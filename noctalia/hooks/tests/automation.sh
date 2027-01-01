#!/usr/bin/env bash
# Exercise the actual hooks without touching the session, audio or power state.
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d ./.automation.XXXXXXXX)
work=$PWD/${work#./}
trap 'rm -rf -- "$work"' EXIT
export work XDG_STATE_HOME=$work XDG_RUNTIME_DIR=$work
export NOCTALIA_BATTERY_STATE=discharging NOCTALIA_BATTERY_PERCENT=5
export CLOCK_CS=10000 CAPACITY=5 POWER=true MODE=normal ROUTE=Speaker
# The hook helpers and their children must run under real Bash with inherited
# file descriptors. Only the local fixture process is ever signalled.
export LOCKED=false
# Bounded handshakes let the test observe the worker without sleeping or polling.
mkfifo "$work/updates" "$work/acks"
exec 4<>"$work/updates" 5<>"$work/acks"
pactl() {
    [[ $1 == subscribe ]] || exit 79
    trap 'echo stopped >&5; exit 0' TERM
    echo started >&5
    while builtin read -r -t 5 -u 4 update; do
        printf '%s\n' "$update"
    done
}
ack() {
    local actual
    builtin read -r -t 4 -u 5 actual && [[ $actual == "$1" ]] || {
        echo "Expected $1, got ${actual:-timeout}" >&2
        exit 1
    }
}

# Only replace the clock and sysfs reads. Keep real flock and process boundaries.
read() {
    case "$*" in
    '-r uptime _')
        local tick=$CLOCK_CS
        if [[ -e $work/deadline ]]; then
            tick=$(<"$work/deadline")
            echo $((tick + 100)) >"$work/deadline"
        fi
        printf -v uptime '%d.%02d' "$((tick / 100))" "$((tick % 100))"
        ;;
    '-r status') status=Charging ;;
    '-r capacity') capacity=$CAPACITY ;;
    *) builtin read "$@" ;;
    esac
}
sleep() {
    if [[ $1 == *.* && $1 != 0.25 && $1 != 0.2 ]]; then
        printf 'wait %s\n' "$1" >>"$work/events"
    fi
}
busctl() {
    if [[ $1 == --system ]]; then
        echo "b $POWER"; return
    fi
    case " $* " in
    *' ListNames '*) echo '{"data":[["org.mpris.MediaPlayer2.test"]]}' ;;
    *' GetNameOwner '*) echo '{"data":[":1.8"]}' ;;
    *' GetAll '*) printf '{"data":[{"PlaybackStatus":{"data":"%s"},"Metadata":{"data":{"mpris:trackid":{"data":"/track"}}}}]}\n' "$(<"$work/media")" ;;
    *' Pause '*)
        echo Paused >"$work/media"
        echo pause >>"$work/events"
        ;;
    *' Play '*)
        echo Playing >"$work/media"
        echo resume >>"$work/events"
        ;;
    *) exit 78 ;;
    esac
}

