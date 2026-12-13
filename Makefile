PORT ?= 8000
ROOT_DIR := $(dir $(abspath $(lastword $(MAKEFILE_LIST))))
BACKEND_DIR := $(ROOT_DIR)backend
LOCAL_FLUTTER := $(ROOT_DIR).toolchains/flutter/bin/flutter
FLUTTER ?= $(if $(wildcard $(LOCAL_FLUTTER)),$(LOCAL_FLUTTER),flutter)
FLUTTER_ENV = $(if $(filter $(LOCAL_FLUTTER),$(FLUTTER)),XDG_CONFIG_HOME="$(ROOT_DIR).toolchains/config" DART_SUPPRESS_ANALYTICS=true,)

.PHONY: setup web web-public serve test benchmark demo-data
setup:
	uv sync --project backend --locked
	cd frontend && $(FLUTTER_ENV) "$(FLUTTER)" pub get --enforce-lockfile

web:
	cd frontend && $(FLUTTER_ENV) "$(FLUTTER)" build web --no-web-resources-cdn
	python3 frontend/tool/stamp_web_integrity.py

web-public:
	cd frontend && $(FLUTTER_ENV) "$(FLUTTER)" build web --no-web-resources-cdn --dart-define=CIVICOS_PUBLIC_PREVIEW=true --dart-define="CIVICOS_PARTNER_APPLICATION_URL=$${CIVICOS_PARTNER_APPLICATION_URL}" --output=build/public-preview
	python3 frontend/tool/stamp_web_integrity.py frontend/build/public-preview

serve:
	cd "$(BACKEND_DIR)" && uv run --frozen python -m uvicorn civicos.api:app --app-dir "$(BACKEND_DIR)" --host 127.0.0.1 --port $(PORT) --no-access-log

test:
	cd backend && uv run --frozen pytest -q && uv run --frozen ruff check && uv run --frozen ruff format --check && uv run --frozen mypy civicos
	cd frontend && $(FLUTTER_ENV) "$(FLUTTER)" analyze && $(FLUTTER_ENV) "$(FLUTTER)" test

benchmark:
	PYTHONPATH=backend uv run --project backend --frozen python benchmarks/run.py

demo-data:
	cd "$(BACKEND_DIR)" && uv run --frozen python -m civicos reset-demo
