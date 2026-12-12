from datetime import date
from decimal import Decimal
from hashlib import sha256

import pytest
from fastapi.routing import APIRoute
from fastapi.testclient import TestClient
from sqlalchemy import create_engine

from civicos import auth, firebase_services, store
from civicos.api import app
from civicos.archive import compare, ingest
from civicos.demo import AMENDMENT_DATE, DEMO_DATE, benefit, package
from civicos.property import Property, geometry
from civicos.rules import Fact, Outcome, evaluate

GOOD = {
    "plot_area": ("120", "yd2"),
    "road_width": ("6", "m"),
    "height": ("10", "m"),
    "front": ("2.5", "m"),
    "floors": ("3", "count"),
}


def measurements(**changes):
    values = GOOD | changes
    return {
        key: Fact.model_validate({"value": value, "unit": unit})
        for key, (value, unit) in values.items()
    }


@pytest.mark.parametrize(
    "rule,changes,expected",
    [
        ("area", {}, Outcome.SATISFIED),
        ("road", {}, Outcome.SATISFIED),
        ("height", {}, Outcome.SATISFIED),
        ("floors", {}, Outcome.SATISFIED),
        ("front", {}, Outcome.SATISFIED),
        ("road", {"road_width": ("5.999", "m")}, Outcome.VIOLATED),
        ("road", {"road_width": ("20", "ft")}, Outcome.SATISFIED),
        ("height", {"height": ("10.001", "m")}, Outcome.VIOLATED),
        ("area", {"plot_area": ("79.99", "m2")}, Outcome.VIOLATED),
        ("front", {"front": (None, "m")}, Outcome.UNKNOWN),
        ("front", {"front": ("3", "m2")}, Outcome.UNKNOWN),
        ("floors", {"floors": ("4", "count")}, Outcome.VIOLATED),
    ],
)
def test_scenarios(rule, changes, expected):
    inputs = measurements(**changes)
    results = evaluate(package(), inputs, DEMO_DATE, "guntur_demo")
    assert results == evaluate(package(), inputs, DEMO_DATE, "guntur_demo")
    selected = next(result for result in results if result.rule_id == rule)
    assert selected.status == expected
    assert selected.synthetic and selected.source.excerpt.startswith("SYNTHETIC")


def test_jurisdiction_and_transition():
    assert all(
        item.status == Outcome.REVIEW
        for item in evaluate(package(), measurements(), DEMO_DATE, "unconfirmed")
    )
    rule = next(rule for rule in package(True) if rule.id == "front")
    assert (
        evaluate(
            [rule], measurements(), AMENDMENT_DATE, "guntur_demo", transition=True
        )[0].status
        == Outcome.REVIEW
    )
    assert (
        evaluate([rule], measurements(), DEMO_DATE, "guntur_demo")[0].status
        == Outcome.NOT_APPLICABLE
    )


def test_conflicts_and_missing_inputs():
    rule = package()[0]
    assert (
        evaluate([rule, rule], measurements(), DEMO_DATE, "guntur_demo")[0].status
        == Outcome.CONFLICT
    )
    circular = rule.model_copy(update={"dependencies": (rule.id,)})
    assert (
        evaluate([circular], measurements(), DEMO_DATE, "guntur_demo")[0].status
        == Outcome.CONFLICT
    )
    assert evaluate([rule], {}, DEMO_DATE, "guntur_demo")[0].status == Outcome.UNKNOWN


@pytest.mark.parametrize(
    "value,expected",
    [(None, Outcome.UNKNOWN), (True, Outcome.VIOLATED), (False, Outcome.SATISFIED)],
)
def test_benefit(value, expected):
    assert (
        evaluate(
            [benefit()], {"owns_house": Fact(value=value)}, DEMO_DATE, "guntur_demo"
        )[0].status
        == expected
    )


def test_geometry():
    profile = Property(
        name="Example",
        facts=measurements(
            width=("9", "m"),
            depth=("12", "m"),
            rear=("1", "m"),
            left=("1", "m"),
            right=("1", "m"),
        ),
    )
    assert geometry(profile)["envelope_m2"] == Decimal("59.5")
    assert (
        geometry(profile.model_copy(update={"shape": "irregular"}))["status"]
        == "unsupported_case"
    )


