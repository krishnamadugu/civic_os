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
    insert,
    select,
    update,
)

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


def put(kind: str, id_: str, body: dict, *, replace: bool = False) -> None:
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
    with engine.connect() as connection:
        return connection.scalar(
            select(records.c.body).where(records.c.kind == kind, records.c.id == id_)
        )


def list_records(kind: str) -> list[dict]:
    with engine.connect() as connection:
        return list(
            connection.scalars(
                select(records.c.body)
                .where(records.c.kind == kind)
                .order_by(records.c.id)
            )
        )


def remove(kind: str, id_: str) -> bool:
    with engine.begin() as connection:
        result = connection.execute(
            delete(records).where(records.c.kind == kind, records.c.id == id_)
        )
        return result.rowcount == 1
