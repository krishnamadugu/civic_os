"""Synthetic engineering benchmark with fixed, hand-worked expectations."""

import json
from decimal import Decimal

from civicos.demo import AMENDMENT_DATE, package
from civicos.rules import Fact, Outcome, evaluate

# Each tuple describes a distinct case and records the expected v1 and v2
# front-setback outcomes. All other facts are held constant.
CASES = (
    ("1.99", "violated", "violated"),
    ("2", "satisfied", "violated"),
    ("2.01", "satisfied", "violated"),
    ("2.5", "satisfied", "violated"),
    ("2.99", "satisfied", "violated"),
    ("3", "satisfied", "satisfied"),
    ("3.01", "satisfied", "satisfied"),
    (None, "unknown", "unknown"),
)


def run() -> dict:
    matched = false_satisfied = changes = reproducible = total = 0
    # Vary the unaffected height and road-width inputs at and around
    # independent fixture boundaries. 8 x 4 x 4 gives 128 property scenarios.
    for front, expected_v1, expected_v2 in CASES:
        for height in ("9", "9.99", "10", "10.01"):
            for road in ("5.99", "6", "6.01", "7"):
                facts = {
                    "height": Fact(value=Decimal(height), unit="m"),
                    "road_width": Fact(value=Decimal(road), unit="m"),
                    "front": Fact(value=Decimal(front) if front else None, unit="m"),
                    "plot_area": Fact(value=Decimal(120), unit="yd2"),
                    "floors": Fact(value=Decimal(2), unit="count"),
                }
                expected_common = {
                    "area": "satisfied",
                    "floors": "satisfied",
                    "height": "violated" if height == "10.01" else "satisfied",
                    "road": "violated" if road == "5.99" else "satisfied",
                }
                outcomes = []
                for revised, expected_front in ((False, expected_v1), (True, expected_v2)):
                    rules = package(revised)
                    results = evaluate(rules, facts, AMENDMENT_DATE, "guntur_demo")
                    actual = {item.rule_id: item.status for item in results}
                    expected = expected_common | {"front": expected_front}
                    matched += actual == expected
                    false_satisfied += sum(
                        actual[key] == Outcome.SATISFIED and expected[key] != "satisfied"
                        for key in expected
                    )
                    reproducible += results == evaluate(rules, facts, AMENDMENT_DATE, "guntur_demo")
                    total += 1
                    outcomes.append(actual)
                changes += outcomes[0] != outcomes[1]
    return {
        "synthetic": True,
        "property_scenarios": total // 2,
        "exact_evaluation_matches": matched,
        "package_evaluations": total,
        "deterministic_repeat_matches": reproducible,
        "false_satisfied_rule_results": false_satisfied,
        "changed_property_scenarios": changes,
        "live_llm_calls": 0,
    }


if __name__ == "__main__":
    result = run()
    print(json.dumps(result, indent=2))
    raise SystemExit(result["exact_evaluation_matches"] != result["package_evaluations"])
