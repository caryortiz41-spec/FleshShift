# FLESHSHIFT — Playable QA guide (v12.5)

## Launch the game
On Genesis, double-click the existing FLESHSHIFT icon on the desktop.
The main icon now opens the animated title menu. **Continue** resumes the
furthest saved chapter, **Play World I** replays the first level without
deleting or resetting the save, **How to Play** opens a controls reference,
and **Quit** exits. Other existing FLESHSHIFT World desktop shortcuts open
their named stage for testing.
The shortcuts are development/test entry points; normal progress uses the
chapter exits inside the game.

The current game is a Godot 4 development build with illustrated backdrops,
authored hero frames and procedural art/effects still being polished.
A successful automated test is not proof that pacing, difficulty or the
final art is ready.

## Controls
- A/D or arrows: move; Space/W/Up: jump or swim upward.
- J: melee attack; K: change form; L: use that form's charged super.
- 1–9, 0, F, G, H, V, N, M: select a specific available form.
- Shift: human dodge; Escape: controls/pause menu.
- R: restart stage; other stage-specific controls are displayed in-game.

The latest automated campaign screenshot and regression review is recorded
in `qa/CAMPAIGN_REVIEW_2026-11-22.md`. It does not replace the checklist below.

## Human playtest checklist
- [ ] On the title screen, try Continue, How to Play and Play World I.
      Check that replaying World I does not erase late-game progress.
- [ ] Start World I; check HUD, character, enemies, jumping and checkpoint respawn.
- [ ] Try each unlocked form, verifying silhouettes, movement and attack feel.
- [ ] Cast a super, swap to another charged form; verify shared super recovery.
- [ ] Remap a key in Escape menu; verify reserved transformation and jump keys.
- [ ] Living: dodge Heart Regent's red slam and enlarged phase-two indicator.
- [ ] Toybox: move behind the Dollmaker during a locked thread-lash warning.
- [ ] Ocean: swim, dodge barracuda, jelly bolts and Skywhale's water blast.
- [ ] Spore: verify queen's ceiling crawl and dive warning.
- [ ] Gravity: test lift zones and avoid spinning royal sentry discs.
- [ ] Library: avoid ink and the author's teleport warning.
- [ ] Clockwork: experience time zones and clock attacks.
- [ ] Mirror: observe teleport and mirrored enemy trails.
- [ ] Sugar: approach a greeting cupcake, try escaping its surprise bite.
- [ ] Graveyard: dodge Bone Rain and Bone Spire circles.
- [ ] Forge: see the hammer slam, collapsing floor and Underforge chase.
- [ ] Void: verify teleport warning and single regeneration at 50% HP.
- [ ] Check for unreadable attack warnings, HUD overlap, overbright effects,
      unfair damage, dead ends or performance stutters.

Record issues with world, checkpoint, form, what happened and steps to reproduce.

## Repeatable automated visual smoke test
Run on Genesis:

    cd ~/Metamorph
    ./qa/run_visual_smoke.sh

Actual Godot rendering is captured for all twelve worlds and saved as
PNG images inside qa/screenshots/. Both save progress and custom controls
are backed up/restored, even on a test error. Screenshots are QA artifacts
and are not tracked by Git.

## Expanded world QA — biome-specific level extensions

Each longer horizontal stage now contains visually distinct, biome-themed
landmarks. A dedicated renderer test moves the camera into the newly added
traversal section and captures actual rendered frames for eleven chapters:

    cd ~/Metamorph
    ./qa/run_extended_visual_smoke.sh

Results are under qa/screenshots/expanded/ (local QA images, not Git).
The test temporarily opens Godot on the desktop and restores the existing
game save and custom controls when it exits. On playthrough, verify that
all pit edges match floor collision, new checkpoint heals fire only once,
and the boss-intro trigger occurs after the final checkpoint.

## Extended-level encounter playtest
- [ ] Watch for the yellow DODGE warning before each biome-specific eruption.
- [ ] Test jumping/dashing away; standing inside an active trap should not take repeated damage every frame.
- [ ] Confirm the gear, singularity, fungal, bone, lava and candy hazards are visually readable in motion.
- [ ] Test Golem head bowling and Wind-Up ricochets while dodging the new traps.
- [ ] Verify new checkpoint recovery still works and traps do not fire during boss cinematics.

Automated verification:

    godot4 --headless --path . --script res://tests/expanded_encounter_hazards.gd
    ./qa/run_extended_visual_smoke.sh

## Armored Iron Reliquary combat tests
- [ ] In Toybox, Spore, Clockwork, or Forge, approach a shield-bearing Iron Reliquary from the front and observe its short THRUST warning.
- [ ] Throw a Wind-Up gear at its front: the gear should bounce off harmlessly. Try rebounding the gear off terrain into its unshielded back.
- [ ] Bowl the Golem's head into the front guard: the shield should visibly shatter while the head continues forward.
- [ ] Check that non-signature attacks still work (albeit less effectively while the guard remains), and that defeating the guard rewards normal mutation XP.


## Phoenix fire-feather playtest
- [ ] Morph into Phoenix, jump, and tap J to fire three angled feathers.
- [ ] Confirm feathers hit only the first enemy in their flight path, glow
      briefly on impact, and apply two separated burn ticks.
- [ ] Try shooting into a wall; darts should disappear without passing
      through collision.
- [ ] Attack the Iron Reliquary with feathers and compare its armor
      resistance against the Golem's shield-breaking bowling head.

## Spore Titan pod and lingering cloud
- [ ] Select Spore Titan and press J; confirm the pod arcs forward and bursts on terrain or enemy impact.
- [ ] Watch the burst cloud linger while enemies walk into or out of it; escaping the cloud should prevent later ticks.
- [ ] Test a shielded Iron Reliquary inside a spore cloud and compare damage against a Golem head strike.
- [ ] Verify the player never takes damage from their own pod, and several consecutive pods don't freeze or stutter the stage.
- [ ] For actual rendering snapshots use: godot4 --path . --script res://tests/spore_pod_visual_smoke.gd

## Gravity Beast field and debris playtest
- [ ] Morph into Gravity Beast, face a group of enemies, and press J to summon a gravity well ahead.
- [ ] Watch enemies pull inward before the glowing well collapses; grounded targets should launch outward.
- [ ] Try the well near walls and platforms to check for collision-breaking movement.
- [ ] Test against an armored Iron Reliquary, then a major boss: the guard can be knocked back but the boss remains anchored.
- [ ] Ensure a gravity well does not damage a distant enemy, and the effect clears shortly after collapsing.
- [ ] For screenshot capture: godot4 --path . --script res://tests/gravity_well_visual_smoke.gd

## Wolf Revenant pounce test
- [ ] Morph into Wolf and press J; verify a real short dash with blue
      motion streaks, not a stationary bite animation.
- [ ] Pounce through two small foes; both should take damage exactly once.
- [ ] Attack toward a wall or pit and confirm collision and checkpoint
      recovery still behave normally.
- [ ] Morph away during the pounce to confirm it ends immediately.

## Parasite evolving tendril playtest
- [ ] In Awakening, press J against a small enemy group. Only the closest
      nearby target should be struck by the single tendril.
- [ ] At Mutation, check that J branches into two targets at longer reach.
- [ ] At Ascension, check three visible tendrils, longer reach, and small
      capped health recovery when enemies are struck.
- [ ] Pounce as Wolf against an isolated enemy and verify no duplicate
      generic melee damage occurs.

## Abyssal Leviathan pressure lance
- [ ] Morph into Leviathan and press J on dry land. Observe a short, piercing
      current that pushes enemies but stops at walls.
- [ ] Swim into an aquatic section and press J again: the water attack should
      travel farther and faster with stronger knockback.
- [ ] Test firing through two enemies and verify neither is damaged twice by
      the same wave.
- [ ] Confirm bosses remain fixed in their intended arena positions.

## Ink Demon living fissure
- [ ] Morph into Ink Demon and press J to paint a long dark, shimmering
      fissure in front of the character.
- [ ] Watch enemies entering/leaving the ink; damage should pulse a
      limited number of times rather than continuously every frame.
- [ ] Interrupt a library ink wraith or gravity sentry preparing to fire.
      Verify the enemy resumes its attack pattern after the bind expires.
- [ ] Confirm the ink never hurts the player and it disappears quickly.
- [ ] Renderer screenshot: godot4 --path . --script res://tests/ink_fissure_visual_smoke.gd

## Chrono Phantom time echo
- [ ] Morph into Chrono Phantom and press J near two enemies. Observe the
      first hit and a visible clock dial before the delayed second strike.
- [ ] Allow an enemy to move out of the area before the echo; it should
      avoid the second hit, while one that remains should be struck twice.
- [ ] Test against Clockwork sentries and verify their movement and attacks
      slow briefly, then recover at normal speed.
- [ ] Check that bosses retain their scripted arena behaviors.

## Mirror Wraith glass reflection
- [ ] Press J against an enemy in front; watch for the initial prism cut.
- [ ] Watch the REFLECT countdown and verify a second cut strikes behind the original cast point.
- [ ] Test from both directions and move between attacks to confirm the reflection stays in place.

## Glutton Beast double chomp
- [ ] Morph into Glutton Beast, approach a foe and press J. Watch for the deceptive YUM! opening, first bite and second bite.
- [ ] Check that enemies positioned behind the maw avoid a forward bite.
- [ ] Land both bites and verify small health recovery without exceeding the health cap.
- [ ] Confirm the stronger second bite reaches foes that move into range after the first.

