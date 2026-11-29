from graphlib import CycleError, TopologicalSorter


def suggested_graph(steps: tuple[tuple[str, str, tuple[str, ...]], ...]) -> dict:
    prerequisites = {step: required for step, _, required in steps}
    missing = sorted(
        {node for prior in prerequisites.values() for node in prior}
        - prerequisites.keys()
    )
    try:
        order = list(TopologicalSorter(prerequisites).static_order())
    except CycleError:
        return {
            "status": "conflicting_rules",
            "edges": [],
            "order": [],
            "missing": missing,
        }
    return {
        "status": "unknown" if missing else "available",
        "edges": [
            {"from": node, "to": step, "mandatory": False}
            for step, prior in prerequisites.items()
            for node in prior
        ],
        "order": order,
        "missing": missing,
    }
