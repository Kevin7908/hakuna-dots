#!/usr/bin/env bash
#
# Lock the screen with hyprlock; with --suspend, sleep once it is locked.
# If the lock does not come up the machine stays awake: sleeping unlocked
# would leave the session open to whoever wakes it.

set -euo pipefail

if ! pidof -q hyprlock; then
    setsid -f hyprlock > /dev/null 2>&1
fi

[[ "${1:-}" == "--suspend" ]] || exit 0

for _ in {1..50}; do
    if [[ "$(hyprctl locked)" == "true" ]]; then
        # Let the lock screen draw, so it is what shows on wake.
        sleep 0.5
        exec systemctl suspend
    fi
    sleep 0.1
done

notify-send -u critical "No se suspendió" "La pantalla no se pudo bloquear."
exit 1
