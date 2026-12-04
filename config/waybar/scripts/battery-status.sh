#!/usr/bin/bash
set -u
shopt -s nullglob

batteries=(/sys/class/power_supply/BAT*)
if ((${#batteries[@]} == 0)) || [[ ! -r "${batteries[0]}/capacity" ]]; then
    printf '{"text":"󰂑 --","tooltip":"Battery status unavailable","class":"unavailable"}\n'
    exit 0
fi

battery="${batteries[0]}"
raw_capacity="$(<"$battery/capacity")"
status="$(<"$battery/status")"

if [[ ! "$raw_capacity" =~ ^[0-9]{1,3}$ ]]; then
    printf '{"text":"󰂑 --","tooltip":"Battery status unavailable","class":"unavailable"}\n'
    exit 0
fi

capacity=$((10#$raw_capacity))
# Keep a slow system-bus activation from delaying the battery indicator at login.
# Battery values come directly from sysfs and do not depend on this service.
profile="$(/usr/bin/timeout --foreground 0.25 /usr/bin/powerprofilesctl get 2>/dev/null || printf 'starting')"

icon="󰁹"
class="normal"

case "$status" in
    Charging)
        icon="󰂄"
        class="charging"
        ;;
    Full)
        icon="󰁹"
        class="full"
        ;;
    Discharging)
        if ((capacity <= 10)); then
            icon="󰁺"
            class="critical"
        elif ((capacity <= 20)); then
            icon="󰁻"
            class="low"
        elif ((capacity <= 30)); then
            icon="󰁼"
        elif ((capacity <= 40)); then
            icon="󰁽"
        elif ((capacity <= 50)); then
            icon="󰁾"
        elif ((capacity <= 60)); then
            icon="󰁿"
        elif ((capacity <= 70)); then
            icon="󰂀"
        elif ((capacity <= 80)); then
            icon="󰂁"
        elif ((capacity <= 90)); then
            icon="󰂂"
        fi
        ;;
esac

tooltip="<b>Battery</b>\\n${capacity}% · ${status}\\nPower profile: ${profile}"
printf '{"text":"%s %s%%","tooltip":"%s","class":"%s","percentage":%s}\n' \
    "$icon" "$capacity" "$tooltip" "$class" "$capacity"
