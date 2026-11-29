# CivicOS

CivicOS is an independent, property-specific preflight and regulatory change-impact
engine. The first runnable release is a fictional residential scenario in Guntur.
Read [roadmap](docs/roadmap.md) and [session handoff](docs/session-handoff.md) first.

## Architecture and commands

- `backend/civicos` contains the FastAPI modular monolith, CivicLang contracts,
  deterministic engine, SQLite repository, archive and compiler.
- `frontend` contains Flutter Web. A release build is served on the API origin.
- `regulatory-data` holds research leads. `examples` and `benchmarks` contain
  synthetic inputs. Record development and verification in `evidence`.
- Run `make setup web`, then `make serve`. Run `make test` and `make benchmark`.
- Use Ruff format and lint, mypy, Pytest, Dart format, Flutter analysis and tests.

## Engineering and regulatory verification

Use explicit contracts, small modules and deterministic, source-linked assertions.
Missing facts, contradictory inputs and unsupported situations must be visible.
Rules need a version, clause, page, excerpt, effective interval, reviewer and test
references before activation. Keep older versions. Real rules additionally need
verified source bytes and amendment chain, confirmed parcel applicability, and
qualified professional interpretation with boundary and exception tests.
Synthetic approval is confined to the built-in demonstration.

## Privacy and AI

The release is loopback-only and uses fictional inputs. Use allow-listed fields,
body bounds, parameterized storage and no arbitrary rule execution. Do not commit
keys or real property documents. Treat document text and AI output as untrusted.
Keep AI output in candidate state. Never send uploaded records to any AI provider.
Paid calls, credentials, sensitive data processing and publication need authorization.

## Scope and definition of done

Support rectangular individual residential plots for the demonstration. Exclude
official filings, valuation, title certification, structural safety, live parcel
resolution and extra jurisdictions. Preserve user work and keep reports scoped.
Before closing work, verify entry points and failure cases, update documentation
and limitations, and log actual tests and Codex activity. Record model, effort,
cost and commit as unknown where unavailable. Keep roadmap and handoff current.