def test_clause_changes():
    old = ingest(b"front: 2 m\nremove: old")
    new = ingest(b"front: 3 m\nnew: added")
    assert [item["change"] for item in compare(old, new)] == [
        "modified",
        "added",
        "removed",
    ]
    assert ingest(b"a: first\na: second")["review_required"]
    with pytest.raises(ValueError):
        ingest(b"not a pdf", pdf=True)


_TEST_ADMIN_PASSWORD = "fixture-admin-passphrase"


def sign_in_as(client, role="user"):
    email, password = {
        "user": ("demo@civicos.test", "CivicOS-demo-2026"),
        "admin": ("admin@civicos.test", _TEST_ADMIN_PASSWORD),
    }[role]
    response = client.post(
        "/api/session/sign-in",
        json={"email": email, "password": password, "code": "000000"},
    )
    assert response.status_code == 200
    assert response.json() == {"role": role}
    return response


@pytest.fixture
def client(tmp_path, monkeypatch):
    engine = create_engine(f"sqlite:///{tmp_path / 'civicos.sqlite'}")
    monkeypatch.setattr(store, "engine", engine)
    monkeypatch.setenv("CIVICOS_DEMO_ADMIN_PASSWORD", _TEST_ADMIN_PASSWORD)
    monkeypatch.delenv("CIVICOS_DEMO_USER_PASSWORD", raising=False)
    monkeypatch.delenv("CIVICOS_FIREBASE_PROJECT", raising=False)
    with TestClient(app, base_url="https://testserver") as test:
        sign_in_as(test)
        yield test
    engine.dispose()


def add_property(client, name="Demo plot", **kwargs):
    data = {
        "name": name,
        "jurisdiction": "guntur_demo",
        "facts": {
            key: value.model_dump(mode="json")
            for key, value in measurements(
                width=("9", "m"),
                depth=("11.15", "m"),
                rear=("1", "m"),
                left=("1", "m"),
                right=("1", "m"),
            ).items()
        },
    }
    response = client.post("/api/properties", json=data | kwargs)
    assert response.status_code == 201, response.text
    return response.json()["id"]


def test_amendment_end_to_end(client):
    sign_in_as(client, "admin")

    def listed_rules():
        response = client.get("/api/rules")
        response.raise_for_status()
        return {rule["id"]: rule["version"] for rule in response.json()["rules"]}

    assert listed_rules() == dict.fromkeys(
        ("road", "height", "front", "area", "floors", "housing-demo"), 1
    )
    id_ = add_property(client)
    add_property(client, "Prior approval", existing_approval=True)
    add_property(client, "Unconfirmed", jurisdiction="unconfirmed")
    report = f"/api/properties/{id_}/report"
    assert client.get(report).json()["overall"] == "satisfied"
    assert (
        client.post("/api/amendment/approve", json={"reviewer": "Demo"}).status_code
        == 404
    )
    preview = client.post("/api/amendment/import").json()
    assert preview["candidate"]["status"] == "awaiting_review"
    assert len(preview["projected_changes"]) == 2
    assert listed_rules()["front"] == 1
    assert client.get(report).json()["overall"] == "satisfied"
    assert (
        client.post("/api/amendment/approve", json={"reviewer": "Demo"}).status_code
        == 200
    )
    assert (
        client.post("/api/amendment/approve", json={"reviewer": "Demo"}).status_code
        == 409
    )
    revised = client.get(report).json()
    assert listed_rules()["front"] == 2
    assert revised["overall"] == "violated"
    assert {r["rule_id"] for r in revised["results"] if r["status"] == "violated"} == {
        "front"
    }
    assert (
        client.get(report, params={"as_of": date(2026, 6, 30)}).json()["overall"]
        == "satisfied"
    )


