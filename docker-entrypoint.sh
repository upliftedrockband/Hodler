#!/bin/sh

# Replace the placeholder with the DomainName env var in all JS files
# Falls back to http://localhost:5469 if DomainName is not set
API_URL="${DomainName:-http://localhost:5469}"

find /usr/share/nginx/html -name "*.js" -exec sed -i "s|__API_URL__|${API_URL}|g" {} +

exec "$@"

