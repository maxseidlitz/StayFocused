#!/bin/bash
# Alle Qualitätsprüfungen. Läuft nativ (macOS, CI) oder mit Swift aus Docker (siehe lib.sh).
set -uo pipefail
source "$(dirname "$0")/lib.sh"
failed=()

step() {
    local name="$1"
    shift
    echo
    echo "=== $name ==="
    "$@" || failed+=("$name")
}

lint() {
    run_swiftlint lint --strict --quiet --no-cache && echo "0 violations"
}

tests() {
    run_swift swift test --enable-code-coverage || return 1
    local json
    json="$(run_swift swift test --show-codecov-path)" || return 0
    command -v python3 >/dev/null || return 0
    python3 scripts/coverage.py "${json/#\/src\//$ROOT/}"
}

step "Lint" lint
step "Architektur" scripts/check-architecture.sh
step "Tests" tests
step "Website" python3 scripts/check-website.py
step "Refactoring-Hinweise" scripts/refactor-report.sh

echo
if [ ${#failed[@]} -gt 0 ]; then
    echo "FEHLGESCHLAGEN: ${failed[*]}"
    exit 1
fi
echo "Alle Prüfungen grün."
