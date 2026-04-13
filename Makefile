.PHONY: setup dev build test test-coverage test-e2e test-api test-load test-all lint format up down up-dev logs clean deploy-staging deploy-prod

# ---------------------------------------------------------------------------
# First-time setup
# ---------------------------------------------------------------------------
setup:
	@bash scripts/setup.sh

# ---------------------------------------------------------------------------
# Local development
# ---------------------------------------------------------------------------
dev:
	@bash scripts/dev.sh

# ---------------------------------------------------------------------------
# Build
# ---------------------------------------------------------------------------
build:
	cd frontend && npm run build
	cd backend && python manage.py collectstatic --noinput

# ---------------------------------------------------------------------------
# Tests
# ---------------------------------------------------------------------------
test:
	cd frontend && npm test -- --passWithNoTests
	cd backend && uv run pytest

test-coverage:
	cd frontend && npm test -- --passWithNoTests --coverage
	cd backend && uv run pytest --cov --cov-report=html

test-e2e:
	cd frontend && npx cypress run

test-api:
	npx newman run tests/postman/haikus.postman_collection.json

test-load:
	k6 run tests/load/k6.js

test-all: test test-e2e test-api

# ---------------------------------------------------------------------------
# Lint
# ---------------------------------------------------------------------------
lint:
	cd frontend && npx eslint src/
	cd backend && uv run ruff check .

# ---------------------------------------------------------------------------
# Format
# ---------------------------------------------------------------------------
format:
	cd frontend && npx prettier --write "src/**/*.{ts,tsx,css,json}"
	cd backend && uv run ruff format .

# ---------------------------------------------------------------------------
# Docker Compose
# ---------------------------------------------------------------------------
up:
	docker compose up -d

down:
	docker compose down

up-dev:
	docker compose -f docker-compose.yml -f docker-compose.dev.yml up -d

logs:
	docker compose logs -f

# ---------------------------------------------------------------------------
# Clean
# ---------------------------------------------------------------------------
clean:
	rm -rf frontend/dist frontend/node_modules/.cache
	rm -rf backend/__pycache__ backend/**/__pycache__
	rm -rf coverage htmlcov .pytest_cache
	find . -type d -name __pycache__ -exec rm -rf {} + 2>/dev/null || true

# ---------------------------------------------------------------------------
# Deploy
# ---------------------------------------------------------------------------
deploy-staging:
	@echo "Deploying to staging (AWS App Runner)..."
	@echo "Build images, push to ECR, and update App Runner service."
	docker compose -f docker-compose.yml build
	@echo "Push images to ECR and trigger App Runner deployment for staging."

deploy-prod:
	@echo "Deploying to production (AWS App Runner)..."
	@echo "WARNING: This deploys to production."
	@read -p "Are you sure? [y/N] " confirm && [ "$$confirm" = "y" ] || exit 1
	docker compose -f docker-compose.yml build
	@echo "Push images to ECR and trigger App Runner deployment for production."
