#!/usr/bin/env bash
#
# Waybar custom module: show a label while a lock key is on.
# Usage: lock-key.sh capslock|numlock
#
# Waybar runs it once at startup and again on signal SIGRTMIN+8,
# sent by the Caps_Lock / Num_Lock binds in ~/.config/hypr/modules/binds.lua.
# Nothing stays running in the background.

set -euo pipefail

key=${1:?usage: lock-key.sh capslock|numlock}

case "$key" in
    capslock) label="M" ;;
    numlock) label="N" ;;
    *)
        echo "unknown key: $key" >&2
        exit 1
        ;;
esac

# True if any keyboard has that LED on (input numbers change between boots)
for led in /sys/class/leds/*::"$key"/brightness; do
    if [[ -r "$led" && "$(< "$led")" -gt 0 ]]; then
        printf '{"text": "%s", "class": "on"}\n' "$label"
        exit 0
    fi
done

# Empty text: Waybar hides the module
printf '{"text": ""}\n'
