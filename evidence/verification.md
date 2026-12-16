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

On 1 December 2026, 35 backend tests passed, along with Ruff lint and
format checks and mypy. The API regressions cover the 0.1 m² threshold,
withholding the area rule for conflicting inputs, rejecting client-supplied
professional verification on create and update, and handling legacy records.
The synthetic benchmark matched 256 of 256 evaluations across 128 scenarios,
with zero false-satisfied rule results.

Dart formatting, Flutter analysis, all 10 widget tests and the Flutter web
build passed using the cached dependencies and matching Flutter SDK. The
new widget test covers the preflight area discrepancy message. The build
emitted a CupertinoIcons font warning and completed successfully.

On 2 December 2026, Dart formatting, Flutter analysis, all 10 widget tests
and the Flutter web build passed. Widget coverage exercises tapping listing
cards in the public and signed-in browsers, the top-right notification and
its dismiss control, and changing a suggested value and unit before saving.
The review test also checks invalid input and confirms untouched suggestions
retain their provenance. All 35 backend tests and the 256-evaluation
benchmark passed. The web build emitted the known CupertinoIcons warning.

Browser persistence passed a headless Chrome widget test with real local
storage. The test remounts the app during document review, verifies the
restored demo session, edited value and unit, then checks draft cleanup
after save, selected-property restoration and sign-out. Flutter analysis,
10 native widget tests, the web build, 35 backend tests and the 256-evaluation
benchmark passed. The web build emitted the known CupertinoIcons warning.

The Registration and Documents update passed the backend regression for
two conflicting records, including confirmation, removal and isolation
from a second property's register. The Flutter regression checks both
records, the area conflict, field guidance and the Step order page.
Headless Chrome rendered Registration at 1440 × 980 and 390 × 844 with
the two existing fictional text fixtures in an isolated SQLite database.
Flutter analysis, 11 native widget tests, 35 backend tests and the web
build passed. The widget regression also covers the fallback to Documents
when an older local server omits the register from its registration response.

Archive and housing guide verification passed Flutter analysis, 13 native
widget tests, 35 backend tests and the 256-evaluation benchmark. The new
widget tests open both archive versions, confirm rule text and checksums,
and exercise a housing goal and the optional demo on a phone-sized layout.
Headless Chrome visually confirmed the expanded archive at 1440px and the
housing guide at 1440px and 390px. The web build completed with the known
CupertinoIcons warning.

Rule review passed a widget regression for the earlier and updated
minimums, archived clauses, preparation, activation and navigation to the
saved-property impact preview. Flutter analysis, 14 native widget tests,
35 backend tests, the benchmark and the web build passed. Headless Chrome
rendered the active demo rule at 1440px and 390px with isolated data.

Captain intake and review passed Flutter analysis, 14 native widget tests
and the web build. The partner regression switches between engineer and
captain, verifies their required fields, then approves the captain with
identity and service ID checks and selects them in Concierge.

The higher-contrast toast passed Flutter analysis, 14 native widget tests
and the web build. The partner test checks the saved headline, top-right
placement and dismiss control. The build emitted the known CupertinoIcons
warning.

The admin review separation passed Flutter analysis, 14 native widget tests
and the web build. The partner test verifies that the regular workspace
shows status only, regular credentials fail at the admin sign-in, and the
demo admin can approve a captain who becomes selectable by the regular user.

The plain-language Current rules page passed Flutter analysis, 15 native
widget tests and the web build. The new test verifies all five construction
summaries, an alternate setback threshold from the API, and access to the
unmodified source text. The web build emitted the known CupertinoIcons warning.

The typography and alignment update passed Flutter analysis, 15 native
widget tests and the web build. Headless Chrome visually confirmed the
homepage grid and SVG feature icons at 1440px and the stacked layout at
390px. The build emitted the known CupertinoIcons warning.

At 375 CSS pixels, headless Chrome showed the rebuilt homepage with
full-width hero actions and the dashboard with untruncated Andhra Pradesh
and Guntur selections. The native Flutter suite passed all 15 tests,
including checks of every workspace destination at 375 px and the public
listing sign-in flow at 375 px. Analysis and the web build passed.

The Neighborhood Field Guide update passed Flutter analysis, 15 native
widget tests and the web build. Chrome checks at 1440 and 375 CSS pixels
covered the homepage and Registration with fictional saved records. The
final phone check confirmed that Andhra Pradesh fits in the state selector
with Work Sans. The build emitted the known CupertinoIcons warning.

