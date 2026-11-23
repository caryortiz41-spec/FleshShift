# FLESHSHIFT — Campaign smoke review (2026-11-22)

## Automated checks completed on Genesis
- Twelve actual Godot opening-scene GPU screenshots rendered successfully at 1152×648, using `qa/run_visual_smoke.sh` (Living, Toybox, Ocean, Spore, Gravity, Library, Clockwork, Mirror, Sugar, Graveyard, Forge, Void).
- Eleven extended traversal-scene GPU captures passed using `qa/run_extended_visual_smoke.sh` (all horizontal worlds; Ocean instead uses a vertical route).
- `qa/run_playability_gate.sh` passed: 33 boss/campaign combat checks, 22 morph/boss-phase combat checks, and remaining corridor, animation, collision, checkpoint and environment atmosphere checks.
- No Godot parse errors or failing assertions were reported by these commands.
- Both screenshot scripts preserve the user's save and controls. Captured images remain under `qa/screenshots/` (excluded from version control).

## Remaining manual review (not automatically verified)
- [ ] Human play through each chapter entrance, checkpoint, boss arena and exit, checking difficulty pacing, blocked pathways, camera transitions and HUD legibility.
- [ ] Compare attack warning readability in motion against each world's atmospheric particle effects; check bright Forge/Sugar and dark Void/Graveyard especially.
- [ ] Swim through the full Ocean ascent and check camera framing, water boundaries and moving hazards at different heights.
- [ ] Try all sixteen forms against live enemies and confirm responsiveness of morph transitions and supers.
- [ ] Review composition, depth and artistic consistency from chapter screenshots at normal game zoom; mark prototype-looking assets for individual replacement.

## Scope
This is a repeatable automated scene/campaign smoke review, **not** a claim that a complete human-controlled playthrough or production-ready art review has been done. Gameplay/art code was not changed as part of this review.
