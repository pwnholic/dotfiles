#!/usr/bin/env bash
# Resume only the MPRIS track this lock paused, on the same audio output.
set -euo pipefail
umask 077
state=${XDG_RUNTIME_DIR:?}/noctalia-media-resume
player_path=/org/mpris/MediaPlayer2
player_iface=org.mpris.MediaPlayer2.Player
voice=${BASH_SOURCE[0]%/*}/play-warning.sh

clock() {
    local uptime
    read -r uptime _ </proc/uptime
    now=$((10#${uptime/./}))
}

bus() {
    # One shared budget for discovery, not a full timeout for every player.
    if [[ -n ${deadline:-} ]]; then
        clock
        ((now < deadline)) || return 1
    fi
    busctl --user --timeout=600ms --auto-start=no --json=short call "$@"
}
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
    clock
    local deadline=$((now + 180))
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
    read -r owner fingerprint output <"$state" || owner=
    rm -f -- "$state"
    [[ $owner =~ ^:[0-9]+\.[0-9]+$ && $fingerprint =~ ^[0-9a-f]{64}$ && $output =~ ^[0-9a-f]{64}$ ]] || return 0
    current=$(snapshot "$owner") || return 0
    [[ $current == "$owner $fingerprint" && $(route) == "$output" ]] || return 0
    # The session may have locked again during the welcome announcement.
    session_is false || return 0
    bus "$owner" "$player_path" "$player_iface" Play >/dev/null
}

session_is() {
    timeout -k 1s 2s noctalia msg status | jq -e --argjson expected "$1" '.locked == $expected' >/dev/null
}

# Only restore inputs we actually muted. Device indexes can be reused.
mic_state=$state.mics
privacy() {
    local action=$1 inputs index serial name muted key remaining= failed=0
    if [[ $action == unlock && ! -s $mic_state ]]; then return 0; fi
    inputs=$(timeout -k 1s 2s pactl -f json list sources | jq -r '
        .[] | select(.properties["media.class"] == "Audio/Source" and
            .properties["device.class"] != "monitor" and (.mute | type) == "boolean") |
        [.index, .properties["object.serial"], .name, .mute] | @tsv') || return 1
    while IFS=$'\t' read -r index serial name muted; do
        [[ $index =~ ^[0-9]+$ && $serial =~ ^[0-9]+$ && -n $name ]] || continue
        key="$index $serial $name"
        if [[ $action == lock && $muted == false ]]; then
            if timeout -k 1s 2s pactl set-source-mute "$index" 1; then
                if ! grep -Fxsq -- "$key" "$mic_state"; then
                    printf '%s\n' "$key" >>"$mic_state" || return 1
                fi
            else
                echo "Could not mute input $index" >&2
                failed=1
            fi
        elif [[ $action == unlock && $muted == true ]] && grep -Fxq -- "$key" "$mic_state"; then
            session_is false || return 1
            if ! timeout -k 1s 2s pactl set-source-mute "$index" 0; then
                remaining+="$key"$'\n'
            fi
        fi
    done <<<"$inputs"
    if [[ $action == unlock ]]; then
        if [[ -n $remaining ]]; then
            printf '%s' "$remaining" >"$mic_state"
            return 1
        fi
        rm -f -- "$mic_state"
    fi
    return "$failed"
}

sync_mics() {
    privacy "$1" && return 0
    sleep 0.2
    privacy "$1" || echo 'Microphone state could not be synchronized' >&2
}

# One short-lived subscription per lock. A FIFO lets unlock stop it without
# trusting a PID saved on disk. Only the watcher signals its own child.
stop_watch() {
    if [[ -p $state.events ]]; then
        command timeout 1s bash -c 'printf "stop\n" >"$1"' _ "$state.events" || :
        rm -f -- "$state.events"
    fi
}

start_watch() {
    stop_watch
    mkfifo -m 600 "$state.events" || return 1
    # A shared lock on the FIFO identifies a live reader, not just a stale file.
    exec 6<>"$state.events"
    exec 7<"$state.events"
    flock -sn 7
    "$0" watch "$1" "${2:-0}" 8>"$state.events" 6>&- 9>&- </dev/null >/dev/null &
    exec 6>&- 7<&-
}

watch_sources() {
    local token=$1 retries=$2 line
    LC_ALL=C pactl subscribe >&8 8>&- 7<&- &
    subscriber=$!
    exec 8>&-
    trap 'kill "$subscriber" 2>/dev/null || :; wait "$subscriber" 2>/dev/null || :' EXIT
    trap 'exit 0' HUP INT TERM
    # Subscribe before rescanning so a new input cannot fall between snapshots.
    line=scan
    while :; do
        case $line in
        stop) return 0 ;;
        scan | *" on source #"*)
            (
                exec 9>>"$state.lock"
                flock -w 15 9 || exit 1
                [[ -f $state.time && $(<"$state.time") == "$token" ]] || exit 1
                if session_is false; then exit 1; fi
                sync_mics lock
            ) || return 0
            ;;
        esac
        if ! IFS= read -r -u 7 line; then break; fi
    done
    # Bound repeated failures if the audio server is down.
    if ((retries >= 3)); then
        echo 'Microphone subscription unavailable' >&2
        return 1
    fi
    sleep "$((1 << retries))"
    exec 9>>"$state.lock"
    flock -w 15 9 || return 1
    if [[ -f $state.time && $(<"$state.time") == "$token" ]] && session_is true; then
        rm -f -- "$state.events"
        start_watch "$token" "$((retries + 1))"
    fi
}

if [[ ${1:-} == watch ]]; then
    [[ ${2:-} =~ ^[0-9]{1,16}$ && ${3:-} =~ ^[0-3]$ ]] || exit 2
    watch_sources "$2" "$3"
    exit 0
fi

clock
event_time=$now
exec 9>>"$state.lock"
flock -w 15 9 || {
    echo 'Session media lock timed out' >&2; exit 1
}
case ${1:-} in
init)
    stop_watch
    rm -f -- "$state" "$state.time"
    if session_is true; then
        printf '%s\n' "$event_time" >"$state.time"
        start_watch "$event_time"
        sync_mics lock
    elif session_is false; then
        sync_mics unlock
    fi
    ;;
lock)
    if [[ -s $state.time && -p $state.events ]]; then
        if ! flock -n 6 6<>"$state.events"; then
            sync_mics lock
            exit 0
        fi
    fi
    rm -f -- "$mic_state" "$state"
    printf '%s\n' "$event_time" >"$state.time"
    start_watch "$event_time" || echo 'Cannot watch new microphones' >&2
    sync_mics lock
    pause_media
    flock -u 9
    "$voice" session-locked
    ;;
unlock)
    if ! session_is false; then
        sleep 0.2
        if ! session_is false; then
            if ! session_is true; then
                # No trustworthy session state: never unmute or replay stale media.
                rm -f -- "$state" "$state.time"
                stop_watch
                echo 'Unable to verify unlock; leaving inputs muted' >&2
            fi
            exit 0
        fi
    fi
    stop_watch
    sync_mics unlock
    [[ -f $state.time ]] || exit 0
    start=$(<"$state.time")
    rm -f -- "$state.time"
    # Do not hold the privacy lock through audio playback or a slow player.
    resume=$state.resume.$BASHPID
    if [[ -f $state ]]; then mv -- "$state" "$resume"; fi
    flock -u 9
    state=$resume
    trap 'rm -f -- "$state"' EXIT
    if [[ $start =~ ^[0-9]{1,16}$ ]] && ((event_time - 10#$start >= 1000)); then
        "$voice" session-unlocked || echo 'Welcome audio unavailable' >&2
    fi
    resume_media
    ;;
*)
    echo 'Usage: session-media.sh init|lock|unlock' >&2; exit 2
    ;;
esac