def test_document_workflow(client):
    id_ = add_property(client)
    other = add_property(client, "Other")
    url = f"/api/properties/{id_}/documents"
    first = {"text": "plot_area: 120 yd2\nsurvey_number: DEMO-12", "synthetic": True}
    second = {"text": "plot_area: 120 m2\nsurvey_number: DEMO-12", "synthetic": True}
    uploaded = client.post(url, json=first)
    assert uploaded.status_code == 201, uploaded.text
    doc_id = uploaded.json()["id"]
    assert client.post(url, json=first).status_code == 409
    assert client.post(url, json=second).status_code == 201
    assert client.get(f"/api/properties/{other}/documents").json()["documents"] == []
    assert (
        client.post(f"{url}/{doc_id}/confirm", json={"field": "plot_area"}).status_code
        == 200
    )
    assert (
        client.get(f"/api/properties/{id_}/report").json()["overall"]
        == "professional_review_required"
    )
    register = f"/api/properties/{id_}/registration"
    registered = client.get(register).json()
    records = client.get(url).json()
    assert registered["documents"] == records["documents"]
    assert registered["checks"] == records["checks"]
    assert len(registered["documents"]) == 2
    assert client.get(f"/api/properties/{other}/registration").json()["documents"] == []
    assert client.delete(f"{url}/{doc_id}").status_code == 200
    assert len(client.get(register).json()["documents"]) == 1
    assert client.get(f"/api/properties/{id_}/report").json()["overall"] == "satisfied"


def test_security_and_unsupported(client):
    assert (
        client.post(
            "/api/properties", headers={"Origin": "https://external.example"}, json={}
        ).status_code
        == 403
    )
    assert client.post("/api/properties", content=b"x" * 350001).status_code == 413
    assert (
        client.get("/api/properties", headers={"Host": "external.example"}).status_code
        == 400
    )
    id_ = add_property(client, shape="irregular")
    assert (
        client.get(f"/api/properties/{id_}/report").json()["overall"]
        == "unsupported_case"
    )
    assert client.post(f"/api/properties/{id_}/registration/collect").status_code == 200
    assert client.post(f"/api/properties/{id_}/registration/collect").status_code == 200


def test_security_headers_cover_public_and_denied_requests(client):
    client.cookies.clear()
    for scheme in ("http", "https"):
        for path, expected in (("/api/session", 200), ("/api/properties", 401)):
            response = client.get(f"{scheme}://testserver{path}")
            assert response.status_code == expected
            assert response.headers["x-frame-options"] == "DENY"
            assert response.headers["x-content-type-options"] == "nosniff"
            assert response.headers["referrer-policy"] == "no-referrer"
            assert "camera=()" in response.headers["permissions-policy"]
            policy = response.headers["content-security-policy"]
            assert "frame-ancestors 'none'" in policy
            assert "script-src 'self' 'wasm-unsafe-eval'" in policy
            assert "script-src-attr 'none'" in policy
            assert response.headers.get("strict-transport-security") == (
                "max-age=31536000" if scheme == "https" else None
            )


def test_all_restricted_api_routes_require_server_session(client):
    client.cookies.clear()
    public = {
        ("GET", "/api/session"),
        ("GET", "/api/listings"),
        ("POST", "/api/session/sign-in"),
        ("POST", "/api/session/google"),
        ("POST", "/api/session/sign-out"),
        ("POST", "/api/partners"),
    }
    for route in app.routes:
        if isinstance(route, APIRoute) and route.path.startswith("/api/"):
            path = (
                route.path.replace("{id_}", "1" * 32)
                .replace("{doc_id}", "2" * 64)
                .replace("{step}", "collect")
            )
            for method in route.methods:
                if (method, route.path) not in public:
                    assert client.request(method, path).status_code == 401, (
                        method,
                        path,
                    )
    assert client.get("/api/session").json() == {"role": None}


def test_session_cookie_rotates_expires_and_is_revoked_on_sign_out(client):
    original = client.cookies[auth.COOKIE]
    current_response = sign_in_as(client)
    renewed = client.cookies[auth.COOKIE]
    assert original != renewed
    cookie = current_response.headers["set-cookie"]
    assert all(
        flag in cookie for flag in ("HttpOnly", "Secure", "SameSite=strict", "Path=/")
    )
    assert "Domain=" not in cookie
    assert current_response.headers["cache-control"] == "no-store"
    assert store.get("session", renewed) is None
    assert store.get("session", sha256(renewed.encode()).hexdigest()) is not None
    assert (
        client.get(
            "/api/properties", headers={"Cookie": f"{auth.COOKIE}={original}"}
        ).status_code
        == 401
    )
    assert (
        client.post(
            "/api/session/sign-out", headers={"Origin": "https://elsewhere.example"}
        ).status_code
        == 403
    )
    assert client.get("/api/properties").status_code == 200
    assert client.post("/api/session/sign-out").status_code == 200
    assert (
        client.get(
            "/api/properties", headers={"Cookie": f"{auth.COOKIE}={renewed}"}
        ).status_code
        == 401
    )
    sign_in_as(client)
    key = sha256(client.cookies[auth.COOKIE].encode()).hexdigest()
    store.put("session", key, {"role": "user", "expires_at": 0}, replace=True)
    assert client.get("/api/properties").status_code == 401
    assert store.get("session", key) is None


