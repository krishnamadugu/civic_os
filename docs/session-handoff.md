# Session handoff

The local 0.1.0 synthetic release is ready. Milestones 6 and 7 remain in
progress for independent benchmarking and the competition submission. See the
[roadmap](roadmap.md) for module status.

Implemented the FastAPI and SQLite backend, five construction thresholds, one
housing screen, versioned synthetic archives, controlled amendment review,
property records and geometry, UTF-8 document consistency checks and a Flutter
workspace with a current rule catalog and two walkthroughs. Sources and
competitor findings are documented under `docs` and `regulatory-data`.
Git contains local implementation history.
Read the [verification record](../evidence/verification.md) for the tested paths.

The entry page prioritizes paperwork for a property the user already owns.
Saving through this entry opens a property-specific concierge checklist.
The public and signed-in listing browsers share the same fictional inventory.
On the same browser profile and loopback address, refresh restores the demo
sign-in, workspace page, selected property, and unfinished property forms.
Sign-out revokes the server session. Drafts store typed values, units and
extracted preview fields locally. Successful saves clear the submitted draft.
Saved properties and document summaries live in local SQLite. Browser
storage requires site data to be available and retained.

Documents and Registration share a register for the selected property.
Registration displays saved field values, review status and conflicts
alongside the demo checklist. Property creation previews fill measurements.
To attach records to a property, use Documents after saving the property.
Step order explains which tasks can begin and why a record comparison
follows collection. Government process and Concierge explain the purpose
of each checklist document. The guides link to official references for
terminology, and applicability and charges remain for the relevant office
to confirm.
Use the test
credentials in the form and code `000000`. The local provider review desk
simulates checks and makes approved captains and specialists selectable in
Property Concierge. The loopback API validates session cookies on every
protected request and serves one synthetic workspace.
Captain applications use sample identity and service ID checks. Specialist
applications also use a past-work fixture.
Regular demo users can submit and track applications in Property partners.
The review queue is available through a separate Demo admin sign-in beneath
the public partner section with a password configured in
`CIVICOS_DEMO_ADMIN_PASSWORD`. Partner decisions and rule activation require
admin authorization. The server stores applications and decisions in SQLite.
Older browser-only records must be resubmitted for a server review.
The public partner section shows a fictional document pickup and links to
the application, with a three-step overview of review.

Resume with `make setup`, `make web`, then `make serve`. Run `make test`
and `make benchmark`. Follow the [demonstration](../README.md) with the
120-square-yard profile and both fictional documents. The default database is
`backend/civicos.sqlite`. The preview uses a fixed fixture date.
Backend setup installs CivicOS in editable mode so the project interpreter
can import it from an IDE or the repository root. The default SQLite path
resolves relative to the backend package.

Guntur Municipal Corporation is the research entry point. The parcel-specific
planning authority, sanctioned land use, operative gazette chain and
qualified review remain unresolved. Real regulatory execution and actual
PMAY-U eligibility remain disabled. The local build accepts fictional UTF-8
records. Trusted fixture PDF extraction is CLI-only. Keep real property
documents outside this release.

The browser validates labels, measurements and fictional text uploads
before submission. The API independently enforces plain text, JSON
request bodies, schema types, record identifiers and measurement units.
Existing records remain readable. Correct incompatible units before
saving an old property again. Flutter renders values as text and SQLite
uses bound parameters. The web build uses a same-origin content policy.
FastAPI sends that policy as an HTTP header and sends HSTS for HTTPS
responses. The Make, CI and Docker web build steps stamp SHA-384 integrity
for the local Flutter bootstrap. The release uses Flutter 3.50.1 and does
not load third-party scripts.
On this checkout, Make uses the Flutter 3.50.1 SDK in the ignored
`.toolchains/flutter` directory. Its tool configuration stays in
`.toolchains/config`. Other checkouts can set `FLUTTER` or use PATH.

