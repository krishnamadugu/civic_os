"""Same-origin API for the single-user, synthetic CivicOS release."""

from contextlib import asynccontextmanager
from datetime import UTC, date, datetime
from functools import lru_cache
from pathlib import Path
from typing import Annotated, Literal
from uuid import uuid4

from fastapi import FastAPI, HTTPException, Request, Response
from fastapi import Path as PathParameter
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse, RedirectResponse
from fastapi.staticfiles import StaticFiles
from firebase_admin.exceptions import FirebaseError  # type: ignore[import-untyped]
from google.api_core.exceptions import GoogleAPIError
from google.auth.exceptions import GoogleAuthError
from pydantic import Field, StrictBool
from sqlalchemy.exc import IntegrityError
from starlette.concurrency import run_in_threadpool
from starlette.datastructures import Headers
from starlette.middleware.trustedhost import TrustedHostMiddleware
from starlette.types import ASGIApp, Receive, Scope, Send

from . import auth, firebase_services, store
from .archive import compare, ingest
from .compiler import compile_mock
from .demo import AMENDMENT_DATE, benefit, package
from .dependencies import suggested_graph
from .documents import consistency, fields, suggest_property
from .property import Property, PropertyInput, area_discrepancy, geometry
from .rules import Contract, Fact, Outcome, Rule, evaluate
from .validation import DocumentText, Label, SyntheticOnly

DEMO_DAY = date(2026, 11, 29)
STEPS = (
    ("collect", "Collect the synthetic transaction records", ()),
    ("compare", "Review synthetic record discrepancies", ("collect",)),
    ("contact", "Confirm the transaction checklist with the district registrar", ()),
)
# FlutterFire 4.2.0 emits fixed core and auth imports with two indentation
# variants for browsers with and without Trusted Types.
_FIREBASE_LOADER_HASHES = (
    "'sha256-k9B74s4HHrP7qsWLxbghlSaym+z4iZhIgo+kxF4g9d4=' "
    "'sha256-7tDkSCDe5DW5/kf4TTDKmkk5h7vbSL8Y4ucIvVt6Xo4=' "
    "'sha256-b9cYi649gu7hyz5JsxLwe4DAi5xoxETEPFyy+lQi2hU=' "
    "'sha256-7yHurI20JEJ0QMXlofZYIa+i8zd1LxHH1W8hHQKt97I=' "
)
REGISTRAR = "https://guntur.ap.gov.in/registrations-and-stamps-department/"


@asynccontextmanager
async def lifespan(app: FastAPI):
    firebase_services.web_options()
    store.initialize()
    yield


app = FastAPI(
    title="CivicOS | Synthetic demonstration",
    lifespan=lifespan,
    docs_url=None,
    redoc_url=None,
)
app.add_middleware(
    TrustedHostMiddleware, allowed_hosts=["localhost", "127.0.0.1", "testserver"]
)


class LocalRequests:
    def __init__(self, app: ASGIApp):
        self.app = app

    async def __call__(self, scope: Scope, receive: Receive, send: Send) -> None:
        if scope["type"] != "http" or scope["method"] in {"GET", "HEAD", "OPTIONS"}:
            await self.app(scope, receive, send)
            return
        headers = Headers(scope=scope)
        origin, host = headers.get("origin"), headers.get("host", "")
        if headers.get("sec-fetch-site") in {"cross-site", "same-site"} or (
            origin and origin not in {f"http://{host}", f"https://{host}"}
        ):
            await JSONResponse(
                {"detail": "Cross-origin write denied"}, status_code=403
            )(scope, receive, send)
            return
        body = bytearray()
        while True:
            message = await receive()
            if message["type"] == "http.disconnect":
                return
            chunk = message.get("body", b"")
            if len(body) + len(chunk) > 350_000:
                await JSONResponse({"detail": "Request too large"}, status_code=413)(
                    scope, receive, send
                )
                return
            body.extend(chunk)
            if not message.get("more_body", False):
                break

        media_type = headers.get("content-type", "").split(";", 1)[0].strip().lower()
        if body and media_type != "application/json":
            await JSONResponse({"detail": "Use application/json"}, status_code=415)(
                scope, receive, send
            )
            return

        async def replay():
            return {"type": "http.request", "body": bytes(body), "more_body": False}

        await self.app(scope, replay, send)


