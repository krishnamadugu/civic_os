# CivicOS five-minute live demo

## Preflight for the presenter

Build with `make setup web`. Start a fresh fixture-only workspace to avoid a
previous amendment approval. An existing workspace keeps its approval.

```sh
CIVICOS_DEMO_DB="$(mktemp /tmp/civicos-demo.XXXXXX)"
CIVICOS_DATABASE="sqlite:///$CIVICOS_DEMO_DB" make serve PORT=18737
```

Open http://127.0.0.1:18737, choose **Open workspace**, and sign in with the
local demo credentials in the [runbook](../README.md). Keep the two files from `examples/` ready.
Use a short synthetic review label, such as Demo reviewer. Rehearse through
the end and use a new database for the presentation. All times below include
narration and interaction.

## Opening pitch, 0:00–0:30

“A homeowner can fill out a permit form and still have a basic question:
which fact or rule is blocking this design? A plot area can differ across two
records, and the answer can change with an amendment. CivicOS brings those
facts, the rule version and the reason for the decision into one preflight.
I’ll use a fictional Guntur plot to show what changes, what stays stable,
and where a human needs to verify the evidence.”

## Live sequence

| Time | Action and narration | Expected observable result |
| --- | --- | --- |
| 0:30–1:12 | Create a property, fill the 120 sq yd example and save. Open Digital twin, then Construction. Point to plot dimensions and setbacks. | A rectangular envelope of 53.55 m². This is geometry from supplied inputs. |
| 1:12–1:45 | Open Preflight report and expand the front-setback result. Explain the finite typed predicates and how results link to clause versions. | Five synthetic rule results. The 2.5 m proposal satisfies the v1 2 m fixture threshold. |
| 1:45–2:20 | Upload `deed.txt` and `tax.txt`. Open the document checks and return to the report. | 120 yd² and 120 m² trigger review. Delete the tax fixture so the rest of the demonstration isolates the amendment. |
| 2:20–3:14 | Sign in as the configured demo admin, then open Rule review → Prepare update for review. Show source diff and projected impact. Explain that the offline compiler validates the fixture excerpt. An optional external adapter produces candidate output only. | Front clause preview changes 2 m to 3 m. Reopening the report before approval still shows the v1 result. |
| 3:14–4:06 | Open Rule review and record demo approval. Reopen the report and compare the five outcomes. | The front result changes to violated. Four rule outcomes stay stable. The reviewer entry is a synthetic operator decision. |
| 4:06–4:38 | Show the committed benchmark JSON and candidate research file. Explain why an unresolved AP amendment chain prevents real execution. | The fixture benchmark has 128 scenarios, 256 expected evaluation matches, 256 deterministic repeats and 64 changed scenarios. Real review entries are all pending. |
| 4:38–5:00 | Close on scope and evidence. Point to the Git commits, review and research dossier. | The demo ran locally without a model or government service. Permit, legal, title and eligibility decisions remain with their competent authorities. |

## Architecture and differentiation

Flutter Web talks to same-origin FastAPI. SQLite keeps the property facts,
fixture extraction, workflow progress and amendment approval. The mock
compiler checks the clause and records an awaiting-review candidate. The
optional OpenAI adapter requests structured output against an explicit schema
from a built-in excerpt. It was inspected but was not called during this
session. Only approved synthetic rule versions enter the deterministic
interpreter. Approval is checked against the archive checksum and the
expected fixture. The research candidate package is separate from the runtime.

APDPMS and CivitPERMIT address formal permission and scrutiny workflows.
AutoDCR and Archistar cover related plan checking. Margam covers guided
procedures, Orbital covers document diligence, OpenFisca demonstrates
rules-as-code, and FiscalNote covers change intelligence. The hypothesis to
test is whether a direct link from an amended clause to a saved property's
changed outcomes helps applicants before filing. Competitor trials and user
interviews remain open. [Competitor research](competitor-analysis.md)

## Engineering benchmark and rubric mapping

| Evidence area | What can be shown |
| --- | --- |
| Problem and product | Government service and source research, product requirements and the fixture walk-through |
| Design and implementation | Typed CivicLang, same-origin UI, SQLite and reviewed synthetic replay |
| Engineering quality | 30 backend test cases, Flutter widget test, static checks, local build, original loopback smoke and adversarial findings |
| Measurable results | 128 constructed scenarios and 256 evaluations, all matching hand-worked expectations. Zero false satisfied rule results in that dataset. No model calls or independent legal labels. |
| Codex evidence | Usage log shows repository inspection, design and coding, test and build recovery, source research, verification and handoff. Model and reasoning effort are unknown. |
| Release readiness | Runnable local build, CI definitions and Git history. Docker/remote CI and official competition stage mapping remain open. |

The original brief supplied the following rubric. The official lifecycle
stage names still need organizer confirmation.

