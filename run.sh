#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"

if ! command -v docker >/dev/null 2>&1; then
  echo "Docker is required. Install Docker Engine or Docker Desktop with Compose." >&2
  exit 1
fi
if ! docker compose version >/dev/null 2>&1; then
  echo "Docker Compose v2 is required (docker compose)." >&2
  exit 1
fi

if [[ "${1:-}" == "down" ]]; then
  shift
  exec docker compose --profile ros down "$@"
fi

if [[ ! -f .env ]]; then
  echo "First run: generating local certificates, keys, and passwords..."
  docker run --rm -e "HOST_UID=$(id -u)" -e "HOST_GID=$(id -g)" \
    -v "$ROOT:/repo" -w /repo python:3.12-slim \
    sh -c "pip install -q 'cryptography>=42' && python scripts/setup.py && chown -R \"\$HOST_UID:\$HOST_GID\" /repo/.env /repo/secrets /repo/broker"
fi

exec docker compose --profile ros up --build "$@"
