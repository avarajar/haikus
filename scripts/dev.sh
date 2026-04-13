#!/usr/bin/env bash
set -euo pipefail

# =============================================================================
# Haikus — Local Development
# =============================================================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

info()  { echo -e "${GREEN}[INFO]${NC}  $*"; }
warn()  { echo -e "${YELLOW}[WARN]${NC}  $*"; }
error() { echo -e "${RED}[ERROR]${NC} $*"; exit 1; }

cleanup() {
  info "Shutting down services..."
  kill "$BACKEND_PID" 2>/dev/null || true
  kill "$FRONTEND_PID" 2>/dev/null || true
  docker compose stop db redis 2>/dev/null || true
  info "All services stopped."
}
trap cleanup EXIT INT TERM

# ---------------------------------------------------------------------------
# Check Docker
# ---------------------------------------------------------------------------
if ! docker info &>/dev/null; then
  error "Docker is not running. Please start Docker and try again."
fi

# ---------------------------------------------------------------------------
# Start database and cache containers
# ---------------------------------------------------------------------------
info "Starting PostgreSQL and Redis..."
cd "$PROJECT_ROOT"
docker compose up -d db redis

info "Waiting for PostgreSQL to be healthy..."
RETRIES=30
until docker compose exec db pg_isready -U haikus &>/dev/null || [ $RETRIES -eq 0 ]; do
  RETRIES=$((RETRIES - 1))
  sleep 1
done

if [ $RETRIES -eq 0 ]; then
  error "PostgreSQL did not become ready in time."
fi
info "PostgreSQL is ready."

# ---------------------------------------------------------------------------
# Run migrations
# ---------------------------------------------------------------------------
if [ -f "$PROJECT_ROOT/backend/manage.py" ]; then
  info "Running migrations..."
  cd "$PROJECT_ROOT/backend"
  uv run python manage.py migrate --no-input
fi

# ---------------------------------------------------------------------------
# Start backend
# ---------------------------------------------------------------------------
info "Starting Django backend..."
cd "$PROJECT_ROOT/backend"
uv run python manage.py runserver 0.0.0.0:8000 &
BACKEND_PID=$!

# ---------------------------------------------------------------------------
# Start frontend
# ---------------------------------------------------------------------------
info "Starting Vite frontend..."
cd "$PROJECT_ROOT/frontend"
npm run dev &
FRONTEND_PID=$!

# ---------------------------------------------------------------------------
# Print URLs
# ---------------------------------------------------------------------------
echo ""
info "========================================"
info "  Haikus is running!"
info "========================================"
echo ""
info "  Frontend: http://localhost:5173"
info "  Backend:  http://localhost:8000"
info "  API:      http://localhost:8000/api/"
echo ""
info "  Press Ctrl+C to stop all services."
echo ""

# Wait for either process to exit
wait -n "$BACKEND_PID" "$FRONTEND_PID" 2>/dev/null || true
