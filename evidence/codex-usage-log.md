# Codex usage log

The [local turn ledger](codex-session-metadata.csv) and
[message ledger](codex-message-metadata.csv) were exported from retained Codex
rollout files on 16 December 2026. They add recorded model, effort, token and
UTC timing fields for the sessions present locally. Earlier “unknown” notes
below describe what was available when each activity was logged; the ledgers
do not prove that every account conversation is retained. The export excludes
message text and raw session IDs. Token fields are usage telemetry, not cost.

Date 29 November 2026. Model variant, configured reasoning effort, model
selection rationale, cost and per-task latency are unknown. User corrections
during implementation were none. No in-product paid AI calls were made.

| Activity | Capability, commands and result | Files and commit |
| --- | --- | --- |
| Foundation and research | Workspace inspection, Git initialization and web research. Identified official orders, Guntur services and competitor examples. Parcel authority and amendment completeness remain pending. | AGENTS.md, regulatory-data, docs |
| Backend design and implementation | File edits, uv dependency installation, schema generation and tests. Five synthetic rules, provenance, archive comparison, candidate review, local persistence and reporting. Verified missing inputs, overlaps, cycles and versioned execution. | backend, examples, 809e432 and 5675b35 |
| Flutter UI and release build | Flutter create, pub get, analyze, test and build. Fixed file-picker API mismatch and Material navigation assertion. Bundled fonts after Chrome detected Flutter's remote font fetch. | frontend, 809e432 |
| Verification and handoff | Pytest, Ruff, mypy, synthetic benchmark runner, local Uvicorn/HTTPX smoke and Chrome dashboard capture. See the verification record for observed results. | benchmarks, evidence, docs |
| Release preparation | Local commits, Docker configuration and GitHub Actions definition. Docker was unavailable. No remote publication was attempted. | Dockerfile, docker-compose.yml, .github/workflows, README.md |

The official lifecycle mapping remains pending organizer confirmation. The
[lifecycle evidence index](lifecycle-evidence.md) uses provisional project
activities without assigning them official labels.

## Milestone 6 continuation

Date 29 November 2026. Model, reasoning effort and costs remain unknown.
No user corrections or in-product calls occurred. Baseline commit
`693e2b9` before this continuation.

| Activity | Actual capability and verification | Files |
| --- | --- | --- |
| Benchmark and hardening | Read initial guidance, roadmap, risks and implementation. Edited with shell tooling. Ran Pytest, Ruff, mypy, Flutter analysis/widget test/build and benchmark. Fixed Ruff’s duplicate-branch report. | API, Flutter report, tests |
| Adversarial review | Read-only inspection and local synthetic behavior probes of property validation and document normalization. Recommended release gates. | docs/adversarial-review.md |
| Regulatory research | Browser searches and official PDF/portal checks. Verified and hashed the official G.O.4 PDF. Logged inaccessible sources. Ran referential integrity, predicate and runtime exclusion tests. | regulatory-data, regulatory research, research package test |
| Competition preparation | Wrote a timed script and 20 judge answers based on code, recorded results and open review items. | docs/competition-demo.md |

Changes are in the working tree at verification time.

## Workspace UI refresh

Date 29 November 2026. Reviewed the Flutter workspace and redesigned the
dashboard, responsive navigation, property form and preflight feedback.
Ran Flutter format, analysis, widget tests and build, Pytest and local
Chrome viewport checks. Fixed a sidebar overflow found by the widget test.
Model, reasoning effort and cost remain unknown. No in-product calls.

## Document-first property creation

Date 29 November 2026. Added a read-only synthetic text import preview,
review-and-apply UI, and compact manual entry. Verified suggested fields,
conflict withholding, provenance and an actual Chrome fixture upload.
Model, reasoning effort and cost remain unknown. No in-product calls.

## Commit verification

Date 30 November 2026. Reran backend and frontend checks, the web build and
the synthetic benchmark, and updated the roadmap and session handoff. Model,
reasoning effort, cost and resulting commit hash unknown at log time.

Date 30 November 2026. Codex reproduced a working-directory import failure,
made the serve target resolve the backend directory, and verified startup
and loopback requests. Model, reasoning effort, cost and commit unknown.

Date 30 November 2026. Codex configured an editable backend install, anchored
the default database path, and verified direct Uvicorn from the repository
root. Model, reasoning effort, cost and commit unknown.

Date 30 November 2026. Codex added collapsible navigation, a current rule
catalog and separate Government process and CivicOS tutorial pages. Checked
official portal entry points and ran backend and frontend verification.
Model, reasoning effort, cost and commit unknown.

