#!/usr/bin/env bash
# Phase-safe combat integration across all 16 forms and major boss transitions.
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
  all_morphs_stage_combat_smoke
  area_attack_boss_immunity
  projectile_boss_immunity
  signature_projectile_boss_immunity
  wolf_pounce_boss_immunity
  wolf_pounce_combat
  all_form_super_boss_immunity
  combat_super_recovery
  signature_basic_attacks
  armored_signature_counterplay
  lingering_attack_boss_immunity
  real_boss_phase_damage_audit
  gravity_well_combat
  molten_impact_combat
  phoenix_feather_combat
  leviathan_pressure_combat
  spore_pod_combat
  ink_fissure_combat
  bone_spike_wave_combat
  attack_effect_lifetime_audit
  concurrent_morph_combat_stress
  campaign_combat_impact_audit
)
for t in "${tests[@]}"; do
  log="$(mktemp)"
  if timeout 24 godot4 --headless --path . --script "res://tests/$t.gd" >"$log" 2>&1 && ! grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:|Assertion failed' "$log"; then
    echo "$t PASS"
  else
    echo "$t FAIL"
    tail -20 "$log"
    rm -f "$log"
    exit 1
  fi
  rm -f "$log"
done
echo "ALL ${#tests[@]} MORPH / BOSS PHASE COMBAT TESTS PASSED"
