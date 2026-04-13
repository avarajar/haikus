#!/usr/bin/env bash
set -euo pipefail

# =============================================================================
# Haikus — First-time Setup
# =============================================================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

info()  { echo -e "${GREEN}[INFO]${NC}  $*"; }
warn()  { echo -e "${YELLOW}[WARN]${NC}  $*"; }
error() { echo -e "${RED}[ERROR]${NC} $*"; exit 1; }

# ---------------------------------------------------------------------------
# Check prerequisites
# ---------------------------------------------------------------------------
check_command() {
  local cmd="$1"
  local label="${2:-$1}"
  if ! command -v "$cmd" &>/dev/null; then
    error "$label is not installed. Please install it and try again."
  fi
  info "$label found: $(command -v "$cmd")"
}

info "Checking prerequisites..."

check_command node "Node.js"
check_command npm  "npm"
check_command python3 "Python 3"
check_command docker "Docker"
check_command make "Make"

# Check uv
if command -v uv &>/dev/null; then
  info "uv found: $(command -v uv)"
else
  warn "uv not found. Installing uv..."
  if [[ "$OSTYPE" == "darwin"* ]]; then
    curl -LsSf https://astral.sh/uv/install.sh | sh
  elif [[ "$OSTYPE" == "linux"* ]]; then
    curl -LsSf https://astral.sh/uv/install.sh | sh
  else
    error "Unsupported OS for automatic uv install. Install uv manually: https://docs.astral.sh/uv/"
  fi
  info "uv installed."
fi

# Version checks
NODE_VERSION=$(node --version | sed 's/v//')
NODE_MAJOR=$(echo "$NODE_VERSION" | cut -d. -f1)
if [ "$NODE_MAJOR" -lt 20 ]; then
  error "Node.js >= 20 required, found v${NODE_VERSION}"
fi
info "Node.js v${NODE_VERSION} OK"

PYTHON_VERSION=$(python3 --version | awk '{print $2}')
PYTHON_MINOR=$(echo "$PYTHON_VERSION" | cut -d. -f2)
if [ "$PYTHON_MINOR" -lt 12 ]; then
  error "Python >= 3.12 required, found ${PYTHON_VERSION}"
fi
info "Python ${PYTHON_VERSION} OK"

# ---------------------------------------------------------------------------
# Environment file
# ---------------------------------------------------------------------------
if [ ! -f "$PROJECT_ROOT/.env" ]; then
  info "Copying .env.example to .env..."
  cp "$PROJECT_ROOT/.env.example" "$PROJECT_ROOT/.env"
  warn "Edit .env with your actual configuration values."
else
  info ".env already exists, skipping copy."
fi

# ---------------------------------------------------------------------------
# Frontend dependencies
# ---------------------------------------------------------------------------
if [ -d "$PROJECT_ROOT/frontend" ]; then
  info "Installing frontend dependencies..."
  cd "$PROJECT_ROOT/frontend"
  npm install
else
  warn "frontend/ directory not found, skipping frontend install."
fi

# ---------------------------------------------------------------------------
# Backend dependencies
# ---------------------------------------------------------------------------
if [ -d "$PROJECT_ROOT/backend" ]; then
  info "Installing backend dependencies..."
  cd "$PROJECT_ROOT/backend"
  uv sync
else
  warn "backend/ directory not found, skipping backend install."
fi

# ---------------------------------------------------------------------------
# Database migrations
# ---------------------------------------------------------------------------
if [ -f "$PROJECT_ROOT/backend/manage.py" ]; then
  info "Running database migrations..."
  cd "$PROJECT_ROOT/backend"

  # Start database container if docker compose file exists
  if [ -f "$PROJECT_ROOT/docker-compose.yml" ]; then
    info "Starting database container..."
    cd "$PROJECT_ROOT"
    docker compose up -d db redis 2>/dev/null || warn "Could not start database containers. Make sure Docker is running."
    info "Waiting for database to be ready..."
    sleep 3
  fi

  cd "$PROJECT_ROOT/backend"
  uv run python manage.py migrate || warn "Migration failed. Database may not be running yet."
else
  warn "backend/manage.py not found, skipping migrations."
fi

# ---------------------------------------------------------------------------
# Pre-commit hooks
# ---------------------------------------------------------------------------
if command -v pre-commit &>/dev/null; then
  info "Installing pre-commit hooks..."
  cd "$PROJECT_ROOT"
  pre-commit install
elif command -v uv &>/dev/null; then
  info "Installing pre-commit via uv and setting up hooks..."
  uv tool install pre-commit 2>/dev/null || true
  cd "$PROJECT_ROOT"
  pre-commit install 2>/dev/null || warn "Could not install pre-commit hooks."
else
  warn "pre-commit not found. Install it with: uv tool install pre-commit"
fi

# ---------------------------------------------------------------------------
# Husky (frontend git hooks)
# ---------------------------------------------------------------------------
if [ -d "$PROJECT_ROOT/frontend" ] && [ -f "$PROJECT_ROOT/frontend/package.json" ]; then
  info "Setting up Husky git hooks..."
  cd "$PROJECT_ROOT"
  npx husky init 2>/dev/null || true
fi

# ---------------------------------------------------------------------------
# Done
# ---------------------------------------------------------------------------
echo ""
info "========================================"
info "  Setup complete!"
info "========================================"
echo ""
info "Next steps:"
info "  1. Edit .env with your configuration"
info "  2. Run 'make dev' to start developing"
echo ""
info "  Frontend: http://localhost:5173"
info "  Backend:  http://localhost:8000"
info "  API:      http://localhost:8000/api/"
echo ""
