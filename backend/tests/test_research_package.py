import json
from pathlib import Path

import pytest
from pydantic import ValidationError

from civicos.rules import Predicate, Rule

DATA = Path(__file__).resolve().parents[2] / "regulatory-data"


def test_research_package_stays_outside_executable_contract():
    package = json.loads((DATA / "guntur-civiclang-candidates.json").read_text())
    manifest = json.loads((DATA / "source-manifest.json").read_text())
    ids = {entry["id"] for entry in manifest}
    assert len(ids) == len(manifest)
    assert all(set(entry["related"]) <= ids for entry in manifest)
    assert package["executable"] is False and package["synthetic"] is False
    requirements = {rule["id"]: rule for rule in package["requirements"]}
    assert len(requirements) == len(package["requirements"])
    for rule in requirements.values():
        ref = rule["source"]
        assert ref["source_id"] in ids
        assert set(rule["dependencies"]) <= requirements.keys()
        assert rule["status"] == "awaiting_review"
        assert rule["professional_review"] == "pending"
        for predicate in rule["applicability"]:
            Predicate.model_validate(predicate)
        if rule["assertion"] is not None:
            Predicate.model_validate(rule["assertion"])
        # Even a structurally minimal transplant cannot mark a real candidate
        # as belonging to the synthetic executable package.
        with pytest.raises(ValidationError, match="synthetic"):
            Rule.model_validate(
                {
                    "id": rule["id"],
                    "version": 1,
                    "title": rule["title"],
                    "source": {
                        "source_id": ref["source_id"],
                        "version": 1,
                        "page": ref["page"] or 1,
                        "clause": ref["clause"],
                        "excerpt": ref["summary"],
                    },
                    "assertion": rule["assertion"]
                    or {"field": "site", "op": "present"},
                    "status": "awaiting_review",
                    "synthetic": package["synthetic"],
                }
            )
