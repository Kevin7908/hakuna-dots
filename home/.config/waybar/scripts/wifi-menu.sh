#!/usr/bin/env bash
#
# Wi-Fi menu for Waybar using rofi + NetworkManager (nmcli).
# Runs only while the menu is open: nothing stays in the background.
#
# Usage: wifi-menu.sh   (bound to on-click of the "network" module)

set -euo pipefail

ROFI_THEME="$HOME/.config/rofi/type-2/style-15.rasi"

notify() {
    command -v notify-send > /dev/null && notify-send -a "Wi-Fi" "$1" "${2:-}" || true
}

rofi_menu() {
    # $1 = prompt; options come from stdin; prints the chosen index
    rofi -dmenu -i -p "$1" -format i -theme "$ROFI_THEME" \
        -theme-str 'window { width: 480px; }'
}

ask_password() {
    rofi -dmenu -password -p "Contraseña de $1" -l 0 -theme "$ROFI_THEME" \
        -theme-str 'listview { enabled: false; } window { width: 480px; }' < /dev/null
}

signal_icon() {
    local s=$1
    if ((s >= 80)); then
        echo "󰤨"
    elif ((s >= 60)); then
        echo "󰤥"
    elif ((s >= 40)); then
        echo "󰤢"
    elif ((s >= 20)); then
        echo "󰤟"
    else
        echo "󰤯"
    fi
}

# Toggle: a second click closes the menu, like the app launcher
if pkill -x rofi; then
    exit 0
fi

# Wi-Fi turned off: offer to turn it on
if [[ "$(nmcli radio wifi)" != "enabled" ]]; then
    choice=$(printf '%s\n' "󰖩  Encender Wi-Fi" | rofi_menu "Wi-Fi apagado") || exit 0
    [[ "$choice" == 0 ]] && nmcli radio wifi on
    exit 0
fi

# Fields: IN-USE:SIGNAL:SECURITY:SSID (-e no: SSID goes last so ':' in it is safe)
# Keep the strongest access point per SSID and skip hidden networks.
mapfile -t networks < <(
    nmcli -e no -t -f IN-USE,SIGNAL,SECURITY,SSID dev wifi list --rescan auto \
        | awk -F: '{ ssid = $0; sub(/^([^:]*:){3}/, "", ssid)
                   if (ssid != "" && !seen[ssid]++) print }'
)

entries=("󰖪  Apagar Wi-Fi")
ssids=("")
secures=("")
for line in "${networks[@]}"; do
    IFS=: read -r in_use signal security _ <<< "$line"
    ssid=${line#*:*:*:}
    lock=""
    [[ -n "$security" && "$security" != "--" ]] && lock=" 󰌾"
    mark=""
    [[ "$in_use" == "*" ]] && mark="  (conectado)"
    entries+=("$(signal_icon "$signal")  ${ssid}${lock}${mark}")
    ssids+=("$ssid")
    secures+=("$lock")
done

choice=$(printf '%s\n' "${entries[@]}" | rofi_menu "Wi-Fi") || exit 0
[[ -z "$choice" ]] && exit 0

if ((choice == 0)); then
    nmcli radio wifi off
    exit 0
fi

ssid=${ssids[choice]}

# Saved network: reuse its profile and stored password
if grep -Fxq -- "$ssid" < <(nmcli -g NAME connection show); then
    if nmcli connection up id "$ssid" > /dev/null 2>&1; then
        notify "Conectado" "$ssid"
    else
        notify "No se pudo conectar" "$ssid"
    fi
    exit 0
fi

# New network
if [[ -n "${secures[choice]}" ]]; then
    password=$(ask_password "$ssid") || exit 0
    [[ -z "$password" ]] && exit 0
    # Note: the password is briefly visible to local users in the process list
    result=$(nmcli dev wifi connect "$ssid" password "$password" 2>&1) || true
else
    result=$(nmcli dev wifi connect "$ssid" 2>&1) || true
fi

if grep -Fxq -- "yes:$ssid" < <(nmcli -t -f ACTIVE,NAME connection show); then
    notify "Conectado" "$ssid"
else
    # Remove the profile a wrong password leaves behind, so it asks again next time
    nmcli connection delete id "$ssid" > /dev/null 2>&1 || true
    notify "No se pudo conectar" "${result:-$ssid}"
fi