def test_admin_actions_are_authorized_on_server(client, monkeypatch):
    client.cookies.clear()
    pending = client.post(
        "/api/partners",
        json={
            "name": "Fictional Courier",
            "role": "captain",
            "region": "andhra",
            "identity": "governmentId",
        },
    )
    assert pending.status_code == 201
    path = f"/api/admin/partners/{pending.json()['id']}/decision"
    assert client.get("/api/partners").status_code == 401
    sign_in_as(client)
    assert "identity" not in client.get("/api/partners").json()["applications"][0]
    assert client.get("/api/admin/partners").status_code == 403
    assert client.post(path, json={"status": "verified"}).status_code == 403
    assert client.post("/api/amendment/import").status_code == 403
    assert (
        client.post("/api/amendment/approve", json={"reviewer": "Demo"}).status_code
        == 403
    )
    monkeypatch.delenv("CIVICOS_DEMO_ADMIN_PASSWORD")
    assert (
        client.post(
            "/api/session/sign-in",
            json={
                "email": "admin@civicos.test",
                "password": _TEST_ADMIN_PASSWORD,
                "code": "000000",
            },
        ).status_code
        == 401
    )
    monkeypatch.setenv("CIVICOS_DEMO_ADMIN_PASSWORD", _TEST_ADMIN_PASSWORD)
    sign_in_as(client, "admin")
    assert (
        client.get("/api/admin/partners").json()["applications"][0]["identity"]
        == "governmentId"
    )
    assert client.post(path, json={"status": "verified"}).status_code == 200
    assert client.post(path, json={"status": "rejected"}).status_code == 409
    assert client.get("/api/partners").json()["applications"][0]["status"] == "verified"


@pytest.mark.parametrize(
    "data",
    [
        {"name": "<b>Demo</b>"},
        {"name": "Demo\nlabel"},
        {"name": "   "},
        {"existing_approval": "true"},
        {"facts": {"unused": {"value": "7", "unit": "m"}}},
        {"facts": {"height": {"value": "2"}}},
        {"facts": {"height": {"value": "1e99999999", "unit": "m"}}},
        {"facts": {"height": {"value": "1e-99999999", "unit": "m"}}},
    ],
)
def test_property_rejects_invalid_input_on_create_and_update(client, data):
    id_ = add_property(client)
    body = {"name": "Demo", **data}
    for response in (
        client.post("/api/properties", json=body),
        client.put(f"/api/properties/{id_}", json=body),
    ):
        assert response.status_code == 422
        assert response.json() == {"detail": "Invalid request fields"}
    assert len(client.get("/api/properties").json()) == 1


def test_demo_text_is_literal_and_mutations_validate_their_contract(client):
    sign_in_as(client, "admin")
    name = "  O'Brien & Co. · గుంటూరు  "
    property_id = add_property(client, name=name)
    listed = client.get("/api/properties")
    assert listed.json()[0]["profile"]["name"] == name.strip()
    assert listed.headers["x-content-type-options"] == "nosniff"
    assert listed.headers["x-frame-options"] == "DENY"
    assert client.get("/api/properties/invalid/report").status_code == 422

    base = f"/api/properties/{property_id}"
    assert client.post("/api/properties", data={"name": "Demo"}).status_code == 415
    assert client.post("/api/benefits", json={"owns_house": "yes"}).status_code == 422
    assert (
        client.post(
            "/api/amendment/approve", json={"reviewer": "<b>Demo</b>"}
        ).status_code
        == 422
    )
    assert (
        client.post(
            f"{base}/documents",
            json={
                "text": "property_reference: <b>Sample</b>",
                "synthetic": True,
            },
        ).status_code
        == 422
    )
    assert (
        client.post(
            "/api/properties/document-preview",
            json={
                "documents": ["property_reference: Example"],
                "synthetic": 1,
            },
        ).status_code
        == 422
    )
    record = client.post(
        f"{base}/documents",
        json={
            "text": "property_reference: O'Brien & Co.\r\nplot_area: 120 yd2",
            "synthetic": True,
        },
    )
    assert record.status_code == 201
    doc_id = record.json()["id"]
    assert (
        client.post(
            f"{base}/documents/{doc_id}/confirm", json={"field": "unknown"}
        ).status_code
        == 422
    )
    assert client.delete(f"{base}/documents/invalid").status_code == 422


