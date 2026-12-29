#!/bin/bash
# CI: Ergebnisse als Annotationen ausgeben; Screenshots als lose Git-Blobs ablegen (kein Commit, kein Branch).
set -euo pipefail
log="$1"
shots="$2"
[ -f "$log" ] || exit 0   # Build fehlgeschlagen: Fehler stehen schon als Annotation da
esc() { sed 's/%/%25/g' | awk 'BEGIN{ORS="%0A"}{print}'; }
echo "::notice title=ui-results::$(grep -E '^(PASS|FAIL|note|accessibility|UI test)' "$log" | esc)"
if grep -q '^FAIL' "$log"; then
    echo "::notice title=ui-tree::$(sed -n '/--- accessibility tree ---/,$p' "$log" | head -c 30000 | esc)"
fi
list=""
for png in "$shots"/*.png; do
    [ -f "$png" ] || continue
    small="${png%.png}.jpg"
    sips -Z 1280 -s format jpeg -s formatOptions 70 "$png" --out "$small" >/dev/null
    sha="$(printf '{"encoding":"base64","content":"%s"}' "$(base64 -i "$small")" \
        | gh api "repos/$GITHUB_REPOSITORY/git/blobs" --input - --jq .sha)"
    list+="$(basename "$small") $sha%0A"
done
echo "::notice title=ui-shots::$list"
