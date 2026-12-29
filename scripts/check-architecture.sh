#!/bin/bash
# Sources/Core ist die reine Logik: außer Foundation darf nichts importiert werden.
set -uo pipefail
cd "$(dirname "$0")/.."

bad=$(grep -rnE '^[[:space:]]*(@[A-Za-z_]+[[:space:]]+)*import[[:space:]]' Sources/Core \
    | grep -vE 'import[[:space:]]+Foundation[[:space:]]*$')
if [ -n "$bad" ]; then
    echo "Verbotene Imports in Sources/Core:"
    echo "$bad"
    exit 1
fi
echo "Sources/Core importiert nur Foundation."