def test_changed_archive_evidence_blocks_execution(client):
    sign_in_as(client, "admin")
    property_id = add_property(client)
    client.post("/api/amendment/import").raise_for_status()
    client.post("/api/amendment/approve", json={"reviewer": "Demo"}).raise_for_status()
    record = store.get("approval", "front-v2")
    record["source_sha256"] = "different"
    store.put("approval", "front-v2", record, replace=True)
    assert client.get(f"/api/properties/{property_id}/report").status_code == 409


@pytest.mark.parametrize(
    "key,value",
    [
        ("width", (None, "m")),
        ("right", ("1", "m2")),
        ("left", ("8", "m")),
        ("footprint", ("53.56", "m2")),
    ],
)
def test_geometry_blocks_false_satisfied(client, key, value):
    facts = measurements(
        width=("9", "m"),
        depth=("11.15", "m"),
        rear=("1", "m"),
        left=("1", "m"),
        right=("1", "m"),
    )
    facts.update(measurements(**{key: value}))
    fact_data = {name: fact.model_dump(mode="json") for name, fact in facts.items()}
    if key == "right":
        assert (
            client.post(
                "/api/properties", json={"name": "Wrong unit", "facts": fact_data}
            ).status_code
            == 422
        )
        # Older records with a wrong unit still produce unknown geometry.
        property_id = add_property(client)
        entry = store.get("property", property_id)
        entry["profile"]["facts"] = fact_data
        store.put("property", property_id, entry, replace=True)
    else:
        property_id = add_property(client, facts=fact_data)
    report = client.get(f"/api/properties/{property_id}/report").json()
    assert all(result["status"] == "satisfied" for result in report["results"])
    assert report["overall"] == ("unknown" if key in {"width", "right"} else "violated")
    assert report["geometry"]["preflight_note"]


@pytest.mark.parametrize(
    "declared,expected", [("100.25", "satisfied"), ("100.24", "conflicting_rules")]
)
def test_area_reconciliation_at_tolerance(client, declared, expected):
    facts = measurements(
        plot_area=(declared, "m2"),
        width=("9", "m"),
        depth=("11.15", "m"),
        rear=("1", "m"),
        left=("1", "m"),
        right=("1", "m"),
    )
    property_id = add_property(
        client, facts={key: fact.model_dump(mode="json") for key, fact in facts.items()}
    )
    report = client.get(f"/api/properties/{property_id}/report").json()
    area = next(result for result in report["results"] if result["rule_id"] == "area")
    assert report["overall"] == expected
    if expected == "conflicting_rules":
        assert area["status"] == "unknown"
        assert report["geometry"]["area_discrepancy"] == {
            "declared_area_m2": float(declared),
            "computed_area_m2": 100.35,
            "tolerance_m2": 0.1,
        }
    else:
        assert area["status"] == "satisfied"
        assert "area_discrepancy" not in report["geometry"]


def test_property_provenance_on_writes_and_legacy_reads(client):
    property_id = add_property(client)
    entry = client.get("/api/properties").json()[0]
    entry["profile"]["facts"]["plot_area"]["provenance"] = "professionally_verified"
    assert client.post("/api/properties", json=entry["profile"]).status_code == 422
    base = f"/api/properties/{property_id}"
    assert client.put(base, json=entry["profile"]).status_code == 422
    store.put("property", property_id, entry, replace=True)
    legacy = client.get("/api/properties").json()[0]["profile"]
    assert legacy["facts"]["plot_area"]["provenance"] == "unknown"
    assert client.get(f"{base}/report").json()["overall"] == "unknown"
    assert client.put(base, json=legacy).status_code == 200


