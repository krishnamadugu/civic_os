"""Allow-listed fields for synthetic property documents."""

from decimal import Decimal, DecimalException

from .rules import Fact, normalize

MEASUREMENT_FIELDS = {
    "plot_area": "m2",
    "width": "m",
    "depth": "m",
    "road_width": "m",
    "front": "m",
    "rear": "m",
    "left": "m",
    "right": "m",
    "height": "m",
    "floors": "count",
    "footprint": "m2",
    "floor_area": "m2",
}

ALLOWED = {
    "survey_number",
    "property_reference",
    "plot_area",
    "registration_reference",
    "document_date",
}


def fields(clauses: dict) -> dict:
    return {key: clauses[key]["text"][:120] for key in ALLOWED if key in clauses}


def comparable(key: str, value: str) -> str | Decimal | None:
    if key != "plot_area":
        return " ".join(value.casefold().split())
    try:
        amount, unit = value.split()
        number = Decimal(amount)
        if not number.is_finite() or number <= 0:
            return None
        return normalize(Fact.model_validate({"value": number, "unit": unit}), "m2")
    except (ValueError, DecimalException):
        return None


def consistency(documents: list[dict]) -> list[dict]:
    output = []
    for key in sorted(ALLOWED):
        values = {
            doc["id"]: comparable(key, doc["fields"][key])
            if key in doc["fields"]
            else None
            for doc in documents
        }
        known = [value for value in values.values() if value is not None]
        if key == "plot_area":
            areas = [value for value in known if isinstance(value, Decimal)]
            conflict = len(areas) > 1 and max(areas) - min(areas) > Decimal("0.01")
        else:
            conflict = (
                key not in {"document_date", "registration_reference"}
                and len(set(known)) > 1
            )
        output.append(
            {
                "field": key,
                "conflict": conflict,
                "missing_or_unusable": [
                    id_ for id_, value in values.items() if value is None
                ],
                "awaiting_confirmation": [
                    doc["id"]
                    for doc in documents
                    if key in doc["fields"] and key not in doc["confirmed"]
                ],
            }
        )
    return output


def suggest_property(documents: list[dict]) -> dict:
    """Preview explicit fields, holding conflicts and uncertain values for manual entry."""
    facts = {}
    warnings = {}
    name = None
    for key in ("property_reference", *MEASUREMENT_FIELDS):
        if any(key in document["duplicate_clauses"] for document in documents):
            warnings[key] = (
                "Repeated field. Check the record and enter a value manually."
            )
            continue
        entries = [
            doc["clauses"][key]["text"] for doc in documents if key in doc["clauses"]
        ]
        if not entries:
            continue
        if key == "property_reference":
            if len(set(entries)) > 1:
                warnings[key] = "Records disagree. Choose a property label."
            elif len(entries[0]) <= 60:
                name = entries[0]
            else:
                warnings[key] = (
                    "Reference is too long. Choose a shorter property label."
                )
            continue
        target = MEASUREMENT_FIELDS[key]
        matches = []
        for entry in entries:
            try:
                amount, *units = entry.split()
                unit = "count" if target == "count" and not units else " ".join(units)
                unit = {"m²": "m2", "yd²": "yd2", "sq yd": "yd2", "sq m": "m2"}.get(
                    unit, unit
                )
                fact = Fact.model_validate({"value": amount, "unit": unit})
                number = normalize(fact, target)
                if (
                    number is None
                    or number < 0
                    or (key in {"plot_area", "width", "depth"} and number == 0)
                    or (target == "count" and number != number.to_integral_value())
                ):
                    raise ValueError("Unsupported measurement")
                matches.append((number, fact))
            except (ValueError, DecimalException):
                warnings[key] = "Could not read the value or unit. Enter it manually."
                break
        if key in warnings:
            continue
        if len({number for number, _ in matches}) > 1:
            warnings[key] = (
                "Records disagree. Check the measurement before entering it."
            )
            continue
        facts[key] = matches[0][1].model_dump(mode="json", exclude={"provenance"})
    return {"name": name, "facts": facts, "warnings": warnings, "synthetic": True}
