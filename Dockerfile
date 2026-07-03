FROM python:3.13-slim

ENV UV_SYSTEM_PYTHON=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

COPY --from=ghcr.io/astral-sh/uv:latest /uv /usr/local/bin/uv

WORKDIR /app

COPY pyproject.toml uv.lock* ./
RUN uv sync --frozen --no-install-project 2>/dev/null || uv sync --no-install-project

COPY . .
RUN uv sync --frozen 2>/dev/null || uv sync

RUN uv run pre-commit install 2>/dev/null || true

CMD ["uv", "run", "python", "-m", "pytest", "--cov=app", "--cov-report=term-missing"]