The refreshed Flutter workspace supports creating a property from up to three
fictional UTF-8 text records. The preview withholds conflicting values and
lets users correct suggested values and units before applying them to the
property form. Unit selectors keep the typed number. Corrected measurements
are saved as user-declared, and unchanged suggestions retain user-confirmed
provenance. The property is stored only when the user saves it.

All workspace pages fill the available width. Closing desktop navigation
expands the current page and retains unsaved form input. Card and measurement
layouts reflow according to the space available inside the page.
The shared theme uses bundled Roboto for headings and body text, with 15 px
standard body text and 14 px button labels. The workspace uses sage and
white surfaces, forest-green navigation, green actions and tinted notices with
matching icons. Green marks completed stages and successful checks. The homepage and dashboard introduce the paperwork flow.
Documents and preflight explain how to act on the details and results.
The public homepage aligns its header and sections to the same content
width. Its public walkthrough uses local icons and presents record comparison,
preflight and concierge examples with short, user-triggered transitions.
The hero and walkthrough respect the browser’s reduced-motion setting.
Registration shows the next action and progress first, then the checklist,
document register and full-width record guide. The guide uses two columns
when there is room and stacks on phones.
At phone widths the workspace puts the state and district selectors on a
separate row below its title.

Workspace pages share a page header, panel hierarchy and status styling.
Government process surfaces the next unfinished stage, checklist progress and
official sources. Preflight separates its overall outcome from rule details.
The tutorial presents one lesson at a time with numbered navigation and
retains the selected lesson while the user opens a workspace tool.
Listing previews place the image beside the price and key facts on desktop
and stack the content on phones. Sign-in and review dialogs use the same
visual treatment.
Listing cards hold their grid width when filters reduce the result count.
The whole listing card opens its preview in both listing browsers.
High-contrast notifications slide in below the top bar on the right and
can be dismissed. Application confirmations distinguish the saved status
from the next step.
Source Explorer and Concierge stack supporting panels in a separate column on
wide screens.

Source Explorer renders fictional archive versions as readable rule text
with effective dates, page labels and a copyable SHA-256 checksum. Housing
assistance explains the four PMAY-U 2.0 routes by user goal and points to
the official portal and guidelines. Goal buttons align in two equal columns
when space allows and stack at full width on narrow screens. The single fictional rule remains
available under the optional demo disclosure.

Rule review explains the front setback in plain language, shows the
earlier and updated minimums side by side, and gives a worked example.
The original clauses remain available in a disclosure. The review panel
shows which version demo reports use and links to the saved-property
impact preview and archive.

Current rules shows readable limits such as “At least 6 m” directly on
the cards. These limits come from the active rule data. Expanding a card
explains the measurement and provides access to the original archive text.

The app bar keeps the state and district selectors visible on every screen.
Andhra Pradesh and Telangana have separate official sources and checklists.
Government process, Current rules, Source explorer and Property Concierge
use that selection. Government process tracks land
purchase and self-construction, flat purchase and completed-house purchase.
Stage and document statuses, preferred pickup date and simulated service
milestones live in browser storage by state, district and journey. District sources
are research entry points. The Guntur fixture remains the only rule execution
scope, and concierge operations and payments are simulated.

The next implementation task is to capture and checksum the permitted gazette
source set and define a small independently checked coverage package with a
qualified local reviewer. The CI container job builds and starts Docker
Compose, probes the SQLite-backed listings API and verifies the served
bootstrap digest and release headers. Confirm its first successful run on
a Docker-enabled runner. Confirm the competition lifecycle stages and
publication authority before creating a public submission.

## Milestone 6 continuation

Local benchmark and hardening checks are software verified. The preflight
summary now gates missing or impossible geometry and ambiguous document
extraction. Validation errors withhold submitted values. The code-only audit
recorded eleven release findings. Preflight now withholds the area rule when
declared area differs from width × depth by more than 0.1 m². This tolerance
accounts for rounding in the fictional fixture. Property writes reject
client-supplied professional verification. Legacy facts with that provenance
are treated as unknown on reads and during evaluation. Survey tolerances and
qualified verification remain open for real properties.

