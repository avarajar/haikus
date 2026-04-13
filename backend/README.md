# Haikus Backend

Django 6 + Django REST Framework API for the Haikus project.

## Prerequisites

- Python 3.13+
- [uv](https://docs.astral.sh/uv/) package manager
- PostgreSQL 15+
- Redis 7+

## Quick Start

```bash
# Copy env file and edit as needed
cp .env.example .env

# Install dependencies
uv sync

# Run migrations
uv run python manage.py migrate

# Create a superuser (optional)
uv run python manage.py createsuperuser

# Seed sample data (optional)
uv run python manage.py seed_items

# Start dev server
uv run python manage.py runserver
```

The API is available at `http://localhost:8000`.

## API Endpoints

| Method | URL                   | Description        |
|--------|-----------------------|--------------------|
| GET    | `/health`             | Health check       |
| GET    | `/api/items/`         | List items (paged) |
| POST   | `/api/items/`         | Create an item     |
| GET    | `/api/items/{id}/`    | Get one item       |
| PUT    | `/api/items/{id}/`    | Update an item     |
| PATCH  | `/api/items/{id}/`    | Partial update     |
| DELETE | `/api/items/{id}/`    | Delete an item     |

## Development

```bash
# Lint
uv run ruff check .

# Format
uv run ruff format .

# Run tests
uv run pytest
```

## Docker

```bash
docker build -t haikus-backend .
docker run -p 8000:8000 --env-file .env haikus-backend
```

## Observability

- **Sentry**: Set `SENTRY_DSN` in `.env` to enable error tracking.
- **Datadog**: The Dockerfile uses `ddtrace-run` to bootstrap APM. Set `DD_AGENT_HOST` and `DD_ENV` environment variables in your deployment.