Date 30 November 2026. Codex removed the shared workspace width cap, adapted
card grids and measurement fields to the available width, verified all 16
destinations at three widths and rebuilt Flutter Web. Model, reasoning effort,
cost and commit unknown.

Date 30 November 2026. Codex checked government district and service portals,
implemented the district selector, three journey checklists and a simulated
concierge pickup, and rebuilt and tested the local app. Model, reasoning
effort, cost and commit unknown.

On 10 December 2026, Codex committed the pending homepage work as
`46465e9`, added a Docker Compose smoke test to CI and checked Andhra
Pradesh Building Rules source leads. Model, reasoning effort, cost and
follow-up commit unknown at recording.

Date 30 November 2026. Codex moved district selection onto the dashboard and
verified the shared selection with desktop navigation closed. Model, reasoning
effort, cost and commit unknown.

Date 30 November 2026. Codex moved the district selector to the shared app
bar and exercised it across all workspace pages. Model, reasoning effort,
cost and commit unknown.

Date 30 November 2026. Codex added state and district selection, checked
Telangana district and service sources, and tested separate guidance and
progress across both states. Model, reasoning effort, cost and commit unknown.

Date 30 November 2026. Codex built the public marketplace homepage, added the
fixed-code sign-in and role-based provider review, and connected verified demo
providers to concierge booking. Generated three fictional listing photos using
the built-in image tool. Ran widget, Chrome, build and backend checks. Model,
reasoning effort, cost and commit unknown.

Date 30 November 2026. Codex prioritized owned-property paperwork on the
homepage and dashboard, connected saved properties to concierge tracking,
and reused the listing browser in the signed-in workspace. Verified Flutter
tests and production build and inspected Chrome at two widths. Model,
reasoning effort, cost and commit unknown.

Date 30 November 2026. Codex refreshed the shared workspace styles, rebuilt
the Government process layout and grouped report and amendment details. Model,
reasoning effort, cost and commit unknown.

Date 30 November 2026. Codex turned the tutorial into a six-step walkthrough
and removed the repeated sidebar branding. Model, reasoning effort, cost and
commit unknown.

Date 30 November 2026. Codex redesigned the responsive listing preview and
applied a shared dialog style to sign-in, partner intake and review. Model,
reasoning effort, cost and commit unknown.

Date 30 November 2026. Codex compacted the six-digit code field, stabilized
listing card sizes during filtering and regrouped supporting panels. Model,
reasoning effort, cost and commit unknown.

Date 30 November 2026. Codex refreshed sign-in and partner intake, added a
rider animation and added fixed sample evidence and review checks. Model,
reasoning effort, cost and commit unknown.

Date 30 November 2026. Codex reviewed Rapido's official captain signup,
replaced the rider animation with an original generated document-pickup
photo and clarified the CivicOS application steps. Model, reasoning effort,
cost and commit unknown.

Date 1 December 2026. Codex resumed the handoff's local hardening work,
implemented declared-area reconciliation and restricted writable property
provenance. Added API and widget regression coverage and ran the local
benchmark. Model, reasoning effort, cost and commit unknown.

Date 2 December 2026. Codex made listing cards open their previews directly,
introduced an animated toast, and added editable values and units to the
document review and measurement forms. Updated widget assertions for the
affected flows. Model, reasoning effort, cost and commit unknown.

Codex added browser-local restoration for the demo session, workspace page,
selected property and unfinished property drafts. Added a Chrome widget test
that remounts the app against browser storage and checks draft cleanup after
save and session cleanup after sign-out. Model, reasoning effort, cost and
commit unknown.

Codex added the shared document register to Registration, rewrote record and
step guidance, and linked AP Seva and India Code references for terminology.
Added backend and Flutter assertions for record scoping and user-facing
guidance. Model, reasoning effort, cost and commit unknown.

Codex replaced the archive disclosure's selectable checksum surface with
readable rule text and a copy action. Checked official PMAY-U 2.0 sources
and built a goal-based housing guide with an optional fictional rule check.
Added Flutter regressions for both flows. Model, reasoning effort, cost
and commit unknown.

Codex revised Rule review and the amendment comparison to explain the
minimum front setback, work through a sample value, and show the effect of
activation and the report date. Added a widget regression for review,
activation and navigation to the saved-property impact preview. Model,
reasoning effort, cost and commit unknown.

