# Security

This release supports a single local synthetic workspace. Bind to loopback and
keep uploaded personal, legal and financial records outside the application.
Report issues privately to the repository owner. Share reproducible synthetic
examples and omit credentials and property documents.

FastAPI sends the release Content Security Policy as a response header.
Browser scripts, API requests and web assets stay on the CivicOS origin.
The policy permits WebAssembly evaluation for Flutter, inline styles for
Flutter rendering, and blob workers. It blocks embedded frames and inline
scripts. HTTPS responses set HSTS with a one-year lifetime. The local
HTTP demo continues to run on loopback.

Use `make web` to build the app and generate the SHA-384 integrity value
for its local Flutter bootstrap script. Docker and CI run the same stamp
step. The build rejects unexpected HTML scripts. Package integrity hashes
are recorded in the Dart and Python lockfiles.

Read the [threat model](docs/threat-model.md) for controls and release gates.
