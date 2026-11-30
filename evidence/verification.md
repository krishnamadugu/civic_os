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

## Workspace UI refresh, 29 November 2026

Flutter analysis, both widget tests and the web build passed. The widget tests
exercise desktop example creation and the single-property report shortcut at
360 px. Chrome rendered the dashboard at desktop and mobile widths. The
backend suite still passed all 30 cases.

## Document-first property creation, 29 November 2026

All 32 backend cases and all three Flutter widget tests passed. Ruff, mypy,
Flutter analysis and the Flutter Web build passed. In Chrome, the native
file picker submitted the two synthetic fixture files. The preview showed
their conflicting plot area and the property list stayed empty. The Flutter
test also verifies that accepting a suggestion and saving preserves the unit
and records the value as user-confirmed.

The 30 November 2026 commit verification passed 32 backend tests, Ruff
lint and format checks, mypy, Dart formatting, Flutter analysis, three
widget tests and the Flutter Web build. The synthetic benchmark matched all
256 expected evaluations and all 256 repeat evaluations, with zero false
satisfied rule results.

## Uvicorn startup, 30 November 2026

Reproduced the `civicos` import failure with the backend interpreter from
the repository root. After correcting the Makefile launch path, started the
server using the Makefile from `/tmp`. Both `/` and `/api/properties`
returned HTTP 200 on loopback, and all 32 backend tests passed.

After installing CivicOS with `uv sync --project backend --locked --offline`,
direct Uvicorn startup from the repository root returned HTTP 200 for
`/api/properties`. All 32 backend tests, Ruff and mypy passed again.

## Workspace guides, 30 November 2026

All 32 backend tests, Ruff, mypy, Flutter analysis, four widget tests and
the Flutter Web build passed. The amendment test verifies the rule catalog
keeps version 1 while the amendment awaits approval and shows version 2
after approval. The navigation test covers closing, reopening and opening
all three guide pages. The benchmark matched all 256 expected evaluations.

## Responsive workspace, 30 November 2026

The widget suite exercised all 16 destinations at 1600, 820 and 360 logical
pixels, checked the full-width workspace after closing navigation, and verified
that unsaved property input survives closing navigation and resizing. All five
widget tests, Dart formatting, Flutter analysis and the web build passed. All
32 backend tests, Ruff, mypy and all 256 benchmark evaluations also passed.

## District journeys and concierge, 30 November 2026

Flutter analysis, all six widget tests and the web build passed. The Chrome
test verified that the selected district, requested EC and concierge pickup
milestone survive recreating the app from browser storage. The viewport test
covered all 17 destinations. All 32 backend tests, Ruff, mypy and 256 synthetic
benchmark evaluations passed. District guidance and service tracking were
verified as software behavior only.

The dashboard selector was verified with navigation closed. The selected
district carried through to Government process and Current rules. Flutter
analysis, all six widget tests and the web build passed.

The shared app-bar selector was verified on all 17 screens at 1600, 820 and
360 logical pixels. All six widget tests, Flutter analysis and the web build
passed again.

The state selector test switched from Andhra Pradesh to Telangana, changed
district, checked Telangana-specific land-record and permit stages and the
eGazette link, then restored Andhra Pradesh concierge progress. Both selectors
were exercised across 17 screens at three widths. All six widget tests,
Flutter analysis and the web build passed.

## Public homepage and provider intake

All eight Flutter widget tests passed on the VM and in Chrome. The tests
cover rejected demo credentials and code, listing-to-journey handoff, provider
approval gates, captain choice on a pickup request and sign-out. Flutter
analysis and the production web build passed. The homepage was served on
loopback, with all three JPEG assets available, and visually checked in Chrome
at 1440 and 390 CSS pixels. All 32 backend tests, Ruff, mypy and all 256
synthetic benchmark evaluations also passed.

## Owned-property paperwork entry

All nine Flutter widget tests, Flutter analysis and the web build passed. The
tests cover the homepage upload entry, the saved property's captain and
document screens, and listing browsing without signing in again. The updated
homepage was visually checked at 1440 and 390 CSS pixels in Chrome.

## Workspace visual refresh

All nine Flutter widget tests, analysis and the web build passed. The stage
test verifies that marking a stage complete updates the count and moves
the next-step summary forward. All 19 workspace destinations were exercised
at 1600, 820 and 360 logical pixels. The signed-in Government process page
was visually checked in Chrome at 1440 and 390 CSS pixels. All 32 backend
tests passed and the benchmark matched all 256 expected evaluations.

The tutorial test verifies Next step, direct step selection, the final
dashboard action and the link to Create property. It also checks that the
CivicOS name appears once on the dashboard. All nine Flutter tests, analysis
and the web build passed. The tutorial was visually checked in Chrome at
1440 and 390 CSS pixels.

The dialog refresh passed Flutter analysis, all nine widget tests and the
web build. Tests exercise the public listing preview on a phone viewport,
the signed-in preview on desktop, demo sign-in and partner review.

The compact layout checks passed Flutter analysis, all nine widget tests
and the web build. The tests reject the old five-digit code, accept the
six-digit code and compare a listing card's dimensions before and after
filtering to one result.

The partner intake refresh passed Flutter analysis, all nine widget tests and
the web build. The partner test verifies evidence is required and a new
provider cannot be approved before all checks, including prior work, pass.

The photo-led partner section passed Flutter analysis, all nine widget tests
and the web build. The application test starts from the section's CTA. The
section was visually checked in local Chrome at 1440 and 390 CSS pixels.
