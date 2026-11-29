"""Invented thresholds and clauses for the offline scenario."""

from datetime import date
from decimal import Decimal

from .rules import Predicate, Rule, SourceRef

DEMO_DATE = date(2026, 1, 1)
AMENDMENT_DATE = date(2026, 7, 1)
RULES = [
    ("road", "Adjacent road width", "road_width", "ge", "6", "m"),
    ("height", "Proposed building height", "height", "le", "10", "m"),
    ("front", "Proposed front setback", "front", "ge", "2", "m"),
    ("area", "Declared plot area", "plot_area", "ge", "80", "m2"),
    ("floors", "Proposed floors", "floors", "le", "3", "count"),
]


def package(amended: bool = False) -> list[Rule]:
    rules = []
    for id_, title, field, op, threshold, unit in RULES:
        revised = amended and id_ == "front"
        value = "3" if revised else threshold
        rules.append(
            Rule.model_validate(
                {
                    "id": id_,
                    "title": title,
                    "version": 2 if revised else 1,
                    "source": {
                        "source_id": "synthetic-guntur",
                        "version": 2 if revised else 1,
                        "page": 1,
                        "clause": id_,
                        "excerpt": f"SYNTHETIC ONLY. {title}: {op} {value} {unit}.",
                    },
                    "effective_from": AMENDMENT_DATE if revised else DEMO_DATE,
                    "assertion": {
                        "field": field,
                        "op": op,
                        "value": Decimal(value),
                        "unit": unit,
                    },
                    "status": "approved",
                    "reviewer": "Built-in synthetic fixture",
                    "tests": ["test_scenarios"],
                    "transition_review": revised,
                }
            )
        )
    return rules


def benefit() -> Rule:
    return Rule(
        id="housing-demo",
        version=1,
        title="Illustrative housing screen",
        domain="benefits",
        effective_from=DEMO_DATE,
        status="approved",
        reviewer="Built-in synthetic fixture",
        tests=("test_benefit",),
        assertion=Predicate(field="owns_house", op="eq", value=False),
        source=SourceRef(
            source_id="synthetic-housing",
            version=1,
            page=1,
            clause="eligibility",
            excerpt="SYNTHETIC ONLY. Applicant declares no existing house.",
        ),
    )