Regulatory follow-up expanded the manifest to 20 source records and created
15 isolated, awaiting-review findings. Three include numeric CivicLang
predicates and zero can execute. G.O.4 official bytes were checksummed.
Later official orders, operative parcel evidence, local fees and PMAY BLC
participation for Guntur still require review.

Run `make test benchmark` and `make web`. Results and release gaps are in the
[verification log](../evidence/verification.md). The
[competition demo](competition-demo.md) includes timing, Q&A and a backup.
Milestone 7 remains open for release logistics and organizer confirmation.

Source explorer loads its archive data directly. If the request fails, the
district links remain available alongside an archive retry.


The presentation workspace is loaded with `make demo-data`. It backs up the
active SQLite file, replaces the records transactionally, and creates a new
browser storage namespace for workspace and journey data. It includes six
public listings, five saved Guntur scenarios, ten synthetic documents,
registration progress, 16 provider records, and a pending rule amendment.


Registration and Property Concierge share a paperwork handoff based on saved
document checks. The brief identifies conflicts and shows the contributing
demo record values alongside suggested follow-up. Owners can select tasks
in Concierge and copy a task-only brief. The selection is stored locally
for that property and journey.


The public homepage opens with a full-width forest-green hero, a warm
primary action and an inset Riverstone comparison. The CivicOS wordmark returns visitors to the top of the homepage from the
homepage and public information pages. The illustrated feature
sections use distinct surfaces and retain their scroll reveals. On narrow screens the headline and actions
sit above Riverstone’s illustrative roadside plot photo. The rule controls
compare the same fictional proposal. On wider cards the photo sits beside the
setback diagram. On narrower cards the diagram sits below the rule controls. The plan and its text result use sage for clearance
and clay for a shortfall. The hero and each major section settle into place once as they enter view.
The setback boundary and result tint transition together on selection.
These transitions respect reduced motion.

Three illustrated features show a record mismatch, a setback shortfall and
a simulated document handoff. Each links to its matching walkthrough. The
visual panels fade and rise over 520 ms after enough of the feature section
is in view. The effect resets when the section scrolls fully below the
viewport. Headings and buttons stay fixed, and reduced motion shows the
visuals immediately. The pickup card shows an uncropped doorstep illustration above a timeline
that connects the brief, pickup and return. The walkthrough supports direct step
selection and sequential advance with short transitions. Both sections appear
before pricing near the bottom of the homepage. Each card lists its features
above the price. The partner banner and footer follow pricing. The footer
links to About, Careers, Contact, Help, Privacy and Demo Guidelines pages.
The footer leads with a help shortcut and groups underlined product,
company and resource links. The information pages have topic-specific
content and reduced-motion-aware section reveals. The Help search sits in
the illustrated page header, and results expand in place. Contact provides a copyable
feedback template to share with the demo organiser. The cards open the matching Record Review, Plot
Preflight or Captain Assist walkthrough. The demo prices are ₹0, ₹499 per
plot check and ₹1,499 per pickup request. All previews are free. Listings retain search by name or district, type
filters and keyboard-accessible previews. Create property groups the plot
options into responsive cards with a distinct save area.

Browser reloads revalidate the HTML and Flutter startup files. The browser
API stays same-origin. Session cookies are server-managed, and browser
storage holds demo drafts and preferences. The Flutter source has no
platform HTML views or HTML sinks.

## Optional Firebase mode

The project `civicos-demo-krishna` contains the CivicOS Web registration
and an empty default Cloud Firestore Standard database in Mumbai
(`asia-south1`). Firestore has closed client rules. No billing upgrade
or SQLite migration was applied.

The default local release uses SQLite and synthetic sign-in. To enable
Firebase mode on the loopback preview, configure the server credentials
and run the preview at `http://localhost:8173/`. The Firebase CLI enabled
the Google provider and the Authentication settings now authorize
`localhost`. The authenticated web app runs on the local backend.

