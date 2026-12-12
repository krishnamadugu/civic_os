"""Optional Firebase identity and storage for isolated synthetic workspaces."""

import hashlib
import os
import re
from contextvars import ContextVar
from functools import lru_cache
from threading import Lock

import firebase_admin  # type: ignore[import-untyped]
from firebase_admin import auth, firestore
from google.api_core.exceptions import AlreadyExists, NotFound
from google.cloud.firestore import ArrayUnion, Client, transactional
from pydantic import Field

from .rules import Contract

workspace: ContextVar[str | None] = ContextVar("firebase_workspace", default=None)
_APP_LOCK = Lock()


class RecordExists(Exception):
    pass


def project_id() -> str | None:
    return os.environ.get("CIVICOS_FIREBASE_PROJECT") or None


def web_options() -> dict[str, str] | None:
    project = project_id()
    if project is None:
        return None
    api_key = os.environ.get("CIVICOS_FIREBASE_WEB_API_KEY", "")
    app_id = os.environ.get("CIVICOS_FIREBASE_WEB_APP_ID", "")
    if (
        not re.fullmatch(r"[a-z][a-z0-9-]{4,28}[a-z0-9]", project)
        or not re.fullmatch(r"[A-Za-z0-9_-]{20,80}", api_key)
        or not re.fullmatch(r"1:[0-9]+:web:[0-9a-f]+", app_id)
    ):
        raise RuntimeError(
            "Firebase mode requires a project ID, web API key and app ID"
        )
    return {
        "projectId": project,
        "authDomain": f"{project}.firebaseapp.com",
        "apiKey": api_key,
        "appId": app_id,
    }


def local_demo_url() -> str | None:
    port = os.environ.get("CIVICOS_LOCAL_DEMO_PORT", "")
    if not re.fullmatch(r"[1-9][0-9]{0,4}", port) or int(port) > 65535:
        return None
    # Different loopback hostnames keep the two servers' cookies separate.
    return f"http://127.0.0.1:{port}/?demo=sign-in"


def _app(project: str) -> firebase_admin.App:
    with _APP_LOCK:
        try:
            return firebase_admin.get_app(project)
        except ValueError:
            return firebase_admin.initialize_app(
                options={"projectId": project}, name=project
            )


def google_workspace(id_token: str, project: str) -> str | None:
    try:
        claims = auth.verify_id_token(id_token, app=_app(project), check_revoked=True)
    except (auth.InvalidIdTokenError, auth.UserDisabledError, auth.UserNotFoundError):
        return None
    firebase = claims.get("firebase", {})
    uid = claims.get("uid")
    if firebase.get("sign_in_provider") != "google.com" or not isinstance(uid, str):
        return None
    return hashlib.sha256(f"{project}:{uid}".encode()).hexdigest()


@lru_cache(maxsize=2)
def _database(project: str) -> Client:
    return firestore.client(app=_app(project))


def _collection(kind: str):
    owner = workspace.get()
    project = project_id()
    if project is None or owner is None:
        raise RuntimeError("Firestore access requires a Firebase workspace")
    return _database(project).collection("workspaces", owner, kind)


def put(kind: str, id_: str, body: dict, *, replace: bool) -> None:
    ref = _collection(kind).document(id_)
    try:
        if replace:
            ref.update(body)
        else:
            ref.create(body)
    except AlreadyExists as exc:
        raise RecordExists(id_) from exc
    except NotFound as exc:
        raise KeyError(id_) from exc


def get(kind: str, id_: str) -> dict | None:
    return _collection(kind).document(id_).get().to_dict()


def list_records(kind: str) -> list[dict]:
    return [
        body
        for snapshot in _collection(kind).order_by("__name__").stream()
        if (body := snapshot.to_dict()) is not None
    ]


def confirm_field(kind: str, id_: str, field: str) -> dict | None:
    ref = _collection(kind).document(id_)
    try:
        ref.update({"confirmed": ArrayUnion([field])})
    except NotFound:
        return None
    return ref.get().to_dict()


def remove(kind: str, id_: str) -> bool:
    ref = _collection(kind).document(id_)
    project = project_id()
    assert project is not None

    @transactional
    def delete_record(transaction):
        if not ref.get(transaction=transaction).exists:
            return False
        transaction.delete(ref)
        return True

    return delete_record(_database(project).transaction())


class GoogleSignIn(Contract):
    id_token: str = Field(min_length=40, max_length=8192, exclude=True)
