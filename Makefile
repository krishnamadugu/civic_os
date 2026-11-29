PORT ?= 8000

.PHONY: setup web serve test benchmark
setup:
	uv sync --project backend --locked
	cd frontend && flutter pub get --enforce-lockfile

web:
	cd frontend && flutter build web --no-web-resources-cdn

serve:
	cd backend && uv run --frozen uvicorn civicos.api:app --host 127.0.0.1 --port $(PORT) --no-access-log

test:
	cd backend && uv run --frozen pytest -q && uv run --frozen ruff check && uv run --frozen ruff format --check && uv run --frozen mypy civicos
	cd frontend && flutter analyze && flutter test

benchmark:
	PYTHONPATH=backend uv run --project backend --frozen python benchmarks/run.py