Supply `CIVICOS_FIREBASE_PROJECT`, `CIVICOS_FIREBASE_WEB_API_KEY` and
`CIVICOS_FIREBASE_WEB_APP_ID` from CivicOS Web's Firebase SDK configuration
to the server environment. Use server-side Application Default Credentials
for an authorized service identity with Firestore read/write access and
Firebase Auth user-read access for revocation checks. Keep any credential
file outside the repository. The server passes only the Firebase web
settings and derived auth domain to Flutter.

The Google popup exchanges a verified Firebase ID token for the normal
server session cookie. Firestore properties, document summaries, checklist
progress and partner applications are scoped to that Google account.
The API keeps session records in SQLite. Firebase mode uses the built-in
listing and rule fixtures, and demo admin decisions remain available only
in local mode. Browser drafts use an account-specific storage namespace.
The release still requires fictional inputs.

The provider and authorized domain are verified. The owner authorized a
dedicated service account for local testing. Provisioning still requires
a Google Cloud CLI sign-in by a project administrator. A live Google login
and Firestore round trip remain pending server credentials.

The public homepage uses a compact three-column feature gallery at viewport
widths of 1100 pixels and above. Narrower screens keep stacked examples.
The fixed header shows reading progress, and feature illustrations reveal
as they enter the viewport. Reduced-motion preferences remove the reveal
movement and preserve the reading indicator.

The Company and Resources footer pages use a shared directory and
page-specific layouts. About explains why CivicOS exists, describes the
work behind it, and introduces the fictional Riverstone release.
Careers leads with job availability, Contact pairs help and feedback
actions, Help offers searchable questions, and Privacy and Demo guidelines
summarise their key points in responsive grids.

Company and Resources content cards rise into place as they enter the
viewport. The movement follows the scroll position and is bypassed when
the visitor has enabled reduced motion.

The Firebase browser preview can run beside the demo using the existing
web settings. Use `localhost` on the Firebase port. Its security policy
permits the pinned FlutterFire loader hashes and the Google popup script
paths. Recheck those hashes when updating FlutterFire Web or its JS SDK.


The separate public Firebase Hosting build uses `make web-public`. It
includes the fictional walkthrough and public information pages. It
makes no API requests. Demo sign-in opens a temporary fictional workspace.
The Hosting configuration deploys only `frontend/build/public-preview`.
The Firebase web key is runtime configuration for the local sign-in
client. Admin credentials stay server-side outside the build and Git.

With `CIVICOS_LOCAL_DEMO_PORT=8173` on the Firebase preview server, the
dialog shows Google sign-in first and offers the original demo form at
`127.0.0.1:8173`. Open the Firebase preview via `localhost` to keep the
demo and Firebase session cookies on separate hostnames.

GitHub Actions builds and scans the same public artifact that Hosting
deploys. The deploy job runs on a successful push to main when the
repository variables `FIREBASE_WORKLOAD_IDENTITY_PROVIDER` and
`FIREBASE_HOSTING_SERVICE_ACCOUNT` are set. Configure a Google Workload
Identity pool provider for GitHub's OIDC issuer and restrict its trust
condition to `krishnamadugu/civic_os` and `refs/heads/main`, preferably
using the numeric repository ID. Grant that principal
`roles/iam.workloadIdentityUser` on a dedicated deploy account. Grant
the deploy account Firebase Hosting Admin and API Keys Viewer on the
CivicOS project. Store the full provider resource name and service
account email as the two repository variables. No JSON key is needed.
Restrict the `firebase-hosting` environment to main when available.

The container smoke job retries transient HTTP transport failures into
a file before validating the listings JSON. On failure it prints all
Compose container statuses and the last 200 log lines before cleanup.

The homepage walkthrough presents property records, building preflight,
and simulated pickup in the regular page flow. Each illustrated card
slides into view with the page scroll. Users can click a card or its
Scroll label to reach the next example or the sample properties.
Reduced-motion preferences disable the entrance motion and make the
navigation jump immediately.