app.add_middleware(LocalRequests)


CONTENT_SECURITY_POLICY = (
    "default-src 'none'; "
    "script-src 'self' 'wasm-unsafe-eval'; script-src-attr 'none'; "
    "style-src 'self' 'unsafe-inline'; img-src 'self' data: blob:; "
    "font-src 'self' data:; connect-src 'self'; worker-src 'self' blob:; "
    "manifest-src 'self'; object-src 'none'; frame-src 'none'; "
    "frame-ancestors 'none'; base-uri 'self'; form-action 'self'"
)
_PUBLIC_API = {
    ("GET", "/api/session"),
    ("GET", "/api/listings"),
    ("POST", "/api/session/sign-in"),
    ("POST", "/api/session/google"),
    ("POST", "/api/session/sign-out"),
    ("POST", "/api/partners"),
}
_ADMIN_API = {
    ("POST", "/api/amendment/import"),
    ("POST", "/api/amendment/approve"),
    ("GET", "/api/admin/partners"),
}


@app.middleware("http")
async def protect_api(request: Request, call_next):
    path = request.scope["path"].rstrip("/")
    endpoint = (request.method, path)
    api_route = path == "/api" or path.startswith("/api/")
    project = firebase_services.project_id()
    public = endpoint in _PUBLIC_API and not (
        project and endpoint == ("POST", "/api/partners")
    )
    if api_route and not public:
        role, owner = await run_in_threadpool(auth.identity, request)
        admin_required = (
            path == "/api/admin"
            or path.startswith("/api/admin/")
            or endpoint in _ADMIN_API
        )
        if role is None:
            response = JSONResponse({"detail": "Sign in to continue"}, status_code=401)
        elif admin_required and role != "admin":
            response = JSONResponse(
                {"detail": "Admin access is required"}, status_code=403
            )
        else:
            scope_token = firebase_services.workspace.set(owner)
            try:
                response = await call_next(request)
            finally:
                firebase_services.workspace.reset(scope_token)
    else:
        response = await call_next(request)
    if api_route:
        response.headers["Cache-Control"] = "no-store"
    elif path in {
        "",
        "/index.html",
        "/workspace",
        "/workspace/index.html",
        "/flutter_bootstrap.js",
        "/main.dart.js",
    }:
        response.headers["Cache-Control"] = "no-cache"
    policy = CONTENT_SECURITY_POLICY
    if project:
        auth_origin = f"https://{project}.firebaseapp.com"
        policy = (
            policy.replace(
                "script-src 'self'",
                "script-src 'self' https://www.gstatic.com/firebasejs/ "
                "https://apis.google.com/js/api.js "
                "https://apis.google.com/_/scs/abc-static/_/js/ "
                + _FIREBASE_LOADER_HASHES.strip(),
            )
            .replace(
                "connect-src 'self';",
                f"connect-src 'self' {auth_origin} https://identitytoolkit.googleapis.com "
                "https://securetoken.googleapis.com https://www.googleapis.com; "
                f"frame-src {auth_origin};",
            )
            .replace("frame-src 'none'; ", "")
        )
        response.headers["Cross-Origin-Opener-Policy"] = "same-origin-allow-popups"
    response.headers["Content-Security-Policy"] = policy
    if request.url.scheme == "https":
        response.headers["Strict-Transport-Security"] = "max-age=31536000"
    response.headers["Permissions-Policy"] = (
        "camera=(), microphone=(), geolocation=(), payment=()"
    )
    response.headers["X-Content-Type-Options"] = "nosniff"
    response.headers["X-Frame-Options"] = "DENY"
    response.headers["Referrer-Policy"] = "no-referrer"
    return response


@app.exception_handler(FirebaseError)
@app.exception_handler(GoogleAPIError)
@app.exception_handler(GoogleAuthError)
async def firebase_unavailable(request: Request, error: Exception):
    return JSONResponse(
        {"detail": "Firebase is unavailable. Check the server configuration."},
        status_code=503,
    )


