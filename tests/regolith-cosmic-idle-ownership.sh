#!/bin/sh
set -eu

base_commit=31306b2902140b1421749a07c99bb67781ba5ac1
control=debian/control
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

package_block() {
  source=$1
  package=$2
  awk -v package="$package" '
    $0 == "Package: " package { found = 1 }
    found { print }
    found && /^$/ { exit }
  ' "$source"
}

field_contains() {
  block=$1
  field=$2
  value=$3
  awk -v field="$field" -v value="$value" '
    $0 == field ":" || index($0, field ":") == 1 {
      in_field = 1
      if (index($0, value)) found = 1
      next
    }
    in_field && /^[^[:space:]]/ { in_field = 0 }
    in_field && index($0, value) { found = 1 }
    END { exit found ? 0 : 1 }
  ' "$block"
}

git show "$base_commit:$control" > "$tmp/base-control"
package_block "$control" regolith-sway-control-center-gnome > "$tmp/current-sway-gnome"
package_block "$tmp/base-control" regolith-sway-control-center-gnome > "$tmp/base-sway-gnome"
cmp -s "$tmp/current-sway-gnome" "$tmp/base-sway-gnome"
git show "$base_commit:usr/share/regolith/sway/config.d/60_gnome_config_keybindings" > "$tmp/base-gnome-keybindings"
cmp -s usr/share/regolith/sway/config.d/60_gnome_config_keybindings "$tmp/base-gnome-keybindings"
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

package_block "$control" regolith-sway-root-config > "$tmp/root"
field_contains "$tmp/root" Recommends 'regolith-sway-control-center-regolith | regolith-sway-control-center-gnome,'

package_block "$control" regolith-sway-cosmic-idle > "$tmp/idle"
field_contains "$tmp/idle" Depends 'cosmic-idle,'
grep -Fxq 'usr/share/regolith/sway/config.d/82_cosmic_idle' debian/regolith-sway-cosmic-idle.install
test "$(cat usr/share/regolith/sway/config.d/82_cosmic_idle)" = 'exec cosmic-idle'

package_block "$control" regolith-sway-control-center-gnome > "$tmp/sway-gnome"
field_contains "$tmp/sway-gnome" Provides 'regolith-wm-control-center'
field_contains "$tmp/sway-gnome" Conflicts 'regolith-wm-gnome, regolith-sway-control-center-regolith'
field_contains "$tmp/sway-gnome" Replaces 'regolith-wm-gnome, regolith-sway-control-center-regolith'

package_block "$control" regolith-i3-control-center-gnome > "$tmp/i3-gnome"
field_contains "$tmp/i3-gnome" Depends 'regolith-wm-config,'
field_contains "$tmp/i3-gnome" Depends 'gnome-control-center,'
field_contains "$tmp/i3-gnome" Depends 'gnome-settings-daemon'
field_contains "$tmp/i3-gnome" Provides 'regolith-wm-control-center'
field_contains "$tmp/i3-gnome" Conflicts 'regolith-wm-gnome, regolith-i3-control-center-regolith'
field_contains "$tmp/i3-gnome" Replaces 'regolith-wm-gnome, regolith-i3-control-center-regolith'

printf '%s\n' 'COSMIC idle ownership metadata is correct.'
