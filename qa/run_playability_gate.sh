#!/usr/bin/env bash
# Full repeatable gameplay gate; optional full GPU captures with --visual.
set -euo pipefail
cd "$(dirname "$0")/.."
show_visual=false
if [[ "${1:-}" == "--visual" ]]; then
  show_visual=true
elif [[ $# -ne 0 ]]; then
  echo "Usage: $0 [--visual]" >&2
  exit 2
fi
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
echo "=== Godot import and GDScript compilation ==="
timeout 75 godot4 --headless --path . --editor --quit >"$tmp/import.log" 2>&1
if grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:' "$tmp/import.log"; then
  tail -50 "$tmp/import.log"
  exit 1
fi
echo "IMPORT PASS"
echo "=== Twelve boss warnings, animation and campaign ==="
qa/run_boss_warning_audit.sh
echo "=== Sixteen morphs, supers, phases and stress ==="
qa/run_boss_phase_combat_audit.sh
echo "=== Optional actual GPU scene captures ==="
if $show_visual; then
  if [[ -z "${DISPLAY:-}" ]]; then
    echo "DISPLAY must be set for --visual (e.g., DISPLAY=:0)." >&2
    exit 2
  fi
  qa/run_boss_visual_audit.sh
  qa/run_all_morph_visual_smoke.sh
else
  echo "GPU renders skipped. Run with DISPLAY=:0 and --visual to include."
fi
echo "ALL REQUESTED PLAYABILITY GATES PASSED"