## Bone Colossus ground eruption
- [ ] Morph into Bone Colossus and press J to watch three bone spires erupt consecutively in front.
- [ ] Test against a line of grounded foes; all three sites should be able to hit enemies once.
- [ ] Try it against high flying enemies and confirm they can avoid the ground-spike attack.
- [ ] Test both facing directions, especially near platform edges.

## Molten Juggernaut smash
- [ ] Press J while facing a group. Watch for the SMASH warning and heavy initial blow.
- [ ] Check that the glowing ember puddle pulses three times, and enemies leaving it avoid subsequent damage.
- [ ] Test on both left and right sides; the player must not take damage from the hot ground.

## Chimera Prime rotating attack
- [ ] Morph into Chimera Prime. Press J three times in separate attack windows:
      heavy cleave, fire-feather volley, then gravity pull.
- [ ] Watch the colored halo change with each style; fourth press returns
      to the initial cleave.
- [ ] Morph away and return to Chimera Prime: the attack cycle starts fresh.
- [ ] Verify shielded enemies still interact with fire and gravity according
      to their original armor rules.

## Full transformation integration audit (2026-11-21)
- Run `qa/run_all_morph_combat_smoke.sh` to instantiate authentic stage
  scenes and exercise all 16 hero attack entrypoints. This checks that
  character-specific projectiles and timed attacks spawn correctly in
  their campaign chapters.
- Run `DISPLAY=:0 qa/run_all_morph_visual_smoke.sh` while the Genesis
  X11 desktop session is available. It captures 16 renderer screenshots
  under `qa/screenshots/morph_combat/` and rejects empty/flat frames.
- Ocean uses its own vertical-stage checkpoint/camera coordinates rather
  than the horizontal chapter's stage coordinates.
- Both wrappers back up and restore progress and custom control files.
- These are render and integration smoke tests, not a substitute for a
  complete human playthrough evaluating movement, animation timing and fun.

## Combat effect lifetime cleanup (2026-11-21)
- Run `godot4 --headless --path . --script res://tests/attack_effect_lifetime_audit.gd`.
- The audit creates three independent waves of 11 timed attack effects
  (33 total), advances time through their expected lifetimes, and requires
  every one to be freed before starting the next batch.
- The audit prevents accidental scene buildup from lingering projectiles,
  clouds, fissures and delayed effects. It does not measure GPU frame rate.

## Attack recovery / combat pace
- [ ] Run `godot4 --headless --path . --script res://tests/morph_attack_recovery_balance.gd`
      to verify all sixteen recovery values and their slowed equivalents.
- [ ] As Human, tap J three times at a reasonable pace; the full
      morning-star combo should fit its existing chain window.
- [ ] As Wolf, verify the short pounce remains responsive without
      launching another pounce before the previous dash finishes.
- [ ] As Molten, Glutton, Ink, Spore and Gravity, rapidly tap attack.
      Heavier, multi-phase abilities should feel committed instead of
      triggering every 0.38 seconds.
- [ ] Repeat in temporary slow effects to confirm recovery grows rather
      than allowing attacks to bypass the slow.

## On-screen morph attack guidance
- [ ] Run `godot4 --headless --path . --script res://tests/morph_attack_hud_guidance.gd`.
- [ ] Enter a chapter, cycle through unlocked forms with K, and confirm the
      ability line updates to the new J/basic attack and L/super reminder.
- [ ] Switch to Parasite at each evolution and confirm the stage name.
- [ ] Break into Human via Last Stand; the morph-lock warning should still
      override the ordinary ability line.
- [ ] Observe long hints near smaller window sizes, particularly Chimera,
      to ensure they remain readable instead of clipping off the HUD.

## Iron Reliquary combat readability
- [ ] Watch an idle guard inhale/exhale and shift weight from foot to foot.
- [ ] Approach its shielded side. Confirm an obvious THRUST warning and
      spear lift before the committed forward strike and recoil.
- [ ] Fire a Wind-Up gear at the frontal shield and watch a short block
      flinch with bright sparks. Ricochet behind for the counterhit.
- [ ] Fire Golem's bowling head at the guard. The shield should vanish
      into brief fragments while the exposed foe staggers.
- [ ] Screenshots: `DISPLAY=:0 godot4 --path . --script
      res://tests/armored_guard_visual_smoke.gd`.
- [ ] Regression: `godot4 --headless --path . --script
      res://tests/armored_guard_animation_audit.gd`.

## Iron Reliquary shield-break counterplay
- [ ] Approach a guard and wait for the spear THRUST warning.
- [ ] Break the shield mid-warning with the Golem head. The attack should
      cancel, the guard should stagger, and there should be time to move
      past it before another stab starts.
- [ ] Instead block a Wind-Up gear on the frontal shield: short sparks
      should appear, but the spear preparation should still complete.
- [ ] Run `godot4 --headless --path . --script
      res://tests/armored_guard_interrupt_counterplay.gd`.

## Clockwork sentry heavy-hit interrupts
- [ ] Stand near a clockwork shooter until its golden warning appears; hit it with a weak strike and verify the warned volley still fires.
- [ ] Repeat with a strong strike (at least 30 damage). The warning should cancel, gears spark, and the enemy should stagger briefly before resuming its normal cadence.
- [ ] Test the animated numeral enemies and confirm they share the same misfire language.
- [ ] Confirm Chrono Phantom's slow still functions without permanently freezing the sentry.
- [ ] Reproduce the tests with `godot4 --headless --path . --script res://tests/clockwork_sentry_stagger_counterplay.gd` and visual captures with `DISPLAY=:0 godot4 --path . --script res://tests/clockwork_stagger_visual_smoke.gd`.

## Ink wraith heavy-hit cough
- [ ] Enter Library, approach a floating ink wraith, and wait for its visible projectile windup.
- [ ] A weak hit should not cancel the windup. A stronger strike (at least 26 damage) should make it cough violet ink droplets and interrupt the spell.
- [ ] Wait for the specter to recover, then verify that it can still telegraph and launch its usual three shards.
- [ ] Test Ink Demon's binding fissure as a separate interrupt method.
- [ ] Automation: `godot4 --headless --path . --script res://tests/library_wraith_cough_counterplay.gd`.

## Gravity sentry orbital disruption
- [ ] Approach a Gravity sentry and wait for the violet aiming ring.
- [ ] A light hit should not cancel its charged disc. A stronger strike (32+ damage) should break the ring with flying crystals and cancel that particular shot.
- [ ] Confirm it returns to its orbit and eventually telegraphs a new disc after recovery.
- [ ] Test an Ink Demon fissure nearby to verify its separate binding behavior.
- [ ] Run godot4 --headless --path . --script res://tests/gravity_sentry_disruption_counterplay.gd and the GPU capture DISPLAY=:0 godot4 --path . --script res://tests/gravity_sentry_visual_smoke.gd.

## Spore Spitter charge interruption
- [ ] Approach a Spore Spitter while it swells its throat and marks a target before firing.
- [ ] A light hit should allow the projectile to fire. A heavy hit (25+ damage) should trigger a larger cough with drifting green spores and cancel the pending shot.
- [ ] Wait for the spitter to recover and verify it can charge and fire again.
- [ ] Verify Capcrawler contact attacks remain unaffected.
- [ ] Run godot4 --headless --path . --script res://tests/spore_spitter_cough_counterplay.gd and DISPLAY=:0 godot4 --path . --script res://tests/spore_spitter_visual_smoke.gd.

## Sugar Bomb defuse counterplay
- [ ] Approach a smiling Sugar Bomb and wait for its rapid wobble and explosion warning.
- [ ] A weak attack should not cancel the blast. A stronger strike (28+ damage) during the warning should create a brief glittery fizzle and defuse the bomb.
- [ ] Allow the stunned candy to recover; it should arm again if approached, retaining its original damage.
- [ ] Approach a separate cupcake to confirm its cheerful Hi! greeting, delayed CHOMP warning and special defeat sequence remain unchanged.
- [ ] Run godot4 --headless --path . --script res://tests/sugar_bomb_defuse_counterplay.gd.

## Forge sentry pressure vent
- [ ] Wait for a Forge sentry to draw a glowing molten target marker.
- [ ] Small attacks should not remove the warning. A strong 38+ damage blow should release steam and cancel the pending molten strike.
- [ ] Wait until the furnace recovers. It should still mark and strike a fixed target after warning.
- [ ] Run godot4 --headless --path . --script res://tests/forge_sentry_pressure_vent.gd.

## First Smith boss warning clarity
- [ ] In the Underforge, watch all three warned attacks: FURNACE SWEEP, HAMMER SHOCK, STAR HAMMER. Each shows its danger zone and shrinking warning timer.
- [ ] Dodge just outside the outer edges of each marker; the warning geometry should agree with actual damage.
- [ ] Move away from a STAR HAMMER location while the warning is active. The marker must not follow the player.
- [ ] Test both phases. Keep the scripted floor-collapse hammer cinematic intact.
- [ ] Run godot4 --headless --path . --script res://tests/smith_attack_warning_geometry.gd and DISPLAY=:0 godot4 --path . --script res://tests/smith_warning_visual_smoke.gd.

## Confectioner warning and dodge edges
- [ ] During Sugar Apocalypse boss fight, read each warning: CANDY SWEEP, SUGAR SHOCK and SUGAR CRASH. Each must clearly mark the complete danger area and show a shrinking timer.
- [ ] Test narrowly beyond each marked edge; taking damage should agree with the highlighted zone.
- [ ] Run away from SUGAR CRASH after it locks a target position. The marker must stay put.
- [ ] Confirm the cupcake greeting/chomp and sugar bomb defuse still work elsewhere in the level.
- [ ] Run godot4 --headless --path . --script res://tests/confectioner_warning_geometry.gd and DISPLAY=:0 godot4 --path . --script res://tests/confectioner_warning_visual_smoke.gd.

