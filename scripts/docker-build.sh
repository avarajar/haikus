#!/usr/bin/env bash
set -euo pipefail

# Build production images for all services.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

cd "$PROJECT_ROOT"

TAG="${1:-latest}"

echo "Building production images with tag: $TAG"

docker compose -f docker-compose.yml build

echo ""
echo "Built images:"
docker compose -f docker-compose.yml images

echo ""
echo "To tag and push to a registry:"
echo "  docker tag haikus-frontend:latest YOUR_REGISTRY/haikus-frontend:$TAG"
echo "  docker tag haikus-backend:latest YOUR_REGISTRY/haikus-backend:$TAG"
echo "  docker push YOUR_REGISTRY/haikus-frontend:$TAG"
echo "  docker push YOUR_REGISTRY/haikus-backend:$TAG"