Input hardening passed 44 backend tests, Ruff lint and format checks,
mypy, Flutter analysis, 15 native widget tests, and the 256-evaluation
benchmark. Regressions cover markup and control rejection, strict types,
invalid units and identifiers, numeric bounds, redacted errors, ordinary
punctuation and Unicode, and browser form submission blocking. Headless
Chrome loaded the homepage and Registration without security console
errors under the new content policy. The web build passed.

Session and role checks passed 47 backend tests, Ruff, mypy, Flutter
analysis, 15 native widget tests, the targeted Chrome widget test, the
web build, and the benchmark. Backend tests enumerate restricted API
routes and verify anonymous denial, regular-user admin denial, expiry,
rotation, revocation, and cross-origin write denial. A live Chrome
loopback check verified that the Secure, HttpOnly, SameSite=Strict cookie
is accepted, is inaccessible to JavaScript, and restores an admin session
on reload.

The security-header and dependency refresh passed 48 backend tests, Ruff,
mypy, Flutter analysis, 15 native widget tests, the 256-evaluation
benchmark, and `make web` using Flutter 3.50.1. The integrity step passed
digest, repeat-stamp and unexpected-script checks. Chrome compared the
served bootstrap digest and loaded the app and admin session with no
off-origin requests or content-policy errors. Tests checked HSTS for HTTPS
and its absence on HTTP. Docker was unavailable locally.

On 4 December 2026, plain `make web` selected the workspace-local Flutter
3.50.1 SDK and built and stamped the release. `make test` passed all 48
backend and 15 native Flutter tests. The 256-evaluation benchmark passed.

On 4 December 2026, the Roboto theme change passed 48 backend tests,
Ruff, mypy, Flutter analysis, 15 native widget tests, and the
256-evaluation benchmark. The browser reload test was skipped by the
native runner. The web release built and stamped successfully, and its
font manifest and packaged files contained all three Roboto weights.

On 4 December 2026, the compact typography change passed Dart formatting,
Flutter analysis, all 15 native widget tests, 48 backend tests, Ruff, mypy,
the 256-evaluation benchmark and the stamped web build. Chrome passed 13
widget tests, including workspace reflow and reload, and reported three
failures in the full suite. The release was not visually inspected in-browser.

On 4 December 2026, the Housing assistance layout passed the focused Chrome
widget test and the native suite. The test checks equal widths and row alignment
on desktop, a full-width vertical stack on phone, and route selection and demo
behavior. Flutter analysis, 48 backend tests, Ruff, mypy, the 256-evaluation
benchmark and the stamped web build passed.

On 4 December 2026, Source explorer recovery passed the focused Chrome
test and all 15 native widget tests. With the property API unavailable,
district links remain visible during archive failure and retry restores
the archives. The live server returned 200 from the properties and sources
endpoints with a demo session and served the rebuilt JavaScript byte for byte.
Flutter analysis, 48 backend tests, Ruff, mypy, the 256-evaluation benchmark,
and the stamped web build passed.

On 4 December 2026, the shared UI refresh passed Dart formatting, Flutter
analysis, all 15 native widget tests, 48 backend tests, Ruff, mypy and the
256-evaluation benchmark. The desktop-to-phone reflow test covered the
workspace pages. The stamped release built successfully, and the public
homepage was visually checked in Chrome at 1440 × 1000 on the running local
server. The browser-only reload test was outside this verification run.

On 4 December 2026, the blue palette update passed Flutter analysis,
all 15 native widget tests, 48 backend tests, Ruff, mypy, the
256-evaluation benchmark and the stamped web build. Calculated contrast
ratios were 6.87:1 for white on the primary button, 5.99:1 for accent text
on the blue tint, and 8.29:1 for white on the sidebar selection.

On 4 December 2026, the green palette passed Dart formatting, Flutter
analysis, 15 native widget tests, 48 backend tests, Ruff, mypy, the
256-evaluation benchmark and the stamped web build. The primary button,
accent text on sage, and selected navigation label had contrast ratios
of 6.73:1, 5.87:1 and 7.62:1, respectively.

