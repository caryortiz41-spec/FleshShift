#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
# A temporary copy of the save is restored even if rendering fails.
save="$HOME/.local/share/godot/app_userdata/Fleshshift/metamorph_progress.cfg"
controls="$HOME/.local/share/godot/app_userdata/Fleshshift/metamorph_controls.cfg"
tmpdir="$(mktemp -d)"
restore() {
  if test -e "$tmpdir/progress.cfg"; then cp "$tmpdir/progress.cfg" "$save"; else rm -f "$save"; fi
  if test -e "$tmpdir/controls.cfg"; then cp "$tmpdir/controls.cfg" "$controls"; else rm -f "$controls"; fi
  rm -rf "$tmpdir"
}
trap restore EXIT
if test -f "$save"; then cp "$save" "$tmpdir/progress.cfg"; fi
if test -f "$controls"; then cp "$controls" "$tmpdir/controls.cfg"; fi
timeout 75s godot4 --path . --script res://tests/visual_smoke.gd
