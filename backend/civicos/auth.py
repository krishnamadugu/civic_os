"""Server-owned sessions for the loopback demo workspace."""

import hashlib
import os
import re
import secrets
import time
from collections import deque
from threading import Lock
from typing import Literal

from fastapi import HTTPException, Request, Response
from pydantic import Field

from . import firebase_services, store
from .rules import Contract

Role = Literal["user", "admin"]
COOKIE = "__Host-civicos_session"
LIFETIME = 8 * 60 * 60
SESSION_KIND = "session"
_TOKEN = re.compile(r"[A-Za-z0-9_-]{43}")
_DEMO_PASSWORD = "CivicOS-demo-2026"
_FAILED_LOGINS: deque[float] = deque(maxlen=12)
_LOGIN_LOCK = Lock()


class SignIn(Contract):
    email: str = Field(min_length=3, max_length=254)
    password: str = Field(min_length=1, max_length=128)
    code: str = Field(pattern=r"^[0-9]{6}$")


def _session_key(request: Request) -> str | None:
    token = request.cookies.get(COOKIE, "")
    if not _TOKEN.fullmatch(token):
        return None
    return hashlib.sha256(token.encode("ascii")).hexdigest()


def identity(request: Request) -> tuple[Role | None, str | None]:
    key = _session_key(request)
    record = store.get(SESSION_KIND, key) if key is not None else None
    if not record:
        return None, None
    if record["expires_at"] <= int(time.time()):
        assert key is not None
        store.remove(SESSION_KIND, key)
        return None, None
    owner = record.get("owner")
    project = firebase_services.project_id()
    if project is not None:
        if isinstance(owner, str) and record.get("project") == project:
            return "user", owner
        return None, None
    role = record.get("role")
    if owner is None and role in ("user", "admin"):
        return role, None
    return None, None


def _authenticate(payload: SignIn) -> Role:
    now = time.monotonic()
    with _LOGIN_LOCK:
        while _FAILED_LOGINS and _FAILED_LOGINS[0] <= now - 60:
            _FAILED_LOGINS.popleft()
        if len(_FAILED_LOGINS) == _FAILED_LOGINS.maxlen:
            raise HTTPException(
                429, "Too many sign-in attempts. Try again in a minute."
            )
        email = payload.email.strip().casefold()
        admin_password = os.environ.get("CIVICOS_DEMO_ADMIN_PASSWORD", "")
        role: Role | None = None
        expected = _DEMO_PASSWORD
        if email == "demo@civicos.test":
            role = "user"
            expected = os.environ.get("CIVICOS_DEMO_USER_PASSWORD", _DEMO_PASSWORD)
        elif (
            email == "admin@civicos.test"
            and len(admin_password) >= 12
            and admin_password
            not in {
                _DEMO_PASSWORD,
                os.environ.get("CIVICOS_DEMO_USER_PASSWORD", _DEMO_PASSWORD),
            }
        ):
            role = "admin"
            expected = admin_password
        matches = secrets.compare_digest(
            payload.password.encode("utf-8", errors="surrogatepass"),
            expected.encode("utf-8", errors="surrogatepass"),
        )
        if role is not None and expected and matches and payload.code == "000000":
            return role
        _FAILED_LOGINS.append(now)
        raise HTTPException(401, "Sign-in details were not accepted")


def start_session(request: Request, response: Response, payload: SignIn) -> Role:
    if firebase_services.project_id() is not None:
        raise HTTPException(403, "Use Google sign-in")
    return issue_cookie(request, response, _authenticate(payload))


def issue_cookie(
    request: Request, response: Response, role: Role, owner: str | None = None
) -> Role:
    key = _session_key(request)
    token = secrets.token_urlsafe(32)
    now = int(time.time())
    store.issue_session(
        key,
        hashlib.sha256(token.encode("ascii")).hexdigest(),
        role,
        now,
        now + LIFETIME,
        owner,
    )
    response.set_cookie(
        COOKIE, token, max_age=LIFETIME, secure=True, httponly=True, samesite="strict"
    )
    return role


def end_session(request: Request, response: Response) -> None:
    key = _session_key(request)
    if key is not None:
        store.remove(SESSION_KIND, key)
    response.delete_cookie(COOKIE, secure=True, httponly=True, samesite="strict")