## Heart Regent warning distinction
- [ ] During Heart Regent's first phase, observe the RIB SLAM / EVADE warning and its shrinking countdown.
- [ ] In phase two, look for the longer-range HEART PULSE / RETREAT warning and avoid the highlighted 250-pixel zone.
- [ ] Stand just outside the edge of either warning to verify that the attack does not damage the player.
- [ ] Run godot4 --headless --path . --script res://tests/heart_regent_warning_boundaries.gd and DISPLAY=:0 godot4 --path . --script res://tests/heart_regent_warning_visual_smoke.gd.

## Skywhale underwater warning clarity
- [ ] In Ocean's Skywhale encounter, observe the TIDAL LANCE horizontal band and leave it vertically before it resolves.
- [ ] Observe the WHIRLPOOL circle and swim beyond the ring. Both attacks must have a readable countdown.
- [ ] Check safe outer edges in both boss phases, including the larger phase-two Whirlpool.
- [ ] Verify the whale's breach animation and original damage values remain unchanged.
- [ ] Run godot4 --headless --path . --script res://tests/skywhale_warning_geometry.gd and DISPLAY=:0 godot4 --path . --script res://tests/skywhale_warning_visual_smoke.gd.

## Dollmaker thread warning clarity
- [ ] Observe THREAD LASH / DODGE BEHIND. Move behind the committed attack direction after the warning begins; the lash should not reverse.
- [ ] Observe FALLING STRINGS / RETREAT. The rectangle covers all dangerous space and provides a shrinking countdown.
- [ ] Test both attacks in phase two, and confirm the same safe edges.
- [ ] Run godot4 --headless --path . --script res://tests/dollmaker_warning_geometry.gd and DISPLAY=:0 godot4 --path . --script res://tests/dollmaker_warning_visual_smoke.gd.

## Five-boss warning integration
- [ ] Run qa/run_boss_warning_audit.sh to check all five revised boss
      warning geometries, movement, general telegraph fairness, and
      campaign progression in one repeatable command.
- [ ] Use the individual GPU visual smoke tests for actual rendered
      warning poses; the headless audit does not judge visual legibility.

## First Smith stagger without stun-lock
- [ ] During an ordinary warned Smith hammer, land a strong 75+ damage hit. The warning should cancel with sparks and a hammer recoil.
- [ ] Immediately repeat the same attack during the lockout; the second warning should not be canceled.
- [ ] Cross 50% boss health while a hammer is warned; the scripted floor collapse and Underforge transition must still occur.
- [ ] Repeat in phase two after the lockout expires.
- [ ] Run godot4 --headless --path . --script res://tests/smith_hammer_stagger_counterplay.gd.

## Confectioner sugar-shell reaction
- [ ] During a Confectioner attack warning, strike for 68+ damage. Watch shell fragments and verify the current candy warning cancels.
- [ ] Attempt a second heavy strike immediately: the shell should resist another interrupt until its 3.4-second recovery expires.
- [ ] Damage the boss below half health during that recovery and verify phase two still begins.
- [ ] Run godot4 --headless --path . --script res://tests/confectioner_shell_crack_counterplay.gd.

## Unmaking warnings and protected regeneration
- [ ] In Void, watch Reality Rip, Void Shock and Erase. Verify the full danger zone and countdown are visible.
- [ ] Check the boundary edges during each pattern. Dodging just outside each warning should be safe.
- [ ] Cross 50% boss health and confirm that the one-time restoration to 75% cannot be canceled, phase two is permanent and teleport warnings remain visible.
- [ ] Run godot4 --headless --path . --script res://tests/unmaking_warning_geometry.gd and DISPLAY=:0 godot4 --path . --script res://tests/unmaking_warning_visual_smoke.gd.

## Extended boss regression command
- [ ] Run qa/run_boss_warning_audit.sh to validate all six revised boss warning boundaries, two boss-stagger counterplays, Forge/Void phase cinematics, movement, and campaign flow/checkpoints.
- [ ] GPU visual screenshots remain separate; this automated gate verifies gameplay behavior, not artistic quality.

## Bone Cathedral warning clarity
- [ ] In the Graveyard, identify RIB SWEEP, BONE SHOCK and BONE SPIRE from their separate warning labels.
- [ ] Dodge just beyond the highlighted boundary: damage should match all three warning shapes.
- [ ] Move away from Bone Spire's marked location during the windup; it should not track the hero.
- [ ] Run qa/run_boss_warning_audit.sh and DISPLAY=:0 godot4 --path . --script res://tests/bone_cathedral_warning_visual_smoke.gd.

## Spore Queen ceiling-drop warning
- [ ] Watch FUNGAL SWEEP and SPORE SHOCK warnings during the rooted phase; their colored danger zones should match the damage.
- [ ] In ceiling phase, move sideways outside the rectangular QUEEN DROP warning. The boss should land at the marked x coordinate instead of tracking movement.
- [ ] Compare narrowly safe landing edges at +/-82 horizontal and +/-125 vertical to the warning.
- [ ] Run qa/run_boss_warning_audit.sh and DISPLAY=:0 godot4 --path . --script res://tests/spore_queen_warning_visual_smoke.gd.

## Inverted Monarch attack warning clarity
- [ ] Observe INVERSION WAVE / ESCAPE and ROYAL GRAVITY / RETREAT in phase one and phase two.
- [ ] Dodge narrowly past the boundary of each warning; the highlighted regions must agree with damage.
- [ ] Check that animation, crown fragments and existing phase progression are intact.
- [ ] Run qa/run_boss_warning_audit.sh and DISPLAY=:0 godot4 --path . --script res://tests/inverted_monarch_warning_visual_smoke.gd.

## Unwritten Author danger-zone clarity
- [ ] Observe INK REVISION / EVADE and ERASURE WAVE / RETREAT while exploring the Great Library boss arena.
- [ ] Verify attack damage stays inside the precisely highlighted areas in both phases.
- [ ] Confirm the Author still cannot be hit during its visible Ink Rewrite teleportation.
- [ ] Run qa/run_boss_warning_audit.sh and DISPLAY=:0 godot4 --path . --script res://tests/unwritten_author_warning_visual_smoke.gd.

## Last Clockkeeper temporal attack clarity
- [ ] Identify GEAR CRUSH, CLOCK SHOCK and CLOCK SNARE and watch their warning countdowns.
- [ ] Confirm Clock Snare slows the player only inside its clearly marked radius, and escaping the ring avoids the effect.
- [ ] Test precise borders in both boss phases. No invisible damage outside the warning zone.
- [ ] Run qa/run_boss_warning_audit.sh and DISPLAY=:0 godot4 --path . --script res://tests/clockkeeper_warning_visual_smoke.gd.

## Other Self mirror warnings
- [ ] Read MIRROR SLASH, REFLECTION BURST and ECHO STRIKE warnings in both phases; check precise safe boundaries.
- [ ] Leave the fixed Echo Strike marker while it counts down. It must not chase the player.
- [ ] Verify Mirror Step still makes the boss temporarily unattackable as the destination is shown.
- [ ] Run qa/run_boss_warning_audit.sh and DISPLAY=:0 godot4 --path . --script res://tests/other_self_warning_visual_smoke.gd.

## All-boss visual smoke automation
- [ ] Run DISPLAY=:0 qa/run_boss_visual_audit.sh from the project root with Genesis's X11 session available.
- [ ] It captures all 31 warning frames across 12 bosses, verifies each PNG and preserves the player's save files and keybindings.
- [ ] For a quick check of previously captured files only, run python3 qa/verify_boss_warning_images.py.
- [ ] Inspect the results in qa/screenshots/ by eye for overlapping HUD labels and visually confusing hazard shapes.

## Area attacks during boss invulnerability
- [ ] Trigger a Spore Queen ceiling hunt or Author/Mirror teleport and cast Gravity Beast's well. A protected boss must not register a hit until it becomes vulnerable.
- [ ] Repeat with Molten Juggernaut's hammer and delayed ember field. A protected boss should not trigger a hit confirmation; exposed enemies should still take damage.
- [ ] During normal boss phases, confirm both attacks hit and the gravity collapse reduces damage against anchored bosses.
- [ ] Run godot4 --headless --path . --script res://tests/area_attack_boss_immunity.gd.

## Projectile damage during protected boss phases
- [ ] Fire Phoenix feathers while a boss is entering a protected teleport or regeneration phase. No new feather hit or lingering burn tick should damage the protected boss.
- [ ] Fire a Leviathan pressure lance during the same transition; the boss should not register a hit, but other exposed enemies should remain hittable.
- [ ] After the boss becomes vulnerable, verify both forms can damage it normally.
- [ ] Run godot4 --headless --path . --script res://tests/projectile_boss_immunity.gd.

## Persistent attacks and boss invulnerability
- [ ] Place a Spore cloud over a boss during a teleport warning and verify it deals no damage while the boss is protected; later cloud ticks may hit again when exposed.
- [ ] Cast Ink fissure during an Author or Other Self teleport and confirm no false impact or consumed damage ticks while the boss is untouchable.
- [ ] Cast Bone spikes during a protected transition, and verify new spikes can still hit when the boss returns.
- [ ] Run godot4 --headless --path . --script res://tests/lingering_attack_boss_immunity.gd.

## Full protected-phase combat integration
- [ ] Run qa/run_boss_phase_combat_audit.sh to check all 16 attack entrypoints, projectiles, persistent hazards, attack cleanup and four actual campaign boss protected/exposed transitions.
- [ ] Verify by hand that a Spore Queen ceiling attack, Ink Rewrite, Mirror Step or Unmaking regeneration visually communicate why a boss cannot be hit.
- [ ] Run qa/run_boss_warning_audit.sh separately for telegraph geometry and phase progression.

