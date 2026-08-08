#!/bin/bash
set -Eeu -o pipefail

ROOT_DIR=$(cd "$(dirname "$0")/.." && pwd)
CONFIG="$ROOT_DIR/usr/share/regolith/sway/config.d/81_gsd_integrations"

fail() { echo "Kanshi ownership test: $*" >&2; exit 1; }

grep -Fqx "exec_always sh -c '[ \"\${XDG_CURRENT_DESKTOP:-}\" = GNOME ] && systemctl restart --user regolith-init-kanshi.service'" "$CONFIG" || \
    fail "Kanshi restart is not gated to the GNOME desktop"
if grep -Fqx 'exec_always systemctl restart --user regolith-init-kanshi.service' "$CONFIG"; then
    fail "Kanshi restart is still unconditional"
fi
grep -Fqx 'exec_always im-config -n none' "$CONFIG" || fail "input method setup changed"

echo "Kanshi ownership: PASS"
