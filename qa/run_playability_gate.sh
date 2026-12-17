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
echo "=== Campaign traversability, checkpoint healing and boss-entry ordering ==="
for t in expanded_route_traversal_audit checkpoint_balance_audit expanded_checkpoint_save boss_checkpoint_approach; do
  log="$tmp/$t.log"
  if ! timeout 45 godot4 --headless --path . --script "res://tests/$t.gd" >"$log" 2>&1; then
    echo "$t FAILED"
    tail -40 "$log"
    exit 1
  fi
  if grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:|Assertion failed' "$log"; then
    echo "$t FAILED"
    tail -40 "$log"
    exit 1
  fi
  case "$t" in
    expanded_route_traversal_audit) test "$(grep -c 'FLOOR GAPS WITHIN HUMAN JUMP' "$log")" -eq 11 ;;
    checkpoint_balance_audit) test "$(grep -c 'TWO 20% HEALS, NO REPEAT' "$log")" -eq 12 ;;
    expanded_checkpoint_save) grep -q 'ALL TWELVE EXTENDED WORLDS PERSIST NEW CHECKPOINT INDEXES: PASS' "$log" ;;
    boss_checkpoint_approach) test "$(grep -c 'FINAL CHECKPOINT SAVES BEFORE BOSS INTRO' "$log")" -eq 9 ;;
  esac || { echo "$t did not report complete expected coverage"; tail -40 "$log"; exit 1; }
  echo "$t PASS"
done
echo "ALL FOUR CAMPAIGN ROUTE / CHECKPOINT READINESS AUDITS PASSED"
echo "=== Sixteen morphs, supers, phases and stress ==="
qa/run_boss_phase_combat_audit.sh
echo "=== Corridor encounter telegraphs and collision ==="
for t in encounter_hazard_warning_geometry expanded_encounter_hazards encounter_spawn_spacing_regression expanded_projectile_lifetime expanded_ranged_enemy_integration ranged_enemy_release_animation upper_ocean_electric_bolts upper_ocean_jelly_integration expanded_vein_projectile_lifetime living_art_audit living_backdrop_extension_audit living_depth_continuity_audit living_platform_finish_audit living_foreground_hero_art_audit living_gate_visual_safety living_painted_seam_blend_audit living_cinematic_lighting_audit heart_regent_awakening_audit toybox_patchwork_visual_audit toybox_ghost_train_visual_audit dollmaker_curtain_reveal_audit dollmaker_arena_containment toybox_ocean_backdrop_coverage ocean_abyssal_garden_audit ocean_ruined_ledges_audit extended_corridor_gap_diagnostic all_biome_identity_audit biome_checkpoint_identity mutation_pickup_aura_regression mutation_unlock_reveal_regression checkpoint_feedback_regression respawn_combat_state_regression environment_presentation_regression chapter_completion_art_regression ocean_jelly_discharge_recovery bone_skull_jaw_interrupt bone_skull_stationary_rain_warning bone_enemy_hit_recoil sugar_blast_warning_geometry sugar_cupcake_swept_chomp sugar_enemy_hit_recoil clockwork_enemy_hit_recoil clockwork_stationary_bolt_warning spore_enemy_hit_recoil spore_spitter_stationary_aim super_visual_reach_accuracy super_visual_cast_persistence all_super_audio_cues impact_tier_feedback crowded_impact_fx_stress dense_impact_readability living_warning_recoil_anchor human_dodge_counterattack_window human_combat_animation_polish living_enemy_hit_recoil living_recoil_tissue_audit living_leaper_prejump_warning toybox_enemy_hit_recoil toybox_character_silhouette_audit toybox_checkpoint_gateway_art_audit toybox_soldier_strike_warning ocean_enemy_hit_recoil ocean_barracuda_committed_aim gravity_sentry_hit_wobble gravity_sentry_stationary_charge forge_furnace_hit_recoil forge_sentry_stationary_strike_warning library_wraith_hit_recoil library_wraith_stationary_volley void_fragment_hit_recoil void_reality_rip_stationary_warning mirror_enemy_hit_fracture mirror_enemy_stable_strike_warning; do
  log="$tmp/$t.log"
  timeout 30 godot4 --headless --path . --script "res://tests/$t.gd" >"$log" 2>&1
  if grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:|Assertion failed' "$log"; then
    tail -25 "$log"
    exit 1
  fi
  echo "$t PASS"
