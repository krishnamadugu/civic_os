"""Stamp the web release's bootstrap integrity and Material Icons asset."""

from __future__ import annotations

import json
import re
import sys
from base64 import b64encode
from hashlib import sha256, sha384
from html.parser import HTMLParser
from pathlib import Path

WEB = Path(__file__).resolve().parents[1] / "build" / "web"
BOOTSTRAP = re.compile(
    r'<script src="flutter_bootstrap\.js"'
    r'(?: integrity="sha384-[A-Za-z0-9+/]{64}")? async></script>'
)
MATERIAL_ICONS = "fonts/MaterialIcons-Regular.otf"


class Scripts(HTMLParser):
    def __init__(self) -> None:
        super().__init__()
        self.sources: list[str | None] = []

    def handle_starttag(self, tag: str, attrs: list[tuple[str, str | None]]) -> None:
        if tag == "script":
            self.sources.append(dict(attrs).get("src"))


def fingerprint_material_icons(output: Path) -> None:
    assets = output / "assets"
    manifest = assets / "FontManifest.json"
    families = json.loads(manifest.read_text(encoding="utf-8"))
    (material,) = (family for family in families if family["family"] == "MaterialIcons")
    (font,) = material["fonts"]
    contents = (assets / MATERIAL_ICONS).read_bytes()
    digest = sha256(contents).hexdigest()[:16]
    fingerprinted = f"fonts/MaterialIcons-Regular.{digest}.otf"
    (assets / fingerprinted).write_bytes(contents)
    font["asset"] = fingerprinted
    manifest.write_text(json.dumps(families, separators=(",", ":")), encoding="utf-8")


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
    fingerprint_material_icons(output)
    index.write_text(
        BOOTSTRAP.sub(
            f'<script src="flutter_bootstrap.js" integrity="sha384-{digest}" async></script>',
            markup,
        ),
        encoding="utf-8",
    )
    workspace = output / "workspace"
    workspace.mkdir(exist_ok=True)
    (workspace / "index.html").write_bytes(index.read_bytes())


if __name__ == "__main__":
    stamp(Path(sys.argv[1]) if len(sys.argv) > 1 else WEB)