Codex updated captain intake and review to use identity and service ID.
Older captain applications no longer use past-work checks. Specialist
intake retains its work-sample requirement. Model, reasoning effort,
cost and commit unknown.

Codex increased notification contrast and separated the application
confirmation headline from its review status. Model, reasoning effort,
cost and commit unknown.

Codex separated applicant status from the demo admin review queue, added
distinct sample admin credentials, and extended the captain flow test
across applicant and admin sign-ins. Model, reasoning effort, cost and
commit unknown.

Codex rewrote Current rules to explain each demo check in everyday
language and display limits from the active rule assertions. Added coverage
for the visible limits and original source disclosure. Model, reasoning
effort, cost and commit unknown.

Codex applied the shared type scale and solid workspace header treatment,
aligned public homepage sections and service panels, and authored three
line SVG icons. Model, reasoning effort, cost and commit unknown.

Codex tested the existing layout at 375 px. The workspace location fields
have a separate row at phone widths and the homepage actions have a
full-width stack. Model, reasoning effort, cost and commit unknown.

Codex applied the Neighborhood Field Guide identity, bundled Asul and
Work Sans with SIL Open Font Licenses, and made the next registration
action visible above the records. Model, reasoning effort, cost and
commit unknown.

Codex audited form inputs, API validation, text rendering and SQLite
queries. Added matching input restrictions, a browser content policy
and regression assertions. Model, reasoning effort, cost and commit
unknown.

Codex added server-owned sessions, server checks for restricted and admin
routes, and a SQLite-backed partner queue. Verified role separation and
cookie handling on the actual Chrome loopback origin. Model, reasoning
effort, cost and commit unknown.

Codex added release CSP and transport headers, a build-time bootstrap
integrity check, and stable Flutter and Python dependency updates. Verified
same-origin browser traffic and the served digest. Model, reasoning effort,
cost and commit unknown.

Date 4 December 2026. Codex diagnosed the old Flutter SDK selected by
PATH and configured Make to prefer an ignored, workspace-local Flutter
3.50.1 installation. Model, reasoning effort, cost and commit unknown.

Date 4 December 2026. Codex switched the Flutter theme to the repository's
bundled Roboto family and removed the separate heading font overrides.
Model, reasoning effort, cost and commit unknown.

Date 4 December 2026. Codex reduced the Roboto type scale and adjusted
emphasis for shared workspace, form, and public-page styles after reviewing
the Documents screenshot. Model, reasoning effort, cost and commit unknown.

Date 4 December 2026. Codex aligned Housing assistance goal controls in
the existing responsive grid and added desktop and phone layout assertions
to the housing widget test. Model, reasoning effort, cost and commit unknown.

Date 4 December 2026. Codex checked the live loopback API with a fictional
demo session, removed Source explorer's property-list dependency, and added
archive retry coverage. Model, reasoning effort, cost and commit unknown.

Date 4 December 2026. Codex refreshed the shared Flutter theme, workspace
navigation and panels, homepage and dashboard, and guidance in property
documents, preflight and current rules. Model, reasoning effort, cost and
commit unknown.

Date 4 December 2026. Codex unified the navy workspace and teal controls
in a blue palette, keeping green for success states. Model, reasoning
effort, cost and commit unknown.

Date 4 December 2026. Codex switched the shared CivicOS palette to forest
green and sage, including navigation, controls and illustrations. Model,
reasoning effort, cost and commit unknown.

Date 4 December 2026. Codex built a transactional, backed-up SQLite reset
and populated presentation fixtures. The public listing browser and signed-in
provider directory use API data, and a new workspace generation starts fresh
browser drafts and checklists. Model, reasoning effort, cost and commit unknown.

Date 4 December 2026. Codex used Groww’s feature-led homepage as a design
reference and built an original, animated CivicOS walkthrough with
fictional property examples and reduced-motion support. Model, reasoning
effort, cost and commit unknown.

Date 4 December 2026. Codex moved Registration from a sidebar split to a
full-width checklist, document register and record guide, and checked the
layout against the supplied screenshot. Model, reasoning effort, cost and
commit unknown.

Date 4 December 2026. Codex implemented a property-specific paperwork
handoff from document checks, with source-value comparisons in Registration
and locally selected follow-up tasks in Property Concierge. Model, reasoning
effort, cost and commit unknown.

Date 4 December 2026. Codex used Groww’s feature navigation and NoBroker’s
listing discovery as UI references, then refreshed the CivicOS homepage,
listing search and property workspace navigation. Model, reasoning effort,
cost and commit unknown.

