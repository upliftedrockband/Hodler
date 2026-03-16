#!/bin/sh
set -e

# Assemble connection strings from individual secrets.
# This lets docker-compose (and any runtime) pass only POSTGRES_PASSWORD
# and CACHE_PASSWORD instead of full connection string blobs.

# Validate required environment variables to avoid constructing invalid connection strings.
if [ -z "${POSTGRES_PASSWORD}" ]; then
  echo "Error: POSTGRES_PASSWORD environment variable is not set or empty." >&2
  exit 1
fi

if [ -z "${CACHE_PASSWORD}" ]; then
  echo "Error: CACHE_PASSWORD environment variable is not set or empty." >&2
  exit 1
fi

exec env \
  "ConnectionStrings__hodler-db=Host=postgres;Port=5432;Username=postgres;Password=${POSTGRES_PASSWORD};Database=hodler-db" \
  "ConnectionStrings__cache=hodler-cache:6379,password=${CACHE_PASSWORD}" \
  dotnet Hodler.ApiService.dll "$@"

