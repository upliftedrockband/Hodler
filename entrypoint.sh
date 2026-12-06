#!/bin/sh
set -e

# Connection strings, the HTTP port and the JWT secret are normalized by
# DeploymentEnvironment before configuration is read. That keeps the image
# usable on every managed platform: a full connection string, DATABASE_URL /
# REDIS_URL, or the individual POSTGRES_* / CACHE_* variables all work.
exec dotnet Hodler.ApiService.dll "$@"
