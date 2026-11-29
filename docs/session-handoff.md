# Session handoff

The local 0.1.0 synthetic release is ready. Milestones 6 and 7 remain in
progress for independent benchmarking and the competition submission. See the
[roadmap](roadmap.md) for module status.

Implemented the FastAPI and SQLite backend, five construction thresholds, one
housing screen, versioned synthetic archives, controlled amendment review,
property records and geometry, UTF-8 document consistency checks and thirteen
Flutter screens. The sources and competitor findings are documented under
`docs` and `regulatory-data`. Git contains local implementation history.
Read the [verification record](../evidence/verification.md) for the tested paths.

Resume with `make setup`, `make web`, then `make serve`. Run `make test`
and `make benchmark`. Follow the [demonstration](../README.md) with the
120-square-yard profile and both fictional documents. The default database is
`backend/civicos.sqlite`. The preview uses a fixed fixture date.

Guntur Municipal Corporation is the research entry point. The parcel-specific
planning authority, sanctioned land use, operative gazette chain and
qualified review remain unresolved. Real regulatory execution and actual
PMAY-U eligibility remain disabled. The local build accepts fictional UTF-8
records. Trusted fixture PDF extraction is CLI-only. Keep real property
documents outside this release.

The next implementation task is to capture and checksum the permitted gazette
source set and define a small independently checked coverage package with a
qualified local reviewer. Validate Docker in an environment with Docker
installed. Confirm the competition lifecycle stages and publication authority
before creating a public submission.
