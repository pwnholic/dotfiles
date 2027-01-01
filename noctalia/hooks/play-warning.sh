#!/usr/bin/env bash
# Serialize announcements and leave a recovery record before touching a speaker.
set -euo pipefail
umask 077
runtime=${XDG_RUNTIME_DIR:?}/noctalia-warning
journal=$runtime.restore
quiet_cs=500
repeat_cs=1500

clock() {
    local uptime
    read -r uptime _ </proc/uptime
    now=$((10#${uptime/./}))
}

recent() {
    local stamp
    [[ -s $1 ]] && read -r stamp <"$1" && [[ $stamp =~ ^[0-9]{1,16}$ ]] || return 1
    elapsed=$((now - 10#$stamp))
    ((elapsed >= 0 && elapsed < $2))
}

# A blocked player must not swallow the five-minute visual warning. Noctalia
# already owns the corresponding battery toasts, even while DND is active.
idle_notice() (
    exec 7>>"$runtime.notice.lock"
    flock -n 7 || exit 0
    clock
    if recent "$runtime.notice" 1500; then exit 0; fi
    if timeout -k 1s 3s notify-send -a IdleWarning -u critical -e -t 15000 \
        'Komputer akan mati otomatis dalam 5 menit' \
        'Gerakkan mouse atau tekan tombol untuk membatalkan.'; then
        printf '%s\n' "$now" >"$runtime.notice"
    else
        echo 'Idle notification unavailable' >&2
    fi
)

pa() { timeout -k 1s 2s pactl "$@"; }
play() { timeout -k 1s 8s pw-play --media-role Notification "$@" "$clip"; }

# Only touch a positively identified speaker. Never boost a monitor, headset,
# Bluetooth device or an unidentified route. Preserve the channel order.
speaker_snapshot() {
    pa --format=json list sinks | jq -r --arg name "$1" '
        .[] | select(.name == $name and (.name | startswith("bluez") | not))
        | .active_port as $port
        | select(($port | type) == "string" and any(.ports[]?; .name == $port and .type == "Speaker"))
        | select(.properties["object.serial"] != null and (.mute | type) == "boolean" and (.volume | length) > 0)
        | select(all(.volume[]; (.value | type) == "number"))
        | [.properties["object.serial"], $port, .mute, .volume[].value] | @tsv'
}

# Descriptor 8 protects the snapshot, the temporary volume and its rollback.
# A failed pactl query is retryable. A different device or manual change is not.
restore() {
    local sink target current channel
    local -a saved values
    [[ -s $journal ]] || return 0
    IFS=$'\t' read -r -a saved <"$journal" || return 1
    ((${#saved[@]} >= 6)) || return 1
    sink=${saved[0]}
    target=${saved[1]}
    saved=("${saved[@]:2}")
    [[ $target =~ ^[0-9]+$ ]] || return 1
    current=$(speaker_snapshot "$sink") || return 1
    IFS=$'\t' read -r -a values <<<"$current"
    if [[ ${#values[@]} == "${#saved[@]}" && ${values[0]:-} == "${saved[0]}" && ${values[1]:-} == "${saved[1]}" ]]; then
        if [[ ${saved[2]} == true && ${values[2]} == false ]]; then
            pa set-sink-mute "$sink" 1 || return 1
        fi
        for channel in "${values[@]:3}"; do
            if [[ $channel != "$target" ]]; then
                rm -f -- "$journal"
                return 0
            fi
        done
        for channel in "${saved[@]:3}"; do [[ $channel =~ ^[0-9]+$ ]] || return 1; done
        pa set-sink-volume "$sink" "${saved[@]:3}" || return 1
    fi
    rm -f -- "$journal"
}

# A helper waiting on the lock survives SIGKILL of the player alone. When the
# whole process group dies, startup or the next hook picks up the same journal.
recover() {
    exec 8>>"$runtime.lock"
    flock -w 30 8 || return 1
    restore && return 0
    sleep 0.25
    restore || {
        echo 'Speaker recovery deferred until next hook' >&2; return 1
    }
}

finish() {
    trap '' HUP INT TERM
    restore || echo 'Speaker restore pending' >&2
    clock
    printf '%s\n' "$now" >"$runtime.last"
    printf '%s\n' "$now" >"$runtime.$event"
}

if [[ ${1:-} == recover ]]; then
    if [[ -s $journal ]]; then recover; fi
    exit 0
fi
if [[ ${1:-} == power-profile ]]; then
    profile=${NOCTALIA_POWER_PROFILE:-}
    case $profile in
    performance | balanced | power-saver) ;;
    *) exit 0 ;;
    esac
    [[ $profile != "${NOCTALIA_POWER_PROFILE_PREVIOUS:-}" ]] || exit 0
    set -- "profile-$profile"
fi

event=${1:-}
case $event in
idle-warning | battery-low | battery-critical | battery-full) percent=100 ;;
session-locked | session-unlocked | profile-performance | profile-balanced | profile-power-saver) percent=40 ;;
logging-out | rebooting | shutting-down | session-ready | bluetooth-enabled | bluetooth-disabled | wifi-enabled | wifi-disabled) percent=50 ;;
charger-connected | charger-at-limit | charger-disconnected) percent=50 ;;
*)
    echo 'Usage: play-warning.sh CLIP (without .wav)' >&2; exit 2
    ;;
esac
if [[ $event == idle-warning ]]; then idle_notice || echo 'Cannot deliver idle notice' >&2; fi
clip="${BASH_SOURCE[0]%/*}/../audio/$event.wav"
[[ -r $clip ]] || {
    echo "Missing recording: $event" >&2; exit 1
}

# Drop routine bursts. Important events can wait; never delay critical suspend
# for a long audio queue. A busy player cannot suppress native battery toasts.
case $event in
battery-critical) wait_seconds=3 ;;
battery-low | battery-full | idle-warning) wait_seconds=9 ;;
*) wait_seconds=0 ;;
esac
exec 8>>"$runtime.lock"
flock -E 75 -w "$wait_seconds" 8 || {
    result=$?
    if ((result == 75 && wait_seconds == 0)); then exit 0; fi
    echo "Cannot acquire notification lock: $event" >&2
    exit "$result"
}
restore || echo 'Speaker unavailable; keeping system volume' >&2
clock
if recent "$runtime.$event" "$repeat_cs"; then exit 0; fi
if recent "$runtime.last" "$quiet_cs"; then
    if ((wait_seconds == 0)); then exit 0; fi
    remaining=$((quiet_cs - elapsed))
    printf -v delay '%d.%02d' "$((remaining / 100))" "$((remaining % 100))"
    LC_ALL=C sleep "$delay"
fi

# Claim before playback too: SIGKILL cannot run the normal completion trap.
clock
printf '%s\n' "$now" >"$runtime.$event" || echo 'Cannot save warning timestamp' >&2
trap finish EXIT
trap 'exit 1' HUP INT TERM
if ! sink=$(pa get-default-sink); then
    play
elif [[ -s $journal ]] || ! snapshot=$(speaker_snapshot "$sink") || [[ -z $snapshot ]]; then
    play --target "$sink"
else
    IFS=$'\t' read -r -a saved <<<"$snapshot"
    target=$((65536 * percent / 100))
    if ! printf '%s\t%s\t%s\n' "$sink" "$target" "$snapshot" >"$journal.tmp" || ! mv -f -- "$journal.tmp" "$journal"; then
        echo 'Cannot save speaker settings; keeping system volume' >&2
        play --target "$sink"
        exit 0
    fi
    "$0" recover 8>&- 9>&- </dev/null >/dev/null &
    pa set-sink-volume "$sink" "$target"
    if [[ ${saved[2]} == true ]]; then pa set-sink-mute "$sink" 0; fi
    play --target "$sink" --volume 1.0
fi