def test_ambiguous_document_and_validation_privacy(client):
    property_id = add_property(client)
    base = f"/api/properties/{property_id}"
    text = "plot_area: 120 yd2\nplot_area: 120 m2\nsurvey_number: DEMO"
    rejected = client.post(f"{base}/documents", json={"text": text})
    assert rejected.status_code == 422
    assert "survey_number" not in rejected.text
    assert (
        client.post(
            f"{base}/documents", json={"text": text, "synthetic": True}
        ).status_code
        == 201
    )
    assert (
        client.get(f"{base}/report").json()["overall"] == "professional_review_required"
    )


def test_candidate_statuses_never_execute():
    for status in ("draft", "ai_extracted", "awaiting_review", "rejected", "withdrawn"):
        rule = package()[0].model_copy(update={"status": status})
        assert evaluate([rule], measurements(), DEMO_DATE, "guntur_demo") == []


def test_property_document_preview_preserves_units_and_does_not_persist(client):
    response = client.post(
        "/api/properties/document-preview",
        json={
            "synthetic": True,
            "documents": [
                "property_reference: Demo plot\nplot_area: 120 yd2\nwidth: 30 ft\nfloors: 2",
                "width: 9.144 m\nheight: 8 m\nsurvey_number: OMIT-ME",
            ],
        },
    )
    assert response.status_code == 200, response.text
    preview = response.json()
    assert preview["name"] == "Demo plot"
    assert preview["facts"]["width"] == {"value": "30", "unit": "ft"}
    assert preview["facts"]["plot_area"] == {"value": "120", "unit": "yd2"}
    assert preview["facts"]["floors"] == {"value": "2", "unit": "count"}
    assert not preview["warnings"]
    assert "OMIT-ME" not in response.text
    assert client.get("/api/properties").json() == []


def test_property_document_preview_withholds_conflicting_values(client):
    response = client.post(
        "/api/properties/document-preview",
        json={
            "synthetic": True,
            "documents": [
                "plot_area: 120 yd2\nheight: 8 m\nheight: 9 m\nfloors: 2.5\nwidth: 10 m2",
                "plot_area: 120 m2\ndepth: 10 m",
            ],
        },
    )
    assert response.status_code == 200, response.text
    preview = response.json()
    assert set(preview["warnings"]) == {"plot_area", "height", "floors", "width"}
    assert set(preview["facts"]) == {"depth"}
    assert (
        client.post(
            "/api/properties/document-preview",
            json={
                "documents": ["property_reference: Demo plot"],
            },
        ).status_code
        == 422
    )


def test_reset_demo_backs_up_existing_workspace_and_seeds_workflows(client):
    from contextlib import closing
    from sqlite3 import connect

    from civicos.demo_data import reset_database

    old_property = add_property(client, name="Previous demo property")
    _, backup, _ = reset_database()
    with closing(connect(backup)) as connection:
        assert connection.execute(
            "SELECT id FROM records WHERE kind = 'property'"
        ).fetchone() == (old_property,)
    assert client.get("/api/properties").status_code == 401
    assert client.get("/api/session").json()["workspace_generation"]
    assert len(client.get("/api/listings").json()["listings"]) == 6

    sign_in_as(client)
    assert client.get(f"/api/properties/{old_property}/report").status_code == 404
    profiles = client.get("/api/properties").json()
    assert len(profiles) == 5
    expected = {
        "Jasmine Grove": Outcome.SATISFIED,
        "Tamarind Court": Outcome.VIOLATED,
        "Riverstone Plot": Outcome.SATISFIED,
        "Neem Lane": Outcome.REVIEW,
        "Orchard Walk": Outcome.UNKNOWN,
    }
    for profile in profiles:
        prefix = profile["profile"]["name"].partition(" · ")[0]
        base = f"/api/properties/{profile['id']}"
        assert client.get(f"{base}/report").json()["overall"] == expected[prefix]
        assert len(client.get(f"{base}/documents").json()["documents"]) == 2
    assert any(
        row["property"].startswith("Riverstone Plot")
        for row in client.get("/api/amendment").json()["projected_changes"]
    )

    partners = client.get("/api/partners").json()["applications"]
    assert len(partners) == 16
    assert {partner["role"] for partner in partners} == {
        "captain",
        "engineer",
        "intermediary",
        "banker",
        "facilitator",
    }
    assert all(
        "identity" not in partner and "work" not in partner for partner in partners
    )
    sign_in_as(client, "admin")
    pending = next(partner for partner in partners if partner["status"] == "pending")
    decision = client.post(
        f"/api/admin/partners/{pending['id']}/decision", json={"status": "verified"}
    )
    assert decision.status_code == 200