@app.get("/api/session")
def session(request: Request):
    role, owner = auth.identity(request)
    options = firebase_services.web_options()
    if options is not None:
        return {
            "role": role,
            "workspace_generation": owner,
            "firebase": options,
            "local_demo_url": firebase_services.local_demo_url(),
        }
    generation = store.get("workspace", "generation")
    return {
        "role": role,
        **({"workspace_generation": generation["id"]} if generation else {}),
    }


@app.get("/api/listings")
def listings():
    from .demo_data import LISTINGS

    fields = ("title", "region", "district", "journey", "details", "price", "summary")
    return {
        "listings": [
            {field: entry[field] for field in fields}
            for entry in (
                [] if firebase_services.project_id() else store.list_records("listing")
            )
            or LISTINGS
        ]
    }


@app.post("/api/session/sign-in")
def sign_in(request: Request, response: Response, payload: auth.SignIn):
    return {"role": auth.start_session(request, response, payload)}


@app.post("/api/session/google")
def sign_in_google(
    request: Request, response: Response, payload: firebase_services.GoogleSignIn
):
    project = firebase_services.project_id()
    if project is None:
        raise HTTPException(404, "Google sign-in is not enabled")
    owner = firebase_services.google_workspace(payload.id_token, project)
    if owner is None:
        raise HTTPException(401, "Google sign-in was not accepted")
    return {"role": auth.issue_cookie(request, response, "user", owner)}


@app.post("/api/session/sign-out")
def sign_out(request: Request, response: Response):
    auth.end_session(request, response)
    return {"role": None}


class PartnerApplication(Contract):
    name: Label
    role: Literal["captain", "intermediary", "engineer", "banker", "facilitator"]
    region: Literal["andhra", "telangana"]
    identity: Literal["aadhaar", "governmentId"]
    work: Literal["portfolio", "reference"] | None = None


class PartnerDecision(Contract):
    status: Literal["verified", "rejected"]


@app.post("/api/partners", status_code=201)
def apply_partner(payload: PartnerApplication):
    if len(payload.name) < 2 or (payload.role != "captain") != (
        payload.work is not None
    ):
        raise HTTPException(422, "Provide the sample evidence for the selected role")
    id_ = uuid4().hex
    store.put("partner", id_, {**payload.model_dump(), "id": id_, "status": "pending"})
    return {"id": id_, "status": "pending"}


@app.get("/api/partners")
def list_partners():
    return {
        "applications": [
            {
                key: value
                for key, value in entry.items()
                if key
                in {
                    "id",
                    "name",
                    "role",
                    "region",
                    "status",
                    "summary",
                    "catalog_entry",
                }
            }
            for entry in store.list_records("partner")
        ]
    }


@app.get("/api/admin/partners")
def admin_partners():
    return {"applications": store.list_records("partner")}


@app.post("/api/admin/partners/{id_}/decision")
def decide_partner(
    id_: Annotated[str, PathParameter(pattern=r"^[0-9a-f]{32}$")],
    payload: PartnerDecision,
):
    if not store.decide_partner(id_, payload.status):
        raise HTTPException(409, "Application is missing or already reviewed")
    return {"status": payload.status}


PropertyId = Annotated[str, PathParameter(pattern=r"^[0-9a-f]{32}$")]
DocumentId = Annotated[str, PathParameter(pattern=r"^[0-9a-f]{64}$")]


@app.exception_handler(RequestValidationError)
async def invalid_request(request: Request, error: RequestValidationError):
    # Validation errors can contain complete submitted documents in "input".
    return JSONResponse({"detail": "Invalid request fields"}, status_code=422)


def require(kind: str, id_: str) -> dict:
    record = store.get(kind, id_)
    if record is None:
        raise HTTPException(404, "Record not found")
    return record


class SyntheticText(Contract):
    text: DocumentText
    synthetic: SyntheticOnly


class PropertyPreview(Contract):
    documents: list[DocumentText] = Field(min_length=1, max_length=3)
    synthetic: SyntheticOnly