On 4 December 2026, the backed-up presentation reset passed 49 backend
tests, Ruff, mypy, Flutter analysis, all 15 native widget tests, the
256-evaluation benchmark, and the stamped web build. Two focused Chrome
widget tests passed for listing sign-in and captain review. The reset test
confirmed that the backup retained the prior property and that the active
workspace revoked the prior session. Live checks on port 8000 confirmed six
listings, five properties with two records each, all expected report
outcomes, 16 provider records, the amendment candidate and the rebuilt
web bundle. SQLite reported the backup was intact, and its file mode
restricted access to the owner. Live admin review was not exercised
because the local server has no demo admin password configured.

On 4 December 2026, the public walkthrough passed 49 backend tests,
Ruff, mypy, Flutter analysis, 15 native widget tests, the focused Chrome
phone-layout interaction test, the 256-evaluation benchmark and the stamped
web build. The Chrome test exercised all three examples and the existing
listing sign-in flow. A desktop screenshot from the running server confirmed
the finished layout and successful local image and SVG loads.

On 4 December 2026, the revised Registration layout passed a focused Chrome
widget test and the 15 native widget tests. The test checked full-width
section order, the guide grid on desktop, the phone stack and an expanded
record explanation. A screenshot from the live fictional workspace confirmed
the guide uses the main content width when scrolled into view. Flutter
analysis, 49 backend tests, Ruff, mypy, the 256-evaluation benchmark and the
stamped web build passed.

On 4 December 2026, the paperwork handoff passed Flutter analysis, all
15 native widget tests, the focused Chrome workflow test, 49 backend tests,
Ruff, mypy, the 256-evaluation benchmark and the stamped web build. The
workflow test checked both conflicting values, selected and copied a
follow-up task without its record identifier, and reopened Concierge to
verify the selection. Live desktop Chrome showed Neem Lane’s two stored
plot areas and the Captain handoff controls.

On 4 December 2026, the homepage and workspace UI refresh passed Dart
formatting, Flutter analysis, 15 native widget tests, two focused Chrome
widget tests, 49 backend tests, Ruff, mypy, the 256-evaluation benchmark,
and the stamped web build. The tests covered name/district filtering,
empty results and filter reset, mobile walkthrough and listing sign-in,
and switching workspace tools with a saved property. Chrome screenshots
from the running app verified the desktop and 390 px homepage and the
signed-in Registration toolbar.

On 4 December 2026, the demo plans and scroll motion passed Flutter
analysis, 15 native widget tests, the focused Chrome interaction test,
49 backend tests, Ruff, mypy, the 256-evaluation benchmark and the stamped
web build. The widget test checked opacity before, during and after
scrolling, opened the plan comparison and followed its plot preview.
Desktop Chrome captured the setback lines during and after scroll reveal,
the aligned plan cards, and the completed Create property form layout.
Both local ports 8000 and 8001 served the final JavaScript bundle.

On 4 December 2026, the interactive homepage hero passed Flutter analysis,
15 native widget tests, the focused Chrome phone interaction test, 49 backend
tests, Ruff, mypy, the 256-evaluation benchmark and the stamped web build.
Desktop and phone Chrome screenshots verified the interactive preview layout.

On 5 December 2026, the custom homepage passed the 375 px public
walkthrough and listing sign-in test and the desktop partner flow.
All 15 native Flutter tests, 49 backend tests, the web build and the
256-evaluation benchmark passed.

On 10 December 2026, the homepage passed Flutter analysis, 15 native
widget tests, and the 375 px Chrome walkthrough and listing sign-in
test. The 49 backend tests, Ruff, mypy, and integrity-stamped web build
passed. Chrome captures at 1440 and 375 CSS pixels verified the header,
hero, rule controls, and desktop task grid.

The full-width homepage passed the native desktop header alignment check
and the 375 px Chrome flow. A 1920 px Chrome capture of the rebuilt
loopback release showed the 16 px gutters and both account actions.
FastAPI checks confirmed revalidation and conditional 304 responses for
the four web entry URLs. The full test suite and release build passed.

On 10 December 2026, 49 backend tests, Ruff, mypy, Flutter analysis,
15 native Flutter tests, the 256-evaluation benchmark and the
integrity-stamped web build passed. The new container workflow parsed
as YAML and its smoke script passed Bash syntax validation. Docker was
unavailable locally, so container execution remains pending. The
APCRDA G.O.119 download parsed as a 313-page PDF and its SHA-256 is
recorded in the source manifest.

## Public homepage redesign · 12 December 2026

