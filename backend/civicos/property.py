from decimal import Decimal
from typing import Literal, Self

from pydantic import Field, StrictBool, model_validator

from .rules import UNITS, Contract, Fact, normalize
from .validation import Label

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


class Property(Contract):
    name: str = Field(min_length=1, max_length=60)
    jurisdiction: Literal["unconfirmed", "guntur_demo"] = "unconfirmed"
    category: Literal["residential", "other"] = "residential"
    shape: Literal["rectangle", "irregular"] = "rectangle"
    special_cases: tuple[
        Literal[
            "corner_plot",
            "multiple_frontages",
            "restricted_zone",
            "road_widening",
            "legal_dispute",
            "unauthorized_construction",
            "restricted_land_use",
            "high_rise",
        ],
        ...,
    ] = ()
    existing_approval: bool = False
    pending_application: bool = False
    facts: dict[str, Fact] = Field(default_factory=dict, max_length=25)

    @model_validator(mode="after")
    def validate_measurements(self) -> Self:
        for key, fact in self.facts.items():
            if fact.unit is None or not isinstance(fact.value, Decimal):
                continue
            if fact.value < 0 or (
                key == "floors" and fact.value != fact.value.to_integral_value()
            ):
                raise ValueError(f"Invalid measurement for {key}")
        return self


class PropertyInput(Property):
    name: Label
    existing_approval: StrictBool = False
    pending_application: StrictBool = False

    @model_validator(mode="after")
    def validate_writable_facts(self) -> Self:
        for key, fact in self.facts.items():
            target = MEASUREMENT_FIELDS.get(key)
            if target is None:
                raise ValueError("Unsupported property measurement")
            if fact.provenance == "professionally_verified":
                raise ValueError(
                    "Professional verification cannot be supplied by clients"
                )
            if fact.unit is not None and UNITS[fact.unit][0] != target:
                raise ValueError("Unit does not match measurement")
            if fact.value is not None and (
                fact.unit is None
                or not isinstance(fact.value, Decimal)
                or (fact.value != 0 and fact.value.adjusted() < -12)
            ):
                raise ValueError("Enter a bounded numeric measurement with its unit")
        return self


def area_discrepancy(profile: Property) -> dict[str, Decimal]:
    if profile.shape != "rectangle" or profile.special_cases:
        return {}
    width = normalize(profile.facts.get("width", Fact(value=None)), "m")
    depth = normalize(profile.facts.get("depth", Fact(value=None)), "m")
    declared = normalize(profile.facts.get("plot_area", Fact(value=None)), "m2")
    if width is None or depth is None or declared is None or min(width, depth) <= 0:
        return {}
    computed = width * depth
    # Fixed tolerance for rounding in synthetic fixtures.
    tolerance = Decimal("0.1")
    if abs(declared - computed) <= tolerance:
        return {}
    return {
        "declared_area_m2": declared,
        "computed_area_m2": computed,
        "tolerance_m2": tolerance,
    }


def geometry(profile: Property) -> dict:
    if profile.shape != "rectangle" or profile.special_cases:
        return {"status": "unsupported_case"}
    names = ("width", "depth", "front", "rear", "left", "right")
    values = {
        name: normalize(profile.facts[name], "m") if name in profile.facts else None
        for name in names
    }
    if any(value is None for value in values.values()):
        return {"status": "unknown", "missing": [n for n in names if values[n] is None]}
    width, depth, front, rear, left, right = (
        value for value in values.values() if value is not None
    )
    if width <= 0 or depth <= 0 or min(front, rear, left, right) < 0:
        return {"status": "unknown", "reason": "Invalid dimensions"}
    w, d = width - left - right, depth - front - rear
    if w <= 0 or d <= 0:
        return {"status": "no_envelope", "reason": "Setbacks consume the plot"}
    area = width * depth
    metrics = {
        "status": "calculated",
        "plot_width_m": width,
        "plot_depth_m": depth,
        "plot_area_m2": area,
        "envelope_width_m": w,
        "envelope_depth_m": d,
        "left_m": left,
        "front_m": front,
        "envelope_m2": w * d,
    }
    if "footprint" in profile.facts:
        footprint = normalize(profile.facts["footprint"], "m2")
        if footprint is not None and footprint >= 0:
            metrics["footprint_m2"] = footprint
            metrics["coverage_percent"] = footprint / area * Decimal(100)
            metrics["footprint_exceeds_envelope_area"] = footprint > w * d
    if "floor_area" in profile.facts:
        floor_area = normalize(profile.facts["floor_area"], "m2")
        if floor_area is not None and floor_area >= 0:
            metrics["floor_area_m2"] = floor_area
    return metrics