@app.post("/api/properties/document-preview")
def preview_property(payload: PropertyPreview):
    try:
        archives = [ingest(document.encode()) for document in payload.documents]
    except ValueError as exc:
        raise HTTPException(422, str(exc)) from exc
    return suggest_property(archives)


class Approval(Contract):
    reviewer: Label


class Confirm(Contract):
    field: Literal[
        "survey_number",
        "property_reference",
        "plot_area",
        "registration_reference",
        "document_date",
    ]


class BenefitInput(Contract):
    owns_house: StrictBool | None = None


@app.get("/api/properties")
def properties():
    return [
        {**entry, "profile": stored_profile(entry).model_dump(mode="json")}
        for entry in store.list_records("property")
    ]


def stored_profile(entry: dict) -> Property:
    profile = Property.model_validate(entry["profile"])
    for key, fact in profile.facts.items():
        if fact.provenance == "professionally_verified":
            profile.facts[key] = fact.model_copy(update={"provenance": "unknown"})
    return profile


@app.post("/api/properties", status_code=201)
def create_property(profile: PropertyInput):
    id_ = uuid4().hex
    entry = {"id": id_, "profile": profile.model_dump(mode="json")}
    store.put("property", id_, entry)
    return entry


@app.put("/api/properties/{id_}")
def update_property(id_: PropertyId, profile: PropertyInput):
    require("property", id_)
    entry = {"id": id_, "profile": profile.model_dump(mode="json")}
    store.put("property", id_, entry, replace=True)
    return entry


def results_for(profile: Property, rules: list[Rule], as_of: date):
    if (
        profile.category != "residential"
        or profile.shape != "rectangle"
        or profile.special_cases
    ):
        return []
    discrepancy = area_discrepancy(profile)
    facts = profile.facts
    if discrepancy:
        facts = {key: fact for key, fact in facts.items() if key != "plot_area"}
    return evaluate(
        rules,
        facts,
        as_of,
        profile.jurisdiction,
        transition=profile.existing_approval or profile.pending_application,
    )


def active_package(as_of: date) -> list[Rule]:
    base = package()
    approval = (
        None if firebase_services.project_id() else store.get("approval", "front-v2")
    )
    if approval and as_of >= AMENDMENT_DATE:
        rule = Rule.model_validate(approval["rule"])
        expected = amendment_candidate().model_dump()
        expected.update(status="approved", reviewer=rule.reviewer)
        if (
            approval.get("source_sha256") != fixture(True)["checksum"]
            or rule.model_dump() != expected
        ):
            raise HTTPException(
                409, "Archived amendment evidence changed. Review required."
            )
        return [item for item in base if item.id != rule.id] + [rule]
    return base


@app.get("/api/rules")
def current_rules():
    return {"as_of": DEMO_DAY, "rules": [*active_package(DEMO_DAY), benefit()]}


@app.get("/api/properties/{id_}/report")
def report(id_: PropertyId, as_of: date = DEMO_DAY):
    profile = stored_profile(require("property", id_))
    results = results_for(profile, active_package(as_of), as_of)
    calculated = geometry(profile)
    discrepancy = area_discrepancy(profile)
    if discrepancy:
        calculated["area_discrepancy"] = discrepancy
    entries = store.list_records(f"document:{id_}")
    checks = consistency(entries)
    geometry_blocked = calculated["status"] == "no_envelope" or calculated.get(
        "footprint_exceeds_envelope_area", False
    )
    if geometry_blocked:
        calculated["preflight_note"] = (
            "The proposed scheme exceeds the geometric envelope."
        )
    elif calculated["status"] == "unknown":
        calculated["preflight_note"] = (
            "Complete the plot and setback inputs to assess the envelope."
        )
    if not results:
        status = Outcome.UNSUPPORTED
    elif (
        any(result.status == Outcome.VIOLATED and result.critical for result in results)
        or geometry_blocked
    ):
        status = Outcome.VIOLATED
    elif any(result.status == Outcome.REVIEW for result in results):
        status = Outcome.REVIEW
    elif discrepancy or any(result.status == Outcome.CONFLICT for result in results):
        status = Outcome.CONFLICT
    elif any(
        result.status == Outcome.UNKNOWN and result.critical for result in results
    ) or not any(result.status == Outcome.SATISFIED for result in results):
        status = Outcome.UNKNOWN
    elif any(check["conflict"] for check in checks) or any(
        entry["review_required"] for entry in entries
    ):
        status = Outcome.REVIEW
    elif calculated["status"] != "calculated":
        status = Outcome.UNKNOWN
    else:
        status = Outcome.SATISFIED
    return {
        "synthetic": True,
        "as_of": as_of,
        "overall": status,
        "results": results,
        "geometry": calculated,
        "documents": checks,
        "property": profile.name,
    }


