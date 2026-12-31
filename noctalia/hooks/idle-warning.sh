#!/usr/bin/env bash
set -euo pipefail

# The screen is normally locked and off. Play the announcement even if the toast fails.
if ! timeout 3s notify-send -a IdleWarning -u critical -e -t 15000 \
    'Komputer akan mati otomatis dalam 5 menit' \
    'Gerakkan mouse atau tekan tombol untuk membatalkan.'; then
    logger -t noctalia-hooks 'idle warning: notification unavailable'
fi

exec "${BASH_SOURCE[0]%/*}/play-warning.sh" idle-warning
