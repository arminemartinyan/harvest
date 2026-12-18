#!/usr/bin/env sh
set -eu
if command -v docker >/dev/null 2>&1; then
  docker compose up --build
else
  echo "Docker is not installed. Install Docker Desktop or run with Java 21, Maven and PostgreSQL."
  exit 1
fi