Date 4 December 2026. Codex reviewed the supplied property-service and
feasibility references, implemented viewport-triggered reveals, plan
comparison and an original setback illustration, and regrouped the
property form. Model, reasoning effort, cost and commit unknown.

Date 4 December 2026. Codex rebuilt the homepage hero around an interactive
isometric Riverstone setback comparison. Model, reasoning effort, cost
and commit unknown.

Date 4 December 2026. Codex replaced the separate demo-plan table with
comparable, responsive cards featuring concrete examples and preview
actions. Model, reasoning effort, cost and commit unknown.

On 5 December 2026, Codex adapted the current homepage to custom header
and hero controls and sliver scrolling, preserving the walkthrough and
listing routes. Model, reasoning effort, cost and commit unknown.

On 10 December 2026, Codex simplified the public header, widened the
content grid, restyled the Riverstone plot preview and removed scroll
reveals. Model, reasoning effort, cost and commit unknown.

On 10 December 2026, Codex removed the public homepage width cap and
configured web entry files to revalidate on reload. Model, reasoning
effort, cost and commit unknown.

On 12 December 2026, Codex redesigned the public homepage around a
labeled Riverstone site plan and a compact walkthrough index. Model,
reasoning effort, cost and change commit unknown. Starting revision 3385a32.

On 12 December 2026, Codex refined the homepage palette and added brief
hero and setback-result transitions that respect reduced motion. Model,
reasoning effort, cost and change commit unknown.

On 12 December 2026, Codex put an illustrative roadside plot photo in the
Riverstone preview and moved the interactive drawing into a disclosure.
Model, reasoning effort, cost and change commit unknown.

On 12 December 2026, Codex laid out Riverstone’s photo and animated diagram
side by side on desktop and stacked them on narrow screens. Model,
reasoning effort, cost and change commit unknown.

On 12 December 2026, Codex added a one-time scroll reveal to the major
public homepage sections with reduced-motion support. Model, reasoning
effort, cost and change commit unknown.

On 12 December 2026, Codex used Framer’s pricing page as a layout reference,
built three illustrative CivicOS pricing cards and revised the walkthrough.
Model, reasoning effort, cost and change commit unknown.

On 12 December 2026, Codex added a plain-language homepage feature overview
and moved illustrative pricing below the walkthrough and other public
sections. Model, reasoning effort, cost and change commit unknown.

On 12 December 2026, Codex used the signed-in Firebase CLI to create the
CivicOS project `civicos-demo-krishna` and register the CivicOS Web app.
Model, reasoning effort, cost and commit unknown.

On 12 December 2026, Codex moved the public partner banner after pricing
and added a footer with six routed information pages. Model, reasoning
effort, cost and change commit unknown.

On 12 December 2026, Codex installed the Animate, Accessible Animation
and 60fps Animation skills, and built three illustrated homepage features
with independent viewport-triggered Flutter reveals. Model, reasoning
effort, cost and commit unknown.

On 12 December 2026, Codex reviewed Notion and GOV.UK information pages,
expanded the six CivicOS information routes and added scoped Flutter
motion, help search and a feedback template. Model, effort, cost and
change commit unknown.

On 12 December 2026, Codex connected the pickup illustration into a
timeline and updated the public walkthrough with numbered steps,
sequential advance, and shorter exit transitions. Model, reasoning
effort, cost and change commit unknown.

On 12 December 2026, Codex implemented optional Firebase Google sign-in
and per-account Firestore storage, and checked the provider configuration.
Model, reasoning effort, cost and change commit unknown.

On 12 December 2026, Codex reviewed Netflix and NoBroker information
patterns, generated a fictional record-review illustration, and revised
the homepage scroll reveal, feature artwork and support navigation.
Model, reasoning effort, cost and change commit unknown.

On 12 December 2026, Codex enabled Google sign-in with Firebase CLI auth
deployment and verified that localhost is authorized. Approval review
rejected the proposed local service account key provisioning. Model,
reasoning effort, cost and change commit unknown.

On 12 December 2026, Codex generated a new document handoff illustration
and changed the homepage pickup card to show the complete image.
Model, reasoning effort, cost and change commit unknown.

On 12 December 2026, Codex redesigned the CivicOS homepage hero, refined
the Riverstone result panel and added desktop navigation to features and
pricing. Model, reasoning effort, cost and change commit unknown.

On 12 December 2026, Codex used Animate and Accessible Animation guidance
to delay feature reveals until the section is in view, simplified the
public header and made the CivicOS wordmark return visitors home. Model,
reasoning effort, cost and change commit unknown.

