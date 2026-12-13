"""Export the server-generated fictional fixtures for the static demo."""

import json
import os
import tempfile
from pathlib import Path

from fastapi.encoders import jsonable_encoder


def main() -> None:
    with tempfile.TemporaryDirectory() as workspace:
        os.environ.pop("CIVICOS_FIREBASE_PROJECT", None)
        os.environ["CIVICOS_DATABASE"] = f"sqlite:///{workspace}/fixtures.sqlite"
        from civicos import api, store
        from civicos.demo_data import seed_records

        store.initialize()
        for row in seed_records("browser-v1"):
            store.put(row["kind"], row["id"], row["body"])
        properties = api.properties()
        sources = api.sources()
        for archive in sources["synthetic_archives"]:
            archive.pop("retrieved_at", None)
        fixture = {
            "listings": api.listings(),
            "properties": properties,
            "partners": api.list_partners(),
            "rules": api.current_rules(),
            "sources": sources,
            "amendment": api.amendment(),
            "benefits": {
                key: api.benefits(api.BenefitInput(owns_house=value))
                for key, value in (("true", True), ("false", False), ("null", None))
            },
            "records": {
                item["id"]: {
                    "report": api.report(item["id"]),
                    "registration": api.registration(item["id"]),
                }
                for item in properties
            },
        }
    destination = Path(__file__).resolve().parents[1] / "assets/demo/workspace.json"
    destination.write_text(
        json.dumps(
            jsonable_encoder(fixture),
            ensure_ascii=False,
            sort_keys=True,
            separators=(",", ":"),
        )
        + "\n",
        encoding="utf-8",
    )


if __name__ == "__main__":
    main()
