#!/usr/bin/env bash
#
# Lint the Quickshell config with qmllint.
#
# At runtime Quickshell turns every folder of the config into a QML module
# (qs, qs.bar, qs.services, ...) with a generated qmldir. qmllint needs the
# same qmldir files to resolve `import qs.services` and singletons, so this
# script copies the config into a temporary tree, writes them, and lints there.
#
# Usage: scripts/lint-qml.sh [config dir]   (default: home/.config/quickshell)

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
QS_DIR="$(cd "${1:-$REPO_DIR/home/.config/quickshell}" && pwd)"
QT_BIN="${QT_BIN:-/usr/lib/qt6/bin}"
QML_IMPORTS="${QML_IMPORTS:-/usr/lib/qt6/qml}"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
root="$tmp/qs"

# One module per folder, named after its path: bar/modules -> qs.bar.modules.
while IFS= read -r -d '' dir; do
    rel="${dir#"$QS_DIR"}"
    rel="${rel#/}"
    dest="$root${rel:+/$rel}"
    mkdir -p "$dest"
    module="qs${rel:+.${rel//\//.}}"
    printf 'module %s\n' "$module" > "$dest/qmldir"

    for file in "$dir"/*.qml "$dir"/*.js; do
        [[ -e "$file" ]] || continue
        name="$(basename "$file")"
        cp "$file" "$dest/$name"
        # Only capitalised files are types; shell.qml is the entry point.
        [[ "$name" =~ ^[A-Z] ]] || continue
        if grep -q '^pragma Singleton' "$file"; then
            printf 'singleton %s 1.0 %s\n' "${name%.*}" "$name" >> "$dest/qmldir"
        else
            printf '%s 1.0 %s\n' "${name%.*}" "$name" >> "$dest/qmldir"
        fi
    done
done < <(find "$QS_DIR" -mindepth 1 -name '.*' -prune -o -type d -print0)

cp "$REPO_DIR/.qmllint.ini" "$tmp/.qmllint.ini"

mapfile -d '' files < <(find "$root" -name '*.qml' -print0 | sort -z)

# Report paths as they are in the repo, not in the temporary copy.
set +e
"$QT_BIN/qmllint" -I "$tmp" -I "$QML_IMPORTS" "${files[@]}" 2>&1 | sed -e "s|$root|$QS_DIR|g" -e "/^---$/d" -e "/^$/d"
status=${PIPESTATUS[0]}
set -e
exit "$status"
