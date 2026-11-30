#!/usr/bin/env bash
# Boss warning geometry and presentation regression with save preservation.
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
  heart_regent_warning_boundaries
  heart_regent_dodge_counterplay
  dollmaker_warning_geometry
  dollmaker_dodge_damage_regression
  skywhale_warning_geometry
  skywhale_dodge_damage_regression
  confectioner_warning_geometry
  smith_attack_warning_geometry
  unmaking_warning_geometry
  unmaking_dodge_damage_regression
  bone_cathedral_warning_geometry
  bone_cathedral_dodge_damage_regression
  spore_queen_warning_geometry
  spore_queen_dodge_damage_regression
  inverted_monarch_warning_geometry
  inverted_monarch_dodge_damage_regression
  unwritten_author_warning_geometry
  unwritten_author_dodge_damage_regression
  clockkeeper_warning_geometry
  clockkeeper_dodge_damage_regression
  other_self_warning_geometry
  other_self_dodge_damage_regression
  smith_hammer_stagger_counterplay
  first_smith_dodge_damage_regression
  confectioner_shell_crack_counterplay
  confectioner_dodge_damage_regression
  boss_death_dissolve_regression
  void_creature_animation
  forge_creature_animation
  boss_telegraph_fairness
  boss_movement
  campaign_flow
  campaign_checkpoints
  boss_retry_after_respawn
  boss_retry_early_worlds
  title_chapter_select_regression
)
for t in "${tests[@]}"; do
  log="$(mktemp)"
  if timeout 24 godot4 --headless --path . --script "res://tests/$t.gd" >"$log" 2>&1 && ! grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:|Assertion failed' "$log"; then
    echo "$t PASS"
  else
    echo "$t FAIL"
    tail -18 "$log"
    rm -f "$log"
    exit 1
  fi
  rm -f "$log"
done
echo "ALL ${#tests[@]} BOSS / CAMPAIGN COMBAT CHECKS PASS"