## Wind-Up and Golem against protected bosses
- [ ] Fire a ricochet gear while the Author or Other Self is teleporting. The protected boss should not reflect or consume it; solid enemy and terrain reflections should remain intact.
- [ ] Roll the Golem head through a temporarily protected boss. It should be able to hit that boss after vulnerability returns without counting a previous false impact.
- [ ] Test the Golem head against an Iron Reliquary to confirm its shield break still works.
- [ ] Run godot4 --headless --path . --script res://tests/signature_projectile_boss_immunity.gd.

## Simultaneous morph attack lifecycle stress
- [ ] Run godot4 --headless --path . --script res://tests/concurrent_morph_combat_stress.gd.
- [ ] Five repeated waves should each free all eleven attack effects, leave the protected target undamaged, and still hit ordinary enemies.
- [ ] This does not establish the game's real-time framerate; conduct a separate measured playthrough with effects and enemies on screen.

## Wolf pounce through boss transitions
- [ ] Pounce through a boss during a protected teleport or regeneration. No damage/hit marker should register against the boss.
- [ ] Pounce into an exposed boss after its warning ends. It should count exactly one hit per pounce.
- [ ] Check ordinary enemies in the same dash are still struck normally.
- [ ] Run qa/run_boss_phase_combat_audit.sh, including the Wolf-specific boss immunity test.

## Fifteen charged supers and boss phase protection
- [ ] Run qa/run_boss_phase_combat_audit.sh to verify all 15 super attacks, shared cooldown, wolf pounce, projectile and area interactions, and actual protected boss phases.
- [ ] During an Author/Mirror teleport or Unmaking regeneration, cast a super and confirm no false damage or hit indicator against the protected boss.
- [ ] After the boss returns, a charged super must damage it normally while spending its meter and entering shared cooldown.
- [ ] The automated super test isolates immediate attack damage; inspect secondary trails/dashes by hand in actual play.

## Full playability regression before major milestones
- [ ] Headless: qa/run_playability_gate.sh. Must pass editor import, 20 boss checks and 22 combat checks; user progress and controls are restored afterward.
- [ ] Full renderer: DISPLAY=:0 qa/run_playability_gate.sh --visual. Adds 12 boss GPU scripts with 31 validated screenshots and 16 playable morph visual captures.
- [ ] Review captured screenshots manually and perform full campaign playtesting before describing the game as polished or release-ready.

## Corridor hazard warnings match hitboxes
- [ ] Approach a corridor trap in each biome. The marked 132x210 rectangle is the full dangerous area, not merely the small countdown arc.
- [ ] Move just beyond the left/right or vertical edge before the warning finishes. Escaped attacks must not inflict damage.
- [ ] Verify each trap strikes only once per pulse and offers its normal recovery window.
- [ ] Run Godot headless tests/encounter_hazard_warning_geometry.gd or the complete qa/run_playability_gate.sh. Use DISPLAY=:0 with --visual for warning/active GPU snapshots.

## Expanded corridor spawn spacing
- [ ] Walk through late Living World, Toybox, Spore and Forge corridors. Confirm the adjusted traps no longer appear directly under the nearby stationary enemy spawns.
- [ ] Verify the five relocated traps are still recognizable, threatening and reachable from the main floor; check whether other enemy-and-trap pairings feel overly crowded in hands-on play.
- [ ] Run godot4 --headless --path . --script res://tests/encounter_spawn_spacing_regression.gd to confirm five traps remain grounded and separated from enemy spawns and checkpoints.
- [ ] Use tests/encounter_spacing_audit.gd to print all expanded encounter proximity observations before any further layout changes.

## Expanded level projectile reliability
- [ ] In the far-right extended corridors of Clockwork, Library, and Gravity, approach a ranged foe and verify its warned bolts, shards or disc travel normally instead of disappearing at the old level boundary.
- [ ] Dodge shots normally and verify their damage and trajectory have not changed.
- [ ] Move away: shots should expire naturally after their normal travel/time budget, rather than accumulating offscreen.
- [ ] Run godot4 --headless --path . --script res://tests/expanded_projectile_lifetime.gd, now also included in qa/run_playability_gate.sh.

## Real expanded-corridor ranged enemies
- [ ] Run godot4 --headless --path . --script res://tests/expanded_ranged_enemy_integration.gd.
- [ ] Three real scenes should create 2 clockwork bolts, 3 Library ink shards, and 1 Gravity disc in a far-right encounter, with projectiles remaining active after their first movement step.
- [ ] This now runs as part of qa/run_playability_gate.sh.

## Clockwork and Library projectile release reactions
- [ ] Watch Clockwork shooters and living numeral enemies fire. A brief golden muzzle flash and recoiling mechanism should follow the two bolts, then settle normally.
- [ ] Watch Library ink wraiths cast. Their three shards should be followed by a short body contraction and ink-exhale droplets without extra damage.
- [ ] Heavy interrupt during a warning should still cancel the original attack without triggering its successful-firing recoil.
- [ ] Run qa/run_playability_gate.sh; the GPU command DISPLAY=:0 qa/run_playability_gate.sh --visual also captures the new release poses.

## Upper Ocean Volt Jelly shots
- [ ] At the highest Ocean checkpoints, especially above y=-3320, approach a Volt Jelly and ensure its two electric arcs travel normally and can be dodged.
- [ ] Verify the bolts still expire when they miss after their original range or lifetime.
- [ ] Run godot4 --headless --path . --script res://tests/upper_ocean_electric_bolts.gd and tests/upper_ocean_jelly_integration.gd. Both are now included in qa/run_playability_gate.sh.

## Living vein projectile range and illustrated platform preservation
- [ ] Run godot4 --headless --path . --script res://tests/expanded_vein_projectile_lifetime.gd to verify expanded positions, lifetime, and a three-beat volley.
- [ ] Run godot4 --headless --path . --script res://tests/living_art_audit.gd to verify the backdrop remains behind the geometry and every original platform still exists.
- [ ] Both checks are included in qa/run_playability_gate.sh. The visual backdrop's illustration width remains the original 2880px and still warrants an art pass for the extended chapter.

## Living World late-area illustrated continuation
- [ ] In Living World, walk east beyond x=2880 toward the Heart Regent. The atmosphere should continue with breathing ribs, faint arterial loops and a dark violet tissue horizon rather than an empty black background.
- [ ] Check the painting seam around x=2880, and assess whether the transition is sufficiently subtle at normal camera speed.
- [ ] Confirm all original platform footholds, checkpoints, enemy interactions and the Regent encounter are unchanged.
- [ ] Run godot4 --headless --path . --script res://tests/living_backdrop_extension_audit.gd and DISPLAY=:0 godot4 --path . --script res://tests/living_backdrop_extension_visual_smoke.gd.

## Extended-biome pit visibility
- [ ] Run godot4 --headless --path . --script res://tests/extended_corridor_gap_diagnostic.gd.
- [ ] All nine long chapters should report 1,700 aligned pixel columns and two painted gaps; a mismatch fails the test before the game is considered ready.
- [ ] In gameplay, visually inspect the cliff edges at both extended gap locations for adequate contrast even if their collision geometry matches exactly.

## Ocean Volt Jelly electric recoil
- [ ] Watch a Volt Jelly finish its violet two-bolt warning. The jelly should contract, flash and send a brief arc of purple electrical sparks outward.
- [ ] Confirm the two electric bolts are unchanged in trajectory, count, damage and dodge timing; the cosmetic recoil must not trigger extra shots.
- [ ] Inspect the upper-Ocean y<-3320 encounters and verify the new release effect remains visible.
- [ ] Run godot4 --headless --path . --script res://tests/ocean_jelly_discharge_recovery.gd and DISPLAY=:0 godot4 --path . --script res://tests/ocean_jelly_discharge_visual_smoke.gd.

## Clear expanded-chapter pit rims
- [ ] Cross the two extended pitfalls in Spore and Forge. Confirm the colored ledge trims and descending lights make the exact drop edge easier to judge without making a false landing area.
- [ ] Inspect alternate biome colors, especially dark Mirror and Void corridors, for sufficient contrast over their region-specific backgrounds.
- [ ] Run godot4 --headless --path . --script res://tests/extended_corridor_gap_diagnostic.gd to verify the open pits still match the collision floor at every pixel.
- [ ] Run DISPLAY=:0 godot4 --path . --script res://tests/extended_pit_rim_visual_smoke.gd for Spore and Forge motion captures.

## Distinct Gravity, Mirror, and Void environmental silhouettes
- [ ] Traverse each world’s extended corridor. Gravity should show orbiting suspended stone, Mirror should show pale broken glass spires, and Void should show dark hollow rings and drifting fragments.
- [ ] The motifs must remain behind enemy telegraphs and never read as collidable platforms.
- [ ] Verify the two actual pit boundaries per extended world remain visually obvious and unchanged.
- [ ] Run DISPLAY=:0 godot4 --path . --script res://tests/distinct_corridor_silhouettes_visual_smoke.gd and qa/run_playability_gate.sh.

## Spore, Toybox and Clockwork distinct atmosphere
- [ ] Traverse the expanded Spore corridor. Mushroom gills, floating spores and moving stalks should read distinctly from the Living World's organic artery theme.
- [ ] Traverse Toybox. Hanging articulated dolls should read as toys, not stationary enemies or platforms.
- [ ] Traverse Clockwork. Rotating gear teeth and pendulum weights should be visibly mechanical and not obscure enemy attack warnings.
- [ ] Run DISPLAY=:0 godot4 --path . --script res://tests/organic_toy_clockwork_corridors_visual_smoke.gd. The full --visual playability gate also runs it.

