"""Restricted CivicLang interpreter for the synthetic release."""

from datetime import date
from decimal import Decimal, InvalidOperation
from enum import StrEnum
from operator import eq, ge, gt, le, lt, ne
from re import fullmatch
from typing import Literal, Self

from pydantic import BaseModel, ConfigDict, Field, model_validator


class Contract(BaseModel):
    model_config = ConfigDict(extra="forbid", frozen=True, allow_inf_nan=False)


class Outcome(StrEnum):
    SATISFIED = "satisfied"
    VIOLATED = "violated"
    UNKNOWN = "unknown"
    NOT_APPLICABLE = "not_applicable"
    CONFLICT = "conflicting_rules"
    UNSUPPORTED = "unsupported_case"
    REVIEW = "professional_review_required"


def parse_measurement(data: object) -> object:
    if isinstance(data, dict) and data.get("unit") and data.get("value") is not None:
        value = data["value"]
        if isinstance(value, bool) or not isinstance(value, (str, int, float, Decimal)):
            raise ValueError("Measurements must be numeric")
        text = str(value).strip()
        if len(text) > 64 or not fullmatch(
            r"[+-]?(?:[0-9]+(?:\.[0-9]*)?|\.[0-9]+)(?:[eE][+-]?[0-9]+)?",
            text,
        ):
            raise ValueError("Invalid measurement")
        try:
            number = Decimal(text)
        except InvalidOperation as exc:
            raise ValueError("Invalid measurement") from exc
        if not number.is_finite() or number.copy_abs() > Decimal(1000000000):
            raise ValueError("Measurement outside supported range")
        return {**data, "value": number}
    return data


class Fact(Contract):
    @model_validator(mode="before")
    @classmethod
    def measurement(cls, data: object) -> object:
        return parse_measurement(data)

    value: Decimal | bool | str | None
    unit: Literal["m", "ft", "m2", "yd2", "count"] | None = None
    provenance: Literal[
        "user_declared",
        "document_extracted",
        "user_confirmed",
        "professionally_verified",
        "unknown",
    ] = "user_declared"


class Predicate(Contract):
    field: str
    op: Literal["eq", "ne", "lt", "le", "gt", "ge", "present"]
    value: Decimal | bool | str | None = None
    unit: Literal["m", "m2", "count"] | None = None

    @model_validator(mode="before")
    @classmethod
    def measurement(cls, data: object) -> object:
        return parse_measurement(data)

    @model_validator(mode="after")
    def validate_comparison(self) -> Self:
        if self.op == "present":
            if self.value is not None or self.unit is not None:
                raise ValueError("Presence checks take no value or unit")
        elif self.value is None:
            raise ValueError("Comparison requires a value")
        if self.unit and not isinstance(self.value, Decimal):
            raise ValueError("Unit comparisons require a decimal threshold")
        if self.op in {"lt", "le", "gt", "ge"} and not isinstance(self.value, Decimal):
            raise ValueError("Ordered comparisons require a decimal threshold")
        return self


class SourceRef(Contract):
    source_id: str
    version: int = Field(ge=1)
    page: int = Field(ge=1)
    clause: str
    excerpt: str


class Rule(Contract):
    id: str
    version: int = Field(ge=1)
    title: str
    jurisdiction: Literal["guntur_demo"] = "guntur_demo"
    domain: Literal["construction", "benefits"] = "construction"
    source: SourceRef
    effective_from: date | None = None
    effective_until: date | None = None
    applicability: tuple[Predicate, ...] = ()
    exceptions: tuple[Predicate, ...] = ()
    required_inputs: tuple[str, ...] = ()
    assertion: Predicate
    dependencies: tuple[str, ...] = ()
    critical: bool = True
    status: Literal[
        "draft",
        "ai_extracted",
        "awaiting_review",
        "approved",
        "rejected",
        "superseded",
        "withdrawn",
    ]
    reviewer: str | None = None
    tests: tuple[str, ...] = ()
    ambiguities: tuple[str, ...] = ()
    transition_review: bool = False
    synthetic: Literal[True] = True

    @model_validator(mode="after")
    def validate_approval(self) -> Self:
        if self.effective_until and (
            not self.effective_from or self.effective_until <= self.effective_from
        ):
            raise ValueError("Invalid effective period")
        if self.status == "approved" and (
            not self.effective_from
            or not self.reviewer
            or not self.tests
            or self.ambiguities
        ):
            raise ValueError(
                "Approval requires dates, reviewer, tests and resolved ambiguities"
            )
        return self


