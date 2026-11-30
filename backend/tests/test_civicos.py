from datetime import date
from decimal import Decimal

import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine

from civicos import store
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


@pytest.fixture
def client(tmp_path, monkeypatch):
    engine = create_engine(f"sqlite:///{tmp_path / 'civicos.sqlite'}")
    monkeypatch.setattr(store, "engine", engine)
    with TestClient(app) as test:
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
    assert client.delete(f"{url}/{doc_id}").status_code == 200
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


def test_changed_archive_evidence_blocks_execution(client):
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
    property_id = add_property(
        client,
        facts={name: fact.model_dump(mode="json") for name, fact in facts.items()},
    )
    report = client.get(f"/api/properties/{property_id}/report").json()
    assert all(result["status"] == "satisfied" for result in report["results"])
    assert report["overall"] == ("unknown" if key in {"width", "right"} else "violated")
    assert report["geometry"]["preflight_note"]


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