timeout() {
    if [[ $1 == -k ]]; then shift 2; fi
    shift
    case "$*" in
    'pactl get-default-sink') echo output ;;
    'pactl --format=json list sinks' | 'pactl -f json list sinks')
        if [[ -e $work/down ]]; then return 1; fi
        local left right
        builtin read -r left right <"$work/levels"
        printf '[{"index":2,"name":"output","properties":{"object.serial":"1"},"active_port":"a","ports":[{"name":"a","type":"%s"}],"mute":%s,"volume":{"l":{"value":%s},"r":{"value":%s}}}]\n' "$ROUTE" "$(<"$work/muted")" "$left" "$right"
        ;;
    'pactl set-sink-volume '*)
        echo "$4 ${5:-$4}" >"$work/levels"
        if [[ $MODE == killed && $4 == 31000 ]]; then echo restored >&5; fi
        ;;
    'pactl set-sink-mute '*) if [[ $4 == 1 ]]; then echo true; else echo false; fi >"$work/muted" ;;
    'pactl -f json list sink-inputs') echo '[]' ;;
    'pactl -f json list sources')
        printf '[{"index":1,"name":"mic","properties":{"media.class":"Audio/Source","object.serial":"%s"},"mute":%s}]\n' "${MIC_ID:-1}" "$(<"$work/mic")"
        ;;
    'pactl set-source-mute '*)
        if [[ $4 == 1 ]]; then echo true; else echo false; fi >"$work/mic"
        if [[ -e $work/added && $4 == 1 ]]; then echo muted >&5; fi
        ;;
    'pw-play '*)
        local name=${!#}
        echo "${name##*/} $(<"$work/levels") $(<"$work/muted")" >>"$work/events"
        if [[ $MODE == block ]]; then
            echo ready >"$work/ready"
            builtin read -r _ <"$work/release"
        fi
        if [[ $MODE == manual ]]; then echo '10000 11000' >"$work/levels"; fi
        if [[ $MODE == outage ]]; then touch "$work/down"; fi
        if [[ $MODE == killed || $MODE == orphan ]]; then
            echo playing >&5
            builtin read -r -t 4 -u 4 _
        fi
        [[ $MODE != fail ]]
        ;;
    'notify-send '*) echo toast >>"$work/events" ;;
    'noctalia msg status') printf '{"locked":%s}\n' "$LOCKED" ;;
    'noctalia msg media pause') echo fallback >>"$work/events" ;;
    'noctalia msg session lock-and-suspend')
        echo suspend >>"$work/events"
        [[ $MODE != retry ]]
        ;;
    'logger '*) return 0 ;;
    *)
        echo "Unexpected test command: $1" >&2; exit 78
        ;;
    esac
}
export -f timeout read sleep busctl pactl
expect() {
    diff -u <(printf '%s\n' "$@") "$work/events"
    : >"$work/events"
}
echo '31000 28000' >"$work/levels"
echo true >"$work/muted"
mkfifo "$work/ready" "$work/release"
exec 6<>"$work/ready" 7<>"$work/release"
MODE=block ./play-warning.sh wifi-enabled &
first=$!
builtin read -r -t 4 -u 6 _
./play-warning.sh wifi-enabled
./play-warning.sh bluetooth-enabled
echo release >"$work/release"
wait "$first"
exec 6>&- 7>&-
CLOCK_CS=10499 ./play-warning.sh bluetooth-disabled
CLOCK_CS=10500 ./play-warning.sh wifi-enabled
CLOCK_CS=10500 ./play-warning.sh bluetooth-enabled
expect 'wifi-enabled.wav 32768 32768 false' 'bluetooth-enabled.wav 32768 32768 false'
[[ $(<"$work/muted") == true && $(<"$work/levels") == '31000 28000' ]]

CLOCK_CS=10600 ./play-warning.sh idle-warning
CLOCK_CS=10600 ./play-warning.sh idle-warning
expect toast 'wait 4.00' 'idle-warning.wav 65536 65536 false'
CLOCK_CS=13000 ROUTE=Headphones ./play-warning.sh session-ready
expect 'session-ready.wav 31000 28000 true'
CLOCK_CS=14000 MODE=manual ./play-warning.sh logging-out
expect 'logging-out.wav 32768 32768 false'
[[ $(<"$work/levels") == '10000 11000' ]]

# The two hooks can arrive together. A failed suspend can retry, not repeat the audio.
CLOCK_CS=16000
printf 'charging\n' >"$work/noctalia-charger-state"
./battery.sh discharging &
first=$!
./battery.sh percentage
wait "$first"
expect 'battery-critical.wav 65536 65536 false' suspend
NOCTALIA_BATTERY_PERCENT=22 ./battery.sh percentage
CLOCK_CS=18000
if MODE=retry ./battery.sh percentage; then exit 1; fi
./battery.sh percentage
expect 'battery-critical.wav 65536 65536 false' suspend suspend
NOCTALIA_BATTERY_PERCENT=22 ./battery.sh percentage
CLOCK_CS=20000 MODE=fail POWER=false ./battery.sh percentage
expect 'battery-critical.wav 65536 65536 false'
[[ $(<"$work/muted") == true && $(<"$work/levels") == '10000 11000' ]]

