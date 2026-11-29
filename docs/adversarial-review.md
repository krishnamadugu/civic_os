# Adversarial review

Reviewed the working tree after the Milestone 6 hardening against baseline
`693e2b9`. The review phase made no application changes. Data used in local
checks was fictional. Release decisions below distinguish the local synthetic
demo from a service handling actual property data or regulations.

| ID / severity | Affected artifact and evidence | Reproduction or inspection | Consequence and residual risk | Correction and release decision |
| --- | --- | --- | --- | --- |
| A01 Critical | `source-manifest.json`, `rules.py`. Research leads lack a complete operative chain, parcel authority and signed interpretations. | Compare source records with authority/date prerequisites in AGENTS.md and the separate research dossier. | Statewide wording could be applied to a parcel governed by different boundaries, exceptions or transition provisions. Source provenance alone cannot resolve a parcel. | Retain the execution isolation. Require cadastral authority, gazette chain, local exceptions and independent review. Blocks real regulatory release. |
| A02 High | `property.py`, `api.py`. Declared area and computed area never reconcile. | Use a 20 × 20 m synthetic rectangle and 100 yd² declared. The local geometry function returned 400 m² while the area predicate still uses the declared number. | An inconsistent profile can receive favorable independent outcomes. Survey tolerance and non-rectangular geometry remain domain questions. | Show and gate discrepancies using an explicit engineering tolerance and provenance. Blocks a real feasibility release. |
| A03 High | `rules.py`, `api.py`, `main.dart`. API accepts `professionally_verified` as caller-supplied provenance. Flutter uses fixed units on save. | Construct the public Property model with a self-assigned provenance enum. Inspect the edit initializer and save mapper. | A caller can manufacture apparent verification. Editing an imported value can silently reinterpret its unit. | Restrict writable provenance and preserve units on read/edit. Blocks verified-property claims and externally supplied data. |
| A04 High | `api.py`, `store.py`, Compose. Workspace has loopback/Host/origin controls, one shared SQLite store and no identity boundary. | Inspect configured bind, middleware and record queries. The local workflow intentionally retrieves records without identity. | Local users/processes can read the workspace. A hosted deployment would expose shared property and review records. File retention and backups remain risks. | Keep loopback and use fixtures only. Add authorization, isolation, data minimization and abuse controls before hosting. Blocks hosting and real data. |
| A05 High | `api.py`, `rules.py`, `demo.py`. Demo date controls the front-setback swap. Historical reports still use current property facts and current documents. Transition model is two booleans. | Inspect reports with a date before and after the fixture amendment and edit profile data between runs. | Result can be mistaken for an audit-time snapshot or a general grandfathering decision. Local history of property facts is absent. | Label date as rule-package evaluation only. Add versioned input snapshots and explicit statutory transition applicability before real replay. Blocks historical legal claims. |
| A06 Medium | `property.py`. Area comparison is only a necessary fit condition. | Inspect the footprint/envelope comparison, which receives no footprint shape, orientation or position. | A narrow or rotated footprint may fail to fit even when its area is below the envelope. | Present the metric as area screening and require actual footprint geometry for dimensional claims. Blocks claims of geometric fit. |
| A07 Medium | `documents.py`, `api.py`, `store.py`. Dates normalize as text; the 120-character truncation and read/modify/write confirmation can hide issues. | Pass `document_date: unknown` to the document consistency function. It reports no unusable date. Inspect truncation and record updates. | Malformed or truncated evidence can appear usable; simultaneous confirmations can overwrite each other. No authenticated title evidence exists. | Validate field types, retain truncation indicators, and serialize confirmations. Blocks document assurance claims. |
| A08 Medium | `compiler.py`, `rules.py`. Strict shape validation does not establish evidence fidelity. The optional provider accepts a model-chosen field and comparison. | Inspect how a syntactically valid extraction becomes an `ai_extracted` candidate; the evaluator returned no results for an awaiting-review candidate. | A hallucinated candidate could mislead an operator. Current fixture approval ignores provider outputs and checks exact local evidence. | Add semantic source comparison and mocked failure/refusal tests before exposing any provider workflow. Blocks live extraction claims. |
| A09 Medium | `api.py`, `main.dart`. Registrar link is real; the checklist is synthetic. Housing evaluates one boolean. | Inspect source and UI labels and compare them with official procedures and scheme guidelines. | A viewer may confuse suggested steps with mandatory documents or one observed input with PMAY-U eligibility. | Keep demonstration labels visible and retain separate official links. Blocks actual registration or eligibility claims. |
| A10 Medium | `benchmarks/run.py`, CI and evidence. The matrix combines three varied inputs with fixed area/floors and same-run deterministic repeats. No external labels, deployed CI, Docker run or official lifecycle stage names are evidenced. | Run the benchmark and inspect the matrix and Git history. | A finite internal baseline can be mistaken for legal accuracy or a three-way evaluated comparison. | Keep denominators and baseline provenance explicit. Add independent labels and release execution evidence. Blocks those competition claims. |
| A11 Low | `archive.py`, `compiler.py`. PDF parsing is a trusted fixture CLI and text parsing uses an allow-list. HTTP adapter has a fixed destination, no redirects/tools and no stored uploads. | Inspect ingress and outbound call sites. Review the finite predicate operator map and absence of dynamic source execution. | Enlarging accepted inputs or wiring the provider to uploads would change the threat boundary. Parser resource use and model semantic errors remain possible. | Keep PDF off the web, preserve the explicit operator boundary and isolate future ingestion. No local-demo blocker. |

The invented limits are consistently marked synthetic. No professional
verification or government certification was evidenced. Foot-to-metre and
square-yard-to-square-metre conversion constants agree with the exact unit
definitions. No arbitrary code evaluation or upload-to-model path was found in
the reviewed entry points. This is a scoped code review, with no claim of
exhaustive security proof.

## Remediation order

1. Keep the local synthetic release boundary. Resolve A01 and A04 before
   introducing live property data, real rules or public access.
2. Resolve A02, A03, A05 and A06 before calling outcomes feasible or historical.
3. Improve document validation and candidate evaluation for A07 and A08.
   Keep official links distinct from sample procedures and eligibility.
4. Resolve the evidence and release gaps in A10 before claiming external
   reproducibility, competition completeness or model performance.
