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
