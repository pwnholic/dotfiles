#!/usr/bin/env bash
set -euo pipefail

case ${1:-} in
idle-warning | battery-low | battery-critical | battery-full) clip="${BASH_SOURCE[0]%/*}/$1.wav" ;;
*) exit 2 ;;
esac

# Never snapshot another announcement's temporary 100% volume.
exec 8>>"${XDG_RUNTIME_DIR:?}/noctalia-warning.lock"
flock -w 8 8
pa() { timeout 2s pactl "$@"; }

# Keep the original device and exact per-channel levels, including stereo balance.
sink=$(pa get-default-sink)
# Only boost positively identified speakers. Headphones, Bluetooth and
# unknown routes keep their current volume and mute state.
if ! pa --format=json list sinks | jq -e --arg sink "$sink" '
    .[] | select(.name == $sink and (.name | startswith("bluez") | not))
    | .active_port as $port
    | any(.ports[]?; .name == $port and .type == "Speaker")
' >/dev/null; then
    exec timeout 8s pw-play --target "$sink" --media-role Notification "$clip"
fi
levels=$(pa --format=json get-sink-volume "$sink" | jq -er '[.volume[].value] | join(" ")')
read -r -a saved <<<"$levels"
muted=$(pa --format=json get-sink-mute "$sink" | jq -r '.mute')

restore() {
    if [[ $muted == true ]]; then
        pa set-sink-mute "$sink" 1 || logger -t noctalia-hooks 'warning: cannot restore mute'
    fi
    # Preserve manual adjustments during playback. PulseAudio unity is 65536.
    if pa --format=json get-sink-volume "$sink" | jq -e 'all(.volume[]; .value == 65536)' >/dev/null; then
        pa set-sink-volume "$sink" "${saved[@]}"
    fi
}
trap restore EXIT
trap 'exit 1' HUP INT TERM

pa set-sink-volume "$sink" 100%
if [[ $muted == true ]]; then
    pa set-sink-mute "$sink" 0
fi
timeout 8s pw-play --target "$sink" --media-role Notification --volume 1.0 "$clip"
