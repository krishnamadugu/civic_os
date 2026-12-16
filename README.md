# CivicOS Property Preflight Engine

Making real estate regulations executable.

CivicOS is a local demonstration of source-linked property preflight. It uses
invented construction and housing rules in a fictional Guntur jurisdiction.
Use synthetic data only. All outcomes apply to the demonstration fixtures.

## Run locally

Requires Python 3.12 or 3.13, uv, and Flutter 3.50.1. Download dependencies once,
then run the local release without AI credentials or internet access.
Make prefers a Flutter SDK at `.toolchains/flutter` when present. You can
also select an SDK explicitly with `make web FLUTTER=/path/to/flutter/bin/flutter`.

```sh
make setup
make web
make serve
```

`make web` builds with local Flutter assets and stamps the bootstrap
script's integrity value. See [Security](SECURITY.md) for the HTTP policy.

Open the [CivicOS story](http://127.0.0.1:8000/), choose **Open workspace**,
and sign in with `demo@civicos.test`, `CivicOS-demo-2026` and code `000000`. The dashboard
is served at `/workspace/`; sign-out returns to the story. The [API schema](http://127.0.0.1:8000/openapi.json)
is available separately.
If port 8000 is occupied, run `make serve PORT=18737` and open that port.
For a direct Uvicorn launch from the repository root, sync the backend environment
to install CivicOS, then use that environment’s Python interpreter.

```sh
uv sync --project backend --locked
backend/.venv/bin/python -m uvicorn civicos.api:app --host 127.0.0.1 --no-access-log
```

Run `make test` and `make benchmark` to reproduce checks. The SQLite file is
created in `backend` by default. Docker Compose is also configured for loopback.

## Load the presentation workspace

Run `make demo-data` to replace the active local demo records with fictional
sample data. The command writes a private SQLite backup beside the active
database and prints its path. Reload CivicOS and sign in again after a reset.
The browser opens a new workspace for each reset, with fresh checklist and
draft state. Keep both the active database and backups local.

For a walkthrough, open **My properties** and choose **Jasmine Grove** to show
a passing preflight, **Tamarind Court** for a road-width blocker, or **Neem Lane**
for mismatched records in **Documents**. Open **Registration → Prepare a
Captain handoff** to compare the two values, choose a follow-up task and
copy the task brief. **RegulationDiff** shows why the
proposed threshold affects **Riverstone Plot**. **Property partners** shows
fictional captains, engineers and other specialists for the selected state.
To demonstrate provider review, use the configured demo admin sign-in and open
one of the two pending applications.

## Browse listings and sign in

The story's **Open workspace** action opens the demo sign-in dialog. Use
`demo@civicos.test`, `CivicOS-demo-2026` and code `000000` for the local
workspace. The public Hosting demo shows separate fictional credentials in
its dialog. After sign-in, **Browse properties** lists the sample plots,
flats, houses and asking prices. Upload fictional records or enter details,
then choose a captain and track paperwork for a saved property.

For an already saved property, use **My properties** and choose its
**Track paperwork** action. **Manage property documents** opens that
property’s document screen. The initial upload previews and extracts fields,
and the document screen can attach synthetic text records to the property.

Choose **Become a partner** to apply as a fictional captain, property
intermediary, engineer, bank representative or loan facilitator. Check
application status in **Property partners**. To simulate a decision, sign
out and use **Demo admin sign-in** below the public partner section. The
admin queue reads the local server's demo applications. An approved captain
appears in the **Property Concierge** picker for their service state, and
approved specialists can be added to a pickup request.

Captains select a sample identity document and service ID for pickup and
handover work. Specialists also select a sample portfolio or previous-work
reference. The review desk uses the evidence for each role.

The loopback API checks a server session on every protected request. The
browser receives an eight-hour Secure, HttpOnly, SameSite=Strict cookie;
sign-out revokes the session. The ordinary demo account is shared. To change
its password, set `CIVICOS_DEMO_USER_PASSWORD` in the server environment.

To enable admin sign-in, set `CIVICOS_DEMO_ADMIN_PASSWORD` to a distinct
password of at least 12 characters in the server environment before starting
CivicOS. Sign in as `admin@civicos.test` with that password and demo code
`000000`. Partner decisions and rule preparation and activation require an
admin session. The fixed code is for the demonstration. Keep this release
on loopback with fictional data.

Partner applications and decisions are stored in the local SQLite database.
Older browser-only applications remain in browser storage and must be
resubmitted to enter the server review queue.

## Start a property from a document

Open **Create property** and choose **Upload documents** or **Try a sample
document**. The preview accepts up to three synthetic UTF-8 text files with
labeled fields, such as `plot_area: 120 yd2` or `width: 30 ft`. You can use
[deed.txt](examples/deed.txt) to try an upload. Choose **Use these details**
after reviewing the suggestions, then save the property. Conflicting values
stay blank. Files are processed for the preview and discarded. Importing
files does not assign a jurisdiction or create a property until you save.

Manual entry and **Fill the 120 sq yd example** are available on the same
screen. PDFs, scans and unlabeled prose are outside this import flow.

## Try the demonstration

Use **CivicOS tutorial** for a guided walkthrough, **Government process**
for the Guntur verification steps and official portals, and **Current rules**
for the active fictional rule versions and government source links. The close
button hides the navigation so the active page can use the full workspace
width. The menu button reopens it. On smaller screens, navigation opens as
a drawer and cards stack as space becomes limited.

## Plan a property journey

Use **State** and then **District** at the top right of any screen. The guide
covers Andhra Pradesh (28 districts) and Telangana (33 districts). Open
**Government process** to choose land
purchase or self-construction, flat purchase, or completed-house purchase.
Expand a stage to see what to verify, open official sources and track records
you have or want help obtaining. **Current rules** and **Source explorer**
show links for the selected district. Confirm parcel-level requirements with
the responsible authority. Rule evaluation remains a fictional Guntur demo.

Open **Property Concierge** to see requested records, choose a preferred
pickup date and window, review the example ₹1,499 service fee and simulate
updates through document handover. District and journey progress are stored
in the current browser. The demo collects no address, payment or real
documents and sends no requests to a concierge or government office.

1. Create a property and choose **Fill the 120 sq yd example**. Save the profile.
2. Open **Construction**. The supplied setbacks give a rectangular envelope
   of 53.55 m². Open **Preflight report** to inspect the five fixture assertions.
3. Upload [deed.txt](examples/deed.txt) and [tax.txt](examples/tax.txt) in
   **Documents**. A 120 yd² vs. 120 m² plot-area conflict triggers review.
4. Open **Registration** and **Step order** to follow suggested steps and
   locate the official registrar. Delete either conflicting fixture to isolate
   the amendment in the preflight.
5. Inspect affected properties in **RegulationDiff**. Sign in as the configured
   demo admin, then open **Rule review** to prepare and activate the update.
6. Reopen **Preflight report**. The proposed 2.5 m front setback satisfied
   version 1 and violates version 2. The other four outcomes are unchanged.
7. Open **Housing assistance** and choose a goal to find an official starting
   point. Expand **Try the fictional demo check** to compare sample answers.

See [architecture](docs/architecture.md), [limits](docs/limitations.md),
[regulatory research](docs/regulatory-research.md), and [verification](evidence/verification.md).

CivicOS is an independent decision-support project. Verify actual requirements
with the responsible authority and a qualified professional.

See the [five-minute demo](docs/competition-demo.md) and
[adversarial review](docs/adversarial-review.md) for competition preparation
and release blockers.
# civic_os
