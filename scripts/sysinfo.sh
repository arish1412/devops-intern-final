#!/usr/bin/env bash
set -euo pipefail

printf '%s\n' '--- System information ---'
printf 'User: %s\n' "$(whoami)"
printf 'Date (UTC): %s\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')"
printf 'Kernel: %s\n' "$(uname -sr)"
printf '%s\n' '--- Disk usage ---'
df -h
