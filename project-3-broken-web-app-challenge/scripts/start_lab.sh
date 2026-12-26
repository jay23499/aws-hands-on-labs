#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."

mode="${1:-broken}"

case "$mode" in
    broken|recovered) ;;
    *) echo "Usage: $0 broken|recovered"; exit 1 ;;
esac

docker compose -p broken-web \
    -f compose.yaml \
    -f compose.public.yaml \
    -f compose.recovered.yaml down

cp "runtime/target-group.$mode.json" runtime/target-group.json

if [ "$mode" = "broken" ]; then
    docker compose -p broken-web up -d
else
    docker compose -p broken-web \
        -f compose.yaml \
        -f compose.public.yaml \
        -f compose.recovered.yaml up -d
fi

echo "Started $mode environment"
