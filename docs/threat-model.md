# Threat model

| Surface | Control | Residual exposure |
| --- | --- | --- |
| Local API | Loopback bind, trusted Host, same-origin write checks and server session roles | The demo uses a shared workspace. Hosted data requires isolated accounts and production identity. |
| Browser scripts and framing | Same-origin CSP, no inline scripts or nested frames, SHA-384 for the local bootstrap, and HTTPS HSTS | Build files and the release HTML remain under the local operator's control. |
| Uploads | 350,000-byte request bound, 256,000-byte UTF-8 fixture limit, allow-listed extracted fields, SHA-256 duplicate detection and deletion | Users can mislabel real data. SQLite has no secure erasure or per-user access controls. |
| PDF | No web PDF ingestion. Local CLI supports only operator-selected, trusted fixtures with byte and page limits. | Untrusted PDFs require isolated resource-limited processing. |
| AI and SSRF | No model route, no external lookup from input, no redirects, fixed optional provider URL, structured output | The external adapter needs isolated operator validation before real use. |
| Rule and source integrity | Typed predicates, no dynamic code, candidate-only compiler, first-write approval and source hash | Local files and database are writable by the operator. Signed packages and audit retention remain future work. |
| Sensitive logs | No raw file persistence, no input echo in ordinary logs, disabled access logging in release commands | Errors returned locally may include validation details. Whole database retention is under the local operator's control. |
