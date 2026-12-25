#!/usr/bin/env bash
#
# Fails when a text file has more than MAX_LINES lines (400 by default).
# A file that long should be split into smaller pieces. LICENSE is exempt
# because its text is not ours to split.

set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

max="${MAX_LINES:-400}"
status=0

while IFS= read -r -d '' file; do
    lines="$(wc -l < "$file")"
    if ((lines > max)); then
        echo "too long: ${file#./} has $lines lines (max $max), split it"
        status=1
    fi
    # grep -I skips images and other binaries.
done < <(find . -path ./.git -prune -o -type f ! -name LICENSE -exec grep -IlZ '' {} +)

exit "$status"