# Duplicate lock and unlock callbacks cannot overwrite the media snapshot.
echo Playing >"$work/media"
echo false >"$work/mic"
CLOCK_CS=23000
LOCKED=true ./session-media.sh lock
ack started
LOCKED=true ./session-media.sh lock
[[ $(<"$work/mic") == true ]]
CLOCK_CS=24000
./session-media.sh unlock
ack stopped
./session-media.sh unlock
expect pause 'session-locked.wav 26214 26214 false' 'session-unlocked.wav 26214 26214 false' resume
[[ $(<"$work/mic") == false ]]
CLOCK_CS=26000 LOCKED=true ./session-media.sh lock
ack started
CLOCK_CS=26999 MIC_ID=2 ./session-media.sh unlock
ack stopped
expect pause 'session-locked.wav 26214 26214 false' resume
[[ $(<"$work/mic") == true ]]
# Fresh startup must discard stale lock and battery markers.
echo 123 >"$work/noctalia-media-resume.time"
echo stale >"$work/noctalia-media-resume"
./session-media.sh init
[[ ! -e $work/noctalia-media-resume.time && ! -e $work/noctalia-media-resume ]]
touch "$work/noctalia-battery-low" "$work/noctalia-battery-critical"
CAPACITY=80 ./battery.sh init
[[ ! -e $work/noctalia-battery-low && ! -e $work/noctalia-battery-critical ]]

# Failed state writes and a busy audio lock must not block suspend.
mkdir "$work/noctalia-battery-low" "$work/noctalia-battery-critical"
CLOCK_CS=30000 ./battery.sh percentage
expect 'battery-critical.wav 65536 65536 false' suspend
rmdir "$work/noctalia-battery-low" "$work/noctalia-battery-critical"
flock() {
    if [[ $1 == -E ]]; then return 75; fi
    command flock "$@"
}
export -f flock
CLOCK_CS=32000 ./battery.sh percentage
CLOCK_CS=32000 ./play-warning.sh idle-warning && exit 1
CLOCK_CS=32000 ./play-warning.sh idle-warning && exit 1
expect suspend toast
unset -f flock

# A hotplug event must mute the new input, and unlock must stop the watcher.
echo true >"$work/mic"
echo 35000 >"$work/deadline"
CLOCK_CS=35000 LOCKED=true ./session-media.sh lock
ack started
rm -f "$work/deadline"
touch "$work/added"
echo false >"$work/mic"
echo "Event 'new' on source #1" >&4
ack muted
[[ $(<"$work/mic") == true ]]
CLOCK_CS=35500 ./session-media.sh unlock
ack stopped
[[ $(<"$work/mic") == false && ! -p $work/noctalia-media-resume.events ]]
expect fallback 'session-locked.wav 26214 26214 false'

# Simulate an audio-server outage and then a hard kill of the test player only.
echo '31000 28000' >"$work/levels"
CLOCK_CS=38000 MODE=outage ./play-warning.sh battery-full
[[ -s $work/noctalia-warning.restore ]]
rm "$work/down"
./play-warning.sh recover
[[ $(<"$work/levels") == '31000 28000' && $(<"$work/muted") == true ]]
CLOCK_CS=41000 MODE=killed ./play-warning.sh battery-critical &
victim=$!
ack playing
kill -KILL "$victim"
wait "$victim" 2>/dev/null || [[ $? == 137 ]]
ack restored
[[ $(<"$work/levels") == '31000 28000' && $(<"$work/muted") == true ]]
expect 'battery-full.wav 65536 65536 false' 'battery-critical.wav 65536 65536 false'
# Simulate loss of the recovery worker as well: the next startup must restore
# the journal, but a second startup may not override a later user adjustment.
flock() {
    if [[ $* == '-w 30 8' ]]; then
        echo unavailable >&5; return 1
    fi
    command flock "$@"
}
export -f flock
CLOCK_CS=44000 MODE=orphan ./play-warning.sh session-ready &
victim=$!
for i in 1 2; do
    builtin read -r -t 4 -u 5 event
    case $event in
    unavailable) worker_failed=1 ;;
    playing) playing=1 ;;
    *) exit 1 ;;
    esac
done
[[ $worker_failed == 1 && $playing == 1 ]]
kill -KILL "$victim"
wait "$victim" 2>/dev/null || [[ $? == 137 ]]
unset -f flock
[[ -s $work/noctalia-warning.restore ]]
./play-warning.sh recover
[[ $(<"$work/levels") == '31000 28000' && $(<"$work/muted") == true ]]
echo '20500 21200' >"$work/levels"
./play-warning.sh recover
[[ $(<"$work/levels") == '20500 21200' && ! -e $work/noctalia-warning.restore ]]
expect 'session-ready.wav 32768 32768 false'
echo 'Hook concurrency, cooldown, power, playback and privacy checks passed'