done
echo "=== Optional actual GPU scene captures ==="
if $show_visual; then
  if [[ -z "${DISPLAY:-}" ]]; then
    echo "DISPLAY must be set for --visual (e.g., DISPLAY=:0)." >&2
    exit 2
  fi
  timeout 40 godot4 --path . --script res://tests/human_combat_animation_visual.gd >"$tmp/human_combat_animation_visual.log" 2>&1
  if grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:|Assertion failed' "$tmp/human_combat_animation_visual.log"; then
    tail -25 "$tmp/human_combat_animation_visual.log"
    exit 1
  fi
  grep 'GPU HUMAN MORNING-STAR EARLY/MID/LATE POSES: PASS' "$tmp/human_combat_animation_visual.log"
  grep 'GPU HUMAN DODGE TRAIL AND IMMUNITY END: PASS' "$tmp/human_combat_animation_visual.log"
  timeout 40 godot4 --path . --script res://tests/boss_death_dissolve_visual.gd >"$tmp/boss_death_dissolve_visual.log" 2>&1
  if grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:|Assertion failed' "$tmp/boss_death_dissolve_visual.log"; then
    tail -25 "$tmp/boss_death_dissolve_visual.log"
    exit 1
  fi
  grep 'BOSS DEATH DISSOLUTION GPU EARLY/MID/LATE MOTION: PASS' "$tmp/boss_death_dissolve_visual.log"
  timeout 100 godot4 --path . --script res://tests/environment_presentation_gpu.gd >"$tmp/environment_presentation_gpu.log" 2>&1
  if grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:|Assertion failed' "$tmp/environment_presentation_gpu.log"; then
    tail -30 "$tmp/environment_presentation_gpu.log"
    exit 1
  fi
  grep 'ALL 12 WORLD GPU ATMOSPHERE LAYERS: PASS' "$tmp/environment_presentation_gpu.log"
  timeout 75 godot4 --path . --script res://tests/toybox_ocean_backdrop_visual.gd >"$tmp/toybox_ocean_backdrop_visual.log" 2>&1
  if grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:|Assertion failed' "$tmp/toybox_ocean_backdrop_visual.log"; then
    tail -30 "$tmp/toybox_ocean_backdrop_visual.log"
    exit 1
  fi
  grep 'OCEAN_SEABED GPU ART COVERAGE' "$tmp/toybox_ocean_backdrop_visual.log"
  timeout 55 godot4 --path . --script res://tests/chapter_completion_art_visual.gd >"$tmp/chapter_completion_art_visual.log" 2>&1
  if grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:|Assertion failed' "$tmp/chapter_completion_art_visual.log"; then
    tail -25 "$tmp/chapter_completion_art_visual.log"
    exit 1
  fi
  grep 'CHAPTER COMPLETION FRAME GPU VISIBILITY AND ANIMATION: PASS' "$tmp/chapter_completion_art_visual.log"
  grep 'CHAPTER COMPLETION PALETTE VARIATION GPU: PASS' "$tmp/chapter_completion_art_visual.log"
  timeout 55 godot4 --path . --script res://tests/living_completion_visual.gd >"$tmp/living_completion_visual.log" 2>&1
  if grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:|Assertion failed' "$tmp/living_completion_visual.log"; then
    tail -25 "$tmp/living_completion_visual.log"
    exit 1
  fi
  grep 'LIVING WORLD COMPLETION GPU DECORATIVE MOTION: PASS' "$tmp/living_completion_visual.log"
  timeout 65 godot4 --path . --script res://tests/biome_checkpoint_visual.gd >"$tmp/biome_checkpoint_visual.log" 2>&1
  if grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:|Assertion failed' "$tmp/biome_checkpoint_visual.log"; then
    tail -25 "$tmp/biome_checkpoint_visual.log"
    exit 1
  fi
  grep 'ALL NINE CHECKPOINT GPU IDENTITIES: PASS' "$tmp/biome_checkpoint_visual.log"
  timeout 85 godot4 --path . --script res://tests/mutation_pickup_aura_visual.gd >"$tmp/mutation_pickup_aura_visual.log" 2>&1
  if grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:|Assertion failed' "$tmp/mutation_pickup_aura_visual.log"; then
    tail -25 "$tmp/mutation_pickup_aura_visual.log"
    exit 1
  fi
  grep 'ALL TWELVE PICKUP GPU VISUAL TESTS: PASS' "$tmp/mutation_pickup_aura_visual.log"
  timeout 45 godot4 --path . --script res://tests/mutation_unlock_reveal_visual.gd >"$tmp/mutation_unlock_reveal_visual.log" 2>&1
  if grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:|Assertion failed' "$tmp/mutation_unlock_reveal_visual.log"; then
    tail -25 "$tmp/mutation_unlock_reveal_visual.log"
    exit 1
  fi
  grep 'GPU REVEAL READABILITY AND ANIMATED EMBLEM: PASS' "$tmp/mutation_unlock_reveal_visual.log"
  grep 'GPU UNIQUE MUTATION COLOR AND NAME: PASS' "$tmp/mutation_unlock_reveal_visual.log"
  timeout 60 godot4 --path . --script res://tests/checkpoint_feedback_visual.gd >"$tmp/checkpoint_feedback_visual.log" 2>&1
  if grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:|Assertion failed' "$tmp/checkpoint_feedback_visual.log"; then
    tail -25 "$tmp/checkpoint_feedback_visual.log"
    exit 1
  fi
  grep 'GPU CHECKPOINT SAVE AND RECOVERY VISUAL MOTION: PASS' "$tmp/checkpoint_feedback_visual.log"
  qa/run_boss_visual_audit.sh
  qa/run_all_morph_visual_smoke.sh
  timeout 35 godot4 --path . --script res://tests/encounter_hazard_visual_smoke.gd >"$tmp/corridor_visual.log" 2>&1
  if grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:|Assertion failed' "$tmp/corridor_visual.log"; then
    tail -25 "$tmp/corridor_visual.log"
    exit 1
  fi
  grep 'GPU RENDER: PASS' "$tmp/corridor_visual.log"
  timeout 35 godot4 --path . --script res://tests/ranged_enemy_release_visual_smoke.gd >"$tmp/ranged_visual.log" 2>&1
  if grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:|Assertion failed' "$tmp/ranged_visual.log"; then
    tail -25 "$tmp/ranged_visual.log"
    exit 1
  fi
  grep 'GPU RENDER: PASS' "$tmp/ranged_visual.log"
  timeout 35 godot4 --path . --script res://tests/living_backdrop_extension_visual_smoke.gd >"$tmp/living_extension_visual.log" 2>&1
  if grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:|Assertion failed' "$tmp/living_extension_visual.log"; then
    tail -25 "$tmp/living_extension_visual.log"
    exit 1
  fi
  grep 'GPU RENDER: PASS' "$tmp/living_extension_visual.log"
  timeout 35 godot4 --path . --script res://tests/ocean_jelly_discharge_visual_smoke.gd >"$tmp/jelly_discharge_visual.log" 2>&1
  if grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:|Assertion failed' "$tmp/jelly_discharge_visual.log"; then
    tail -25 "$tmp/jelly_discharge_visual.log"
    exit 1
  fi
  grep 'GPU RENDER: PASS' "$tmp/jelly_discharge_visual.log"
  timeout 35 godot4 --path . --script res://tests/extended_pit_rim_visual_smoke.gd >"$tmp/pit_rim_visual.log" 2>&1
  if grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:|Assertion failed' "$tmp/pit_rim_visual.log"; then
    tail -25 "$tmp/pit_rim_visual.log"
    exit 1
  fi
  grep 'GPU RENDER: PASS' "$tmp/pit_rim_visual.log"
  timeout 35 godot4 --path . --script res://tests/distinct_corridor_silhouettes_visual_smoke.gd >"$tmp/distinct_corridors_visual.log" 2>&1
  if grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:|Assertion failed' "$tmp/distinct_corridors_visual.log"; then
    tail -25 "$tmp/distinct_corridors_visual.log"
    exit 1
  fi
  grep 'GPU RENDER: PASS' "$tmp/distinct_corridors_visual.log"
  timeout 40 godot4 --path . --script res://tests/organic_toy_clockwork_corridors_visual_smoke.gd >"$tmp/organic_toy_clockwork_visual.log" 2>&1
  if grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:|Assertion failed' "$tmp/organic_toy_clockwork_visual.log"; then
    tail -25 "$tmp/organic_toy_clockwork_visual.log"
    exit 1
  fi
  grep 'GPU RENDER: PASS' "$tmp/organic_toy_clockwork_visual.log"
  timeout 45 godot4 --path . --script res://tests/library_sugar_graveyard_forge_corridors_visual_smoke.gd >"$tmp/four_worlds_visual.log" 2>&1
  if grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:|Assertion failed' "$tmp/four_worlds_visual.log"; then
    tail -25 "$tmp/four_worlds_visual.log"
    exit 1
  fi
  grep 'GPU RENDER: PASS' "$tmp/four_worlds_visual.log"
  timeout 35 godot4 --path . --script res://tests/bone_skull_jaw_visual_smoke.gd >"$tmp/bone_skull_visual.log" 2>&1
  if grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:|Assertion failed' "$tmp/bone_skull_visual.log"; then
    tail -25 "$tmp/bone_skull_visual.log"
    exit 1
  fi
  grep 'GPU FRAME: PASS' "$tmp/bone_skull_visual.log"
  timeout 35 godot4 --path . --script res://tests/sugar_blast_warning_visual_smoke.gd >"$tmp/sugar_blast_visual.log" 2>&1
  if grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:|Assertion failed' "$tmp/sugar_blast_visual.log"; then
    tail -25 "$tmp/sugar_blast_visual.log"
    exit 1
  fi
  grep 'GPU RENDER: PASS' "$tmp/sugar_blast_visual.log"
  timeout 35 godot4 --path . --script res://tests/super_visual_reach_smoke.gd >"$tmp/super_reach_visual.log" 2>&1
  if grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:|Assertion failed' "$tmp/super_reach_visual.log"; then
    tail -25 "$tmp/super_reach_visual.log"
    exit 1
  fi
  grep 'ACTUAL RENDER: PASS' "$tmp/super_reach_visual.log"
  timeout 55 godot4 --path . --script res://tests/super_signature_motion_audit.gd >"$tmp/super_motion_visual.log" 2>&1
  if grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:|Assertion failed' "$tmp/super_motion_visual.log"; then
    tail -25 "$tmp/super_motion_visual.log"
    exit 1
  fi
  grep 'SUPER ANIMATIONS HAVE VISIBLE TEMPORAL MOTION' "$tmp/super_motion_visual.log"
  timeout 35 godot4 --path . --script res://tests/super_audio_display_smoke.gd >"$tmp/super_audio_display.log" 2>&1
  if grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:|Assertion failed' "$tmp/super_audio_display.log"; then
    tail -25 "$tmp/super_audio_display.log"
    exit 1
  fi
  grep -c 'DISPLAY AUDIO SUPER.*PASS' "$tmp/super_audio_display.log"
  timeout 35 godot4 --path . --script res://tests/impact_tier_visual_smoke.gd >"$tmp/impact_tier_visual.log" 2>&1
  if grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:|Assertion failed' "$tmp/impact_tier_visual.log"; then
    tail -25 "$tmp/impact_tier_visual.log"
    exit 1
  fi
  grep 'REAL GPU RENDER: PASS' "$tmp/impact_tier_visual.log"
  timeout 45 godot4 --path . --script res://tests/living_enemy_hit_recoil_visual.gd >"$tmp/living_recoil_visual.log" 2>&1
  if grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:|Assertion failed' "$tmp/living_recoil_visual.log"; then
    tail -25 "$tmp/living_recoil_visual.log"
    exit 1
  fi
  grep 'RECOIL GPU FRAME: PASS' "$tmp/living_recoil_visual.log"
  timeout 40 godot4 --path . --script res://tests/living_warning_recoil_visual.gd >"$tmp/living_warning_anchor_visual.log" 2>&1
  if grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:|Assertion failed|ObjectDB instances were leaked' "$tmp/living_warning_anchor_visual.log"; then
    tail -25 "$tmp/living_warning_anchor_visual.log"
    exit 1
  fi
  grep 'ANCHORED WARNING GPU FRAME: PASS' "$tmp/living_warning_anchor_visual.log"
  timeout 40 godot4 --path . --script res://tests/toybox_hit_recoil_visual.gd >"$tmp/toybox_recoil_visual.log" 2>&1
  if grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:|Assertion failed' "$tmp/toybox_recoil_visual.log"; then
    tail -25 "$tmp/toybox_recoil_visual.log"
    exit 1
  fi
  grep 'RECOIL GPU FRAME: PASS' "$tmp/toybox_recoil_visual.log"
  for world in gravity forge; do
    test_script="gravity_sentry_hit_wobble_visual"
    if [[ "$world" == "forge" ]]; then test_script="forge_furnace_hit_recoil_visual"; fi
    timeout 40 godot4 --path . --script "res://tests/$test_script.gd" >"$tmp/$world-hit-visual.log" 2>&1
    if grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:|Assertion failed' "$tmp/$world-hit-visual.log"; then
      tail -25 "$tmp/$world-hit-visual.log"
      exit 1
    fi
    grep 'HIT POSE GPU RENDER: PASS' "$tmp/$world-hit-visual.log"
  done
  timeout 40 godot4 --path . --script res://tests/library_wraith_hit_recoil_visual.gd >"$tmp/library-hit-visual.log" 2>&1
  if grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:|Assertion failed' "$tmp/library-hit-visual.log"; then
    tail -25 "$tmp/library-hit-visual.log"
    exit 1
  fi
  grep 'HIT POSE GPU RENDER: PASS' "$tmp/library-hit-visual.log"
  timeout 40 godot4 --path . --script res://tests/void_fragment_hit_recoil_visual.gd >"$tmp/void-hit-visual.log" 2>&1
  if grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:|Assertion failed' "$tmp/void-hit-visual.log"; then
    tail -25 "$tmp/void-hit-visual.log"
    exit 1
  fi
  grep 'HIT POSE GPU RENDER: PASS' "$tmp/void-hit-visual.log"
  timeout 40 godot4 --path . --script res://tests/mirror_enemy_hit_fracture_visual.gd >"$tmp/mirror-hit-visual.log" 2>&1
  if grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:|Assertion failed' "$tmp/mirror-hit-visual.log"; then
    tail -25 "$tmp/mirror-hit-visual.log"
    exit 1
  fi
  grep 'HIT POSE GPU RENDER: PASS' "$tmp/mirror-hit-visual.log"
  timeout 55 godot4 --path . --script res://tests/crowded_live_gpu_combat.gd >"$tmp/crowded_live_gpu.log" 2>&1
  if grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:|Assertion failed|ObjectDB instances were leaked' "$tmp/crowded_live_gpu.log"; then
    tail -25 "$tmp/crowded_live_gpu.log"
    exit 1
  fi
  grep 'CROWDED GPU COMBAT EFFECTS RELEASE CLEANLY: PASS' "$tmp/crowded_live_gpu.log"
  timeout 70 godot4 --path . --script res://tests/crowded_real_ai_gpu_combat.gd >"$tmp/crowded_real_ai_gpu.log" 2>&1
  if grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:|Assertion failed|ObjectDB instances were leaked' "$tmp/crowded_real_ai_gpu.log"; then
    tail -30 "$tmp/crowded_real_ai_gpu.log"
    exit 1
  fi
  grep 'REAL ENEMY AI, ACTUAL ATTACK WARNINGS AND SUPER HIT CONFIRMED: PASS' "$tmp/crowded_real_ai_gpu.log"
  timeout 70 godot4 --path . --script res://tests/crowded_moving_ai_gpu_combat.gd >"$tmp/crowded_moving_ai_gpu.log" 2>&1
  if grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:|Assertion failed|ObjectDB instances were leaked' "$tmp/crowded_moving_ai_gpu.log"; then
    tail -30 "$tmp/crowded_moving_ai_gpu.log"
    exit 1
  fi
  grep 'MOVING HERO, NATIVE ENEMY AI, WARNINGS AND SUPER HIT CONFIRMED: PASS' "$tmp/crowded_moving_ai_gpu.log"
  timeout 70 godot4 --path . --script res://tests/crowded_human_dodge_gpu_combat.gd >"$tmp/crowded_human_dodge_gpu.log" 2>&1
  if grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:|Assertion failed|ObjectDB instances were leaked' "$tmp/crowded_human_dodge_gpu.log"; then
    tail -30 "$tmp/crowded_human_dodge_gpu.log"
    exit 1
  fi
  grep 'MOVING HUMAN, I-FRAMES, COOLDOWN, REAL AI AND COUNTERATTACK: PASS' "$tmp/crowded_human_dodge_gpu.log"
else
  echo "GPU renders skipped. Run with DISPLAY=:0 and --visual to include."
fi
echo "ALL REQUESTED PLAYABILITY GATES PASSED"
