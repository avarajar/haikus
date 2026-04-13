#!/usr/bin/env bash
#
# security-scan.sh — Run dependency audits for backend (Python) and frontend (Node).
# Usage: ./scripts/security-scan.sh
#

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

EXIT_CODE=0

echo "========================================"
echo " Security Scan — haikus"
echo "========================================"
echo ""

# --- Python (backend) ---
echo -e "${YELLOW}[1/2] Scanning Python dependencies (backend/)${NC}"
echo "----------------------------------------"

if [ -d "$PROJECT_ROOT/backend" ]; then
    if command -v pip-audit &> /dev/null; then
        if [ -f "$PROJECT_ROOT/backend/requirements.txt" ]; then
            pip-audit -r "$PROJECT_ROOT/backend/requirements.txt" && \
                echo -e "${GREEN}pip-audit: no vulnerabilities found${NC}" || \
                { echo -e "${RED}pip-audit: vulnerabilities detected${NC}"; EXIT_CODE=1; }
        elif [ -f "$PROJECT_ROOT/backend/pyproject.toml" ]; then
            (cd "$PROJECT_ROOT/backend" && pip-audit) && \
                echo -e "${GREEN}pip-audit: no vulnerabilities found${NC}" || \
                { echo -e "${RED}pip-audit: vulnerabilities detected${NC}"; EXIT_CODE=1; }
        else
            echo -e "${YELLOW}No requirements.txt or pyproject.toml found in backend/. Skipping.${NC}"
        fi
    else
        echo -e "${YELLOW}pip-audit not installed. Install with: pip install pip-audit${NC}"
        EXIT_CODE=1
    fi
else
    echo -e "${YELLOW}backend/ directory not found. Skipping.${NC}"
fi

echo ""

# --- Node.js (frontend) ---
echo -e "${YELLOW}[2/2] Scanning Node dependencies (frontend/)${NC}"
echo "----------------------------------------"

if [ -d "$PROJECT_ROOT/frontend" ]; then
    if [ -f "$PROJECT_ROOT/frontend/package-lock.json" ] || [ -f "$PROJECT_ROOT/frontend/package.json" ]; then
        (cd "$PROJECT_ROOT/frontend" && npm audit --audit-level=high 2>&1) && \
            echo -e "${GREEN}npm audit: no high/critical vulnerabilities found${NC}" || \
            { echo -e "${RED}npm audit: high/critical vulnerabilities detected${NC}"; EXIT_CODE=1; }
    else
        echo -e "${YELLOW}No package.json found in frontend/. Skipping.${NC}"
    fi
else
    echo -e "${YELLOW}frontend/ directory not found. Skipping.${NC}"
fi

echo ""
echo "========================================"
if [ $EXIT_CODE -eq 0 ]; then
    echo -e "${GREEN}All scans passed.${NC}"
else
    echo -e "${RED}Some scans reported issues. Review output above.${NC}"
fi
echo "========================================"

exit $EXIT_CODE