- `make test` passed with 49 backend tests and 15 Flutter widget tests.
  Flutter analysis, Ruff lint and format, and mypy passed. The existing
  browser-only session restoration test was skipped by the native Flutter
  runner. The phone flow covered the setback toggle, walkthrough, listing
  filters and sign-in. The desktop flow checked header and hero alignment
  and completed the partner application path.
- Dart formatting passed for all five edited Dart files. `make web` built
  the release and stamped bootstrap integrity. The loopback server returned
  HTTP 200 with the updated title, integrity attribute and content security
  policy. The browser access host was unavailable for visual inspection.
- `make benchmark` returned 256 exact matches and 256 deterministic repeat
  matches across 128 synthetic scenarios, with zero false-satisfied results.

The follow-up palette and motion changes passed Dart formatting, Flutter
analysis, 49 backend tests, 15 Flutter widget tests, and the integrity-stamped
web build. The browser-only restoration test remained skipped by the native
runner.

The Riverstone photo update passed Dart formatting, Flutter analysis,
49 backend tests, 15 Flutter widget tests, and the benchmark. The phone
widget test checks the illustrated preview, both rule results, and the
expanded drawing's width. The integrity-stamped web release contains the
same roadside image bytes as the bundled asset.

The side-by-side Riverstone layout passed Dart formatting, Flutter analysis,
49 backend tests, 15 Flutter widget tests, the web build and the benchmark.
The desktop test checks that the photo and diagram captions share a row.
The phone test checks that the drawing sits below the rule controls and
that both rule results remain reachable.

The homepage scroll reveal passed Dart formatting, Flutter analysis, 49
backend tests, 15 Flutter widget tests, the web build and the benchmark.
The existing phone flow exercised scrolling to the walkthrough and listings
with the reveal enabled.

The pricing cards and walkthrough update passed Dart formatting, Flutter
analysis, 49 backend tests, 15 Flutter widget tests, the benchmark and the
integrity-stamped web build. The phone flow opens the Plot Preflight card
and verifies the walkthrough selection and measurements.

The feature-first homepage passed Flutter analysis, 49 backend tests, 15
Flutter widget tests, the benchmark and the web build. The phone test
asserts that features and walkthrough precede pricing and that the
Plot Preflight card lists its features above its price.

## Firebase provisioning · 12 December 2026

The Firebase CLI confirmed creation of project `civicos-demo-krishna`,
registration of the CivicOS Web app, and creation of the default Standard
Firestore database in Mumbai with closed rules. No user records were
uploaded. The browser host was unavailable for Google provider setup.

The partner banner and footer update passed Dart formatting, Flutter
analysis, 49 backend tests, 16 Flutter widget tests, the benchmark and the
web build. The new widget test verifies that the partner banner follows
pricing and opens each of the six public information pages from the footer.

The illustrated homepage features passed Dart formatting, Flutter
analysis, 49 backend tests, 16 Flutter widget tests, the web build and
the benchmark. The phone flow scrolls to the setback illustration and
opens its corresponding walkthrough. The browser access host was
unavailable for visual inspection.

The six revised information pages passed Dart formatting, Flutter
analysis, 49 backend tests, 16 Flutter widget tests, the benchmark and
the web build. The footer test also verifies Help topic filtering,
opening an answer, and the no-results state.

The revised walkthrough passed Dart formatting, Flutter analysis, 49 backend
tests, 16 Flutter widget tests, the benchmark and the web build. The phone
flow verifies sequential advance from records to preflight and direct
navigation to pickup, including the animated panel change.

Optional Firebase mode passed 50 backend tests, 16 Flutter widget tests,
Flutter analysis, Ruff, mypy, the integrity-stamped web build and the
benchmark. The Firebase isolation test substitutes identity verification
and Firestore calls, then checks that two accounts cannot access the same
property and that demo cookies cannot enter Firebase mode. The live Google
provider lookup returned 404, no local Application Default Credentials
source was configured, and the browser host could not open the console.
Live login and Firestore round-trip verification remain pending.

The illustrated feature and footer update passed 50 backend tests, 17
Flutter widget tests, static checks, the release build and the benchmark.
The scroll test verifies intermediate reveal progress and that the visual
stays settled when scrolling back. The browser host could not open the
local preview for visual inspection.

The Firebase CLI deployed only Google Authentication to
`civicos-demo-krishna`. An authenticated read confirmed the Google
provider was enabled and `localhost` was authorized. Automatic approval
review rejected creating the proposed service account, granting its IAM
roles and generating a private key. No service credential was created by
that action.

