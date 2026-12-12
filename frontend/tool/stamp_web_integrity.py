"""Bind the release HTML's local script to its SHA-384 digest."""

from __future__ import annotations

import re
import sys
from base64 import b64encode
from hashlib import sha384
from html.parser import HTMLParser
from pathlib import Path

WEB = Path(__file__).resolve().parents[1] / "build" / "web"
BOOTSTRAP = re.compile(
    r'<script src="flutter_bootstrap\.js"'
    r'(?: integrity="sha384-[A-Za-z0-9+/]{64}")? async></script>'
)


class Scripts(HTMLParser):
    def __init__(self) -> None:
        super().__init__()
        self.sources: list[str | None] = []

    def handle_starttag(self, tag: str, attrs: list[tuple[str, str | None]]) -> None:
        if tag == "script":
            self.sources.append(dict(attrs).get("src"))


def stamp(output: Path = WEB) -> None:
    index = output / "index.html"
    markup = index.read_text(encoding="utf-8")
    parser = Scripts()
    parser.feed(markup)
    if (
        parser.sources != ["flutter_bootstrap.js"]
        or len(BOOTSTRAP.findall(markup)) != 1
    ):
        raise SystemExit(
            "Unexpected web scripts. Review and pin their integrity before release."
        )
    digest = b64encode(
        sha384((output / "flutter_bootstrap.js").read_bytes()).digest()
    ).decode("ascii")
    index.write_text(
        BOOTSTRAP.sub(
            f'<script src="flutter_bootstrap.js" integrity="sha384-{digest}" async></script>',
            markup,
        ),
        encoding="utf-8",
    )


if __name__ == "__main__":
    stamp(Path(sys.argv[1]) if len(sys.argv) > 1 else WEB)