## Distinct Library, Sugar, Graveyard, and Forge backgrounds
- [ ] Inspect the expanded Library for shelves and moving manuscript pages. They should not obstruct incoming ink volleys.
- [ ] Inspect Sugar's candy coils and falling droplets; the environment should look playful while enemy candy attacks remain clearly visible.
- [ ] Inspect Graveyard's engraved stones, spirits, and hanging censers. All are atmospheric, not jumping surfaces.
- [ ] Inspect Forge's riveted furnaces and glowing embers. Keep the orange flame effects behind Smith/forge enemy telegraphs.
- [ ] Run DISPLAY=:0 godot4 --path . --script res://tests/library_sugar_graveyard_forge_corridors_visual_smoke.gd. This also runs in qa/run_playability_gate.sh --visual.

## Stable Heart Regent warning regression
- [ ] Run qa/run_playability_gate.sh after any new art pass; the Heart Regent telegraph test explicitly clears any player damage immunity before testing the phase-two slam hitbox.
- [ ] For a focused check run godot4 --headless --path . --script res://tests/boss_telegraph_fairness.gd.

## All grounded chapter art identities
- [ ] Run godot4 --headless --path . --script res://tests/all_biome_identity_audit.gd to verify all eleven grounded chapters retain their individual biome modes, colors and non-colliding extension geometry.
- [ ] Ocean is a separate vertical scrolling level with its own distinct underwater art, not part of the horizontal corridor system.

## Rattling skull Bone Rain counterplay
- [ ] During a Graveyard skull's BONE RAIN telegraph, strike for 31+ damage. The jaw should separate with brief bone shards and the attack should be canceled.
- [ ] Try repeating the strike immediately during its brief lockout. The second warned attack should not be canceled indefinitely.
- [ ] After recovery, the skull must regain normal Bone Rain range and warning timing. Small attacks never cancel an attack.
- [ ] Run godot4 --headless --path . --script res://tests/bone_skull_jaw_interrupt.gd. For real GPU visuals, use DISPLAY=:0 godot4 --path . --script res://tests/bone_skull_jaw_visual_smoke.gd.

## Gumdrop sugar burst warning accuracy
- [ ] Approach a smiling gumdrop until it charges. The entire 195px explosion region should be marked, not just a tiny halo over the candy.
- [ ] Step immediately outside the outer circular warning to escape all damage; stepping inside it before the warning ends should be dangerous.
- [ ] Heavy attacks of 28+ damage during the charge must still defuse and delay the bomb, without disabling its later rearm.
- [ ] Confirm the rarer cupcake's cheerful HI! voice, deceptive approach and special devouring sequence remain unchanged.
- [ ] Run godot4 --headless --path . --script res://tests/sugar_blast_warning_geometry.gd. A real GPU capture is available through tests/sugar_blast_warning_visual_smoke.gd.

## GPU performance baseline after background refinement
- [ ] Run DISPLAY=:0 godot4 --path . --script res://tests/expanded_biome_frame_pacing.gd on Genesis to measure representative frame intervals in the real extended Spore, Toybox, Gravity, Forge, and Void scenes.
- [ ] Compare median and p95 frame times after adding new lighting, particles, bosses or complex scenery.
- [ ] Test real moving player combat, GPU resolution changes, and slower hardware separately; this script only measures a stationary camera-centered scene and is capped by display vsync.

## Super feedback matches actual damage reach
- [ ] Try Wolf's super facing left and right. Its effect should show a forward-only half-disc, never an omni-ring that suggests hits behind the player.
- [ ] Compare Phoenix's 265px super radius against Chimera's 550px arena-scale burst; the outer afterimage should accurately reflect initial attack reach, and fade quickly after the immediate hit.
- [ ] Verify meter consumption, 2.4-second shared super cooldown and delayed secondary attacks remain unchanged.
- [ ] Run godot4 --headless --path . --script res://tests/super_visual_reach_accuracy.gd and DISPLAY=:0 godot4 --path . --script res://tests/super_visual_reach_smoke.gd.

## Super effects through form changes
- [ ] Cast Wolf's left-facing super and immediately switch to Human. The remaining attack effect must retain the original Wolf color and range, rather than borrowing Human's palette.
- [ ] Enter a defeat or Morph Break transition while the super effect is still visible. Its stale afterimage should disappear cleanly.
- [ ] Run godot4 --headless --path . --script res://tests/super_visual_cast_persistence.gd.

## Signature charged super release animations
- [ ] Verify Wolf's forward claw release, Phoenix's feather burst, Gravity's orbiting rocks, Chrono's clock dial and Chimera's intertwined triad are distinguishable during the short effect window.
- [ ] Change forms immediately after casting and confirm the original signature remains visible without changing color or reach.
- [ ] Confirm no additional damage, no new hitbox, no extra super charges and no change to shared cooldown.
- [ ] Use DISPLAY=:0 godot4 --path . --script res://tests/super_visual_reach_smoke.gd to capture all five signatures on Genesis.

## Fifteen individually animated super releases
- [ ] Cycle through all fifteen non-Human forms. Each charged super should read as its own signature: stone shards, feathers, springs, water, fungus, gravity, ink, time, mirrors, jaws, bone and fire rather than one generic ring.
- [ ] Compare the effect at early/mid/late frames; verify it fades within 0.65 seconds and does not promise ongoing damage after its initial strike.
- [ ] Check actual hit reach, existing meter/cooldown, color persistence across immediate form changes, and effects clearing on respawn.
- [ ] Run DISPLAY=:0 godot4 --path . --script res://tests/super_visual_reach_smoke.gd for all fifteen GPU frames, and qa/run_playability_gate.sh for the gameplay regression suite.

## All super signature animation motion
- [ ] Run DISPLAY=:0 godot4 --path . --script res://tests/super_signature_motion_audit.gd to verify all fifteen charged-super release effects change visibly between the early and mid animation frames.
- [ ] Repeat after any gameplay VFX changes; actual playtesting still needs to assess clarity and perceived power.

## Original super sound cues
- [ ] Listen to all fifteen super releases in actual gameplay and verify each has a distinct short cue that suits its morph. Rebalance gain if sounds cover speech or environmental cues.
- [ ] Confirm no audio plays when the super meter is empty or shared cooldown is still active, and that changing form after casting does not retrigger sound.
- [ ] Generate/regenerate the deterministic assets with python3 tools/generate_super_audio.py. No paid service is required.
- [ ] Headless tests: godot4 --headless --path . --script res://tests/all_super_audio_cues.gd. Muted live-device test: DISPLAY=:0 godot4 --path . --script res://tests/super_audio_display_smoke.gd.

## Light, heavy, and crushing hit confirmation
- [ ] Strike an ordinary enemy with weak, strong and arena-scale super attacks. The visible impact should graduate from a single flash to an angular fracture burst and then a second crush ring.
- [ ] Confirm these effects do not modify actual damage, interrupt rules, cooldown or attack range.
- [ ] Hit a boss during an invulnerable phase and confirm no false impact appears.
- [ ] Run godot4 --headless --path . --script res://tests/impact_tier_feedback.gd and DISPLAY=:0 godot4 --path . --script res://tests/impact_tier_visual_smoke.gd.

## Crowded hit impact cleanup
- [ ] Run godot4 --headless --path . --script res://tests/crowded_impact_fx_stress.gd and confirm all four waves dispose their forty impact nodes cleanly.
- [ ] Check real crowded fights and lower-end GPUs separately; deterministic node cleanup does not establish sustained framerate.

## Living World hit recoil
- [ ] Hit Stalker, Leaper, and Spore creatures with weak, heavy and crushing blows. Bodies should recoil and lean away briefly, with noticeably stronger recoil for higher damage.
- [ ] Confirm the health bars remain readable and stationary, collisions stay aligned with the terrain, and leaper jump/spore cough gameplay remains unchanged.
- [ ] Verify bosses still use their existing distinct phase, stagger and hit-reaction rules.
- [ ] Run godot4 --headless --path . --script res://tests/living_enemy_hit_recoil.gd. GPU visual capture: DISPLAY=:0 godot4 --path . --script res://tests/living_enemy_hit_recoil_visual.gd.

## Toybox enemy hit recoil
- [ ] Strike the tin soldier with weak, heavy, and crushing attacks. Its rigid body should compress briefly without making the soldier's actual collision box shift.
- [ ] Hit the stitched doll at the same strengths; its cloth body should flop and swing more noticeably than the soldier.
- [ ] Confirm their old jump, attack and patrol timings are unchanged and health bars remain stationary.
- [ ] Run godot4 --headless --path . --script res://tests/toybox_enemy_hit_recoil.gd and DISPLAY=:0 godot4 --path . --script res://tests/toybox_hit_recoil_visual.gd.

## Gravity sentry physical hit reaction
- [ ] Strike a floating royal sentry lightly and heavily. Its body should recoil and distort briefly while the aim line and health bar remain stationary.
- [ ] A 32+ damage hit during its disc warning must still disrupt the cast; small hits must not.
- [ ] Run godot4 --headless --path . --script res://tests/gravity_sentry_hit_wobble.gd and DISPLAY=:0 godot4 --path . --script res://tests/gravity_sentry_hit_wobble_visual.gd.

## Forge furnace weighted hit recoil
- [ ] Hit the furnace sentry lightly, heavily and with a super; its shell should compress and lurch while the marked MOLTEN STRIKE warning remains fixed.
- [ ] A 38+ damage hit during the molten warning must still vent the furnace; a weaker hit must not cancel its strike.
- [ ] Run godot4 --headless --path . --script res://tests/forge_furnace_hit_recoil.gd. For three real GPU poses use DISPLAY=:0 godot4 --path . --script res://tests/forge_furnace_hit_recoil_visual.gd.

