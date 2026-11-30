# CivicOS Property Preflight Engine

Making real estate regulations executable.

CivicOS is a local demonstration of source-linked property preflight. It uses
invented construction and housing rules in a fictional Guntur jurisdiction.
Use synthetic data only. All outcomes apply to the demonstration fixtures.

## Run locally

Requires Python 3.12 or 3.13, uv, and Flutter 3.44.4. Download dependencies once,
then run the local release without AI credentials or internet access.

```sh
make setup
make web
make serve
```

Open [CivicOS](http://127.0.0.1:8000/) or the [API explorer](http://127.0.0.1:8000/docs).
If port 8000 is occupied, run `make serve PORT=18737` and open that port.
For a direct Uvicorn launch from the repository root, sync the backend environment
to install CivicOS, then use that environment’s Python interpreter.

```sh
uv sync --project backend --locked
backend/.venv/bin/python -m uvicorn civicos.api:app --host 127.0.0.1 --no-access-log
```

Run `make test` and `make benchmark` to reproduce checks. The SQLite file is
created in `backend` by default. Docker Compose is also configured for loopback.

## Browse listings and sign in

The public homepage starts with **Add an existing property**. Sign in and
upload fictional records or enter details, then choose a captain and track
paperwork for that saved property. Sample plots, flats, houses and asking
prices remain available on the homepage and under **Browse properties**
after sign-in. Choose **Sign in**, use `demo@civicos.test` and `CivicOS-demo-2026`,
then enter `000000`. The sign-in form can fill the test credentials. Signing
in from a listing opens its matching property journey.

For an already saved property, use **My properties** and choose its
**Track paperwork** action. **Manage property documents** opens that
property’s document screen. The initial upload previews and extracts fields,
and the document screen can attach synthetic text records to the property.

Choose **Become a partner** to apply as a fictional captain, property
intermediary, engineer, bank representative or loan facilitator. Review the
role-specific mock checks in **Property partners**. An approved captain
appears in the **Property Concierge** picker for their service state, and
approved specialists can be added to a pickup request.

Applications require sample identity evidence, a role-specific sample
credential, and a sample portfolio or previous-work reference. Use the
provided sample options. The review desk displays them and includes a
previous-work check for new applications.

The fixed test code and sign-in are a browser demonstration. The loopback
API has no account authentication. The review flow collects fictional display
names only and performs no real identity or credential checks.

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
4. Open **Registration** and **Dependencies** to follow suggested steps and
   locate the official registrar. Delete either conflicting fixture to isolate
   the amendment in the preflight.
5. In **RegulationDiff**, import the synthetic amendment and inspect the affected
   properties. Open **Rule review** and record a synthetic approval.
6. Reopen **Preflight report**. The proposed 2.5 m front setback satisfied
   version 1 and violates version 2. The other four outcomes are unchanged.
7. Open **Housing assistance** and compare a declared answer with **Unknown**.

See [architecture](docs/architecture.md), [limits](docs/limitations.md),
[regulatory research](docs/regulatory-research.md), and [verification](evidence/verification.md).

CivicOS is an independent decision-support project. Verify actual requirements
with the responsible authority and a qualified professional.

See the [five-minute demo](docs/competition-demo.md) and
[adversarial review](docs/adversarial-review.md) for competition preparation
and release blockers.
# civic_os
