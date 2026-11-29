# CivicOS verification

Verified 29 November 2026 using synthetic data.

| Check | Result |
| --- | --- |
| Locked Python 3.12.16 install | Installed in a fresh virtual environment |
| Pytest | 23 passed on Python 3.12 and 3.13 |
| Ruff and mypy | Lint, format and type checks passed |
| Flutter 3.44.4 | Analysis clean, property creation widget test passed, web build succeeded |
| Browser | Chrome rendered the dashboard and fetched its API, fonts and renderer from loopback |
| Live local smoke | HTTP served compiled UI and completed an API sequence covering 53.55 m² geometry, conflicting fixture records, suggested dependencies, amendment approval and unknown housing inputs |
| Synthetic benchmark | 128 scenarios and 256 exact package matches, 256 deterministic repeats, 64 changed scenarios, zero false satisfied rule results in this dataset |

The browser capture is [available here](verification-reports/dashboard.png).
The exact benchmark output is [in JSON](benchmark-results/synthetic.json).
FastAPI's TestClient emitted an upstream HTTPX compatibility deprecation
warning. Flutter emitted a Cupertino icon font notice after the unused icon
package was removed. Material icons rendered in the browser.

Docker was unavailable. GitHub Actions is defined locally and has no observed
remote run. The OpenAI adapter was not exercised against a live service.
No independent reviewer checked benchmark labels. The benchmark uses hand-worked
synthetic expectations and one deterministic runtime. It does not measure live
model extraction, review time, cost, or legal accuracy.

## Milestone 6 continuation, 29 November 2026

30 backend test cases passed. New coverage exercises missing and wrong-unit
geometry, a consumed envelope, oversized footprint area, ambiguous extracted
records, redacted validation responses, candidate status exclusion and the
research package’s execution boundary. Ruff, mypy, Flutter analysis and the
Flutter widget test passed. The web release rebuilt successfully. The
benchmark rerun matched the checked-in results, including all 256 evaluations.
No independent labels or paid model comparison were available. Historical
browser and live smoke verification above refer to the original release.

The application source was frozen during the adversarial review. Three
probes demonstrated area disagreement, caller-asserted professional
provenance, and an unparsed document date being counted as usable.
[Review report](../docs/adversarial-review.md)

The 30-case backend suite passed on Python 3.12 and 3.13. A fresh
[demo rehearsal](verification-reports/demo-rehearsal.json) exercised the
compiled root and synthetic workflow through FastAPI TestClient. The
separate loopback server was checked for HTTP 200 and empty property and
approval state. The rehearsal is API evidence. It does not assert a live
browser click-through or independently timed presentation.
