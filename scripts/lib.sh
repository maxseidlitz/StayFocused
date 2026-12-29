# Gemeinsame Helfer für check.sh und refactor-report.sh (wird per `source` geladen).
# Ohne lokales Swift (oder mit CHECK_DOCKER=1) laufen Swift-Werkzeuge im Docker-Image.
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
SWIFT_IMAGE="${SWIFT_IMAGE:-swift:6.1}"

use_docker() {
    [ "${CHECK_DOCKER:-}" = 1 ] || ! command -v swift >/dev/null
}

run_swift() {
    if use_docker; then
        docker run --rm -v "$ROOT":/src -w /src "$SWIFT_IMAGE" "$@"
    else
        "$@"
    fi
}

run_swiftlint() {
    local bin="${SWIFTLINT:-}"
    [ -n "$bin" ] || bin="$(scripts/install-swiftlint.sh)" || return 1
    if use_docker && [[ "$bin" = /* ]]; then
        docker run --rm -v "$ROOT":/src -v "$bin":/usr/local/bin/swiftlint:ro -w /src "$SWIFT_IMAGE" swiftlint "$@"
    else
        run_swift "$bin" "$@"
    fi
}
