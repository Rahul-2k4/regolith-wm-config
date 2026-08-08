#!/bin/sh
set -eu

sway_config=etc/regolith/sway/config
ilia_config=usr/share/regolith/sway/config.d/20_ilia

check_lookup() {
  file=$1
  variable=$2
  resource=$3
  fallback=$4
  expected="set_from_resource $variable $resource $fallback"
  grep -Fqx "$expected" "$file"
}

check_lookup "$sway_config" '$focused.color.child_border' \
  wm.client.focused.color.child_border '"#002b36"'
check_lookup "$sway_config" '$focused_inactive.color.child_border' \
  wm.client.focused_inactive.color.child_border '"#002b36"'
check_lookup "$sway_config" '$unfocused.color.child_border' \
  wm.client.unfocused.color.child_border '"#002b36"'
check_lookup "$sway_config" '$urgent.color.child_border' \
  wm.client.urgent.color.child_border '"#002b36"'
check_lookup "$ilia_config" '$ilia.stylesheet' ilia.stylesheet /usr/share/regolith-look/default/ilia.css

printf '%s\n' 'Sway look-resource fallbacks are safe.'
