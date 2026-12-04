FROM debian:bookworm-slim AS web
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl git unzip xz-utils libglu1-mesa python3 && rm -rf /var/lib/apt/lists/*
RUN git clone --depth 1 --branch 3.50.1 https://github.com/flutter/flutter.git /opt/flutter
ENV PATH="/opt/flutter/bin:${PATH}"
WORKDIR /app/frontend
COPY frontend/ .
RUN flutter pub get --enforce-lockfile && flutter build web --no-web-resources-cdn && python3 tool/stamp_web_integrity.py

FROM python:3.12-slim
COPY --from=ghcr.io/astral-sh/uv:0.11 /uv /usr/local/bin/uv
WORKDIR /app/backend
COPY backend/pyproject.toml backend/uv.lock ./
COPY backend/civicos ./civicos
RUN uv sync --locked --no-dev
COPY --from=web /app/frontend/build/web /app/frontend/build/web
RUN mkdir /data && chown 65532:65532 /data
USER 65532:65532
ENV CIVICOS_DATABASE=sqlite:////data/civicos.sqlite
EXPOSE 8000
CMD ["/app/backend/.venv/bin/uvicorn", "civicos.api:app", "--host", "0.0.0.0", "--port", "8000", "--no-access-log"]
