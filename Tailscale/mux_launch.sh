#!/bin/sh
# HELP: Tailscale
# ICON: tailscale
# GRID: Tailscale

# shellcheck source=/dev/null
. /opt/muos/script/var/retro.sh

SETUP_APP "muxterm" ""

# -----------------------------------------------------------------------------

APP_DIR="$1"
[ -n "$APP_DIR" ] || APP_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)

# MustardOS 2612 moved muxterm into module/; 2606 keeps it directly in frontend/
for MUXTERM in /opt/muos/frontend/module/muxterm /opt/muos/frontend/muxterm; do
	[ -x "$MUXTERM" ] && exec "$MUXTERM" -- sh "$APP_DIR/menu.sh"
done

printf 'Mustard Terminal (muxterm) was not found\n' >&2
exit 127
