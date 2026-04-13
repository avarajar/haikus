# Haikus

A haikus project.

## Tech Stack

| Layer          | Technology                | Version    |
|----------------|---------------------------|------------|
| **Frontend**   | React                     | 19.2.5     |
|                | TypeScript                | 6.0.2      |
|                | Tailwind CSS              | 4.2.2      |
|                | Vite                      | 8.0.8      |
|                | Redux Toolkit             | 2.11.2     |
| **Backend**    | Django                    | 6.0.4      |
|                | Django REST Framework     | 3.17.1     |
|                | Python                    | 3.12+      |
| **Database**   | PostgreSQL                | 16+        |
|                | Redis                     | 7+         |
| **Testing**    | Jest                      | 30.3.0     |
|                | Cypress                   | 15.13.1    |
|                | pytest                    | 9.0.3      |
| **Monitoring** | Datadog (ddtrace)         | 4.7.0      |
|                | Sentry                    | 2.58.0     |
| **Infra**      | Docker + Docker Compose   | latest     |
|                | AWS App Runner            | -          |

## Prerequisites

- **Node.js** >= 20.x and **npm** >= 10.x
- **Python** >= 3.12 and **uv** (Python package manager)
- **Docker** >= 24.x and **Docker Compose** >= 2.x
- **PostgreSQL** 16+ (via Docker or local)
- **Redis** 7+ (via Docker or local)
- **Make** (GNU Make)

## Quick Start

```bash
git clone <repo-url> haikus && cd haikus
make setup
make dev
```

## Full Setup Instructions

### 1. Clone and install dependencies

```bash
git clone <repo-url> haikus
cd haikus
make setup
```

This runs `scripts/setup.sh` which:
- Checks all prerequisites are installed with correct versions
- Installs frontend dependencies (`npm install` in `frontend/`)
- Installs backend dependencies (`uv sync` in `backend/`)
- Copies `.env.example` to `.env` if `.env` does not exist
- Runs database migrations
- Seeds sample data
- Installs pre-commit hooks

### 2. Configure environment

Edit `.env` with your actual values for database credentials, Sentry DSN, and Datadog keys.

### 3. Start development servers

```bash
make dev
```

This starts PostgreSQL and Redis via Docker, the Django backend at `http://localhost:8000`, and the React frontend at `http://localhost:5173`.

## API Documentation

Base URL: `http://localhost:8000/api`

### Health Check

| Method | Path             | Description          |
|--------|------------------|----------------------|
| GET    | `/api/health/`   | Health check endpoint |

**Response:**
```json
{ "status": "healthy", "database": "ok", "cache": "ok" }
```

### Items CRUD

| Method | Path               | Description              |
|--------|--------------------|--------------------------|
| GET    | `/api/items/`      | List all items           |
| POST   | `/api/items/`      | Create a new item        |
| GET    | `/api/items/{id}/` | Retrieve a single item   |
| PUT    | `/api/items/{id}/` | Update an item           |
| PATCH  | `/api/items/{id}/` | Partially update an item |
| DELETE | `/api/items/{id}/` | Delete an item           |

**Create / Update Request Body:**
```json
{
  "title": "string (required)",
  "description": "string (optional)",
  "completed": false
}
```

**Response (single item):**
```json
{
  "id": 1,
  "title": "My Item",
  "description": "A description",
  "completed": false,
  "created_at": "2026-04-13T00:00:00Z",
  "updated_at": "2026-04-13T00:00:00Z"
}
```

## Environment Variables