## Library wraith hit-recoil QA
- [ ] Hit ink wraiths with light, heavy, and crushing attacks. They should briefly lean and deform while the attack warning lines stay anchored.
- [ ] Attacks under 26 damage must not cancel an ink volley warning; a hit of 26+ during windup should still trigger coughing.
- [ ] Run godot4 --headless --path . --script res://tests/library_wraith_hit_recoil.gd and DISPLAY=:0 godot4 --path . --script res://tests/library_wraith_hit_recoil_visual.gd.

## Void fractured-body recoil
- [ ] Hit a Void enemy with light, heavy and crushing attacks; fragments should recoil while the Reality Rip marker remains anchored.
- [ ] Confirm strong hits do not bypass the original Reality Rip windup or introduce extra damage.
- [ ] Run godot4 --headless --path . --script res://tests/void_fragment_hit_recoil.gd and DISPLAY=:0 godot4 --path . --script res://tests/void_fragment_hit_recoil_visual.gd.

## Mirror enemy physical hit fracture
- [ ] Hit the Mirror reflection creature with light, heavy and crushing attacks. Its mirrored body should shear and recoil, with stronger hits causing a more dramatic fracture.
- [ ] Watch the original and reflected impact circles during its telegraph: both must remain anchored while the creature recoils.
- [ ] Confirm the old post-attack shard recoil, cooldown and damage remain unchanged.
- [ ] Run godot4 --headless --path . --script res://tests/mirror_enemy_hit_fracture.gd and DISPLAY=:0 godot4 --path . --script res://tests/mirror_enemy_hit_fracture_visual.gd.

## Crowded hit effects and attack readability
- [ ] In fights with several enemies, observe clusters of repeated light hits. The latest redundant sparks should recede rather than completely covering enemy attack warnings.
- [ ] Heavy/crushing confirmed attacks should remain prominent, and distant hits should retain full-brightness cues.
- [ ] Run godot4 --headless --path . --script res://tests/dense_impact_readability.gd. The existing 160-impact stress check should also continue to pass.

## Live crowded-combat GPU frame pacing
- [ ] Run DISPLAY=:0 godot4 --path . --script res://tests/crowded_live_gpu_combat.gd on Genesis; review actual mean, median, p95 intervals and peak simultaneous effects.
- [ ] Inspect qa/screenshots/crowded_combat/mid_volley.png to judge overlapping hit FX against enemy silhouettes and chapter scenery.
- [ ] Test with manual player input, real attack AI and lower-end GPU hardware too. The scripted diagnostic is a reproducible render-load baseline, not proof of flawless crowded gameplay.

## Crowded actual-AI fight and attack-warning readability
- [ ] Run DISPLAY=:0 godot4 --path . --script res://tests/crowded_real_ai_gpu_combat.gd on Genesis. Check for 12 moving foes, natural attack-warning states, accepted player damage, multi-enemy Phoenix super damage, and successful visual rendering.
- [ ] Examine qa/screenshots/crowded_ai_combat/super_and_ai.png. In this stress scenario, eight warnings may overlap; manually assess whether danger zones remain distinguishable from the brighter super effects.
- [ ] Exercise the same encounter with normal player movement and deliberate dodges. Performance and fairness during human-controlled combat can differ substantially from this fixed-hero test.

## Moving-player real-AI crowded GPU run
- [ ] Run DISPLAY=:0 godot4 --path . --script res://tests/crowded_moving_ai_gpu_combat.gd. It should verify movement, active enemy AI, visible warning states, accepted player damage and multiple enemies struck by Phoenix.
- [ ] Compare its p95 frame pacing to the stationary real-AI run; moving the camera and combat is a distinct load.
- [ ] Check qa/screenshots/crowded_moving_ai_combat/moving_super_and_ai.png and manually judge attack-warning clarity while the player navigates moving creatures.

## World-anchored crowded Living World attack warnings
- [ ] Strike a Leaper or Spore enemy while its attack warning is active. Its body should recoil without shifting the warning ring away from the collision and actual impact position.
- [ ] Observe the strengthened final warning pulse: Spore's outer ring must still show the entire 120px danger radius even if multiple foes overlap.
- [ ] Run godot4 --headless --path . --script res://tests/living_warning_recoil_anchor.gd; GPU: DISPLAY=:0 godot4 --path . --script res://tests/living_warning_recoil_visual.gd.

## Human dodge-and-counter against crowded Living World AI
- [ ] Run godot4 --headless --path . --script res://tests/human_dodge_counterattack_window.gd; verify immunity ends when the dodge ends and an immediate second dodge cannot bypass cooldown.
- [ ] Run DISPLAY=:0 godot4 --path . --script res://tests/crowded_human_dodge_gpu_combat.gd. Expect twelve moving enemies, simultaneous attack warnings, one real dodge, at least one accepted counterattack and valid frame pacing diagnostics.
- [ ] Inspect qa/screenshots/crowded_dodge_ai_combat/dodge_counter_ai.png and manually test Shift dodges with the player actually controlling the encounter, especially when multiple Spore warnings overlap.

## Heart Regent dodge/counterattack boss timing
- [ ] Run godot4 --headless --path . --script res://tests/heart_regent_dodge_counterplay.gd.
- [ ] Manually dodge the phase-one 160px red ground slam and phase-two 250px pink pulse; the same attacks must damage the player outside the dodge's brief protected period.
- [ ] Counterattack with Human's first morning-star strike from within its real 91px reach; do not confuse a miss from excessive distance with boss immunity.

## Twelve-world environmental presentation pass
- [ ] Walk through the Living, Toybox, Ocean, Spore, Gravity, Library, Clockwork, Mirror, Sugar, Graveyard, Forge and Void chapters and verify that atmospheric shafts and drifting particles add depth without reducing attack-warning legibility.
- [ ] Move across chapter transitions and both long corridor gaps. Confirm edges remain clear and no atmospheric speck looks like a platform or hitbox.
- [ ] Inspect Ocean at multiple vertical heights, and compare Forge's rising cinders with Graveyard's slower falling ash. Check that animated glints in Mirror remain subtle.
- [ ] For repeatable checks run `qa/run_playability_gate.sh` and use `DISPLAY=:0 qa/run_playability_gate.sh --visual` for GPU validation.

## Environment motif review captures
Run `DISPLAY=:0 godot4 --path . --script res://tests/environment_presentation_gpu.gd`
to regenerate twelve screenshot references in `qa/screenshots/environment_presentation/`.
Review how each subtle chapter motif appears at actual game scale, especially Ocean's
vertical ascent, and ensure foreground threats remain readable over the art.

## Toybox and Ocean backdrop continuity
- [ ] Cross Toybox x=2700 and the final boss approach at approximately x=3900. Inspect whether the painted-to-extended wallpaper feels seamless and whether hanging props remain behind attacks.
- [ ] Swim in Ocean past y=-320 toward the bottom route y=580. Check sediment colors and drowned ruins against the painted section while avoiding water-pocket hazards.
- [ ] For reference GPU captures run `DISPLAY=:0 godot4 --path . --script res://tests/toybox_ocean_backdrop_visual.gd` and inspect `qa/screenshots/backdrop_continuations/`.

## Chapter completion presentation
- [ ] After each world victory, inspect the colored chapter-end ornamental frame, typography and keyboard prompts. Confirm Enter/Return/Escape still navigates as described and the frame cannot block interaction.
- [ ] Verify the subtle chapter progress dots and animated crest are visible without overpowering text. World I retains a separate existing victory UI.

## World I completion screen consistency
- [ ] After defeating Heart Regent, verify the Living World completion interlude shows the same subtle chapter framing as the later worlds and that the new subtitle fits cleanly.
- [ ] Press Enter / Escape / Space to confirm the existing Toybox progression is unchanged and the paused animation does not consume keyboard input.

## Biome checkpoint visual review
- [ ] Visit an inactive then activated checkpoint in Toybox, Gravity, Library, Clockwork, Mirror, Sugar, Graveyard, Forge and Void. Verify its emblem matches the world and the save indicator is readable.
- [ ] Ensure the marker remains distinct from enemy attack warnings and does not block movement.
- [ ] The nine reference images can be regenerated with `DISPLAY=:0 godot4 --path . --script res://tests/biome_checkpoint_visual.gd` and inspected under `qa/screenshots/checkpoint_identity/`.

## Transformation pickup presentation
- [ ] Find the twelve transformation pickups in campaign order and check that animated particles read as collectibles rather than enemy projectiles or hazard warnings.
- [ ] Verify the original pickup names remain legible and that the unlocking distance / animation remains unchanged.
- [ ] Reference captures can be generated with `DISPLAY=:0 godot4 --path . --script res://tests/mutation_pickup_aura_visual.gd` under `qa/screenshots/mutation_pickups/`.

## Transformation unlock reveal (all twelve collectible forms)
- [ ] Collect each mutation core the first time and check a short themed reveal displays the correct new form, with J attack and L super guidance. It should never pause movement or hide hazards at ground level.
- [ ] Reload from a checkpoint after saving a form: the reveal must not replay. Re-selecting an unlocked form must not replay it either.
- [ ] During a reveal, verify damage/attack controls and boss warning readability remain functional; the banner is presentation-only.

## Automated campaign route and checkpoint readiness (2026-11-30)
The standard `qa/run_playability_gate.sh` now **always** runs the existing route
and checkpoint audits rather than leaving them as optional standalone commands:

- `expanded_route_traversal_audit`: 11 horizontal worlds; Human-accessible
  gaps and safe later checkpoint placement (does not simulate full gameplay).
