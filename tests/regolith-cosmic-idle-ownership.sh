#!/bin/sh
set -eu

control=debian/control
base=f7120d9007f4f0de0ff668475843a872507bcb16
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

package_block "$control" regolith-sway-cosmic-idle > "$tmp/idle"
grep -q '^Depends:' "$tmp/idle"
grep -Eq '^[[:space:]]+cosmic-idle,$' "$tmp/idle"
grep -Fxq 'usr/share/regolith/sway/config.d/82_cosmic_idle' debian/regolith-sway-cosmic-idle.install
test "$(cat usr/share/regolith/sway/config.d/82_cosmic_idle)" = 'exec cosmic-idle'

git show "$base:debian/control" > "$tmp/base-control"
for package in regolith-sway-control-center-gnome regolith-i3-control-center-gnome; do
  package_block "$control" "$package" > "$tmp/current-$package"
  package_block "$tmp/base-control" "$package" > "$tmp/base-$package"
  cmp -s "$tmp/current-$package" "$tmp/base-$package"
done

printf '%s\n' 'COSMIC idle ownership metadata is correct.'
