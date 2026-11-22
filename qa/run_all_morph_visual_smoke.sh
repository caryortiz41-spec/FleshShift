#!/usr/bin/env bash
# Reproducible screenshot audit with save/controls restored on exit.
set -euo pipefail
cd "$(dirname "$0")/.."
save="$HOME/.local/share/godot/app_userdata/Fleshshift/metamorph_progress.cfg"
controls="$HOME/.local/share/godot/app_userdata/Fleshshift/metamorph_controls.cfg"
tmp="$(mktemp -d)"
restore() {
  if test -f "$tmp/save"; then cp -p "$tmp/save" "$save"; else rm -f "$save"; fi
  if test -f "$tmp/controls"; then cp -p "$tmp/controls" "$controls"; else rm -f "$controls"; fi
  rm -rf "$tmp"
}
trap restore EXIT
test ! -f "$save" || cp -p "$save" "$tmp/save"
test ! -f "$controls" || cp -p "$controls" "$tmp/controls"
timeout 100 godot4 --path . --script res://tests/all_morphs_visual_smoke.gd
