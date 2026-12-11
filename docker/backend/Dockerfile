# syntax=docker/dockerfile:1
FROM ghcr.io/astral-sh/uv:0.12.21 AS uv
FROM python:3.14-slim AS build

ENV UV_LINK_MODE=copy UV_PYTHON_DOWNLOADS=never
WORKDIR /app

COPY --from=uv /uv /usr/local/bin/uv
COPY pyproject.toml uv.lock README.md ./
RUN --mount=type=cache,target=/root/.cache/uv \
    uv sync --locked --no-dev --no-install-project

COPY src/agrocarajasconnect/__init__.py src/agrocarajasconnect/__init__.py
COPY src/agrocarajasconnect/backend/ src/agrocarajasconnect/backend/
RUN --mount=type=cache,target=/root/.cache/uv \
    uv sync --locked --no-dev --no-editable

FROM python:3.14-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends libpq5 \
    && apt-get clean \
    && find /var/lib/apt/lists -mindepth 1 -delete

WORKDIR /app
ENV PATH="/app/.venv/bin:$PATH" \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1

COPY --from=build /app/.venv /app/.venv
COPY alembic.ini ./
COPY src/agrocarajasconnect/backend/migrations/ src/agrocarajasconnect/backend/migrations/
COPY scripts/piloto_mvp.py scripts/piloto_mvp.py

USER 10001:10001
EXPOSE 8000
CMD ["uvicorn", "agrocarajasconnect.backend.api:app", "--host", "0.0.0.0", "--port", "8000"]
