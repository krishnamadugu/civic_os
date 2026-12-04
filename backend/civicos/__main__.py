"""Local utilities for schema export and inspection of trusted fixtures."""

import argparse
import json
from pathlib import Path

from .archive import MAX_BYTES, ingest
from .rules import Rule


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    subcommands = parser.add_subparsers(dest="command", required=True)
    subcommands.add_parser("schema", help="Print the CivicLang JSON Schema")
    extract = subcommands.add_parser(
        "inspect-fixture", help="Inspect a trusted synthetic text or PDF"
    )
    extract.add_argument("path", type=Path)
    subcommands.add_parser(
        "reset-demo",
        help="Back up the SQLite workspace and load fresh fictional records",
    )
    options = parser.parse_args()
    if options.command == "reset-demo":
        from collections import Counter

        from .demo_data import reset_database

        try:
            database, backup, rows = reset_database()
        except (OSError, ValueError) as exc:
            parser.error(str(exc))
        counts = Counter(row["kind"].partition(":")[0] for row in rows)
        print(
            json.dumps(
                {"database": str(database), "backup": str(backup), "records": counts},
                indent=2,
            )
        )
        return
    if options.command == "schema":
        result = Rule.model_json_schema()
    else:
        if options.path.suffix.lower() not in {".txt", ".pdf"}:
            parser.error("Use a trusted synthetic .txt or .pdf file")
        try:
            with options.path.open("rb") as handle:
                contents = handle.read(MAX_BYTES + 1)
            result = ingest(contents, pdf=options.path.suffix.lower() == ".pdf")
        except (OSError, ValueError) as exc:
            parser.error(str(exc))
    print(json.dumps(result, indent=2))


if __name__ == "__main__":
    main()