The existing web app settings were saved in the user's private local
configuration directory outside the repository. A Firebase-mode HTTP
smoke check with these settings verified the project ID, authentication
domain policy and rejection of unauthenticated property access.

The replacement pickup illustration is 960 × 640 and uses a contained
3:2 image on the homepage. Dart formatting, Flutter analysis, the web
build and the benchmark passed. The built asset matches the source file.
All 50 backend tests and 17 Flutter widget tests also passed.

The forest-green homepage redesign passed Dart formatting, Flutter
analysis, 50 backend tests, 17 Flutter widget tests, the web build and
the benchmark. Desktop tests covered the navigation links and aligned
Riverstone figures. Phone tests covered the rule toggle and stacked
diagram. The local server returned HTTP 200. Browser visual inspection
was unavailable.

The updated reveal and public wordmark passed 50 backend tests, 17 Flutter
widget tests, static checks, the build and the benchmark. The phone test
measures opacity before and during the timed reveal and verifies the
wordmark returns the scroll position to zero. The footer test visits all
six information pages and returns home through the wordmark.

The compact homepage passed the web build, Flutter analysis, 17 native
widget tests, 50 backend tests and the benchmark. The phone widget test
verified the reading indicator against the scroll position, measured the
illustration reveal in progress and checked the reset through the CivicOS
wordmark. The local preview and web bundle returned HTTP 200. Browser
visual inspection was unavailable.

The Company and Resources redesign passed Flutter analysis, 17 native
widget tests, 50 backend tests, the web build and the benchmark. The
footer widget test opened all six routes, checked Help search and opened
a matching answer. Chrome screenshots verified About at 1360 pixels and
Help centre at 390 pixels.

The About copy revision passed the public footer route test and the web
build. The test opens About and returns home through the CivicOS wordmark.

The public card scroll change passed the web build, benchmark, static
checks, 50 backend tests and 18 native Flutter widget tests. The About
widget test measured the lift before and after scrolling. Chrome captures
showed the About page before and after a 155-pixel wheel scroll.

The separate Firebase preview identified its configured project and denied
unsigned property access. Chrome verified the enabled Google button and
the redirect to accounts.google.com after the Firebase-only CSP fix.
Live session exchange and Firestore persistence require the authorized
server credential.

The public walkthrough release passed Flutter analysis, 18 native
widget tests, 50 backend tests, Ruff and mypy. The production Firebase
workspace is outside this release. The hosted build disables backend
actions and restricts browser connections to the Hosting origin.

The Google-first dialog passed the web build, 50 backend tests and 18
Flutter widget tests. Chrome verified that Use demo credentials navigates
to the separate loopback host and immediately opens the original form.

The CI/CD workflow parsed as YAML and the local synthetic benchmark
passed. The deploy job requires a cloud workload identity provider and
a dedicated Hosting service account before GitHub can run it.

On 13 December 2026, the exact container smoke script recovered from an
injected TCP reset (curl exit 56), then passed the listings, security
header, cache header, and bootstrap integrity assertions against Uvicorn
on port 8000 with Firebase settings unset. Docker was unavailable on the
local host. The preceding GitHub Actions run for fd2221d passed the
actual container job.

The walkthrough redesign passed the web build, 50 backend tests, 18
Flutter widget tests and the synthetic benchmark. A desktop Chrome check
opened the walkthrough from the homepage.

The scroll-linked walkthrough passed the web build, 50 backend tests,
19 Flutter widget tests, and the synthetic benchmark. The widget
regression test checks forward and reverse scrolling and verifies that
a direct tab selection survives scrolling within the same threshold.

GitHub Actions run 49115718756, attempt 2, passed backend, frontend,
container, and the first automated Firebase Hosting deployment. The
deployment job matched the live bundle to the CI artifact and checked
the HTTPS security headers. A separate request confirmed HTTP 200.
The deploy service account has zero user-managed keys.

The challenge evidence audit passed 50 backend cases, 19 native Flutter
widget cases, the targeted browser-only Chrome case, both web builds and
the synthetic benchmark. It verified the public HTTPS release and
signed-out local access, scanned 385 reachable Git blobs and 53 public
build files for credential signatures, and checked local evidence links
and commit IDs in the pack. See [the pack](../docs/CODEX_EVIDENCE_PACK.md)
for scope and attribution limits.