@app.get("/api/properties/{id_}/documents")
def documents(id_: PropertyId):
    require("property", id_)
    return document_register(id_)


def document_register(id_: str):
    entries = store.list_records(f"document:{id_}")
    return {"documents": entries, "checks": consistency(entries)}


def document_entry(text: str) -> dict:
    try:
        document = ingest(text.encode())
    except ValueError as exc:
        raise HTTPException(422, str(exc)) from exc
    entry = {
        "id": document["checksum"],
        "fields": fields(document["clauses"]),
        "confirmed": [],
        "synthetic": True,
        "review_required": document["review_required"],
    }
    if not entry["fields"]:
        raise HTTPException(422, "No supported record fields found")
    return entry


@app.post("/api/properties/{id_}/documents", status_code=201)
def upload_document(id_: PropertyId, payload: SyntheticText):
    require("property", id_)
    entry = document_entry(payload.text)
    kind = f"document:{id_}"
    try:
        store.put(kind, entry["id"], entry)
    except (IntegrityError, firebase_services.RecordExists) as exc:
        raise HTTPException(409, "Document already exists") from exc
    return entry


@app.post("/api/properties/{id_}/documents/{doc_id}/confirm")
def confirm_document(id_: PropertyId, doc_id: DocumentId, payload: Confirm):
    kind = f"document:{id_}"
    entry = require(kind, doc_id)
    if payload.field not in entry["fields"]:
        raise HTTPException(422, "Field is absent")
    if firebase_services.workspace.get() is not None:
        confirmed = firebase_services.confirm_field(kind, doc_id, payload.field)
        if confirmed is None:
            raise HTTPException(404, "Document not found")
        confirmed["confirmed"] = sorted(confirmed["confirmed"])
        return confirmed
    entry["confirmed"] = sorted(set(entry["confirmed"]) | {payload.field})
    store.put(kind, doc_id, entry, replace=True)
    return entry


@app.delete("/api/properties/{id_}/documents/{doc_id}")
def delete_document(id_: PropertyId, doc_id: DocumentId):
    if not store.remove(f"document:{id_}", doc_id):
        raise HTTPException(404, "Document not found")
    return {"deleted": True}


@app.get("/api/properties/{id_}/registration")
def registration(id_: PropertyId):
    require("property", id_)
    progress = {item["step"] for item in store.list_records(f"progress:{id_}")}
    return {
        "synthetic": True,
        "authority_url": REGISTRAR,
        "charges": "official confirmation required",
        **document_register(id_),
        "graph": suggested_graph(STEPS),
        "steps": [
            {
                "id": step,
                "title": title,
                "suggested_dependencies": dependencies,
                "complete": step in progress,
                "suggested_next": step not in progress
                and set(dependencies) <= progress,
            }
            for step, title, dependencies in STEPS
        ],
    }


@app.post("/api/properties/{id_}/registration/{step}")
def complete_step(id_: PropertyId, step: Annotated[str, PathParameter(max_length=20)]):
    require("property", id_)
    if step not in {item[0] for item in STEPS}:
        raise HTTPException(404, "Step not found")
    try:
        store.put(f"progress:{id_}", step, {"step": step})
    except (IntegrityError, firebase_services.RecordExists):
        pass
    return registration(id_)