- `checkpoint_balance_audit`: all 12 worlds; healing once at two checkpoints,
  progress saved, and no premature boss activation.
- `expanded_checkpoint_save`: persisted extended checkpoint indexes across
  all 12 worlds, plus actual reload verification in Living and Toybox.
- `boss_checkpoint_approach`: nine late campaign worlds; last checkpoint
  activates and saves before the boss-intro threshold.

Each test runs inside the gate's save-and-controls backup/restore scope, so
QA does not overwrite a player's persisted progress. A full human-controlled
start-to-finish playthrough is still required for release readiness.

## Standalone Linux playtest (no Godot installation required)
The release-readiness package can now be rebuilt on Genesis using:

    cd ~/Metamorph
    ./qa/build_linux_playtest.sh
    ~/FLESHSHIFT-playtest/Play-FLESHSHIFT.sh

This packages a separate game runtime and PCK, with no need for export-template
downloads or paid tooling. Its local `~/FLESHSHIFT-playtest/userdata/` directory
is the playtest save profile; the existing Godot editor game save is not used.
Rebuilding preserves existing playtest progress. The bundled archive
`~/FLESHSHIFT-playtest/FLESHSHIFT-linux-x86_64-playtest.tar.gz` intentionally
excludes save data for sharing with testers. It is a Linux x86_64 development
build; test on each intended target OS/hardware before wider distribution.

The build script verifies export and a headless packed-game startup. A native
GPU title-screen startup was also tested. These checks are *not* a full
hands-on playthrough; each level, boss, and difficulty curve still needs review.

## Windows friend playtest build (November 30, 2026)
Build on Genesis: `cd ~/Metamorph && ./qa/build_windows_playtest.sh`.
Send your tester `~/FLESHSHIFT-windows-playtest/FLESHSHIFT-Windows-x64-playtest.zip`.
The recipient extracts the entire ZIP on Windows 10/11 x64, opens the folder,
and launches `Play-FLESHSHIFT.bat`; `FLESHSHIFT.exe` and `FLESHSHIFT.pck`
must remain next to one another. Instructions are inside `README-WINDOWS.txt`.
This unsigned development executable may trigger a Windows SmartScreen warning.
Never instruct testers to disable antivirus or Windows security globally.

Ask them to verify title/World I start, A/D and jump/attack inputs, UI scaling,
audio and checkpoint save/reload, then play the available chapters and report
crashes, missing assets, and performance (Windows version, GPU, level and steps).
The package was built on Linux and sanity-checked, but no claim of running it
on Windows is made until a Windows tester confirms.

## Friend's feedback questionnaire
The Windows playtest ZIP now includes `FLESHSHIFT-Feedback-Form.html`. After playing,
the tester opens that file in a browser, fills any questions they want, then
selects **Email report to Cary**. That opens an email draft to
`cary.ortiz@proton.me`; the tester must click Send. If their PC has no email
app handler, the form offers **Copy report** and **Save report as .txt**.
The form works without internet for writing answers and stores no collected
responses remotely; email sending requires the tester's configured email app.

## Tracking which build a tester used (2026-11-30)
`qa/build_windows_playtest.sh` now records the Git revision and build UTC date
in `BUILD-INFO.txt` and embeds the same values in the offline HTML feedback
form. Every emailed/copied/saved feedback report automatically includes the
build identifier, so bugs from different test packages can be distinguished.
The source-state flag indicates when a package was built with modified tracked
files; use a committed, clean working tree for packages shared with testers.

## Checkpoint activation and recovery clarity
- [ ] Earn an extended corridor checkpoint and check a brief green "CHECKPOINT SAVED +20% HP" ring appears without hiding projectiles or attack warnings.
- [ ] Die after saving a checkpoint and check the respawn shows a short blue "CHECKPOINT RECOVERED" cue, with full health and existing temporary damage immunity.
- [ ] Reload saved progress and confirm the old checkpoint does not falsely announce new health or show the green activation cue.

## Respawn combat carry-over regression
- [ ] During a Parasite level-three super with its delayed aftershock, die or fall before the second wave: no aftershock should trigger near the respawn point.
- [ ] Repeat during Leviathan's two-wave super: the delayed second wave must not continue after death.
- [ ] Confirm Human form can attack normally after respawn without an animation/cooldown inherited from the prior life; previously earned forms and charge meters remain available.

## Boss retry after death
- [ ] In each late-world boss encounter (Spore through Void), deal some boss damage, then die. You should reappear at the last saved checkpoint; on re-entering, the boss should have full HP and its entrance/warnings should restart from the beginning.
- [ ] Dying in the ordinary corridor before the boss should not restart the whole level; it should use the normal instant checkpoint respawn.
- [ ] After actually defeating a boss, a subsequent fall should not resurrect it or erase earned victory progress.

## Living, Toybox and Ocean boss retry/replay verification
- [ ] Fight the Heart Regent, Dollmaker and Skywhale; lose after causing damage. Each fresh attempt should have a full-health boss, the intro should replay and the last checkpoint should survive.
- [ ] In Living and Toybox, earn a permanent boss victory, request a replay using B where indicated, then lose. The rematch should stay available and reset cleanly without removing the original saved victory.
- [ ] In Ocean, revisit after a saved win, lose the new Skywhale encounter and verify the rematch restarts without clearing campaign completion.
- [ ] Falling during corridor traversal or after a boss has already been defeated must not start a new fight unexpectedly.

## Title chapter selector and Continue
- [ ] On a new save, open Chapter Select: only World I should be selectable; the other eleven should be marked locked.
- [ ] With existing progress, verify each earned world can be selected, later worlds remain locked, and Continue still returns to the latest earned world.
- [ ] Replay an earlier unlocked chapter, exit, and confirm that the latest campaign progress and checkpoint are unchanged.
- [ ] Escape closes the chapter panel. Opening How to Play closes it, and opening Chapter Select closes How to Play.

## Menu keyboard and gamepad navigation
- [ ] Opening Chapter Select with a progressed save focuses the latest earned chapter; arrow keys or gamepad D-pad navigate enabled chapters and scroll naturally.
- [ ] Escape or gamepad back/cancel closes the panel and returns focus to Chapter Select on the main menu.
- [ ] Pressing Enter / gamepad confirm on a highlighted chapter opens that chapter, not an unrelated Continue option.
- [ ] First launch focuses Continue, and locked chapters cannot receive focus or launch.

## Windows crash and diagnostic feedback
- [ ] Extract the ZIP and launch `Play-FLESHSHIFT.bat`; confirm that `FLESHSHIFT-Last-Run.log` appears beside the launcher after launching.
- [ ] After closing, read the log in Notepad, review it for any private paths or Windows account names, and paste only useful error lines into the optional log-excerpt field of the feedback form.
- [ ] Confirm nothing is sent automatically; the email button prepares a draft and requires a separate Send action.
- [ ] Start the game again and confirm that the log reflects the latest run. Save a copy of an important crash log before relaunching.
- [ ] If Windows prevents running the unsigned game, record the exact security prompt without disabling system protections globally.

## Living World leaper fairness
- [ ] Approach a Leaper: it should display a clear pink ring **before** a 0.45-second jump rather than after movement begins.
- [ ] Dodge past it during the ring; the jump should continue in the original warned direction, giving a fair counterplay window.
- [ ] Verify leaper patrol, contact damage, animation and collision still feel consistent, especially near ledges.

## Toybox tin soldier warning and dodge
- [ ] Approach a Tin Soldier and verify a golden attack ring appears before its charged hit, with a brief pause in movement.
- [ ] Dodge behind it or move away during the 0.48-second warning; the charged hit should miss, rather than tracking across the soldier.
- [ ] Stand on a platform significantly above the soldier; a charged strike should not damage you through the floor.
- [ ] Contact bumps and ordinary patrol behavior should still work as expected.

## Ocean Barracuda predictable charge
- [ ] In World III, approach a Barracuda until its long red targeting line appears.
- [ ] Move away from the targeting ray during the 0.72-second tell; it should charge along the original line, not suddenly track your new position.
- [ ] The charge remains fast and dangerous if you stand in the signaled lane, and the Barracuda returns to normal patrol afterward.

## Spore Spitter aimed-shot readability
- [ ] During its orange targeting line, the Spore Spitter should stand still for the 0.9-second charge instead of walking toward you.
- [ ] Step out of the indicated impact location before release; it should fire toward the original marker, not magically reacquire you.
- [ ] After release it should return to its normal slow patrol; existing heavy-hit cough interruption should still work.

## Gravity Royal Sentry charged-disc readability
- [ ] During the Royal Sentry's purple 0.95-second charge, its body should hold still while the orbiting glow animates and the targeting ray stays in one place.
- [ ] Move out of the indicated line before release. The gravity disc must launch along the announced direction and from the marked origin, not chase your new location.
- [ ] The sentry should resume its floating patrol after firing, and a heavy hit during the charge should still interrupt the disc attack and release the stationary stance.

## Library ink-wraith volley warning
- [ ] During the ink-wraith's 0.85-second three-ray aim warning, its body should hover in place while mouth and tentacles still animate.
- [ ] Dodge outside the three indicated violet lanes. Its ink shards must launch from the origin shown by the rays, not shift after the warning.
- [ ] Verify the wraith returns to bobbing after releasing its volley and that a sufficiently strong hit still causes the cough interruption.

## Clockwork gear/numeral warning origin
- [ ] During each mechanical foe's golden 0.85-second charge, its location should stay fixed while gears, springs and numerals continue moving.
- [ ] The pair of launched bolts must emerge from the warned position and travel on the two predicted lanes. Sidestepping during charge should work without last-second aim correction.
- [ ] Confirm the enemy resumes its ordinary hovering route after firing or being interrupted by a sufficiently heavy strike.