The public demo build passed the focused sign-in and sample partner
application widget test. It opened the fictional session and submitted
sample evidence without a backend. The regular release passed 50 backend
cases, 19 native Flutter widget tests, analysis, and the synthetic benchmark.

The public workspace test opened the shared dashboard and Riverstone
sample, signed out, and completed the fictional partner form. The
production artifact also opened the shared dashboard in Chrome over
a static server. The regular suite, synthetic benchmark and public
artifact credential scan passed. Fixture regeneration is deterministic.

The public web build passed with a fingerprinted Material Icons font.
The font's character map contains the dashboard glyphs and its contents
match the original build subset. The Hosting emulator returned
`Cache-Control: no-cache` for the home page and font manifest, and served
the exact fingerprinted font bytes.

The public web build opened the full-width Dashboard in Chrome. A
Flutter widget check verified that the desktop menu opens, returning
to Dashboard collapses it, and the guide pages remain reachable.

The expanded walkthrough passed Flutter analysis and 19 widget tests,
including scroll-linked tab selection in both directions, manual
navigation and narrow layouts. The public build passed. Chrome showed
all three panels and the pinned tabs with normal and reduced motion.

For the expanded walkthrough release, the first GitHub Actions live
verification failed after Hosting deployed successfully. The matching
bundle, font assets, response headers, and browser walkthrough were
verified directly against production afterward. The verifier now retries
the full check and reports the failing assertion.

The isometric homepage artwork passed Flutter analysis, 19 widget
tests, and the public web build. The feature reveal test also verified
that the house moves into place and rests in position with reduced
motion enabled. Chrome rendered all three vector scenes with normal
and reduced motion.

The combined homepage slider passed Flutter analysis, 19 widget tests,
the public sign-in regression, and the release build. The checks covered
scrolling through the slides in both directions, the arrows, pricing
links, and the vertical reading order with reduced motion.

The compact walkthrough passed Flutter analysis, 19 widget tests, the
public sign-in regression, and the web build. Tests verified that cards
slide into view without a blank scroll track, activating any card scrolls
to the next section, and reduced motion skips the horizontal transform.
Desktop and phone Chrome captures confirmed the layout.

## Hosting verifier extension — 2026-12-15

The Hosting verifier extension parses as YAML and passes `git diff --check`.
Every added motion and icon path exists in both `frontend/web` and the local
`frontend/build/public-preview` artifact. The deployment job now compares the
live sign-in entry, motion page, its styles, script and images, and the root
icons and manifest byte for byte with that artifact. A new GitHub deployment
run has not yet exercised these assertions.

On 16 December, GitHub Actions run 49458529905 passed backend, frontend,
container and Hosting deployment for `9a65558`, including the new motion
asset comparisons. The later story-entry release initially failed the
container check because `/workspace/` lacked the expected `no-cache` header.
After `64772ad` added that policy, run 49724438173 passed all four jobs for
`dd7180e`. Its deploy check compared the live story, workspace entry, scripts,
images, icons, bundle and font with the build artifact. Direct HTTPS requests
confirmed the root resolved to `/motion/` and both `/motion/` and
`/workspace/` returned 200. Locally, `make test benchmark` passed 50 backend
tests, 19 Flutter widget tests, Ruff, mypy, Flutter analysis and the
128-scenario synthetic benchmark; `make web web-public` built both artifacts.

## Three.js Riverstone scene review — 2026-12-15

Installed seven CloudAI-X Three.js skills into `.agents/skills` and built separate house, plot, and detail modules. Assembled them in `frontend/web/three/scene.js`; `frontend/web/review.html` presents the existing reference image, best angle, five orthogonal directions, and a live orbit view. Pinned Three.js 0.186.1 and the CC0 Poly Haven rural asphalt road 1K HDRI locally. The main directional light direction is calculated from the brightest HDRI pixel and rotated with the environment. Neutral tone mapping and soft shadow maps are enabled.

Verified with headless Google Chrome using `--use-angle=metal`, `--enable-webgl`, and `--disable-gpu-sandbox`. A full-page 1400×3500 capture showed all six fixed views and the live view, with no detached objects apparent. `node --check` passed for the scene and object modules. Browser UI automation was unavailable, so the review was opened through headless Chrome and served on loopback for manual review.

Visual limitation: the flat grass, road, plaster, and simplified vegetation still read as a 3D architectural model compared with the existing photographic reference. This is a scene review draft. It is not yet integrated into the Flutter homepage hero or approved as photoreal.
