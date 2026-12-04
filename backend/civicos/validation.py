"""Input contracts for the local demo. Free text stays plain text."""

from typing import Annotated, Literal
from unicodedata import category

from pydantic import AfterValidator, BeforeValidator, Field, StrictStr

_DIRECTION_CONTROLS = frozenset(
    "\u061c\u200e\u200f\u202a\u202b\u202c\u202d\u202e\u2066\u2067\u2068\u2069"
)


def _check_text(value: str, whitespace: str = "") -> str:
    if any(
        char in "<>"
        or char in _DIRECTION_CONTROLS
        or (category(char) in {"Cc", "Cs", "Zl", "Zp"} and char not in whitespace)
        for char in value
    ):
        raise ValueError("Use plain text without markup or control characters")
    return value


def _label(value: str) -> str:
    value = _check_text(value).strip()
    if not value:
        raise ValueError("Enter a label")
    return value


def _document(value: str) -> str:
    _check_text(value, whitespace="\t\n\r")
    if not value.strip() or len(value.encode("utf-8")) > 256_000:
        raise ValueError("Text document is blank or too large")
    return value


def _true(value: object) -> object:
    if value is not True:
        raise ValueError("Synthetic record confirmation is required")
    return value


Label = Annotated[StrictStr, Field(min_length=1, max_length=60), AfterValidator(_label)]
DocumentText = Annotated[
    StrictStr, Field(min_length=1, max_length=256_000), AfterValidator(_document)
]
SyntheticOnly = Annotated[Literal[True], BeforeValidator(_true)]
