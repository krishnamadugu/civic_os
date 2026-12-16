# CivicOS motion review — 2026-12-15

Reference: https://www.polpharmabiologics.com/. Playwright Chromium recording at 1440×900: `frontend/tool/record_reference.cjs`, 29 logged stops, 174.48 s video to the bottom. Video, frames, logs and filmstrips are in `.reanimate/polpharma/ref/` and are local ignored evidence. The mp4 was converted using ffmpeg. Reanimate's optional browser download timed out; its setup check completed with installed Google Chrome and the skill's Bun, Playwright and static ffmpeg dependencies.

The plan is in `plan.md`; the 25 numbered reference observations and their driver and role are in `motion.md`. The implementation is `frontend/web/motion/`, linked from the Flutter homepage. The current 14 pinned layers share one scroll timeline. Section anchors were set against observed reference scroll positions. Images were generated for the plot, record pair, site plan, and folder. The page labels the scenario fictional.

Desktop and phone screenshot sweeps cover each layer and handoff at 1440×900 and 390×900 in `.reanimate/polpharma/check/`. The earlier 26-checkpoint sweeps were inspected in full. After splitting the ending into distinct invitation, property and footer layers, all 30 checkpoints at each width were captured; the final eight at each width were inspected. Selected reference and clone frames were reviewed side by side in `.reanimate/polpharma/check/side-by-side/`. The cover transition was revised after the first sweep because outgoing text showed through the incoming surface. The insight beat was split from the people layer after the second sweep. The final invitation, full-bleed plot and footer were separated into their own layers after the stop-by-stop comparison exposed a compressed ending. No visible collision remained in the inspected stable sections. The mobile insight columns were changed to a vertical stack and rechecked at both the stable section and its exit transition.

| Motion numbers | Implementation check | Remaining difference |
|---|---|---|
| 1–2 | Present: loading mark and hero entrance | Entrance time has not been measured to ±80 ms. |
| 3–5 | Present: giant record sheets with autonomous drift and pointer response | Paper geometry replaces the reference's glass optics; parallax magnitude is approximate. |
| 6–9 | Present: plan-corner handoff, record convergence, fragments, full-screen record pair | Handoff path and angular speed are approximate. |
| 10–13 | Present: cream cover, heading shift, blur resolution, checklist row | The blur and copy sequence differ in exact scroll positions. |
| 14–17 | Present: trust introduction, rotating plan states, dark cover, lifecycle rows | Rotation/easing and row timing are approximate. |
| 18–21 | Present: sample properties, roles, separate insight layer | Roles use labelled fictional functions rather than portraits. |
| 22–24 | Present: invitation, folder, full-bleed plot with demo action | The closing plot is a generated still. |
| 25 | Removed at owner direction | The photo now provides the final action and scope note. |

Checks: `make web` passed; `make web-public` passed; Flutter analyze passed; Flutter widget tests passed (19, 2 skipped); backend Pytest passed (50). `make test` was blocked by the sandbox's uv cache path. Direct Ruff reported two pre-existing import-order findings in backend tests, so the full lint gate did not pass. The clone was recorded with the same 29-stop script. Its scroll stop positions differed from the reference by a median 2 px and a maximum 82 px. Animation timing and easing were not numerically verified at ±80 ms. No external publication was made.

Codex activity: model, effort and cost unknown; commit unknown. Reanimate skill source: NiazMorshed2007/reanimate. Four generated assets came from the built-in image generation tool. A temporary local Bun package and Chrome were used for the skill tooling.

Follow-up, 2026-12-15: The motion page's workspace and sample-property actions
now target the sign-in entry. The local-host restriction on that entry was
removed so the same route works in previews. The post-login dashboard and
shared inner-page headers/cards were restyled using the story palette.

The handoff was checked in headless Chrome at 1440×900 and 390×900. The
`?demo=sign-in` URL displayed the demo sign-in dialog at both widths, and the
desktop continue action opened the dashboard. Flutter analysis passed; the
widget suite passed 19 tests with 2 skipped after correcting a dashboard hero
overflow. The final bundled Asul font replaced an unavailable system serif in
the Flutter web build.

Follow-up, 2026-12-15: The full-screen Riverstone photo now carries a short
closing thought and a demo action over a dark gradient. This fills the previously
empty hold without adding a section or autonomous effect. The new scroll reveal
was captured and visually inspected at 1440×900 and 390×900 in
`.reanimate/photo-story-1440.png` and `.reanimate/photo-story-390.png`.

Follow-up, 2026-12-15: At the owner’s request, the redundant final footer scene
and its two decorative circles were removed. The Riverstone photograph is now
the final hold. Its caption carries the compact fictional-scope note, and its
action opens the sign-in flow. This deliberately omits reference motion #25.
The scroll length now ends after the photo scene and the checkpoint script
covers 14 layers at desktop and phone widths.

The final page end was inspected in Chrome at 1440×900 and 390×900. Both
reached scroll position 25063 with 14 layers, no footer layer, visible closing
action and compact scope note. Screenshots are `.reanimate/photo-final-1440.png`
and `.reanimate/photo-final-390.png`.

Follow-up, 2026-12-16: The motion page now owns the demo sign-in dialog. The
static sample credentials open `/workspace/` directly; local API credentials
post to the existing session endpoint. The production root redirects to
`/motion/`, and sign-out returns there. Browser checks at 1440×900 and
390×900 followed popup → dashboard → sign-out without showing the old public
homepage. The local FastAPI test client returned 302 for `/`, 200 for
`/motion/`, and 200 for `/workspace/`. GitHub's deploy verifier now compares
motion assets, icons and workspace routing with the tested build. Live deploy
verification is recorded separately after its GitHub run completes.