| Variable              | Description                          | Required | Default                |
|-----------------------|--------------------------------------|----------|------------------------|
| `DEBUG`               | Django debug mode                    | No       | `False`                |
| `SECRET_KEY`          | Django secret key                    | Yes      | -                      |
| `ALLOWED_HOSTS`       | Comma-separated allowed hosts        | No       | `localhost,127.0.0.1`  |
| `DATABASE_URL`        | PostgreSQL connection URL            | Yes      | -                      |
| `POSTGRES_DB`         | PostgreSQL database name             | Yes      | `haikus`               |
| `POSTGRES_USER`       | PostgreSQL username                  | Yes      | `haikus`               |
| `POSTGRES_PASSWORD`   | PostgreSQL password                  | Yes      | -                      |
| `POSTGRES_HOST`       | PostgreSQL host                      | No       | `localhost`            |
| `POSTGRES_PORT`       | PostgreSQL port                      | No       | `5432`                 |
| `REDIS_URL`           | Redis connection URL                 | Yes      | -                      |
| `SENTRY_DSN`          | Sentry DSN for error tracking        | No       | -                      |
| `SENTRY_ENVIRONMENT`  | Sentry environment name              | No       | `development`          |
| `DD_SERVICE`          | Datadog service name                 | No       | `haikus`               |
| `DD_ENV`              | Datadog environment                  | No       | `development`          |
| `DD_AGENT_HOST`       | Datadog agent host                   | No       | `localhost`            |
| `DD_TRACE_ENABLED`    | Enable Datadog tracing               | No       | `false`                |
| `CORS_ALLOWED_ORIGINS`| Comma-separated CORS origins         | No       | `http://localhost:5173`|
| `VITE_API_URL`        | Backend API URL for frontend         | No       | `http://localhost:8000`|

## Project Structure

```
haikus/
├── frontend/                # React + TypeScript + Tailwind frontend
│   ├── public/
│   ├── src/
│   │   ├── components/      # Reusable UI components
│   │   ├── features/        # Feature-specific modules (Redux slices, views)
│   │   ├── store/           # Redux store configuration
│   │   ├── services/        # API client (Axios)
│   │   ├── App.tsx
│   │   └── main.tsx
│   ├── package.json
│   ├── tsconfig.json
│   ├── vite.config.ts
│   └── tailwind.config.ts
├── backend/                 # Django REST Framework backend
│   ├── config/              # Django project settings
│   │   ├── settings.py
│   │   ├── urls.py
│   │   └── wsgi.py
│   ├── items/               # Items app (CRUD)
│   │   ├── models.py
│   │   ├── serializers.py
│   │   ├── views.py
│   │   ├── urls.py
│   │   └── tests.py
│   ├── manage.py
│   └── pyproject.toml
├── scripts/
│   ├── setup.sh             # First-time setup script
│   └── dev.sh               # Local development startup
├── docker-compose.yml
├── Dockerfile.frontend
├── Dockerfile.backend
├── Makefile
├── .env.example
├── .editorconfig
├── .pre-commit-config.yaml
├── .github/
│   └── dependabot.yml
├── CONTRIBUTING.md
├── LICENSE
└── README.md
```

## Available Commands

| Command                | Description                              |
|------------------------|------------------------------------------|
| `make setup`           | First-time project setup                 |
| `make dev`             | Start all services for local development |
| `make build`           | Build all services                       |
| `make test`            | Run all tests (frontend + backend)       |
| `make test-coverage`   | Run tests with coverage reports          |
| `make lint`            | Lint all code (ESLint + Ruff)            |
| `make format`          | Format all code (Prettier + Ruff)        |
| `make up`              | Docker Compose up (all services)         |
| `make down`            | Docker Compose down                      |
| `make up-dev`          | Docker Compose up with dev overrides     |
| `make logs`            | Tail Docker Compose logs                 |
| `make clean`           | Remove build artifacts                   |
| `make deploy-staging`  | Deploy to staging (AWS App Runner)       |
| `make deploy-prod`     | Deploy to production (AWS App Runner)    |

## Deployment

### AWS App Runner

1. Build and push Docker images to Amazon ECR:
   ```bash
   make build
   docker tag haikus-backend:latest <ecr-repo-url>/haikus-backend:latest
   docker tag haikus-frontend:latest <ecr-repo-url>/haikus-frontend:latest
   docker push <ecr-repo-url>/haikus-backend:latest
   docker push <ecr-repo-url>/haikus-frontend:latest
   ```

2. Create App Runner services pointing to each ECR image.

3. Configure environment variables in App Runner service settings (see the Environment Variables table above).

4. Set up an RDS PostgreSQL instance and ElastiCache Redis cluster for production database and caching.

5. Or use the Makefile shortcut:
   ```bash
   make deploy-staging   # Deploy to staging
   make deploy-prod      # Deploy to production
   ```

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for detailed contribution guidelines.

## License

This project is licensed under the MIT License. See [LICENSE](LICENSE) for details.