The Hosting identity is provisioned in the CivicOS project. Its provider
accepts GitHub push tokens only from the numeric CivicOS repository
and owner IDs for `ci.yml` on `main`. The repository variables contain
the provider resource name and deploy account email. This identity
deploys the static walkthrough and has no Firestore workspace role.

The public site offers Demo sign-in and a sample partner application.
Both run in memory, and the form opens with fictional inputs and sample
evidence. No demo application is sent or persisted. To add real intake,
set the GitHub Actions repository variable `CIVICOS_PARTNER_APPLICATION_URL`
to the owner's public HTTPS form URL or a `mailto:` link to the owner-approved
inbox. Set the equivalent environment variable before `make web-public`
for a local build. The public artifact exposes this destination, so use
only a public form link or public inbox address.

Public Demo sign-in opens the same Flutter workspace shell as the
loopback app. The browser build includes six listings, five sample
properties and their server-generated preflight reports, sample partners,
source archives, registration steps, and regulation-change examples.
The browser can edit fictional records and checklist progress in memory.
Seeded reports are exact snapshots. Recalculating reports after changes,
rule approvals, and live partner verification require the backend.
Regenerate the fixture with `PYTHONPATH=backend uv run --project backend
--frozen python frontend/tool/export_browser_demo.py` after changing the
seed or response contracts. CI checks the generated file for drift.

The web packaging step fingerprints the Material Icons font so browsers
fetch a new font when the set of glyphs changes. Hosting revalidates the
font manifest, and the deployment smoke check compares the live manifest
and its referenced icon font with the release artifact.

The Dashboard opens at full width with desktop navigation collapsed,
including when returning from another workspace page. The app bar
menu opens the sidebar.

A draft Three.js Riverstone scene is available at `frontend/web/review.html`. Run
`python3 -m http.server 8765 --directory frontend/web` and open
`http://127.0.0.1:8765/review.html` to review it. The plot, house, and site
vegetation live in separate modules in `frontend/web/three`. The scene is
awaiting owner visual feedback and is not wired into the Flutter hero. Its
simplified materials and vegetation still need a photorealism pass. See the
verification record for the Metal render check and asset provenance.

A new motion-led CivicOS story page is available at `frontend/web/motion/` and
linked from the Flutter public hero. It is a 14-layer pinned stage using one
scroll timeline and fictional Guntur objects. `motion.md`, `plan.md`, and
`evidence/motion-verification.md` record the reference inventory, placement,
visual checks, and remaining timing deviations. Build with `make web` or
`make web-public`; the stage is available under `/motion/` on the same origin.
The reference recording and desktop/phone screenshot sheets are local in the
ignored `.reanimate/polpharma/` directory. It has not been published. The
approximate paths and timing in the verification record need owner review
before treating the motion as final.

The Hosting deploy verifier now compares the sign-in entry and the motion
page, code, images and root icons with the release artifact. The paths were
checked locally; the new live assertions await the next GitHub deployment run.

## Motion story to workspace handoff

The public entry is `/motion/`. Workspace and sample-property actions open a
sign-in dialog on that page. The static Hosting demo shows fictional sample
credentials (`demo@civicos.test`, `riverstone`, `000000`) and then loads the
Flutter dashboard at `/workspace/`. The public demo remains browser-only and
uses no real account. On the loopback API, the dialog sends the existing local
demo credentials to `/api/session/sign-in`, then opens the same workspace path.
Sign-out returns to `/motion/`. The site root redirects to `/motion/` in
Firebase Hosting and the local FastAPI server.

`stamp_web_integrity.py` copies the verified Flutter entry into
`workspace/index.html`. The Firebase deploy check compares the served motion
HTML, scripts, styles, generated images, app icons, workspace entry, Flutter
bundle, font manifest and Material Icons font to the tested artifact. The
responsive dialog and dashboard were checked in headless Chrome at desktop and
phone widths, including sign-out back to the story.
