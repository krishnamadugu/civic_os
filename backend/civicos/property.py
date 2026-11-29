from decimal import Decimal
from typing import Literal, Self

from pydantic import Field, model_validator

from .rules import Contract, Fact, normalize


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