class Result(Contract):
    rule_id: str
    version: int
    title: str
    status: Outcome
    reason: str
    source: SourceRef
    critical: bool
    synthetic: Literal[True] = True


UNITS = {
    "m": ("m", Decimal(1)),
    "ft": ("m", Decimal("0.3048")),
    "m2": ("m2", Decimal(1)),
    "yd2": ("m2", Decimal("0.83612736")),
    "count": ("count", Decimal(1)),
}
OPERATORS = {"eq": eq, "ne": ne, "lt": lt, "le": le, "gt": gt, "ge": ge}


def normalize(fact: Fact, target: str) -> Decimal | None:
    if fact.provenance in {"unknown", "document_extracted"}:
        return None
    if fact.unit is None or not isinstance(fact.value, Decimal):
        return None
    dimension, factor = UNITS[fact.unit]
    return fact.value * factor if dimension == target else None


def check(predicate: Predicate, facts: dict[str, Fact]) -> bool | None:
    fact = facts.get(predicate.field)
    if (
        not fact
        or fact.value is None
        or fact.provenance in {"unknown", "document_extracted"}
    ):
        return None
    if predicate.op == "present":
        return True
    actual = normalize(fact, predicate.unit) if predicate.unit else fact.value
    if (
        actual is None
        or predicate.value is None
        or type(actual) is not type(predicate.value)
    ):
        return None
    return OPERATORS[predicate.op](actual, predicate.value)


def evaluate(
    rules: list[Rule],
    facts: dict[str, Fact],
    as_of: date,
    jurisdiction: str,
    *,
    transition: bool = False,
) -> list[Result]:
    groups: dict[str, list[Rule]] = {}
    for rule in rules:
        if rule.status == "approved":
            groups.setdefault(rule.id, []).append(rule)
    results: dict[str, Result] = {}

    def visit(rule_id: str, stack: frozenset[str]) -> Result:
        if rule_id in results:
            return results[rule_id]
        versions = groups[rule_id]
        active = [
            rule
            for rule in versions
            if rule.effective_from
            and rule.effective_from <= as_of
            and (rule.effective_until is None or as_of < rule.effective_until)
        ]
        rule = (active or versions)[0]

        def result(status: Outcome, reason: str) -> Result:
            return Result(
                rule_id=rule.id,
                version=rule.version,
                title=rule.title,
                status=status,
                reason=reason,
                source=rule.source,
                critical=any(item.critical for item in versions),
            )

        def determine() -> Result:
            if jurisdiction != rule.jurisdiction:
                return result(Outcome.REVIEW, "Confirm a supported jurisdiction")
            if not active:
                return result(
                    Outcome.NOT_APPLICABLE, "Outside fixture effective period"
                )
            if len(active) > 1 or rule_id in stack:
                return result(
                    Outcome.CONFLICT, "Overlapping versions or circular dependency"
                )
            if transition and rule.transition_review:
                return result(
                    Outcome.REVIEW,
                    "Existing approval or pending application requires review",
                )
            applicability = [check(item, facts) for item in rule.applicability]
            if False in applicability:
                return result(Outcome.NOT_APPLICABLE, "Applicability criteria not met")
            exceptions = [check(item, facts) for item in rule.exceptions]
            if True in exceptions:
                return result(Outcome.NOT_APPLICABLE, "Fixture exception applies")
            if None in applicability or None in exceptions:
                return result(
                    Outcome.UNKNOWN, "Missing applicability or exception information"
                )
            for name in rule.required_inputs:
                if check(Predicate(field=name, op="present"), facts) is None:
                    return result(Outcome.UNKNOWN, f"Confirm {name}")
            for dependency in rule.dependencies:
                if dependency not in groups:
                    return result(Outcome.UNKNOWN, f"Missing dependency {dependency}")
                previous = visit(dependency, stack | {rule_id})
                if previous.status == Outcome.CONFLICT:
                    return result(
                        Outcome.CONFLICT, f"Conflicting dependency {dependency}"
                    )
                if previous.status != Outcome.SATISFIED:
                    return result(Outcome.UNKNOWN, f"Resolve dependency {dependency}")
            passed = check(rule.assertion, facts)
            if passed is None:
                return result(
                    Outcome.UNKNOWN, f"Confirm {rule.assertion.field} and its unit"
                )
            return result(
                Outcome.SATISFIED if passed else Outcome.VIOLATED,
                "Evaluated against synthetic fixture",
            )

        evaluated = determine()
        if rule_id not in stack:
            results[rule_id] = evaluated
        return evaluated

    return [visit(rule_id, frozenset()) for rule_id in sorted(groups)]
