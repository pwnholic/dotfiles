#!/usr/bin/env bash
# Resume only the MPRIS track this lock paused, on the same audio output.
set -euo pipefail
umask 077
state=${XDG_RUNTIME_DIR:?}/noctalia-media-resume
player_path=/org/mpris/MediaPlayer2
player_iface=org.mpris.MediaPlayer2.Player
voice=${BASH_SOURCE[0]%/*}/play-warning.sh

bus() { busctl --user --timeout=1s --auto-start=no --json=short call "$@"; }
dbus() { bus org.freedesktop.DBus /org/freedesktop/DBus org.freedesktop.DBus "$@"; }

# Keep only a fingerprint, not titles or URLs. Some browsers reuse track IDs.
track() {
    jq -ce '.data[0].Metadata.data | select(.["mpris:trackid"].data != null) |
        [."mpris:trackid".data, ."xesam:url".data, ."xesam:title".data]' |
        sha256sum | cut -d' ' -f1
}

# Select a unique playing instance at lock; at unlock reject any competing playback.
snapshot() {
    local wanted=${1:-} names name owner props status selected= fingerprint=
    names=$(dbus ListNames | jq -r '.data[0][] | select(startswith("org.mpris.MediaPlayer2."))') || return 1
    while IFS= read -r name; do
        [[ -n $name ]] || continue
        owner=$(dbus GetNameOwner s "$name" | jq -er '.data[0]') || return 1
        props=$(bus "$owner" "$player_path" org.freedesktop.DBus.Properties GetAll s "$player_iface") || return 1
        status=$(jq -er '.data[0].PlaybackStatus.data' <<<"$props") || return 1
        if [[ -n $wanted ]]; then
            [[ $status != Playing ]] || return 1
            [[ $owner == "$wanted" && $status == Paused ]] || continue
        else
            [[ $status == Playing ]] || continue
            [[ -z $selected || $selected == "$owner" ]] || return 1
        fi
        selected=$owner
        fingerprint=$(track <<<"$props") || return 1
    done <<<"$names"
    [[ -n $selected ]] || return 1
    printf '%s %s\n' "$selected" "$fingerprint"
}

route() {
    local sink output
    sink=$(timeout 2s pactl get-default-sink) || return 1
    output=$(timeout 2s pactl -f json list sinks | jq -ce --arg sink "$sink" '
        .[] | select(.name == $sink and .index != null and .properties["object.serial"] != null) |
        [.index, .name, .active_port, .properties["object.serial"]]') || return 1
    # An app routed separately from the default may be using different headphones.
    timeout 2s pactl -f json list sink-inputs | jq -e --argjson route "$output" \
        'all(.[]; .corked == true or .sink == $route[0])' >/dev/null || return 1
    printf '%s' "$output" | sha256sum | cut -d' ' -f1
}

pause_media() {
    local media output owner
    rm -f -- "$state"
    if media=$(snapshot) && output=$(route); then
        owner=${media%% *}
        if bus "$owner" "$player_path" "$player_iface" Pause >/dev/null; then
            printf '%s %s\n' "$media" "$output" >"$state"
            return
        fi
    fi
    # Preserve Noctalia's active-player pause even if automatic resume is unsafe.
    timeout 3s noctalia msg media pause || echo 'Media pause unavailable' >&2
}

resume_media() {
    local owner fingerprint output current
    [[ -s $state ]] || return 0
    read -r owner fingerprint output <"$state"
    rm -f -- "$state"
    [[ $owner =~ ^:[0-9]+\.[0-9]+$ ]] || return 0
    current=$(snapshot "$owner") || return 0
    [[ $current == "$owner $fingerprint" && $(route) == "$output" ]] || return 0
    # The session may have locked again during the welcome announcement.
    timeout 2s noctalia msg status | jq -e '.locked == false' >/dev/null || return 0
    bus "$owner" "$player_path" "$player_iface" Play >/dev/null
}

# Track only physical inputs we muted, never output monitors or already muted mics.
mic_state=$state.mics
microphones() {
    timeout 2s pactl -f json list sources | jq -r '
        .[] | select(.properties["media.class"] == "Audio/Source" and
            .properties["device.class"] != "monitor" and (.mute | type) == "boolean") |
        [.index, .properties["object.serial"], .name, .mute] | @tsv'
}

privacy() {
    local action=$1 inputs index serial name muted
    if [[ $action == unlock && ! -s $mic_state ]]; then return 0; fi
    inputs=$(microphones) || {
        echo 'Microphone status unavailable' >&2; return 0
    }
    while IFS=$'\t' read -r index serial name muted; do
        [[ $index =~ ^[0-9]+$ && $serial =~ ^[0-9]+$ && -n $name ]] || continue
        if [[ $action == lock && $muted == false ]]; then
            if timeout 2s pactl set-source-mute "$index" 1; then
                printf '%s %s %s\n' "$index" "$serial" "$name" >>"$mic_state"
            else
                echo "Could not mute input $index" >&2
            fi
        elif [[ $action == unlock && $muted == true ]] && grep -Fxq -- "$index $serial $name" "$mic_state"; then
            timeout 2s pactl set-source-mute "$index" 0 || echo "Could not restore input $index" >&2
        fi
    done <<<"$inputs"
    if [[ $action == unlock ]]; then rm -f -- "$mic_state"; fi
}

# Capture the event time before waiting for a previous announcement.
read -r uptime _ </proc/uptime
now=$((10#${uptime/./}))
welcome_delay=1000 # /proc/uptime is in centiseconds after removing the decimal point.
exec 9>>"$state.lock"
flock -w 25 9 || {
    echo 'Session media lock timed out' >&2; exit 1
}
case ${1:-} in
lock)
    if [[ ! -f $state.time ]]; then rm -f -- "$mic_state"; fi
    printf '%s\n' "$now" >"$state.time"
    privacy lock
    pause_media
    "$voice" session-locked
    ;;
unlock)
    timeout 2s noctalia msg status | jq -e '.locked == false' >/dev/null || exit 0
    privacy unlock
    start=
    if [[ -f $state.time ]]; then
        start=$(<"$state.time")
        rm -f -- "$state.time"
    fi
    if [[ ! $start =~ ^[0-9]+$ ]] || ((now - start >= welcome_delay)); then
        "$voice" session-unlocked || echo 'Welcome audio unavailable' >&2
    fi
    resume_media
    ;;
*)
    echo 'Usage: session-media.sh lock|unlock' >&2; exit 2
    ;;
esac