@lru_cache(maxsize=2)
def fixture(amended: bool) -> dict:
    selected = package(amended)
    text = "\n".join(f"{rule.id}: {rule.source.excerpt}" for rule in selected)
    archived = ingest(text.encode())
    return {
        **archived,
        "source_id": "synthetic-guntur",
        "authority": "CivicOS synthetic fixtures",
        "jurisdiction": "guntur_demo",
        "version": 2 if amended else 1,
        "related_versions": [1 if amended else 2],
        "verification": "synthetic_only",
        "title": "Synthetic Guntur construction rules",
        "effective_from": AMENDMENT_DATE if amended else selected[0].effective_from,
    }


@app.get("/api/sources")
def sources():
    return {
        "synthetic_archives": [fixture(False), fixture(True)],
        "official_research": [
            {
                "title": "Guntur municipal services",
                "url": "https://guntur.cdma.ap.gov.in/services",
            },
            {
                "title": "APCRDA orders and rules",
                "url": "https://crda.ap.gov.in/APCRDAV2/Views/DynamicHorizantalGovTab.aspx",
            },
            {"title": "Guntur Registration and Stamps", "url": REGISTRAR},
            {
                "title": "PMAY-U 2.0 guidelines",
                "url": "https://pmay-urban.gov.in/guideline",
            },
        ],
    }


def amendment_candidate() -> Rule:
    rule = next(rule for rule in package(True) if rule.id == "front")
    return compile_mock(rule, fixture(True))


@app.post("/api/amendment/import")
def import_amendment():
    draft = amendment_candidate().model_dump(mode="json")
    try:
        store.put("candidate", "front-v2", draft)
    except IntegrityError:
        pass
    return amendment()


@app.post("/api/amendment/approve")
def approve_amendment(payload: Approval):
    draft = require("candidate", "front-v2")
    if draft != amendment_candidate().model_dump(mode="json"):
        raise HTTPException(
            409, "Archived amendment candidate changed. Review required."
        )
    if not payload.reviewer.strip():
        raise HTTPException(422, "Reviewer label is required")
    rule = Rule.model_validate(
        {**draft, "status": "approved", "reviewer": payload.reviewer.strip()}
    )
    try:
        store.put(
            "approval",
            "front-v2",
            {
                "rule": rule.model_dump(mode="json"),
                "recorded_at": datetime.now(UTC).isoformat(),
                "source_sha256": fixture(True)["checksum"],
            },
        )
    except IntegrityError as exc:
        raise HTTPException(409, "Synthetic amendment already approved") from exc
    return amendment()


@app.get("/api/amendment")
def amendment():
    changes = compare(fixture(False), fixture(True))
    statuses = []
    for entry in store.list_records("property"):
        profile = stored_profile(entry)
        if profile.jurisdiction != "guntur_demo":
            continue
        before = {
            item.rule_id: item.status
            for item in results_for(profile, package(), DEMO_DAY)
        }
        after = {
            item.rule_id: item.status
            for item in results_for(profile, package(True), DEMO_DAY)
        }
        for rule in sorted(before.keys() & after.keys()):
            if before[rule] != after[rule]:
                statuses.append(
                    {
                        "property": profile.name,
                        "id": entry["id"],
                        "rule": rule,
                        "before": before[rule],
                        "after": after[rule],
                    }
                )
    return {
        "synthetic": True,
        "changes": changes,
        "effective_from": AMENDMENT_DATE,
        "candidate": None
        if firebase_services.project_id()
        else store.get("candidate", "front-v2"),
        "approval": None
        if firebase_services.project_id()
        else store.get("approval", "front-v2"),
        "projected_changes": statuses,
    }


@app.post("/api/benefits")
def benefits(payload: BenefitInput):
    facts = {"owns_house": Fact(value=payload.owns_house)}
    return {
        "synthetic": True,
        "results": evaluate([benefit()], facts, DEMO_DAY, "guntur_demo"),
    }


@app.get("/", include_in_schema=False)
@app.get("/index.html", include_in_schema=False)
def open_story() -> RedirectResponse:
    return RedirectResponse("/motion/", status_code=302)


web = Path(__file__).resolve().parents[2] / "frontend" / "build" / "web"
if web.is_dir():
    app.mount("/", StaticFiles(directory=web, html=True), name="frontend")
