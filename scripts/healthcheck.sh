#!/usr/bin/env bash
set -euo pipefail

if [[ $# -gt 1 ]]; then
    printf 'Usage: %s [health-check-url]\n' "$0" >&2
    exit 2
fi

url="${1:-http://127.0.0.1:8080/healthz}"
response_code=""
last_error="No response received"

for attempt in {1..10}; do
    if response_code="$(curl --silent --show-error --connect-timeout 2 --max-time 3 \
        --output /dev/null --write-out '%{http_code}' "$url" 2>&1)"; then
        if [[ "$response_code" == "200" ]]; then
            printf 'Health check passed: %s returned HTTP 200\n' "$url"
            exit 0
        fi
        last_error="Expected HTTP 200, received HTTP ${response_code}"
    else
        last_error="$response_code"
        response_code=""
    fi

    if [[ "$attempt" -lt 10 ]]; then
        sleep 1
    fi
done

printf 'Health check failed for %s: %s\n' "$url" "$last_error" >&2
exit 1
