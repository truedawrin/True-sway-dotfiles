#!/usr/bin/bash
set -uo pipefail

PPCTL=/usr/bin/powerprofilesctl

notify() {
    /usr/bin/notify-send -a "Power profiles" "$1" "$2" 2>/dev/null || true
}

available="$("$PPCTL" list 2>/dev/null)" || {
    notify "Power profiles unavailable" "Is power-profiles-daemon running?"
    exit 1
}

current="$("$PPCTL" get 2>/dev/null || true)"
profiles=()
entries=()

for profile in performance balanced power-saver; do
    if grep -Eq "^[[:space:]]*\*?[[:space:]]*${profile}:[[:space:]]*$" <<<"$available"; then
        case "$profile" in
            performance) label="🗲 Performance" ;;
            balanced)    label="◉ Balanced" ;;
            power-saver) label="☾ Power Saver" ;;
        esac

        if [[ "$profile" == "$current" ]]; then
            entries+=("●  ${label}  — active")
        else
            entries+=("○  ${label}")
        fi
        profiles+=("$profile")
    fi
done

if ((${#entries[@]} == 0)); then
    notify "No power profiles found" "Check power-profiles-daemon."
    exit 1
fi

selected="$(printf '%s\n' "${entries[@]}" |
    /usr/bin/rofi -dmenu -i -no-custom -format i -p "Power profile" \
        -mesg "Current profile: ${current:-unknown}")" || exit 0

[[ "$selected" =~ ^[0-9]+$ ]] || exit 0
((selected < ${#profiles[@]})) || exit 0

profile="${profiles[$selected]}"
if "$PPCTL" set "$profile"; then
    case "$profile" in
        performance) label="Performance" ;;
        balanced)    label="Balanced" ;;
        power-saver) label="Power Saver" ;;
    esac
    /usr/bin/pkill -RTMIN+8 waybar 2>/dev/null || true
    notify "Power profile changed" "${label} is now active."
else
    notify "Could not change power profile" "powerprofilesctl could not activate ${profile}."
    exit 1
fi
