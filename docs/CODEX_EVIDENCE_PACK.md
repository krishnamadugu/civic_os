# CivicOS | Build with Codex Challenge evidence pack

**Evidence review** 16 December 2026 (Asia/Kolkata)

**Repository** [krishnamadugu/civic_os](https://github.com/krishnamadugu/civic_os)

**Latest release revision reviewed** [`dd7180e`](https://github.com/krishnamadugu/civic_os/commit/dd7180e)

**Try CivicOS** [Public entry](https://civicos-demo-krishna.web.app/) · [Motion story](https://civicos-demo-krishna.web.app/motion/) · [Latest release run to inspect](https://github.com/krishnamadugu/civic_os/actions/runs/49724438173)

## Judge's quick route

The supplied submission brief asks for a public repository with history, `AGENTS.md` and tests; an evidence pack for eight lifecycle stages, capabilities and models; and a live URL or runnable release. The form shows a workshop attendance date of **29 November 2026**. The repository's first recorded work is on that date, within the stated one-month window. The submitted form date and individual-build eligibility remain the entrant's responsibility to confirm. [Agent instructions](../AGENTS.md) · [Git history](https://github.com/krishnamadugu/civic_os/commits/main/) · [Usage log](../evidence/codex-usage-log.md)

| Judging criterion | Weight | Best evidence to inspect | Limit on the claim |
| --- | ---: | --- | --- |
| Lifecycle coverage and depth | 30 | The eight-stage table below links requirements, design, code, tests, review, docs, release and automation. | Commit history and activity notes establish work products, not original Codex session transcripts. |
| Codex capability use and fit | 25 | Source research, repository edits, regression tests, browser checks, skills, image generation and CI repair are linked below and in the usage log. | No verified `@codex review` PR or scheduled Codex task is claimed. |
| Model and reasoning-effort discipline | 20 | The local Codex metadata ledger records model, effort and token fields by turn; the deterministic demo makes zero model calls on its evaluated path. | The ledger covers locally retained rollout files, not every account chat. Token fields are not billing or cost data. |
| Working result and engineering craft | 15 | Open the live site and motion story; run the local scenario; inspect tests, benchmark, and the deployment workflow. | The hosted build is a fictional browser demo. Real rule applicability and live Firebase persistence are unverified. |
| Problem worth solving and originality | 10 | Record-conflict gate, source-linked versioned rules, amendment impact, property-specific checklist and source research. | User interviews, adoption data and independent legal labels are not available. |

**Suggested five-minute review:** open the live story, follow Riverstone to a workspace action, sign in with the displayed fictional credentials, and inspect its property, document and rule-review paths. Show the earlier and updated front setback in the sample rule review. Finish with the synthetic benchmark, one archive clause, the CI run and the limitations. [Timed script](competition-demo.md) · [Benchmark output](../evidence/benchmark-results/synthetic.json) · [Limitations](limitations.md)

## 1. Executive summary and runnable setup

CivicOS helps property owners compare records, check a proposed building against a versioned rule, and see which results change after an amendment. The challenge demo uses Riverstone, a fictional rectangular residential plot in Guntur. A 2.5 m front setback clears the earlier 2 m minimum by 0.5 m and falls short of the updated 3 m minimum by 0.5 m. Each result can be traced to the selected rule version and its sample source. The local workspace also shows how a mismatch between a deed and tax record can require review before a conclusion.

**Public walkthrough.** The deployed `dd7180e` build opens the motion story at the site root. Its workspace actions open an in-story sign-in dialog with fictional public credentials, then load the seeded browser workspace at `/workspace/`. Edits remain in browser memory. The CI run passed backend, frontend, container and Hosting jobs, including live byte comparisons for the story, workspace entry and release assets. A direct check returned HTTP 200 for `/motion/` and `/workspace/`, and the root resolved to `/motion/`. Google sign-in, uploaded records and durable workspaces require the local backend. [Hosting configuration](../firebase.json) · [Passing release](https://github.com/krishnamadugu/civic_os/actions/runs/49724438173) · [Deployment workflow](../.github/workflows/ci.yml)

**Local workspace.** With Python 3.12 or 3.13, uv, and Flutter 3.50.1, run these commands from the repository root.

```sh
make setup
make web
make serve
```

Open [the local story on port 8000](http://127.0.0.1:8000/) and choose **Open workspace**. The loopback sign-in uses the test credentials documented in the runbook and code `000000`; the public browser demo displays its separate fictional credentials. Use the supplied [deed](../examples/deed.txt) and [tax](../examples/tax.txt) fixtures. For the complete seeded local workspace, run `make demo-data` against a disposable database. The reset replaces active demo records and retains a backup. The equivalent packaged route is `docker compose up --build`. [Runbook](../README.md) · [Container definition](../Dockerfile) · [Compose configuration](../docker-compose.yml) · [Timed demonstration](competition-demo.md)

The 13 December audit checked a running SQLite demo on port 8173. The homepage returned 200, the listings endpoint returned six fictional listings, and the signed-out properties endpoint returned 401. GitHub Actions built and exercised the Docker package over port 8000. Optional Firebase mode has a verified Google account chooser and mocked backend isolation tests. The evidence does not establish a successful live Google session exchange or Firestore write/read round trip. [Local setup and Firebase status](session-handoff.md) · [Verification record](../evidence/verification.md)

The demonstration uses synthetic thresholds and property records. Real applications, title determinations, structural safety, and parcel-specific regulatory applicability require separate professional and authority verification. [Release limitations](limitations.md)

## 2. Stage-by-stage evidence

The original security and evidence audit covered 26 commits through [`3090abf`](https://github.com/krishnamadugu/civic_os/commit/3090abf). The reviewed release revision, [`dd7180e`](https://github.com/krishnamadugu/civic_os/commit/dd7180e), has **45 commits**. This update inspected the later history and linked its public workspace, motion story, sign-in handoff and deploy checks. The original blob scan below retains its 13 December scope; it has not been represented as a new full-history audit. The repository has used direct commits and Actions; the earlier audit found no PR or `@codex review` record. [Commit history](https://github.com/krishnamadugu/civic_os/commits/main/) · [Workflow runs](https://github.com/krishnamadugu/civic_os/actions)

| Stage | Work and evidence |
| --- | --- |
| **Understand** | Codex mapped where record inconsistencies and rule updates interrupt property decisions and compared existing tools. The repository records regulatory source leads and open questions about parcel applicability. [Problem validation](problem-validation.md) · [Competitor analysis](competitor-analysis.md) · [Guntur source review](regulatory-research.md) · [`693e2b9`](https://github.com/krishnamadugu/civic_os/commit/693e2b9) · [`3385a32`](https://github.com/krishnamadugu/civic_os/commit/3385a32) |
| **Plan** | Codex helped define a loopback, synthetic-first release, versioned evidence requirements, evaluation gates, and release milestones. [Product requirements](product-requirements.md) · [Architecture decision](decisions/0001-local-synthetic-release.md) · [Evaluation plan](evaluation-plan.md) · [Roadmap](roadmap.md) · [`693e2b9`](https://github.com/krishnamadugu/civic_os/commit/693e2b9) |
| **Build** | Implemented FastAPI/SQLite, Flutter, deterministic CivicLang evaluation, document comparison, source archives and amendment impact. Later commits added a seeded browser workspace, scroll-driven Guntur story, and story sign-in that opens `/workspace/`. [Rule evaluator](../backend/civicos/rules.py) · [Browser fixture](../frontend/assets/demo/workspace.json) · [Motion implementation](../frontend/web/motion/motion.js) · [Sign-in handoff](../frontend/web/motion/sign-in.js) · [`7f7aa97`](https://github.com/krishnamadugu/civic_os/commit/7f7aa97) |
| **Test** | Codex added regression tests for geometry boundaries, conflicting facts, amendment activation, server access, browser demo entry and responsive journeys. The motion story has a dedicated checker and visual verification notes. [Backend tests](../backend/tests/test_civicos.py) · [Flutter tests](../frontend/test/widget_test.dart) · [Motion checker](../frontend/tool/check_motion.cjs) · [Motion verification](../evidence/motion-verification.md) · [Benchmark runner](../benchmarks/run.py) |
| **Review** | Codex reviewed input normalization, geometry, archive provenance, release boundaries and motion reference deviations. An amendment must match archived evidence before execution. Real legal and parcel applicability remain open. [Adversarial review](adversarial-review.md) · [Threat model](threat-model.md) · [Motion review](../evidence/motion-verification.md) · [`5675b35`](https://github.com/krishnamadugu/civic_os/commit/5675b35) |
| **Document** | Codex recorded run commands, fixture walkthroughs, verification results, limitations, and a competition rehearsal. [Runbook](../README.md) · [Competition demo](competition-demo.md) · [Rehearsal result](../evidence/verification-reports/demo-rehearsal.json) · [Usage log](../evidence/codex-usage-log.md) · [`693e2b9`](https://github.com/krishnamadugu/civic_os/commit/693e2b9) |
| **Ship** | Published the story-first static build on Firebase Hosting and retained the local authenticated demo package. The `dd7180e` deployment verified the served story, workspace entry and assets against the tested build. [Live site](https://civicos-demo-krishna.web.app/) · [Workspace](https://civicos-demo-krishna.web.app/workspace/) · [Passing deployment](https://github.com/krishnamadugu/civic_os/actions/runs/49724438173) |
| **Automate** | Codex wired backend tests, analysis, benchmark, Flutter builds, fixture drift checks, credential scanning, Compose smoke checks and main-branch Hosting deployment. It added live byte checks for the story assets, adjusted the container probe for the new root redirect, and improved failure diagnostics. [Workflow](../.github/workflows/ci.yml) · [`fd2221d`](https://github.com/krishnamadugu/civic_os/commit/fd2221d) · [`9a65558`](https://github.com/krishnamadugu/civic_os/commit/9a65558) · [`dd7180e`](https://github.com/krishnamadugu/civic_os/commit/dd7180e) |

### Verified test results

| Evidence | Result |
| --- | --- |
| 13 December audit worktree, `make test benchmark` | 50 backend cases and 19 native Flutter widget tests passed. Ruff lint and format, mypy, and Flutter analysis passed. One browser-only test was skipped on the native runner. |
| 13 December audit worktree, targeted Chrome test | `browser reload restores the workspace and property draft` passed. The test uses fixtures and a fake API. |
| 13 December audit worktree, `make web web-public` | Both the loopback workspace build and static walkthrough build passed, including the bootstrap integrity stamp. |
| Synthetic benchmark | 128 scenarios, 256 exact evaluation matches, 256 deterministic repeat matches, zero false-satisfied results in the fixture set, and zero live model calls. These counts describe the synthetic benchmark. |
| Earlier published revision, GitHub Actions attempt 2 | [Backend](https://github.com/krishnamadugu/civic_os/actions/runs/49115718756/job/151086674412), [frontend](https://github.com/krishnamadugu/civic_os/actions/runs/49115718756/job/151086674126), [container](https://github.com/krishnamadugu/civic_os/actions/runs/49115718756/job/151086674391), and [deploy](https://github.com/krishnamadugu/civic_os/actions/runs/49115718756/job/151087560505) passed. |
| `9a65558`, GitHub Actions | [Backend](https://github.com/krishnamadugu/civic_os/actions/runs/49458529905/job/152249535259), [frontend](https://github.com/krishnamadugu/civic_os/actions/runs/49458529905/job/152249534856), [container](https://github.com/krishnamadugu/civic_os/actions/runs/49458529905/job/152249535296), and [Hosting deploy](https://github.com/krishnamadugu/civic_os/actions/runs/49458529905/job/152250956455) passed. |
| Later motion and public workspace work | The verification log records a public workspace Chrome check, 50 backend cases, 19 Flutter cases, builds and benchmark; motion reference checks are recorded separately. [Verification log](../evidence/verification.md) · [Motion checks](../evidence/motion-verification.md) |
| 16 December local worktree, `make test benchmark` and `make web web-public` | 50 backend tests, Ruff, mypy, Flutter analysis, 19 widget tests, both web builds and the 128-scenario benchmark passed. The motion screenshot checker requires a separately running local server and was not completed in this pass. |
| Story-entry release, GitHub Actions | The first two runs passed backend and frontend but failed the container gate, so deploy was skipped. `64772ad` added the workspace cache policy; the `dd7180e` run then passed [backend](https://github.com/krishnamadugu/civic_os/actions/runs/49724438173/job/153175666539), [frontend](https://github.com/krishnamadugu/civic_os/actions/runs/49724438173/job/153175666579), [container](https://github.com/krishnamadugu/civic_os/actions/runs/49724438173/job/153175666258) and [deploy](https://github.com/krishnamadugu/civic_os/actions/runs/49724438173/job/153177204145). |

The dated rows distinguish runs performed at different revisions. Current uncommitted product edits are outside this pack's release claims.

## 3. Codex capabilities and models used

- **Planning and research.** Codex inspected the repository, researched official source leads, and maintained the requirements, risk register, roadmap, and handoff. [Agent instructions](../AGENTS.md) · [Usage log](../evidence/codex-usage-log.md)
- **Implementation and test generation.** Codex edited Dart and Python, authored regression cases, and ran builds, local API checks, benchmarks, and browser checks. The test suites and per-session usage log record this work. [Backend tests](../backend/tests/test_civicos.py) · [Flutter tests](../frontend/test/widget_test.dart)
- **Review.** Codex performed an interactive adversarial review and inspected failure cases locally. No GitHub PRs, review comments, or commits substantiating `@codex review` were found in the audited records. An organizer requirement for that specific capability would need a separate verifiable review artifact. [Review report](adversarial-review.md)
- **Skills and tools.** The usage log records Animate, Accessible Animation, 60fps Animation and the Three.js skill set for the separate scene review. It records use of the built-in image tool for fictional property and paperwork illustrations. The work is visible in motion code, reduced-motion behavior and scene modules. [Usage log](../evidence/codex-usage-log.md) · [Viewport feature code](../frontend/lib/home_features.dart) · [Scene modules](../frontend/web/three/scene.js)
- **CI automation.** Codex wrote the test-and-deploy workflow, diagnosed a failed health check, and configured GitHub OIDC federation and a dedicated Hosting account. GitHub Actions runs the pipeline after a push. [Workflow](../.github/workflows/ci.yml) · [Verified release](https://github.com/krishnamadugu/civic_os/actions/runs/49115718756/attempts/2)
- **Model attribution.** The local rollout metadata snapshot contains 829 turn records from 42 sessions with turns and 2,014 timed user or assistant message records. Of the turns, 664 are labeled `codex-auto-review`, 130 `gpt-6.2-sol` at low effort, 9 `gpt-6.2-sol` at medium effort, 25 `gpt-6-sol` at low effort, and one has no model field. The reviewer records are internal approval activity, not separate development sessions. The ledgers record available UTC timestamps, model, effort, token fields, message/tool counts and observed tool names; missing values remain blank. They contain no message text or raw session IDs. This local export cannot establish that every account chat or response is present. [Turn metadata](../evidence/codex-session-metadata.csv) · [Message metadata](../evidence/codex-message-metadata.csv) · [Export script](../evidence/export_codex_metadata.py) · [Usage log](../evidence/codex-usage-log.md)

| Workload | Model and effort evidence | Why this choice fits |
| --- | --- | --- |
| Project planning, implementation, review and documentation | Local rollout records identify `gpt-6-sol` and `gpt-6.2-sol`, with low or medium effort as recorded per turn. Other conversations outside the local export remain unknown. | The agent handled multi-file engineering and source review, with human direction and local verification. Do not assign undocumented savings or cost. |
| Released rule and document demo | **No model inference** on the evaluated path; deterministic rule evaluator and local fictional record handling. | Repeatable outcomes, visible missing facts and cited versions matter more here than generative output. |
| Candidate compiler adapter | Caller-supplied model and key; no live provider call established in the audited release or benchmark. | Candidate output stays isolated from active rules until source, reviewer and test gates are satisfied. |

[Compiler](../backend/civicos/compiler.py) · [Rule evaluator](../backend/civicos/rules.py) · [API](../backend/civicos/api.py)

## 4. Security and cleanliness checklist

| Check | Audit evidence |
| --- | --- |
| **Repository and reachable history scanned on 13 December** | Inspected 385 unique blobs across the first 26 reachable commits and scanned that tracked working tree. Checks covered common cloud, GitHub, OpenAI and Slack credential signatures, private-key material, embedded URL credentials, private workstation paths, and sensitive filenames. No matches were found by those checks. This count does not cover the later 15 commits. |
| **Private property records excluded** | Reviewed the deed and tax fixtures, rehearsal output, and dashboard capture. The examples carry synthetic identifiers. No tracked database or document export was found. The six current property JPEGs had no GPS, XMP, or IPTC fields in the checked metadata. Historical commit author and committer emails use GitHub’s public noreply address. [Examples](../examples) · [Dashboard capture](../evidence/verification-reports/dashboard.png) |
| **Credentials outside release artifacts** | Git and Docker exclusions cover local environment files, key formats, service-account JSON, and GitHub-generated credentials. CI scans the static build for common credential signatures and the known fictional demo password. All 53 files in the 13 December audit build passed the same signature checks. The local fixed-code login is an intentional test fixture. [Git exclusions](../.gitignore) · [Docker exclusions](../.dockerignore) · [CI scan](../.github/workflows/ci.yml) |
| **Keyless deploy identity** | The verified Hosting deployment used short-lived Google credentials from GitHub OIDC. Trust is restricted by numeric repository and owner IDs, the workflow and branch, and the push event. The deploy account had zero user-managed keys when provisioned. [Deployment job](https://github.com/krishnamadugu/civic_os/actions/runs/49115718756/job/151087560505) · [Setup record](session-handoff.md) |
| **Runtime controls reviewed** | The loopback API enforces server-side sessions, origin checks, JSON request bounds, and authorization on protected routes. Firebase Admin calls are server-side. If enabled locally, only Firebase web client configuration goes to the browser. The public Hosting artifact exposes no workspace API, returned CSP and HSTS, and served the bundle verified by CI. [API](../backend/civicos/api.py) · [Session logic](../backend/civicos/auth.py) · [Security policy](../SECURITY.md) |

The 13 December scan showed no evidence of committed secrets or private property data within its checks. It does not certify later commits, external storage, unreachable Git objects, third-party systems, or every possible secret format.

## Submission readiness and realistic score ceiling

The three required links shown in the form have matching destinations: [repository](https://github.com/krishnamadugu/civic_os), [evidence pack](https://github.com/krishnamadugu/civic_os/blob/main/docs/CODEX_EVIDENCE_PACK.md), and [live project](https://civicos-demo-krishna.web.app/). The project has a credible case in all five judging categories, especially the eight-stage lifecycle and working result. **A maximum score cannot be established or promised**: judging is discretionary, and locally retained Codex metadata may omit account sessions. User validation, independent labels, and professional confirmation of real rule applicability also limit claims in the originality and craft categories.

Before form submission, confirm the workshop date and one-month deadline from the original organizer message; walk through the live story-to-workspace journey; capture any original Codex session metadata that is actually available; and re-run the secret scan against the exact submitted revision. The `dd7180e` story-entry release passed its deployment checks. No organizer submission is claimed.
