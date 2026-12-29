#!/bin/bash
# Zeigt Refactoring-Kandidaten: strengere Schwellen als beim Lint plus doppelter Code.
# Nur Hinweise, endet immer mit 0.
set -uo pipefail
source "$(dirname "$0")/lib.sh"

echo "--- Lange oder komplexe Stellen (scripts/swiftlint-report.yml) ---"
run_swiftlint lint --config scripts/swiftlint-report.yml --quiet --no-cache | sed "s|^$ROOT/||; s|^/src/||" \
    || echo "SwiftLint-Bericht nicht verfügbar"

echo "--- Doppelter Code (jscpd) ---"
if command -v npx >/dev/null; then
    NO_COLOR=1 FORCE_COLOR=0 npx --yes jscpd@4.0.5 Sources Tests/CoreTests --min-lines 5 --min-tokens 50 --reporters console \
        || echo "jscpd nicht verfügbar"
else
    echo "übersprungen: npx fehlt"
fi
exit 0
