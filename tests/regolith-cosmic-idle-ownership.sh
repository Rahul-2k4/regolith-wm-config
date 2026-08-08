#!/bin/sh
set -eu

control=debian/control

awk '
  /^Package: regolith-sway-root-config$/ { package = 1; next }
  /^Package: / { package = 0 }
  package && /^Recommends:/ { recommends = 1; next }
  package && recommends && /^[^ ]/ { recommends = 0 }
  package && recommends && /regolith-sway-cosmic-idle/ { found = 1 }
  END { exit found ? 1 : 0 }
' "$control"

grep -q '^  regolith-sway-gtklock,$' "$control"
grep -q '^Package: regolith-sway-control-center-gnome$' "$control"
grep -q '^Package: regolith-i3-control-center-gnome$' "$control"
grep -q '^Package: regolith-sway-cosmic-idle$' "$control"
grep -Eq '^[[:space:]]+cosmic-idle,$' "$control"

printf '%s\n' 'COSMIC idle ownership metadata is correct.'
