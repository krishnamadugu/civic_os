# CivicOS | Build with Codex Challenge evidence pack

**Audit date** 13 December 2026

**Repository** [krishnamadugu/civic_os](https://github.com/krishnamadugu/civic_os)

**Published revision** [`3090abf`](https://github.com/krishnamadugu/civic_os/commit/3090abfa93abb72d3a317b955c36722a482d3c77)

**Try CivicOS** [Public walkthrough](https://civicos-demo-krishna.web.app/) · [Successful release run](https://github.com/krishnamadugu/civic_os/actions/runs/49115718756/attempts/2)

## 1. Executive summary and runnable setup

CivicOS helps property owners compare records, check a proposed building against a versioned rule, and see which results change after an amendment. The challenge demo uses Riverstone, a fictional rectangular residential plot in Guntur. A 2.5 m front setback clears the earlier 2 m minimum by 0.5 m and falls short of the updated 3 m minimum by 0.5 m. Each result can be traced to the selected rule version and its sample source. The local workspace also shows how a mismatch between a deed and tax record can require review before a conclusion.

**Public walkthrough.** Open the live site, toggle **Earlier rule** and **Updated rule**, then choose **Try the walkthrough** to compare records, run the sample preflight, and plan a simulated pickup. The published Firebase Hosting build runs these examples in the browser. Google sign-in, file uploads, and saved workspaces require the local backend. On the audit date, the live homepage returned HTTP 200 over HTTPS with CSP and HSTS. The public `/api/session` returned 404, consistent with the static release. The deploy job also matched the live JavaScript bundle against the tested artifact. [Hosting configuration](../firebase.json) · [Deployment and live checks](https://github.com/krishnamadugu/civic_os/actions/runs/49115718756/job/151087560505)

**Local workspace.** With Python 3.12 or 3.13, uv, and Flutter 3.50.1, run these commands from the repository root.

```sh
make setup
make web
make serve
```

Open [the local workspace on port 8000](http://127.0.0.1:8000/). Choose **Sign in**, **Use test credentials**, then enter the fictional verification code `000000`. Use the supplied [deed](../examples/deed.txt) and [tax](../examples/tax.txt) fixtures. If you want the complete seeded workspace, run `make demo-data` against a disposable local database. The reset replaces the active demo records and retains a backup. The equivalent packaged route is `docker compose up --build`. [Runbook](../README.md) · [Container definition](../Dockerfile) · [Compose configuration](../docker-compose.yml) · [Timed demonstration](competition-demo.md)

The audit checked a running SQLite demo on port 8173. The homepage returned 200, the listings endpoint returned six fictional listings, and the signed-out properties endpoint returned 401. GitHub Actions built and exercised the Docker package over port 8000. Optional Firebase mode has a verified Google account chooser and mocked backend isolation tests. The evidence does not establish a successful live Google session exchange or Firestore write/read round trip. [Local setup and Firebase status](session-handoff.md) · [Verification record](../evidence/verification.md)

The demonstration uses synthetic thresholds and property records. Real applications, title determinations, structural safety, and parcel-specific regulatory applicability require separate professional and authority verification. [Release limitations](limitations.md)

## 2. Stage-by-stage evidence

The audit covered all **26 commits** reachable from local Git refs at the published revision, from [`809e432`](https://github.com/krishnamadugu/civic_os/commit/809e432) through [`3090abf`](https://github.com/krishnamadugu/civic_os/commit/3090abf). It reviewed changed-file histories, current backend and Flutter code, both backend test modules, the Flutter widget suite, and the repository’s GitHub Actions workflow. The [GitHub pull request listing](https://github.com/krishnamadugu/civic_os/pulls?q=is%3Apr) returned no PRs through the repository API. Direct commits and Actions runs are the available change records.

| Stage | Work and evidence |
| --- | --- |
| **Understand** | Codex mapped where record inconsistencies and rule updates interrupt property decisions and compared existing tools. The repository records regulatory source leads and open questions about parcel applicability. [Problem validation](problem-validation.md) · [Competitor analysis](competitor-analysis.md) · [Guntur source review](regulatory-research.md) · [`693e2b9`](https://github.com/krishnamadugu/civic_os/commit/693e2b9) · [`3385a32`](https://github.com/krishnamadugu/civic_os/commit/3385a32) |
| **Plan** | Codex helped define a loopback, synthetic-first release, versioned evidence requirements, evaluation gates, and release milestones. [Product requirements](product-requirements.md) · [Architecture decision](decisions/0001-local-synthetic-release.md) · [Evaluation plan](evaluation-plan.md) · [Roadmap](roadmap.md) · [`693e2b9`](https://github.com/krishnamadugu/civic_os/commit/693e2b9) |
| **Build** | Implemented the FastAPI/SQLite and Flutter release, deterministic CivicLang evaluation, document comparison, source archives, and amendment impact. Later changes introduced document-first property creation, the public walkthrough, and the optional Firebase adapter. [Rule evaluator](../backend/civicos/rules.py) · [Archive](../backend/civicos/archive.py) · [Flutter entry point](../frontend/lib/main.dart) · [`809e432`](https://github.com/krishnamadugu/civic_os/commit/809e432) · [`c203ded`](https://github.com/krishnamadugu/civic_os/commit/c203ded) · [`f44b8a7`](https://github.com/krishnamadugu/civic_os/commit/f44b8a7) |
| **Test** | Codex added and ran tests for tolerance boundaries, conflicting facts, amendment activation, server access checks and responsive user journeys. [Backend tests](../backend/tests/test_civicos.py) · [Research package test](../backend/tests/test_research_package.py) · [Flutter tests](../frontend/test/widget_test.dart) · [Benchmark runner](../benchmarks/run.py) · [`2f27be0`](https://github.com/krishnamadugu/civic_os/commit/2f27be0) · [`d3f60db`](https://github.com/krishnamadugu/civic_os/commit/d3f60db) |
| **Review** | Codex reviewed input normalization, geometry, archive provenance and release boundaries. One fix requires matching archived evidence before an amendment can execute. The recorded review found outstanding requirements for real legal and parcel applicability. The repository provides no evidence of a GitHub `@codex review` invocation. [Adversarial review](adversarial-review.md) · [Threat model](threat-model.md) · [`5675b35`](https://github.com/krishnamadugu/civic_os/commit/5675b35) · [`2f27be0`](https://github.com/krishnamadugu/civic_os/commit/2f27be0) |
| **Document** | Codex recorded run commands, fixture walkthroughs, verification results, limitations, and a competition rehearsal. [Runbook](../README.md) · [Competition demo](competition-demo.md) · [Rehearsal result](../evidence/verification-reports/demo-rehearsal.json) · [Usage log](../evidence/codex-usage-log.md) · [`693e2b9`](https://github.com/krishnamadugu/civic_os/commit/693e2b9) |
| **Ship** | Published the static public build on Firebase Hosting and retained the local authenticated demo package. GitHub verified the exact release artifact after publishing. [Live site](https://civicos-demo-krishna.web.app/) · [`f44b8a7`](https://github.com/krishnamadugu/civic_os/commit/f44b8a7) · [Live deployment job](https://github.com/krishnamadugu/civic_os/actions/runs/49115718756/job/151087560505) |
| **Automate** | Codex wired backend tests, analysis, the benchmark, Flutter builds, credential scanning, Compose smoke checks, and a main-only Hosting deploy. After a connection reset interrupted the original smoke check, Codex added transport retries, response-file validation, and Compose failure diagnostics. [Workflow](../.github/workflows/ci.yml) · [`c0ff072`](https://github.com/krishnamadugu/civic_os/commit/c0ff072) · [`fd2221d`](https://github.com/krishnamadugu/civic_os/commit/fd2221d) · [`3090abf`](https://github.com/krishnamadugu/civic_os/commit/3090abf) · [Passing rerun](https://github.com/krishnamadugu/civic_os/actions/runs/49115718756/attempts/2) |

### Verified test results

| Evidence | Result |
| --- | --- |
| Audit worktree, `make test benchmark` | 50 backend cases and 19 native Flutter widget tests passed. Ruff lint and format, mypy, and Flutter analysis passed. One browser-only test was skipped on the native runner. |
| Audit worktree, targeted Chrome test | `browser reload restores the workspace and property draft` passed. The test uses fixtures and a fake API. |
| Audit worktree, `make web web-public` | Both the loopback workspace build and static walkthrough build passed, including the bootstrap integrity stamp. |
| Synthetic benchmark | 128 scenarios, 256 exact evaluation matches, 256 deterministic repeat matches, zero false-satisfied results in the fixture set, and zero live model calls. These counts describe the synthetic benchmark. |
| Published revision, GitHub Actions attempt 2 | [Backend](https://github.com/krishnamadugu/civic_os/actions/runs/49115718756/job/151086674412), [frontend](https://github.com/krishnamadugu/civic_os/actions/runs/49115718756/job/151086674126), [container](https://github.com/krishnamadugu/civic_os/actions/runs/49115718756/job/151086674391), and [deploy](https://github.com/krishnamadugu/civic_os/actions/runs/49115718756/job/151087560505) passed. |

The audit worktree included local walkthrough styling and scroll-tab changes. The extra native widget case covers scroll-linked tab selection. The published revision predates those local changes.

## 3. Codex capabilities and models used

- **Planning and research.** Codex inspected the repository, researched official source leads, and maintained the requirements, risk register, roadmap, and handoff. [Agent instructions](../AGENTS.md) · [Usage log](../evidence/codex-usage-log.md)
- **Implementation and test generation.** Codex edited Dart and Python, authored regression cases, and ran builds, local API checks, benchmarks, and browser checks. The test suites and per-session usage log record this work. [Backend tests](../backend/tests/test_civicos.py) · [Flutter tests](../frontend/test/widget_test.dart)
- **Review.** Codex performed an interactive adversarial review and inspected failure cases locally. No GitHub PRs, review comments, or commits substantiating `@codex review` were found in the audited records. An organizer requirement for that specific capability would need a separate verifiable review artifact. [Review report](adversarial-review.md)
- **Skills and tools.** The usage log records installation of Animate, Accessible Animation, and 60fps Animation. It records applying Animate and Accessible Animation to viewport reveals and reduced-motion behavior. It also records use of the built-in image tool for fictional property and paperwork illustrations. [Usage log](../evidence/codex-usage-log.md) · [Viewport feature code](../frontend/lib/home_features.dart)
- **CI automation.** Codex wrote the test-and-deploy workflow, diagnosed a failed health check, and configured GitHub OIDC federation and a dedicated Hosting account. GitHub Actions runs the pipeline after a push. [Workflow](../.github/workflows/ci.yml) · [Verified release](https://github.com/krishnamadugu/civic_os/actions/runs/49115718756/attempts/2)
- **Model attribution.** Codex was the development agent. Exact model IDs, reasoning effort, and costs for the implementation sessions are unverified in the available project records. No model or session ID is inferred from the commit history. The shipped demo uses the deterministic evaluator and a mock candidate compiler. The optional provider adapter accepts an explicit model and API key from its caller. It has no live invocation in the audited demo path or benchmark. [Compiler](../backend/civicos/compiler.py) · [API](../backend/civicos/api.py)

## 4. Security and cleanliness checklist

| Check | Audit evidence |
| --- | --- |
| **Repository and reachable history scanned** | Inspected 385 unique blobs across the 26 reachable commits and scanned the tracked working tree. Checks covered common cloud, GitHub, OpenAI and Slack credential signatures, private-key material, embedded URL credentials, private workstation paths, and sensitive filenames. No matches were found by these checks. |
| **Private property records excluded** | Reviewed the deed and tax fixtures, rehearsal output, and dashboard capture. The examples carry synthetic identifiers. No tracked database or document export was found. The six current property JPEGs had no GPS, XMP, or IPTC fields in the checked metadata. Historical commit author and committer emails use GitHub’s public noreply address. [Examples](../examples) · [Dashboard capture](../evidence/verification-reports/dashboard.png) |
| **Credentials outside release artifacts** | Git and Docker exclusions cover local environment files, key formats, service-account JSON, and GitHub-generated credentials. The environment example has a commented SQLite setting. CI scans the static build for common credential signatures and the known fictional demo password. All 53 files in the audit build passed the same signature checks. The local fixed-code login is an intentional test fixture. [Git exclusions](../.gitignore) · [Docker exclusions](../.dockerignore) · [CI scan](../.github/workflows/ci.yml) |
| **Keyless deploy identity** | The verified Hosting deployment used short-lived Google credentials from GitHub OIDC. Trust is restricted by numeric repository and owner IDs, the workflow and branch, and the push event. The deploy account had zero user-managed keys when provisioned. [Deployment job](https://github.com/krishnamadugu/civic_os/actions/runs/49115718756/job/151087560505) · [Setup record](session-handoff.md) |
| **Runtime controls reviewed** | The loopback API enforces server-side sessions, origin checks, JSON request bounds, and authorization on protected routes. Firebase Admin calls are server-side. If enabled locally, only Firebase web client configuration goes to the browser. The public Hosting artifact exposes no workspace API, returned CSP and HSTS, and served the bundle verified by CI. [API](../backend/civicos/api.py) · [Session logic](../backend/civicos/auth.py) · [Security policy](../SECURITY.md) |

The scan establishes that the reviewed repository and reachable history showed no evidence of committed secrets or private property data within the checks performed. It does not certify external storage, unreachable Git objects, third-party systems, or every possible secret format. Before submitting a form that requires exact model or session attribution, obtain it from the original build session. No submission was made as part of this audit.
