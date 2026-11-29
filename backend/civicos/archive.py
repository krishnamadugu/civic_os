"""Local source ingestion and clause comparison. Synthetic release only."""

import re
from datetime import UTC, datetime
from hashlib import sha256
from io import BytesIO

from pypdf import PdfReader
from pypdf.errors import PdfReadError

MAX_BYTES = 256_000
CLAUSE = re.compile(r"^([a-zA-Z][a-zA-Z0-9_-]{0,39})\s*:\s*(.+)$")


def ingest(data: bytes, *, pdf: bool = False) -> dict:
    if not data or len(data) > MAX_BYTES:
        raise ValueError("Document must contain 1–256,000 bytes")
    if pdf:
        if not data.startswith(b"%PDF-"):
            raise ValueError("Expected PDF signature")
        try:
            reader = PdfReader(BytesIO(data))
            if reader.is_encrypted or len(reader.pages) > 12:
                raise ValueError("Use an unencrypted PDF with up to 12 pages")
            pages = [page.extract_text() or "" for page in reader.pages]
        except (PdfReadError, KeyError, IndexError, RecursionError) as exc:
            raise ValueError("Unreadable PDF") from exc
    else:
        try:
            pages = [data.decode("utf-8")]
        except UnicodeDecodeError as exc:
            raise ValueError("Expected UTF-8 text") from exc
    if sum(map(len, pages)) > MAX_BYTES or any("\x00" in page for page in pages):
        raise ValueError("Invalid extracted text")
    clauses = {}
    duplicates = set()
    for number, page in enumerate(pages, 1):
        for line in page.splitlines():
            match = CLAUSE.fullmatch(line.strip())
            if match:
                key, content = match.groups()
                if key in clauses:
                    duplicates.add(key)
                clauses[key] = {"page": number, "text": content}
    for key in duplicates:
        del clauses[key]
    return {
        "checksum": sha256(data).hexdigest(),
        "pages": pages,
        "clauses": clauses,
        "retrieved_at": datetime.now(UTC).isoformat(),
        "review_required": not bool(clauses) or bool(duplicates),
        "duplicate_clauses": sorted(duplicates),
        "synthetic": True,
    }


def compare(before: dict, after: dict) -> list[dict]:
    old, new = before["clauses"], after["clauses"]
    return [
        {
            "clause": key,
            "before": old.get(key),
            "after": new.get(key),
            "change": "added"
            if key not in old
            else "removed"
            if key not in new
            else "modified",
        }
        for key in sorted(old.keys() | new.keys())
        if (old.get(key) or {}).get("text") != (new.get(key) or {}).get("text")
    ]
