"""Allow-listed fields for synthetic property documents."""

from decimal import Decimal, InvalidOperation

from .rules import Fact, normalize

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
    except (ValueError, InvalidOperation):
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
