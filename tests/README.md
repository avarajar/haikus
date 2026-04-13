# Testing

## Overview

| Layer | Tool | Command |
|-------|------|---------|
| Frontend unit | Jest 30 + Testing Library | `cd frontend && npm test` |
| Frontend E2E | Cypress 15 | `cd frontend && npx cypress run` |
| Backend unit | pytest 9 + pytest-django | `cd backend && uv run pytest` |
| API integration | Postman / Newman | `npx newman run tests/postman/haikus.postman_collection.json` |
| Load | k6 | `k6 run tests/load/k6.js` |

## Quick start

```bash
# Run all tests from project root
make test

# Run with coverage
make test-coverage
```

## Frontend unit tests

```bash
cd frontend
npm test              # single run
npm run test:watch    # watch mode
npm run test:coverage # with coverage report
```

Configuration: `frontend/jest.config.ts`
Setup file: `frontend/src/setupTests.ts`
MSW mock handlers: `frontend/src/mocks/`

## Frontend E2E tests

```bash
cd frontend
npx cypress open      # interactive
npx cypress run       # headless (CI)
```

Configuration: `frontend/cypress.config.ts`
Specs: `frontend/cypress/e2e/`
Custom commands: `frontend/cypress/support/commands.ts`

## Backend tests

```bash
cd backend
uv run pytest                     # run tests
uv run pytest --cov --cov-report=html  # with coverage
```

Configuration: `backend/pyproject.toml` (`[tool.pytest.ini_options]`)
Fixtures: `backend/conftest.py`

## API tests (Postman / Newman)

See `tests/postman/README.md` for details.

```bash
npx newman run tests/postman/haikus.postman_collection.json
```

## Load tests (k6)

```bash
# Install k6: https://grafana.com/docs/k6/latest/set-up/install-k6/
k6 run tests/load/k6.js

# Custom base URL
k6 run -e BASE_URL=http://staging.example.com tests/load/k6.js
```

Default: 10 virtual users, 40 second total duration, p95 < 500ms threshold.
