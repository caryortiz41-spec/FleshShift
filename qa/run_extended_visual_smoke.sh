#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
save="$HOME/.local/share/godot/app_userdata/Fleshshift/metamorph_progress.cfg"
controls="$HOME/.local/share/godot/app_userdata/Fleshshift/metamorph_controls.cfg"
tmpdir="$(mktemp -d)"
restore() {
  if test -f "$tmpdir/progress.cfg"; then cp -p "$tmpdir/progress.cfg" "$save"; else rm -f "$save"; fi
  if test -f "$tmpdir/controls.cfg"; then cp -p "$tmpdir/controls.cfg" "$controls"; else rm -f "$controls"; fi
  rm -rf "$tmpdir"
}
trap restore EXIT
if test -f "$save"; then cp -p "$save" "$tmpdir/progress.cfg"; fi
if test -f "$controls"; then cp -p "$controls" "$tmpdir/controls.cfg"; fi
timeout 60s godot4 --path . --script res://tests/extended_corridor_visual_smoke.gd
