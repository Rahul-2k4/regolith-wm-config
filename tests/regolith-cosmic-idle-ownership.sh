#!/bin/bash
set -Eeu -o pipefail

ROOT_DIR=$(cd "$(dirname "$0")/.." && pwd)
CONTROL="$ROOT_DIR/debian/control"
ROOT_STANZA=$(awk '
    /^Package: regolith-sway-root-config$/ { in_stanza=1 }
    in_stanza { print }
    in_stanza && /^Package:/ && $2 != "regolith-sway-root-config" { exit }
' "$CONTROL")

fail() { echo "COSMIC idle ownership test: $*" >&2; exit 1; }

printf '%s\n' "$ROOT_STANZA" | grep -Fqx '  regolith-sway-gtklock,' || fail "fallback lock package is not recommended"
if printf '%s\n' "$ROOT_STANZA" | grep -Fqx '  regolith-sway-cosmic-idle,'; then
    fail "native cosmic-idle package is still a default root-config recommendation"
fi

grep -Fqx 'Package: regolith-sway-cosmic-idle' "$CONTROL" || fail "native idle package was removed instead of made explicit"
grep -Fqx '    cosmic-idle,' <(sed -n '/^Package: regolith-sway-cosmic-idle$/,/^Package:/p' "$CONTROL") || fail "native idle package no longer depends on cosmic-idle"
[ -f "$ROOT_DIR/usr/share/regolith/sway/config.d/82_cosmic_idle" ] || fail "native idle experiment config was removed"
if grep -Fqx 'exec cosmic-idle' "$ROOT_DIR/usr/share/regolith/sway/config.d/82_cosmic_idle"; then
    fail "native cosmic-idle command is still a second idle owner"
fi
[ -f "$ROOT_DIR/usr/share/regolith/sway/config.d/42_gtklock" ] || fail "fallback lock config was removed"

echo "COSMIC WM idle ownership: PASS"