def test_firebase_workspace_isolation(client, monkeypatch):
    demo_cookie = client.cookies[auth.COOKIE]
    monkeypatch.setenv("CIVICOS_FIREBASE_PROJECT", "civicos-test-project")
    monkeypatch.setenv("CIVICOS_LOCAL_DEMO_PORT", "8173")
    monkeypatch.setenv("CIVICOS_FIREBASE_WEB_API_KEY", "synthetic-example-api-key")
    monkeypatch.setenv("CIVICOS_FIREBASE_WEB_APP_ID", "1:12345:web:abc")
    token_one, token_two = "1" * 40, "2" * 40
    monkeypatch.setattr(
        firebase_services,
        "google_workspace",
        lambda token, project: {
            token_one: "workspace-one",
            token_two: "workspace-two",
        }.get(token),
    )
    remote_records = {}

    def get(kind, id_):
        return remote_records.get((firebase_services.workspace.get(), kind, id_))

    def put(kind, id_, body, *, replace):
        remote_records[firebase_services.workspace.get(), kind, id_] = body

    def list_records(kind):
        return [
            body
            for (owner, category, _), body in remote_records.items()
            if owner == firebase_services.workspace.get() and category == kind
        ]

    monkeypatch.setattr(firebase_services, "get", get)
    monkeypatch.setattr(firebase_services, "put", put)
    monkeypatch.setattr(firebase_services, "list_records", list_records)
    assert client.get("/api/properties").status_code == 401
    assert (
        client.post(
            "/api/session/sign-in",
            json={"email": "demo@civicos.test", "password": "demo", "code": "000000"},
        ).status_code
        == 403
    )
    assert (
        client.post("/api/session/google", json={"id_token": "x" * 40}).status_code
        == 401
    )
    assert (
        client.post("/api/session/google", json={"id_token": token_one}).status_code
        == 200
    )
    cloud_cookie = client.cookies[auth.COOKIE]
    assert cloud_cookie != demo_cookie
    session = client.get("/api/session")
    assert session.json()["workspace_generation"] == "workspace-one"
    assert session.json()["local_demo_url"] == "http://127.0.0.1:8173/?demo=sign-in"
    assert (
        "https://civicos-test-project.firebaseapp.com"
        in session.headers["content-security-policy"]
    )
    policy = session.headers["content-security-policy"]
    assert "'sha256-k9B74s4HHrP7qsWLxbghlSaym+z4iZhIgo+kxF4g9d4='" in policy
    assert "https://apis.google.com/js/api.js" in policy
    script_policy = next(
        part for part in policy.split(";") if part.strip().startswith("script-src ")
    )
    assert "'unsafe-inline'" not in script_policy
    assert client.get("/api/admin/partners").status_code == 403
    profile = Property(name="Fictional workspace plot").model_dump(mode="json")
    created = client.post("/api/properties", json=profile)
    assert created.status_code == 201
    id_ = created.json()["id"]
    assert store.get("property", id_) is None

    assert (
        client.post("/api/session/google", json={"id_token": token_two}).status_code
        == 200
    )
    assert client.get("/api/properties").json() == []
    assert client.put(f"/api/properties/{id_}", json=profile).status_code == 404
    assert client.get(f"/api/properties/{id_}/registration").status_code == 404
    assert client.post("/api/session/sign-out").status_code == 200
    assert client.get("/api/properties").status_code == 401

    monkeypatch.delenv("CIVICOS_FIREBASE_PROJECT")
    assert (
        client.get(
            "/api/properties", headers={"Cookie": f"{auth.COOKIE}={cloud_cookie}"}
        ).status_code
        == 401
    )
