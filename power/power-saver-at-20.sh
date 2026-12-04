#!/usr/bin/bash
set -Eeuo pipefail
shopt -s nullglob

PPCTL=/usr/bin/powerprofilesctl
POWER_SUPPLY_ROOT=/sys/class/power_supply

log() {
    /usr/bin/logger -t power-profile-autoswitch -- "$*" 2>/dev/null || true
}

# Refresh the Waybar battery module as soon as the power-supply event runs,
# even when the selected profile does not need to change.
/usr/bin/pkill -RTMIN+8 -x waybar 2>/dev/null || true

profile_available() {
    local profile="$1"
    local profiles
    profiles="$("$PPCTL" list 2>/dev/null)" || return 1
    /usr/bin/grep -Eq "^[[:space:]]*\\*?[[:space:]]*${profile}:[[:space:]]*$" <<<"$profiles"
}

set_profile() {
    local requested="$1"
    local reason="$2"
    local current

    if ! profile_available "$requested"; then
        log "Requested profile '$requested' is unavailable ($reason)."
        return 1
    fi

    current="$("$PPCTL" get 2>/dev/null || true)"
    [[ "$current" == "$requested" ]] && return 0

    if "$PPCTL" set "$requested"; then
        log "Set power profile to '$requested' ($reason)."
        /usr/bin/pkill -RTMIN+8 waybar 2>/dev/null || true
    else
        log "Failed to set power profile to '$requested' ($reason)."
        return 1
    fi
}

external_power_connected() {
    local supply type online

    for supply in "$POWER_SUPPLY_ROOT"/*; do
        [[ -r "$supply/type" && -r "$supply/online" ]] || continue
        type="$(<"$supply/type")"
        [[ "$type" == "Battery" ]] && continue
        online="$(<"$supply/online")"
        [[ "$online" == "1" ]] && return 0
    done

    return 1
}

battery_is_charging() {
    local battery status

    for battery in "$POWER_SUPPLY_ROOT"/BAT*; do
        [[ -r "$battery/status" ]] || continue
        status="$(<"$battery/status")"
        [[ "$status" == "Charging" ]] && return 0
    done

    return 1
}

game_mode_active() {
    local state_dir
    for state_dir in /run/user/[0-9]*/dotfiles-overview; do
        [[ -e "$state_dir/game-manual" || -e "$state_dir/game-auto" ]] && return 0
    done
    return 1
}

# Handle AC first. This branch deliberately runs before reading battery level,
# so plugging in requests performance immediately.
if external_power_connected || battery_is_charging; then
    if profile_available performance; then
        set_profile performance "external power connected"
    elif profile_available balanced; then
        set_profile balanced "performance profile unavailable while charging"
    else
        log "Charging detected, but neither performance nor balanced is available."
    fi
    exit 0
fi

# A running game takes priority over the low-battery saver until it closes.
if game_mode_active; then
    set_profile performance "game mode is active"
    exit 0
fi

# On battery, switch to power-saver only when a discharging battery is at 20% or less.
for battery in "$POWER_SUPPLY_ROOT"/BAT*; do
    [[ -r "$battery/status" && -r "$battery/capacity" ]] || continue

    status="$(<"$battery/status")"
    raw_capacity="$(<"$battery/capacity")"
    [[ "$status" == "Discharging" ]] || continue
    [[ "$raw_capacity" =~ ^[0-9]{1,3}$ ]] || continue

    capacity=$((10#$raw_capacity))
    if ((capacity <= 20)); then
        set_profile power-saver "battery discharging at ${capacity}% or lower" || exit 1
        exit 0
    fi
done