## Mirror stalker world-locked strike warnings
- [ ] In Mirror Realm, stalkers should pause floating for their 0.92-second blue circular warning, while eyes, fractures and ghost images remain animated.
- [ ] Both the original circle and the reflected circle must stay in place before the strike, with a stable enemy-to-target tether.
- [ ] Step outside the circles to avoid the attack. Watch the foe return to its regular hover after completing the warning.

## Sugar Cupcake Chomper slow-frame bite reliability
- [ ] Approach a friendly "Hi!" cupcake and wait for the 0.95-second CHOMP warning. The warning direction remains locked before the lunge.
- [ ] If the cupcake crosses your location during a lunge, the chomp should register even when the game briefly stutters; no accidental pass-through.
- [ ] Dodges and invulnerability windows should still prevent instant defeat. Escaping the horizontal attack lane or remaining vertically out of reach should be safe.
- [ ] Successful chomp should still play the entire devour, sugar-pile, and respawn sequence.

## Graveyard floating skull Bone Rain warning
- [ ] During the 0.9-second green BONE RAIN circle, the skull should hold still while its jaw and hanging bones rattle.
- [ ] The line from skull to impact circle should not slide. Move outside the 69px radius to dodge the impact.
- [ ] Normal floating movement returns after the attack; a heavy blow during warning should still shatter the jaw and cancel the strike.

## Forge sentry Molten Strike warning
- [ ] During the orange 0.95-second MOLTEN STRIKE circle, sentries should hold their hover position while pistons, embers and furnace glow animate.
- [ ] The warning tether and 72px impact circle stay fixed while charging. Escaping the circle should prevent damage.
- [ ] A sufficiently heavy hit during buildup should still vent the pressure, interrupt the attack, and return the sentry to normal hover after the vent clears.

## World XII Void Fragment Reality Rip
- [ ] During the violet 0.95-second REALITY RIP warning, the enemy should hold its hover position even as shards, eyes and limbs remain animated.
- [ ] The purple 70px strike circle and connecting tether must stay still as the player dodges outside the marked area.
- [ ] Body hits should not displace the warning, and floating movement should resume after the attack.

## World I visual benchmark: breathing approach to Heart Regent
- [ ] Travel from the opening painting into the expanded corridors past x=2880; three dark breathing depth silhouettes should continue without an abrupt cutoff near x=3000.
- [ ] Look behind the late corridor and boss approach for gently swaying sinew strands, faint pink nodes and drifting blood-light motes. These should remain subtle and never cover hazard warnings or the player.
- [ ] Checkpoint arches, platforms, boss activation, player collisions and save state should behave exactly as before.

## World I visual benchmark: illuminated living platform surfaces
- [ ] In both the opening and extended areas, platforms should display dark tissue, a brighter pink upper rim, fine muscle seams and quietly glowing nodules.
- [ ] The same paint language should cover all raised stepping stones and later platforms without covering the two expanded floor gaps.
- [ ] Compare against moving enemies, checkpoints and attack warnings: the new surface layer must remain behind these elements and preserve clear, readable collision edges.

## World I painted seam and organic corridor art — visual review
- [ ] Walk across x=2880 where the illustrated opening meets the expanded corridor: the painted biological formations should dissolve into the procedural extension over about 320 pixels, rather than ending in a sharp wall of color.
- [ ] The extended corridor should have varied darker sinew supports and membranous growths with quiet red cores, not identical high-contrast arches repeated across the screen.
- [ ] Check the far boss approach separately; player, HUD, pit edges and attack warnings must remain readable. No level collision, checkpoint or save logic should change.

## Heart Regent world-anchored awakening cinematic
- [ ] Approach the World I final arena. Look for a subdued blood-light column, several organic tendrils pulling outward, three widening ruptures and upward motes as the Regent emerges.
- [ ] The Heart Regent's chest should glow increasingly during its 3.2-second entrance, while the surrounding cinematic artwork stays the same world size as the boss body scales up.
- [ ] The player should not collide with or take damage from the boss before its original entrance finishes. After the reveal, the effect clears itself and the original slam/pulse telegraphs remain readable.

## Living World hit-response tissue silhouettes
- [ ] Hit a stalker, leaper, and spore creature with weak and strong attacks; each should momentarily show directionally swept tissue folds behind the recoil animation.
- [ ] Heavy and crushing hits should show fine fracture splinters that dissipate after about 0.32 seconds, without covering health bars or attack warning rings.
- [ ] Verify attacks, hitboxes, enemy movement, and the three creature kinds still behave as before.

## World I cinematic lighting and anatomical backdrop
- [ ] Review the opening, x≈2920 painted transition, later corridor and boss approach. Seven widely spaced blush-red light pools and huge irregular spine/rib structures should give these screens layered depth.
- [ ] Light pools must fade smoothly with no concentric rings or harsh light boundaries; subtle growths and tiny suspended motes should pulse without stealing attention from moving characters.
- [ ] Pit edges, attack warnings, HUD, boss entrance and the portal must remain clear. All new artwork is noncolliding scenery behind the characters.

## World I hero silhouette and organic foreground
- [ ] Look at broad ground platforms throughout the world: layered biological cells and scalloped ribs should replace large flat purple walls, with small softly beating organ centers.
- [ ] Move and dodge as Human. The dark rose-lined cloth silhouette behind the hero should respond to motion without obscuring the chain morning star or changing player hitboxes.
- [ ] Verify all ledges and pits remain aligned, with no painted bridges; enemy warning rings and HUD still read over the art.

## World I fleshy checkpoint altars and dimensional portal
- [ ] At checkpoints 2–5, inspect the asymmetrical biological arch, scalloped membrane and small six-petal seed. Amber should identify unactivated altars, while saved altars retain their bright green activation feedback and label.
- [ ] Travel to the far-right World I exit after Heart Regent: the violet iris should sit inside a thorny organic rib cage, with beating nodules. Before victory, the portal remains visibly sealed.
- [ ] Enter using E as before. Verify the lift beam and white spiraling lights retain their existing behavior; neither art pass changes save, collision or transport.

## World II Toybox painted seam and embroidered scenery
- [ ] Walk through the original nursery into x≈2700. The painted wallpaper should fade into the newer corridors over roughly 320 pixels, with no stretched line of source art.
- [ ] Compare the early and expanded Toybox platforms: stitched patchwork panels, fine embroidered crosses, scalloped seams and muted button eyes should feel like one coherent dollhouse world.
- [ ] The two late gaps, raised ledges, checkpoint, haunted train flyby and Dollmaker entrance must behave identically to the previous build, and no decoration may masquerade as walkable floor.

## World II haunted train visual upgrade
- [ ] Wait for the evil-faced locomotive to race through the nursery in any of its three height bands. Verify its animated howling face, ragged roofs, dangling chains and puppet heads in each of the nine carriage windows.
- [ ] Check that the ghost train retains its long purple flame and rapidly passes without colliding with the player or masking critical hazard warnings for extended periods.
- [ ] Verify the flyby repeats on the existing schedule and does not block jumps or change encounter behavior.

## Dollmaker haunted theatre boss entrance
- [ ] Approach the end of World II: giant dark embroidered curtains should pull aside while thin puppet strings and drifting sparks surround the descending Dollmaker.
- [ ] An uneven porcelain halo should unfurl as she lands. The curtain effect should stay anchored to the arena instead of shrinking or swinging with her body, and clear shortly after the reveal.
- [ ] The boss cannot hit or collide with the player before her original 3.5-second entrance ends. The Dollmaker's warning lanes, damage, phase transition and Clockwork Gate remain readable and unchanged.

## World II stitched doll and tin soldier costume upgrade
- [ ] Watch a tin soldier patrol: pointed metal shoulder pieces, engraved chest and brass chain tassels should animate without obscuring the amber strike warning.
- [ ] Watch a stitched doll walk, hop and receive a heavy blow: its uneven torn ears, neck bows and dangling skirt stitches should move with the existing marionette body.
- [ ] Verify health bars, close-range strike damage, hitboxes and encounter timing are unchanged, including while several toy enemies overlap.

## World II toybox checkpoint and gateway theatre
- [ ] At the two expanded Toybox checkpoint markers, inspect the stitched dollhouse wings, moving button details and preserved CHECKPOINT/CHECKPOINT SAVED states.
- [ ] At the Clockwork Gate, verify the plum velvet side curtains, porcelain-toothed brow and music-box lock are readable in both sealed and unlocked states.
- [ ] Beat Dollmaker, then use E to enter the gate. The rotating windup transport, checkpoint saves, original hitboxes, pits and labels should remain unchanged.

## World III Ocean atmosphere: abyssal garden
- [ ] At the seabed, watch illuminated green coral and columns beneath the floating ocean, plus drifting luminous sediment.
- [ ] Swim the vertical route: banks of long, swaying kelp-like fronds and bioluminescent buds should frame the left and right edges without hiding platform ledges, monsters, jelly bolts or pocket outlines.
- [ ] Verify all six swimming pockets, the Skywhale breach, and normal checkpoint navigation behave exactly as before; these are noncolliding background drawings.

## World III Ocean: ruined ledge artwork
- [ ] Visit low, mid, and upper Ocean: every small ledge and starting floor should now have distinct sea-stone panels, an illuminated lip, worn shell-like inlay, and subtle turquoise runes.
- [ ] Check that the decorative faces stay strictly within the original rectangular walkable surfaces, especially 18px steps, without implying extra floors over water gaps.
- [ ] Verify no changes to swim pockets, barracuda movement, electric attacks, checkpoints or the Skywhale arena.
