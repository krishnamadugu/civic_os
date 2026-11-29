# CivicLang

Run `cd backend && uv run python -m civicos schema` to export JSON Schema.
A contract contains a versioned ID, jurisdiction, domain, source ID and
version, page, clause, excerpt, effective period, approval data and test
references. Validity is inclusive at the start and exclusive at the end.

Assertions use eq, ne, lt, le, gt, ge and present. Applicability entries are
conjoined and any known true exception excludes a rule. Required inputs
and dependencies must be resolved before an assertion is evaluated. Unsupported
units, missing values and unconfirmed extracted values produce unknown when
needed. Units normalize with Decimal. Overlapping active versions of an ID
and circular dependencies produce conflict. Critical unknown and review states
prevent a satisfied preflight summary. Every contract in this release requires
the synthetic marker.