| Brief criterion | Weight | Evidence and gap |
| --- | ---: | --- |
| Lifecycle coverage and depth | 30 | Project-activity evidence index, audit, benchmarks and handoff. Official stage mapping pending. |
| Codex capability use and fit | 25 | Usage log records research, implementation, debugging, test execution and evidence collection. |
| Model and reasoning-effort discipline | 20 | Settings are unknown. Show the decision to keep the demo offline and report zero in-product calls. |
| Working result and engineering craft | 15 | Run the fresh local scenario, show the approval gate and cite verification results. |
| Problem worth solving and originality | 10 | Show measurement disagreement and parcel-specific rule replay. User validation and comparative product trials are pending. |

The [evidence index](../evidence/lifecycle-evidence.md) maps project activities
provisionally. [Benchmark output](../evidence/benchmark-results/synthetic.json)

## Twenty hostile judge questions

| # | Question | Evidence-backed answer |
| --- | --- | --- |
| 1 | Is this AP law disguised as a fixture? | The active contracts require `synthetic: true` and use invented, explicitly labeled clauses. |
| 2 | Why launch in Guntur without a confirmed jurisdiction? | It is a local scenario and a research boundary. Real property jurisdiction is unresolved. |
| 3 | Is CivicOS duplicating APDPMS? | APDPMS handles official permission. CivicOS demonstrates pre-filing evidence reconciliation and affected-rule replay. |
| 4 | Why call this AI-assisted if the demo is offline? | The application shows a deterministic mock candidate path. The optional structured-output adapter has no route in this demo and has no live result to present. |
| 5 | What stops an LLM from approving its own work? | The adapter returns `ai_extracted`. The engine filters out unapproved statuses and fixture approval independently checks the known archive. |
| 6 | Who reviewed the rule professionally? | No qualified reviewer has signed off. Approval in the UI is a synthetic operator action. |
| 7 | Can you prove the rule is current? | Only the synthetic effective versions are controlled. Later official-copy gaps prevent a real current-law claim. |
| 8 | What happens with an old permit? | The revised fixture returns review when prior approval or pending application is set. Actual savings provisions require research. |
| 9 | Are historical reports auditable snapshots? | The date chooses a fixture rule version. Property facts and documents remain current. This limitation is in A05 of the audit. |
| 10 | Does the 53.55 m² result mean the home fits? | It is rectangular setback geometry. Area below the envelope does not prove the footprint fits by shape and position. |
| 11 | What about contradictory plot dimensions? | Preflight flags a difference greater than 0.1 m² between the declared area and width × depth, and withholds the area rule result. The tolerance accounts for rounding in the fictional fixture. |
| 12 | How do you prove title? | The app compares selected text fields. It provides no ownership verification. |
| 13 | Can I claim registration fees or procedure from this screen? | The fixture steps are suggestions and link to the district registrar. The current notified charges were not established. |
| 14 | Is the housing screen PMAY eligibility? | It is a one-boolean synthetic screen. National research records multiple dependencies and unresolved local implementation. |
| 15 | Will the app upload my deed to a model? | The document path parses local text. The isolated optional model adapter accepts a built-in excerpt only. |
| 16 | Can you safely host it for multiple applicants? | The verified deployment boundary is loopback and one synthetic workspace. Authentication, isolation and retention controls are prerequisites for hosting real data. |
| 17 | Why should we trust the benchmark? | It is deterministic and reproducible from checked-in hand-worked expectations. It is limited to the synthetic matrix and has no independent labels or inference-cost measurement. |
| 18 | What did Codex actually do? | The usage log and Git history show source inspection, implementation, build fixes, verification, audit and handoff. No model, timing or reasoning configuration is inferred. |
| 19 | Which requirement changed in the demo? | The front setback goes from v1 to v2. The source diff, affected profile and preflight both expose that change. |
| 20 | What would block tomorrow’s public launch? | Authority and Gazette verification, qualified independent review, false-satisfaction gaps and public-data security all block a real deployment. Docker and remote CI evidence also remain pending. |

## Limitations and backup

Say aloud that CivicOS screens fictional inputs. It cannot authorize a plan,
identify a parcel’s governing rules, certify title, quote current charges or
determine real welfare eligibility. Some fields and historical dates require
additional validation. [Adversarial review](adversarial-review.md) ·
[Regulatory dossier](regulatory-research.md)

If the browser fails, show the verified [local dashboard capture](../evidence/verification-reports/dashboard.png)
and run `cd backend && uv run --frozen pytest -q tests/test_civicos.py::test_amendment_end_to_end`.
Explain that the test verifies candidate isolation, approval, historical fixture
selection and the single changed rule. If the machine fails, show the captured
dashboard, committed benchmark JSON, synthetic documents and the amendment
test assertions as recorded evidence. State which part is a backup rather
than a live result.

The [rehearsal outcome record](../evidence/verification-reports/demo-rehearsal.json)
shows the exact before and after values from a fresh API workspace and can
substitute for the live workflow during the backup.
