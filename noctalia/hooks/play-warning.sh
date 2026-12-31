#!/usr/bin/env bash
set -euo pipefail

if [[ ${1:-} == power-profile ]]; then
    profile=${NOCTALIA_POWER_PROFILE:-}
    case $profile in
    performance | balanced | power-saver) ;;
    *) exit 0 ;;
    esac
    [[ $profile != "${NOCTALIA_POWER_PROFILE_PREVIOUS:-}" ]] || exit 0
    set -- "profile-$profile"
fi

case ${1:-} in
idle-warning | battery-low | battery-critical | battery-full) percent=100 ;;
session-locked | session-unlocked | profile-performance | profile-balanced | profile-power-saver) percent=40 ;;
logging-out | rebooting | shutting-down) percent=50 ;;
session-ready | bluetooth-enabled | bluetooth-disabled | wifi-enabled | wifi-disabled) percent=50 ;;
charger-connected | charger-at-limit | charger-disconnected) percent=50 ;;
*)
    echo 'Usage: play-warning.sh CLIP (without .wav)' >&2; exit 2
    ;;
esac
if [[ $1 == idle-warning ]]; then
    timeout 3s notify-send -a IdleWarning -u critical -e -t 15000 \
        'Komputer akan mati otomatis dalam 5 menit' \
        'Gerakkan mouse atau tekan tombol untuk membatalkan.' || echo 'Idle notification unavailable' >&2
fi
clip="${BASH_SOURCE[0]%/*}/../audio/$1.wav"
[[ -r $clip ]] || {
    echo "Missing recording: $1" >&2; exit 1
}

# Never snapshot another alert's temporary volume.
exec 8>>"${XDG_RUNTIME_DIR:?}/noctalia-warning.lock"
flock -w 12 8 || {
    echo 'Audio lock timed out' >&2; exit 1
}
# Serialize duplicate checks with playback. Only remember successful announcements.
if [[ $1 == profile-* ]]; then
    last_profile=$XDG_RUNTIME_DIR/noctalia-last-profile
    if [[ -r $last_profile && $(<"$last_profile") == "$1" ]]; then
        exit 0
    fi
fi

pa() { timeout 2s pactl "$@"; }
play() { timeout 8s pw-play --media-role Notification "$@" "$clip"; }

# Fail closed: no system volume or mute changes on an unidentified route.
speaker_snapshot() {
    pa --format=json list sinks | jq -er --arg name "$sink" '
        .[] | select(.name == $name and (.name | startswith("bluez") | not))
        | .active_port as $port
        | select($port != null and any(.ports[]?; .name == $port and .type == "Speaker"))
        | select((.mute | type) == "boolean" and (.volume | length) > 0)
        | select(all(.volume[]; (.value | type) == "number"))
        | [.mute, .volume[].value] | @tsv'
}

restore() {
    if [[ $muted == true ]]; then
        pa set-sink-mute "$sink" 1 || echo 'Failed to restore mute' >&2
    fi
    # Do not overwrite a manual adjustment made while the clip played.
    local current
    if current=$(pa --format=json get-sink-volume "$sink"); then
        if ! jq -e --argjson target "$target" 'all(.volume[]; .value == $target)' <<<"$current" >/dev/null; then
            return
        fi
    fi
    pa set-sink-volume "$sink" "${saved[@]}" || echo 'Failed to restore volume' >&2
}

if ! sink=$(pa get-default-sink); then
    play
elif ! snapshot=$(speaker_snapshot); then
    play --target "$sink"
else
    IFS=$'\t' read -r -a saved <<<"$snapshot"
    muted=${saved[0]}
    unset 'saved[0]'
    target=$((65536 * percent / 100))
    trap restore EXIT
    trap 'exit 1' HUP INT TERM
    pa set-sink-volume "$sink" "$target"
    if [[ $muted == true ]]; then
        pa set-sink-mute "$sink" 0
    fi
    play --target "$sink" --volume 1.0
fi
if [[ $1 == profile-* ]]; then
    printf '%s\n' "$1" >"$last_profile"
fi
