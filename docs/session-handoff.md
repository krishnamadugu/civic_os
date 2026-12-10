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
At phone widths the hero actions stack at full width, and the workspace
puts the state and district selectors on a separate row below its title.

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


The public homepage has section navigation, a responsive forest-green hero,
and listing search by name or district. Listing cards animate on hover and
keyboard focus and respect reduced motion. Signed-in property tools share a
toolbar with the property selector and shortcuts to all six property pages.


The homepage compares three fictional demo plans on cards that show their
inputs, outcomes, and sample scenarios, with links to the matching walkthroughs. Below-the-fold sections animate once as
they enter the scroll viewport, including an illustrated setback comparison.
Reduced-motion mode shows the same content immediately. Create property
groups the plot options into responsive cards and has a distinct save area.

The homepage opens with an interactive isometric Riverstone Plot preview.
The earlier and updated rule controls move the setback line and show the
result for the same fictional proposal.

The public marketplace uses a custom header and clamped sliver scrolling. The hero switches to two columns above 800 px.
Header and hero actions use custom focus and hover styling and respect
reduced-motion settings. The browser API stays same-origin. Session
cookies are server-managed, and browser storage holds demo drafts and
preferences. The Flutter source has no platform HTML views or HTML sinks.

The public homepage uses a shared 16 px gutter on each side at every
viewport width. Browser reloads revalidate the HTML and Flutter startup files. The header keeps the partner
and sign-in actions. The Riverstone illustration animates only when a
visitor switches rules. Homepage sections display immediately as visitors
scroll, and the walkthrough still includes the detailed rule comparison.
