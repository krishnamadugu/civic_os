"""SQLite storage for a single local demonstration workspace."""

import os
from pathlib import Path

from sqlalchemy import (
    JSON,
    Column,
    MetaData,
    String,
    Table,
    create_engine,
    delete,
    func,
    insert,
    select,
    update,
)

from . import firebase_services

DEFAULT_DB = Path(__file__).resolve().parents[1] / "civicos.sqlite"
engine = create_engine(os.environ.get("CIVICOS_DATABASE", f"sqlite:///{DEFAULT_DB}"))
metadata = MetaData()
records = Table(
    "records",
    metadata,
    Column("kind", String, primary_key=True),
    Column("id", String, primary_key=True),
    Column("body", JSON, nullable=False),
)


def initialize() -> None:
    metadata.create_all(engine)


def _cloud_record(kind: str) -> bool:
    return firebase_services.workspace.get() is not None and (
        kind in {"property", "partner"} or kind.startswith(("document:", "progress:"))
    )


def put(kind: str, id_: str, body: dict, *, replace: bool = False) -> None:
    if _cloud_record(kind):
        firebase_services.put(kind, id_, body, replace=replace)
        return
    with engine.begin() as connection:
        statement = (
            update(records)
            .where(records.c.kind == kind, records.c.id == id_)
            .values(body=body)
            if replace
            else insert(records).values(kind=kind, id=id_, body=body)
        )
        result = connection.execute(statement)
        if replace and result.rowcount != 1:
            raise KeyError(id_)


def get(kind: str, id_: str) -> dict | None:
    if _cloud_record(kind):
        return firebase_services.get(kind, id_)
    with engine.connect() as connection:
        return connection.scalar(
            select(records.c.body).where(records.c.kind == kind, records.c.id == id_)
        )


def list_records(kind: str) -> list[dict]:
    if _cloud_record(kind):
        return firebase_services.list_records(kind)
    with engine.connect() as connection:
        return list(
            connection.scalars(
                select(records.c.body)
                .where(records.c.kind == kind)
                .order_by(records.c.id)
            )
        )


def remove(kind: str, id_: str) -> bool:
    if _cloud_record(kind):
        return firebase_services.remove(kind, id_)
    with engine.begin() as connection:
        result = connection.execute(
            delete(records).where(records.c.kind == kind, records.c.id == id_)
        )
        return result.rowcount == 1


def issue_session(
    previous: str | None,
    key: str,
    role: str,
    now: int,
    expires: int,
    owner: str | None = None,
) -> None:
    with engine.begin() as connection:
        expired = records.c.body["expires_at"].as_integer() <= now
        connection.execute(
            delete(records).where(
                records.c.kind == "session",
                expired if previous is None else (expired | (records.c.id == previous)),
            )
        )
        connection.execute(
            insert(records).values(
                kind="session",
                id=key,
                body={
                    "role": role,
                    "expires_at": expires,
                    "owner": owner,
                    "project": firebase_services.project_id(),
                },
            )
        )


def decide_partner(id_: str, status: str) -> bool:
    with engine.begin() as connection:
        result = connection.execute(
            update(records)
            .where(
                records.c.kind == "partner",
                records.c.id == id_,
                records.c.body["status"].as_string() == "pending",
            )
            .values(body=func.json_set(records.c.body, "$.status", status))
        )
        return result.rowcount == 1
