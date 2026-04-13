#!/usr/bin/env bash
set -euo pipefail

# Start the full development stack with hot reload.
# docker-compose.override.yml is applied automatically.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

cd "$PROJECT_ROOT"

# Create .env from example if it doesn't exist
if [ ! -f .env ]; then
  if [ -f backend/.env.example ]; then
    cp backend/.env.example .env
    echo "Created .env from backend/.env.example — review and update values."
  else
    echo "Warning: no .env file found. Create one before running in production."
  fi
fi

echo "Starting haikus development stack..."
docker compose up --build "$@"
