#!/usr/bin/env bash
# GPU-backed boss screenshot audit, not just headless collision checks.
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
tests=(
  heart_regent_warning_visual_smoke
  dollmaker_warning_visual_smoke
  skywhale_warning_visual_smoke
  spore_queen_warning_visual_smoke
  inverted_monarch_warning_visual_smoke
  unwritten_author_warning_visual_smoke
  clockkeeper_warning_visual_smoke
  other_self_warning_visual_smoke
  confectioner_warning_visual_smoke
  bone_cathedral_warning_visual_smoke
  smith_warning_visual_smoke
  unmaking_warning_visual_smoke
)
for t in "${tests[@]}"; do
  log="$(mktemp)"
  if timeout 35 godot4 --path . --script "res://tests/$t.gd" >"$log" 2>&1 && ! grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:|Assertion failed' "$log"; then
    printf '%s: ' "$t"
    grep 'GPU' "$log" | grep -c 'PASS' || true
  else
    echo "$t FAILED"
    tail -20 "$log"
    rm -f "$log"
    exit 1
  fi
  rm -f "$log"
done
python3 qa/verify_boss_warning_images.py
echo "ALL ${#tests[@]} BOSS RENDER SCRIPTS PASSED"