On 12 December 2026, Codex compacted the homepage layout and applied
Animate and Accessible Animation guidance to the feature gallery and
reading indicator. Model, reasoning effort, cost and change commit unknown.

On 12 December 2026, Codex redesigned the Company and Resources pages
and applied Animate and Accessible Animation guidance to their
transitions. Model, reasoning effort, cost and change commit unknown.

On 12 December 2026, Codex revised About to describe the CivicOS mission,
the work behind the project, and the Riverstone demo. Model, reasoning
effort, cost and change commit unknown.

On 12 December 2026, Codex applied Animate and Accessible Animation
guidance to scroll-linked movement for Company and Resources cards.
Model, reasoning effort, cost and change commit unknown.

On 12 December 2026, Codex started a separate loopback Firebase preview,
corrected the allowed browser loader scripts, and initiated the authorized
Google Cloud setup. Model, reasoning effort, cost and change commit unknown.

On 12 December 2026, Codex prepared a separate public walkthrough build,
added Hosting security headers and credential exclusions, and checked
the staged release for common credential signatures. Model, reasoning
effort, cost and change commit unknown.

On 12 December 2026, Codex added a Google-first sign-in dialog with a
separate local demo credentials option. Model, reasoning effort, cost
and change commit unknown.

Codex added a gated Firebase Hosting deploy job to CivicOS CI with
short-lived workload identity credentials. Model, effort, cost and
change commit unknown.

On 13 December 2026, Codex reviewed container startup and added Compose
status and bounded logs to CI failure diagnostics. Model, effort, cost
and change commit unknown.

On 13 December 2026, Codex compacted the public walkthrough layout.
Model, effort, cost and change commit unknown.

On 13 December 2026, Codex linked walkthrough selection to homepage
scrolling and verified manual tab selection. Model, effort, cost and
change commit unknown.

On 13 December 2026, Codex pushed the container diagnostics and configured
keyless GitHub Actions deployment for Firebase Hosting. Model, effort
and cost unknown. Workflow diagnostics commit 3090abf.

On 13 December 2026, Codex audited 26 reachable commits, the tests,
workflow and public release and prepared the challenge evidence pack.
Historical model IDs, reasoning effort and costs remain unknown.
Evidence pack change commit unknown.

Codex added browser-only demo sign-in and a simulated partner application
to the public walkthrough, and an optional public application destination
for real intake. Model, reasoning effort, cost and change commit unknown.

Codex connected the public demo to the shared Flutter workspace and
exported sample records and reports from the FastAPI fixtures. Model,
reasoning effort, cost, and change commit unknown.

Codex investigated missing public dashboard icons, fingerprinted the
generated font and added a live artifact check to GitHub Actions. Model,
reasoning effort, cost and change commit unknown.

Codex set the Dashboard's default navigation state and verified it
in Chrome and Flutter. Model, reasoning effort, cost and change commit
unknown.

Codex used the animate and accessible-animation skills to expand the
walkthrough into illustrated panels with scroll-linked tabs. Model,
reasoning effort, cost and change commit unknown.

Codex used the animate, 60fps-animation, and accessible-animation skills
to create the homepage SVG scenes and animate their foreground layers.
Model, reasoning effort, cost and change commit unknown.

Codex used the animate and accessible-animation skills to consolidate
the feature cards and walkthrough into one scroll-driven slider.
Model, reasoning effort, cost and change commit unknown.

Codex removed the walkthrough spacer and pagination controls, linked
card entrances to page scrolling, and added tap-to-scroll navigation.
Model, reasoning effort, cost and change commit unknown.

On 16 December 2026, Codex compared the challenge submission screenshots
with the repository evidence pack, checked the local 45-commit history and
working tree, and updated the pack's eight-stage and five-criterion review
routes. It ran 50 backend tests, Ruff, mypy, Flutter analysis, 19 widget
tests, both web builds and the synthetic benchmark. It verified that the
`9a65558` GitHub run passed all four jobs, then tracked two failed container
gates for the later story entry. It reproduced the packaged HTTP assertions
locally, inspected the cache-policy fix, and committed a CI failure diagnostic
as `dd7180e`. The runtime identifies this documentation
session as GPT-6; effort, token count, cost and resulting commit are
unavailable. The `dd7180e` run passed all four jobs, including Hosting's
live artifact comparisons. The public root resolved to `/motion/`, and
`/motion/` and `/workspace/` returned HTTP 200 after deployment.
