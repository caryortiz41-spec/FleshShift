# Project Fleshshift

Creative director: Cary Ortiz

## Vision
An original dark-fantasy action-platformer with side-scrolling gameplay. Transformation is the central mechanic: every form changes movement, combat, appearance and world interaction.

## Prototype
- Human: baseline movement and melee.
- Wolf: speed and agility; Primal Fury.
- Golem: strength and defense; Earthshatter.
- Phoenix: aerial mobility and fire; Inferno.
- Each form has a separate super meter; only the active form recharges. Switching does not reset charge.
- Start with all forms available to test the mechanics.
- One compact ruins-themed sandbox with enemies, traversal and a HUD.

## Roadmap
1. Playable prototype: movement, form switching, combat, charged supers.
2. Vertical slice: one complete level, unlock progression, boss, sound and polished animation.
3. Evolution: three stages per form, secrets, additional regions and bosses.

## Acceptance criteria
Game runs in Godot 4; each form visibly differs and plays differently; enemies take damage; supers drain and recharge independently; HUD displays current form, health and charge. No paid dependencies.


## Combat identity design — each transformation must play differently

Every form needs a unique repeatable BASIC attack, a distinctive traversal/defense
interaction, and its existing rechargeable SUPER. Damage, reach and speed changes
alone do not count as distinct playstyles. Preserve the existing 16-form progression.

| Form | Basic attack direction | Player skill expression |
| --- | --- | --- |
| Human | **Implemented:** three-swing chain morning star with increasing reach and heavy finisher | Deliberate spacing and precise dodge counters |
| Wolf Revenant | Claw-lunge bites | Momentum, wall movement, and chaining close-range takedowns |
| Golem | **Implemented:** remove/roll stone head, piercing several enemies | Align bowling lanes and set up knockdowns; head returns |
| Phoenix | Short feather fire volleys | Air positioning, glide and lingering burn |
| Parasite | Extending grasping tendrils | Stage-dependent reach, pull and positional control |
| Wind-Up Warrior | **Implemented:** bouncing metal gears | Angle ricochets off arena walls and enemy bodies |
| Abyssal Leviathan | Pressurized water lance | Master amphibious control, push targets into hazards |
| Spore Titan | Spore pod that bursts into a cloud | Area denial and spreading environmental damage |
| Gravity Beast | Pull-and-fling small debris | Move enemies and manipulate verticality |
| Ink Demon | Liquid whip that paints persistent hazard lines | Traps, evasive seep and space control |
| Chrono Phantom | Temporal cuts that mark a target | Timing and delayed combo payoffs |
| Mirror Wraith | Mirror slash with a short-lived duplicate | Bait-and-counter play |
| Glutton Beast | Jaw grab and chew | Risk/reward feeding and growth |
| Bone Colossus | Launch detachable skeletal spikes | Terrain-pinning ranged siege |
| Molten Juggernaut | Heavy fist leaving lava patches | Slow unstoppable forward pressure |
| Chimera Prime | Modular combo combining earlier signatures | Mastery and switching attack rhythms |

Implementation requirement: test distinct projectiles, multiple-target behavior,
terrain interaction, cooldown balance and behavior on boss hitboxes. Keep
signature basic attacks independent from each form's super charge and existing
unlock progression. Visual and audio telegraphs should signal each attack's
identity before the finished-art pass.

## World length overhaul (2026-11-21)
The original 2.7k–3.9k horizontal chapters were too short. World I and Toybox have longer traversals and eight subsequent horizontal worlds gained 1,700 game units, two traversable pits with raised alternate paths, five new foes, two checkpoint lanterns and relocated bosses/end gates. The expansion includes biome-tinted architectural scenery and persistent checkpoint save slots. Preserve the original world pickups and progression. Ocean (vertical stage) and Forge (scripted two-phase arena) require individual layout work rather than the generic horizontal extension.

### Ocean and Forge exceptions completed
- World III Ocean: an additional 1,200 vertical units; five new ledges, connected swimming pockets, six additional foes, two saved ascent checkpoints, higher Skywhale arena and camera limits.
- World XI Forge: an additional 1,700 horizontal units with added sentries, platform paths, and two checkpoints; the First Smith's second-phase collapse floor, underground chamber, fire geysers, and boss bounds all move together.
- All twelve campaign worlds have expanded layouts. The existing save format remains backward compatible.

### Human signature chain morning star (2026-11-21)
The Human uses a three-step spiked-ball-on-chain attack. Each press within a 0.95-second combo window advances its attack reach and damage, concluding with a heavy finisher. The original sword element is removed from the authored atlas; the live chain and spiked ball are drawn above the Human sprite during combat and hang at rest. No changes to movement or other forms. The Human still retains its dodge as a defensive signature.

### Long-level checkpoint pacing pass (2026-11-21)
- All nine extended horizontal boss approaches now trigger their encounter 70 game units after the final new checkpoint. The opening Living World and Toybox use the same checkpoint-before-boss ordering.
- Reaching each new expansion checkpoint restores 20% maximum health once. Loading a save or repeating the checkpoint does not create free healing. This keeps the extra enemy gauntlets from becoming attrition-only routes.
- Automated boss_checkpoint_approach and checkpoint_balance_audit tests validate ordering and earned healing. The level layout, transition and combat regression audits also completed without reported errors.

### Distinct scenery and traversability QA (2026-11-21)
- Extended corridors now have biome-specific landmarks: fungal stalks,
  toybox/clockwork gears, floating geometry for gravity/mirror/void,
  library bookshelves, sugar-candy pillars, grave markers, and forge flames.
- Real-renderer screenshots of the new sections are generated by
  qa/run_extended_visual_smoke.sh. The route audit checks ground gaps
  and standing checkpoint coordinates against the Human's base jump.

### Long-level encounter variety (2026-11-21)
- Eleven horizontal chapters now feature two additional telegraphed hazards in their expanded sections, for 22 new encounter sites total. Environmental styles vary by biome: fungal eruptions, gear sweeps, singularity pulses, bone spikes, molten vents, and candy bursts.
- The hazards remain dormant until approached; each has a 1.1-second visible DODGE warning, a 0.52-second active window, and 2.45-second recovery. Each activation damages the player at most once, with damage tailored to the hazard type. Encounters are positioned on solid floor and keep the new checkpoint lanes clear.
- tests/expanded_encounter_hazards.gd checks both encounters in all eleven horizontal chapters for telegraph timing, single damage, and cooldown reset. All existing traversability, checkpoint, character attack, and rendered screenshot smoke tests pass.

### Iron Reliquary armored enemy — counterplay milestone (2026-11-21)
- Pairs of shielded Iron Reliquaries appear in the expanded Toybox, Spore, Clockwork, and Forge approaches (eight total). They hold their guard orientation instead of instantly following the player.
- Ordinary attacks deal reduced damage while the guard is intact. A frontal Wind-Up gear bounces harmlessly off the shield but can strike the exposed rear after a wall ricochet; a Golem bowling head shatters the guard and continues through the target.
- Armor-breaking and successful rear hits use explicit projectile-to-enemy interaction, rather than treating every hit as identical. An armored enemy telegraphs a limited-range frontal thrust before damaging the player.
- Godot tests check frontal blocking, rear hits, shield destruction, reduced generic damage, the attack warning, placements on safe platforms, and existing gameplay regressions.


### Phoenix fire-feather basic combat (2026-11-21)
Phoenix now launches three spread-angle fire-feather darts in place of a
generic melee attack. Darts are aimed horizontally with slight high/low
spread and can be fired in midair; each impacts one enemy, attaching two
short delayed burn ticks. Terrain blocks feathers; burn damage respects
the target's existing armor rules. The form keeps its existing aerial
glide and charged super. Godot tests verify angles, single impact,
delayed burns, and armored target resistance.

### Spore Titan basic attack — lingering pod (2026-11-21)
- Pressing J as Spore Titan throws one slow seed pod in a forward ballistic arc. It bursts upon hitting floor/wall/enemy or after 1.1 seconds, spreading a 95-unit-radius toxic cloud for up to 2.6 seconds.
- Enemies inside take up to four spaced 9-point damage pulses; leaving the cloud avoids later ticks. Clouds do not hurt the player, and enemy-specific armor damage reduction still applies. This differentiates Spore Titan's zone control from Phoenix feather volleys, Human chain strikes, Golem head pierce, and Wind-Up ricochet.
- Godot unit tests validate launch, burst timer, multi-target coverage, moving out of range, maximum tick count, no player-friendly fire, and armored damage reduction.
- Actual renderer captures spore_pod.png and spore_cloud.png under qa/screenshots/expanded/ using tests/spore_pod_visual_smoke.gd.

### Gravity Beast pull-and-fling basic attack (2026-11-21)
- Press J as Gravity Beast to project a temporary 175-unit-radius field in front of the hero. For 0.46 seconds it pulls ordinary nearby enemies inward, respecting terrain; collapse damages and flings enemies outward.
- Anchored bosses resist positional movement and take reduced collapse damage. Shielded Iron Reliquaries retain their armor resistance but can be knocked away. Distant enemies are not affected.
- Automated combat test validates targeting range, pull displacement, single collapse hit, armored knockback, and boss immunity to forced relocation. Actual rendered screenshots gravity_well.png and gravity_collapse.png are saved under qa/screenshots/expanded/ by tests/gravity_well_visual_smoke.gd.

### Wolf Revenant pounce (2026-11-21)
- Wolf's J attack is now a fast, short, committed forward pounce rather
  than a static hit sweep. Its real traveled path determines the enemies
  hit; a single pounce can clip multiple foes without damaging one twice.
- A subtle blue motion trail reinforces velocity and direction. Pounce
  cancels when morphing away, respawning or triggering Last Stand; the
  existing Wolf double jump and charged super are unchanged.
- tests/wolf_pounce_combat.gd verifies facing, two-target sweeps,
  per-attack hit limits, repeat attack resets, and morph cancellation.

### Parasite evolution tendril basics (2026-11-21)
- The J attack now evolves mechanically rather than simply increasing damage:
  Awakening lashes one close foe (130 range, 27 damage); Mutation branches
  to two targets (168 range, 33 each); Ascension reaches three enemies
  (208 range, 39 each) and siphons up to 12 HP per strike, never exceeding
  maximum health.
- Tendrils have distinct branching luminous animation and hit-confirm
  feedback; bosses retain their own attack silhouette checks.
- Wolf pounce combat routing also corrected: the Wolf now triggers only
  the swept pounce and no second generic slash.
- tests/parasite_tendril_evolution.gd verifies stage-specific targeting,
  range, direction and recovery cap. Fifteen focused regression tests passed.

### Abyssal Leviathan pressure lance (2026-11-21)
- The Leviathan's J basic attack now sends a piercing, animated water-pressure
  current horizontally through multiple enemies. Each enemy takes at most one
  hit per wave, and ordinary foes are pushed by the current.
- When swimming, the current travels faster and farther, deals 42 instead of
  32 damage, and causes stronger knockback. On land, it is still usable but
  weaker. Physics terrain blocks the projectile; major bosses stay anchored
  and enemy-specific damage resistance remains active.
- tests/leviathan_pressure_combat.gd tests piercing, per-wave deduplication,
  aquatic boost, armored foe knockback and boss positioning.
- Sixteen targeted gameplay regression scripts passed.

### Ink Demon living fissure basic (2026-11-21)
- The Ink Demon's J basic attack lays an animated 178-unit directional
  cursed-ink strip ahead of the hero. It lasts 2.25 seconds and pulses
  damage up to four times, allowing enemies to escape between pulses.
- Ranged library ink wraiths and gravity sentries become temporarily ink-bound,
  canceling their active attack telegraph and preventing immediate firing.
  Other enemies continue their regular behavior, and the player is never
  damaged by their own ink.
- tests/ink_fissure_combat.gd validates directional casting, avoidance,
  pulse limits, no friendly fire, and bounded attack interruption.
  A real-rendered screenshot is produced by tests/ink_fissure_visual_smoke.gd.
- Seventeen targeted gameplay regression scripts were checked.

### Chrono Phantom delayed echo basic (2026-11-21)
- Press J as Chrono Phantom to stamp an immediate directional time strike,
  with a stronger second strike 0.62 seconds later at the original position.
  An enemy escaping the area between strikes avoids the echo. The animated
  rotating clock dial telegraphs the impending second hit.
- Clockwork foes struck by either blow have their simulated movement and
  attack timers briefly slowed, returning to normal afterward. Boss attack
  choreography is unchanged; other enemies still receive the two hits.
- tests/chrono_echo_combat.gd covers attack timing, avoiding the echo, and
  temporary clockwork slow/recovery; the other targeted regressions pass.

### Mirror Wraith two-sided prism basic (2026-11-21)
- The Mirror Wraith's J basic attack now slashes forward through a luminous glass prism, then strikes behind its original position 0.38 seconds later.
- The reflection direction is determined at cast time, not by the hero's later movement. The two attacks independently track hits, with a bright REFLECT timer.
- tests/mirror_prism_combat.gd checks forward/rear separation, fixed timing, no repeats, and both attack orientations.

### Glutton Beast staged chomp basic (2026-11-21)
- Glutton Beast's J basic attack now uses a readable YUM! feint followed by two directionally aimed maw bites. The delayed follow-up can punish enemies that approach after the first bite.
- Every bite deals a single hit per target and siphons a modest 5 HP per landed bite, capped at maximum health. The two bites track hits independently. Its existing charged super is unchanged.
- tests/glutton_chomp_combat.gd verifies the warning, bite timing, separate hit windows, target direction and health cap.

### Bone Colossus sequential ground spikes (2026-11-21)
- J raises three animated bone-spike eruptions at successive points on the ground, separated by 0.20 seconds. Each location has a short warning. Ground enemies can be caught by the advancing sequence while high flying enemies avoid it.
- Each enemy can take only one strike per sequence; direction is fixed when cast. The charged super and existing form movement remain unchanged.
- tests/bone_spike_wave_combat.gd validates timing, three progressive targets, one-hit policy, aerial avoidance and both directions.

### Molten Juggernaut smash and ember wake (2026-11-21)
- The Juggernaut's J attack winds up a heavy forward hammer blow, then leaves a slowly dissipating pocket of molten heat.
- A single initial smash inflicts 56 damage, followed by three spaced 9-point ember pulses in the impact area. Foes can retreat to avoid later pulses; self damage is disabled. The existing charged super remains intact.
- tests/molten_impact_combat.gd checks windup, smash direction, lingering pulse limits and no friendly fire.

### Chimera Prime three-style combat cycle (2026-11-21)
- The final form's J basic attack now rotates through three mastered
  styles: a heavy 72-point forward cleave, three stronger flaming feathers,
  and a short gravity well. Every successful attack advances the rotation;
  changing form resets it to the cleave.
- A brief colored ring highlights the currently invoked style. Previously
  implemented feather and gravity systems are reused, keeping familiar
  counterplay and damage rules intact. The charged super is unchanged.
- tests/chimera_triad_combat.gd validates the full loop, spawned projectiles,
  cleave damage, gravity well, and reset on morph. All 23 targeted regressions
  have clean output including checkpoint and campaign tests.

### All-morph stage and renderer integration audit (2026-11-21)
- tests/all_morphs_stage_combat_smoke.gd instantiates all 16 forms in
  representative real campaign scenes and verifies their exact basic
  attack entrypoints, spawned groups or active state.
- tests/all_morphs_visual_smoke.gd uses Godot's live GPU renderer to
  capture and sanity-check 16 stage-specific combat screenshots.
  Vertical Ocean is captured in its actual world bounds, not on the
  distant x coordinates used by horizontal chapters.
- QA launchers preserve the player's saved progression and keybindings.
  Both 16-form audits completed successfully on Genesis.

### Combat effect cleanup QA (2026-11-21)
- tests/attack_effect_lifetime_audit.gd checks eleven distinct temporary
  basic-attack node types across three successive waves. Each must free
  itself within five seconds of simulated play.
- All 33 effects correctly disappeared. This complements the 16-stage
  integration and renderer audit to cover cleanup beyond the attack itself.

### Per-transformation basic attack recovery balance (2026-11-21)
- All 16 form basics have individual attack recovery intervals rather
  than sharing the earlier 0.38-second interval. Fast Human combo and Wolf
  pounce retain responsive timing; slow, persistent attacks (Spore,
  Gravity, Ink, Glutton, Bone and Molten) require more commitment.
- Timing remains 1.65x longer during temporal slow effects. Human's three
  basic strikes still fit inside the established 0.95-second combo window.
- The configuration lives in player.gd BASIC_ATTACK_RECOVERY so later
  balancing is data-driven instead of scattered across attack scripts.
- tests/morph_attack_recovery_balance.gd verifies recovery and slowed
  timing for all 16 forms; the 26-target combat and campaign regressions
  were run without reported script errors.

### In-game transformation combat guidance (2026-11-21)
- The shared player script now exposes BASIC_ATTACK_HINTS and
  basic_attack_hint() for all 16 playable forms. It explains what J does
  (and the charged L super) without relying on outdated generic labels.
- Every one of the 12 chapter HUDs displays the currently selected form's
  basic attack when not in Human form or locked by Last Stand. Human's
  previous stage guidance, contextual status messages and super recovery
  remain available.
- Parasite's hint also shows its Awakening/Mutation/Ascension stage.
- tests/morph_attack_hud_guidance.gd validates all 16 texts across all
  12 campaign scenes. The targeted checkpoint, campaign and combat
  regression checks complete without reported script errors.

### Iron Reliquary living combat animation (2026-11-21)
- The shielded Iron Reliquary now breathes and shifts its feet while idle,
  winds up and thrusts an articulated spear, recoils after a successful
  strike, flinches visibly when a gear bounces off its guard, and scatters
  finite sparks and shield fragments when the Golem head shatters its shield.
- Combat timing, guard facing, damage values and existing signature-hit
  counterplay are preserved. Each animation cue tracks its own duration
  rather than remaining on screen after combat.
- tests/armored_guard_animation_audit.gd verifies warning, recoil, blocked
  hit, shield shatter and effect expiration.
- tests/armored_guard_visual_smoke.gd saves three GPU-rendered poses:
  qa/screenshots/armored_guard/idle.png, warning.png and broken.png.
- Existing armor, encounters, hazards, impact, HUD and form integration
  regressions passed during this pass.

### Interruptible Iron Reliquary shield-break window (2026-11-21)
- During the Iron Reliquary's visible THRUST windup, a genuine Golem
  bowling-head guard break now cancels the pending stab and imposes a
  short recovery. This makes the armor-breaking transformation valuable
  defensively, not only as a damage multiplier.
- Reflected gears that bounce harmlessly off the front shield still
  cause a brief rattle, but they do not cancel the attack telegraph.
- tests/armored_guard_interrupt_counterplay.gd verifies both cases and
  ensures a broken guard does not get a free strike while staggered.
- The earlier armor-signature test now clears the prior stagger when it
  deliberately checks a freshly readied guard. All eight relevant
  regression scripts passed.

### Clockwork heavy-hit misfire counterplay (2026-11-21)
- Clockwork sentries and living numeral enemies now have a readable, finite misfire response when struck by a substantial hit (30+ damage) during their visible 0.85-second firing warning.
- Heavy damage cancels the active warning, briefly stalls their mechanical movement, produces golden gear sparks, and respects their normal cooldown before preparing another volley. Light damage still harms the foe but cannot spam-interrupt it. Existing Chrono stasis behavior is preserved.
- tests/clockwork_sentry_stagger_counterplay.gd checks light-versus-heavy interrupts, no untelegraphed bolts, eventual two-bolt recovery, and numeral enemy consistency. tests/clockwork_stagger_visual_smoke.gd renders warning.png and misfire.png under qa/screenshots/clockwork_stagger/.
- tests/three_world_animation.gd now places the Ocean test player near the Volt Jelly so its warning test no longer depends on saved checkpoint position. Ten targeted regressions passed.

### Ink wraith organic cough counterplay (2026-11-21)
- Library ink wraiths now respond to a heavy hit (26+ damage) during their visible three-shard spell windup with a short choking/coughing animation and spat violet droplets. This interrupts the current spell without harming their ability to recover and cast later.
- Weak hits retain ordinary damage but cannot continuously cancel spells. Ink Demon's existing binding-fissure mechanic remains separate and functional.
- tests/library_wraith_cough_counterplay.gd verifies weak-versus-heavy attack responses, no free untelegraphed shard volley, eventual recovery, and interaction with ink binding. Seven targeted regressions passed.

### Gravity sentry heavy-hit orbital disruption (2026-11-21)
- A strong attack (32+ damage) against a floating gravity sentry during its visible disc-charge warning now cancels the charge, briefly suspends the sentry, and shatters its orbiting crystal energy into animated violet fragments.
- Light hits retain damage without permanently suppressing its attack. Ink Demon's existing binding fissure remains a separate form of disruption.
- After the interruption and normal cooldown, the sentry can telegraph and fire again. No unannounced disc fires when its charge is broken.
- tests/gravity_sentry_disruption_counterplay.gd verifies threshold, cancel, recovery, safe firing, and Ink bind; tests/gravity_sentry_visual_smoke.gd captures charging and disrupted poses.
- Eight relevant regressions passed, including three-world animations, impact effects, and stage combat integration.

### Spore Spitter disrupted throat and coughing burst (2026-11-21)
- Spore Spitters now react to a substantial hit (25+ damage) during their visible charged spore warning by choking, coughing extra luminous spores, and losing that pending projectile. Their normal movement, previously released projectile, health and attacks remain active.
- After a short cough and attack cooldown, they can prepare and fire again. Small hits cannot stunlock the spitters and Capcrawlers are unaffected by this special reaction.
- tests/spore_spitter_cough_counterplay.gd verifies interruption threshold, continued safe firing, and species separation. tests/spore_spitter_visual_smoke.gd captures windup/cough poses.
- Nine gameplay regressions and two GPU visual captures pass.

### Sugar Bomb heavy-hit pressure defuse (2026-11-21)
- The common gumdrop-style Sugar Bomb now has an optional tactical counter: a substantial 28+ damage strike during its .85-second swelling warning vents its pressure, sprays frosting sparks, and cancels the impending explosion.
- After a short 1.25-second recovery window the enemy can swell again. Light damage alone is insufficient to suppress a blast, and otherwise-uninterrupted bombs retain their ordinary proximity burst.
- Cupcake Chomper greeting, instant defeat, chomp choreography and existing attack warning are unaffected.
- tests/sugar_bomb_defuse_counterplay.gd verifies heavy-vs-light responses, a safe escape window, rearming and ordinary explosions. Seven related gameplay regressions passed, including cupcake animation.

### Forge sentry molten pressure vent (2026-11-21)
- Forge sentries now have a counterattack opportunity during their visible fixed-position molten strike warning. A 38+ damage hit releases furnace pressure early, cancels that specific marked strike, and produces a short animated steam vent.
- Light damage still leaves the warning and original fixed-target strike intact. After a finite cooling delay and ordinary cooldown the foe can warn and strike normally again.
- tests/forge_sentry_pressure_vent.gd verifies light/heavy thresholds, no unexpected blast after venting and restored original marked attack. Eight relevant regressions passed.

### First Smith three-pattern warning reliability (2026-11-21)
- The Forge boss's Furnace Sweep, Hammer Shock and Star Hammer now use shared hit geometry between telegraph and resolved damage. The sweep display covers the complete 640x370 region (previous warning understated the actual vertical hitbox).
- Each attack has an individual readable warning label, clearer tinted damage zone, and a contracting countdown ring. Marked Star Hammer still targets the original location rather than tracking the player during the warning.
- tests/smith_attack_warning_geometry.gd checks the safe exact boundary, dangerous interior, and moving away from a marked strike across all three patterns in both boss phases. tests/smith_warning_visual_smoke.gd captures three GPU-rendered Underforge warning patterns.
- Seven targeted boss and campaign regressions passed.

### Confectioner danger-zone and countdown fidelity (2026-11-21)
- The Sugar boss's three attack patterns—Candy Sweep, Sugar Shock, and the fixed-target Sugar Crash—now share the same hit-geometry calculations between attack resolution and their warnings. The old Candy Sweep overlay missed five pixels of its real vertical damage band; warning now matches +/-175 exactly.
- Patterns feature stronger outlines, readable escape prompts, tinted danger zones and a shrinking countdown ring. The fixed Sugar Crash still targets only the position locked at warning start.
- tests/confectioner_warning_geometry.gd checks all three patterns in both phases, safe exact edges and stationary marker. tests/confectioner_warning_visual_smoke.gd captures three GPU-rendered warning poses.
- Eight relevant boss and campaign regressions passed, including the Sugar cupcake encounter.

### Heart Regent distinct Rib Slam and Heart Pulse warnings (2026-11-21)
- The Heart Regent now clearly distinguishes its standard Rib Slam from the larger phase-two Heart Pulse using separate readable labels, tinted danger circles, and shrinking countdown indicators. Damage and timing are unchanged.
- The slam covers 160 units in phase one and 190 in phase two; the phase-two pulse covers 250. The visual radius matches the underlying attack boundary.
- tests/heart_regent_warning_boundaries.gd checks both slam phases and the pulse near/outside their damage edges, including boss spawning when the campaign scene has no active boss yet.
- tests/heart_regent_warning_visual_smoke.gd captures the two distinct GPU warnings. Seven targeted regressions passed.

### Skywhale Tidal Lance and Whirlpool warning readability (2026-11-21)
- The Skywhale's horizontal Tidal Lance and circular Whirlpool now have individual attack labels, escape hints and an advancing countdown ring.
- The warning boundaries exactly match the shared hit geometry: +/-490 horizontal and +/-88 vertical for Tidal Lance, and radius 230/295 for Whirlpool across the two boss phases.
- tests/skywhale_warning_geometry.gd checks both attacks in both phases, safe exact edges and dangerous interior. tests/skywhale_warning_visual_smoke.gd captures both phase-two warnings in the actual vertical Ocean level.
- Seven targeted boss, Ocean and campaign regressions and two GPU capture checks passed.

### Dollmaker directional threads and falling strings warning fidelity (2026-11-21)
- Dollmaker's forward thread lash and falling-string curtain now use shared damage tests and outlined warning rectangles. The lash covers -22 to +245 forward from its locked direction (including its tiny rear overlap) within +/-100 vertically, and the curtain covers +/-155 by +/-125.
- Each attack has a separate readable label and shrinking countdown. The directional lash still locks its direction at warning start, so dodging behind remains reliable.
- tests/dollmaker_warning_geometry.gd checks directional safety and attack boundaries in both phases. tests/dollmaker_warning_visual_smoke.gd captures both GPU warnings in Toybox.
- Six boss and campaign regressions passed.

### Unified five-boss warning QA (2026-11-21)
- qa/run_boss_warning_audit.sh runs the new Heart Regent, Dollmaker,
  Skywhale, Confectioner and First Smith warning-boundary checks plus
  shared boss telegraph, movement and campaign progression regressions.
- The launcher preserves the player's existing progression and custom
  controls, fails on any Godot script error, and prints a concise result
  for each test. All nine scripts passed on Genesis.

### First Smith guarded hammer interrupts (2026-11-21)
- A heavy hit of at least 75 damage can interrupt the Smith's ordinary warned hammer attack, producing a dramatic mechanical recoil, sparks and brief opening before the next hammer.
- The interrupt has a 3.8-second lockout to prevent repeated stunlocking; lighter attacks cannot cancel a warning. Both phases retain their original damage and timings outside this counter window.
- The phase-one scripted slam and Underforge floor collapse are immune to combat interrupts and still occur at the 50% health threshold, even if the player lands a powerful hit mid-warning.
- tests/smith_hammer_stagger_counterplay.gd checks threshold, lockout, recoil expiration, phase transition and second-phase behavior; tests/smith_hammer_stagger_visual_smoke.gd captures a real GPU stagger frame.
- Eight focused boss and campaign regressions passed.

### Confectioner sugar-shell vulnerability (2026-11-21)
- A powerful strike of at least 68 damage during an attack warning cracks the confectioner's candy shell, cancels that particular attack and sends transient sugar shards flying.
- A 3.4-second lockout stops repeated strikes from permanently suppressing the boss; ordinary hits still deal full damage. Both boss phases and their existing attack warning shapes are unaffected.
- tests/confectioner_shell_crack_counterplay.gd covers thresholds, cooldown, reaction expiry and phase-two continuation; tests/confectioner_shell_crack_visual_smoke.gd captures the GPU-rendered sugar shatter.
- Eight boss, Sugar-world and campaign regressions passed.

### Unmaking Void attack warning fidelity (2026-11-21)
- The final boss's ordinary Reality Rip, Void Shock and Erase attacks now share their geometric hit tests with their warnings. Reality Rip's old asymmetric warning (-184..196) was replaced with the correct +/-195 vertical bounds.
- Each move has a distinct name, warning fill, outlined danger zone, and shrinking countdown, while the one-time regeneration and warp immunity remain completely unchanged.
- tests/unmaking_warning_geometry.gd verifies all three patterns across both boss phases, exact safe boundaries and one-time uninterrupted regeneration; tests/unmaking_warning_visual_smoke.gd captures three GPU warnings.
- Seven Void, boss and campaign regressions passed.

### Expanded boss combat regression gate (2026-11-21)
- qa/run_boss_warning_audit.sh now checks six revised bosses (Heart Regent, Dollmaker, Skywhale, Confectioner, First Smith and Unmaking), plus the Smith hammer and Confectioner sugar-shell stagger counters, the Forge and Void cinematic/animation sequences, boss telegraphs and movement, and campaign flow/checkpoints.
- The launcher continues to back up and restore the player's saved progress and control settings. All 14 checks passed together on Genesis.

### Bone Cathedral warnings and fixed Bone Spire (2026-11-21)
- The Bone Cathedral's Rib Sweep, Bone Shock and Bone Spire use one shared danger-area definition for both the visual telegraph and damage checks. The previously oversized and vertically undersized sweep rectangle now exactly matches +/-305 horizontal, +/-175 vertical.
- The three attacks have distinct escape prompts, tinted danger zones, outlined boundaries and shrinking countdown rings. The Bone Spire remains locked to its original target.
- tests/bone_cathedral_warning_geometry.gd verifies all three patterns in both phases and safe edges; tests/bone_cathedral_warning_visual_smoke.gd captures three GPU images.
- The shared boss regression launcher now includes Bone Cathedral and all 15 checks passed together.

### Spore Queen ceiling-dive and fungal attacks (2026-11-21)
- Spore Queen's Fungal Sweep and Spore Shock now display outlined, tinted, accurately bounded danger zones with readable countdowns.
- In phase two her ceiling drop warning is a 164x250 rectangular collision zone rather than the misleading 84px circular mark. This uses the exact landing-damage check (+/-82 horizontal, +/-125 vertical) at the locked drop point.
- tests/spore_queen_warning_geometry.gd validates both ordinary attack types, exact dive collision and safe boundaries; tests/spore_queen_warning_visual_smoke.gd captures all three rendered poses.
- The combined boss audit includes Spore Queen; all 16 checks passed together.

### Inverted Monarch gravity attack warning fidelity (2026-11-21)
- Inverted Monarch's Inversion Wave and Royal Gravity burst use shared hit-zone geometry and outlined warnings with clear directional escape prompts and countdown.
- The rectangular wave covers +/-330 by +/-140, and the circular burst covers radius 260. Warnings retain the same damage and recovery timing in both phases.
- tests/inverted_monarch_warning_geometry.gd checks four phase/attack combinations and safe edges; tests/inverted_monarch_warning_visual_smoke.gd captures both rendered warning patterns.
- Added Inverted Monarch to the combined boss audit; all 17 checks passed.

### Unwritten Author living ink warnings (2026-11-21)
- The Unwritten Author's Ink Revision rectangle and Erasure Wave circle now use a shared hitbox test with both warning renderers. Each displays a contrasting outline, descriptive dodge label and shrinking countdown.
- Exact safe edges are +/-345 horizontal and +/-135 vertical for the rectangular attack, radius 270 for the circular attack. The Ink Rewrite repositioning and temporary immunity are unchanged.
- tests/unwritten_author_warning_geometry.gd validates both attacks in both phases and Ink Rewrite immunity; tests/unwritten_author_warning_visual_smoke.gd captures two GPU warnings.
- The combined boss audit now includes the Author; all 18 checks passed.

### Last Clockkeeper timed danger zones (2026-11-21)
- The Last Clockkeeper's Gear Crush, Clock Shock and Clock Snare now use shared hitbox definitions for both telegraph and resolution. Gear Crush's former asymmetric warning missed part of its actual +/-165 vertical range.
- Ordinary attack patterns have descriptive labels, stronger danger outlines, tinted fills, and countdowns. Clock Snare retains its distinct 365px temporal-slow warning, longer timing and impact flash.
- tests/clockkeeper_warning_geometry.gd covers all three patterns in both phases, exact safe edges and whether Clock Snare actually applies temporal slow.
- tests/clockkeeper_warning_visual_smoke.gd captures all three GPU warnings; the combined 19-check boss suite passes.

### Other Self mirror attack warning fidelity (2026-11-21)
- Other Self's Mirror Slash, Reflection Burst, and fixed-position Echo Strike now use one hit-zone definition for both telegraph and damage. The previous Mirror Slash warning missed five vertical pixels; the corrected +/-160 boundary matches damage exactly.
- All three warnings feature clearer contrasting fills and outlines, descriptive escape prompts and a shrinking countdown. Echo Strike remains locked to the original recorded target and Mirror Step retains its brief invulnerability.
- tests/other_self_warning_geometry.gd verifies all attack patterns in both phases and the locked targeting/immunity rules; tests/other_self_warning_visual_smoke.gd captures three GPU warning poses.
- All 20 shared boss/campaign checks passed; every one of the 12 chapter bosses now has dedicated warning geometry coverage.

### Full 12-boss GPU warning audit (2026-11-21)
- qa/run_boss_visual_audit.sh runs all 12 authentic chapter boss GPU warning render scripts in sequence using the desktop Godot renderer, preserving the player's progress and custom controls.
- qa/verify_boss_warning_images.py verifies all 31 expected PNG screenshots exist, are valid PNGs with adequate resolution, and show a nontrivial color distribution and contrast rather than a blank frame.
- All 12 renderer scripts passed and all 31 images passed static validation. This checks renderer integrity and visible content, not final visual polish or human perception of fair play.

### Area-attack boss phase respect (2026-11-21)
- Gravity Beast's collapsing field and Molten Juggernaut's initial hammer impact and three ember pulses now consult a foe's can_receive_attack_at gate before applying damage or registering a successful hit.
- This avoids false hit confirmation while major bosses are intentionally untouchable during teleports, regeneration, or other phase transitions. Vulnerable bosses remain hittable and ordinary enemies remain fully affected.
- tests/area_attack_boss_immunity.gd uses a controllable boss-style target to verify protected and vulnerable phases for both attacks; tests/phase_protected_boss_dummy.gd provides the reusable fixture.
- Eight combat, boss, campaign impact, and attack lifecycle regressions passed.

### Projectile boss phase respect (2026-11-21)
- Phoenix Feather's initial dart impact and subsequent burn ticks now respect boss-specific can_receive_attack_at gates. A pre-embedded feather does not deal invisible burn damage while a boss is protected by teleportation, a phase change or a similar transition.
- Leviathan's piercing pressure lance likewise ignores temporarily immune bosses without recording them as struck. Once a boss returns to a vulnerable state, a later collision can hit it normally.
- Ordinary enemies still receive normal initial hits, burns and water pressure. The existing one-hit-per-projectile guarantee remains intact.
- tests/projectile_boss_immunity.gd verifies protected/exposed boss phases, residual burn suppression, minion hits and piercing lance behavior. Nine relevant combat and campaign regression scripts produced clean results.

### Persistent attack boss phase respect (2026-11-21)
- Spore Titan's cloud pulses, Ink Demon's recurring fissure pulses, and Bone Colossus's advancing spike eruptions now consult a boss's vulnerability gate before dealing damage or recording a confirmed hit.
- Unhittable bosses can still be damaged by later pulses after exiting their protected phase; the Ink fissure does not consume a target's four-hit allowance and the Bone wave does not mark the target as already struck while that target is invulnerable.
- Ordinary enemies and shielded armored foes keep their prior damage/interaction rules.
- tests/lingering_attack_boss_immunity.gd covers both protected and vulnerable phases for all three signatures. Nine combat, effect-lifecycle and campaign-impact regression scripts passed.

### Real-boss protected-phase integration gate (2026-11-21)
- tests/real_boss_phase_damage_audit.gd instantiates four actual campaign scenes, exercises their protected boss windows, then confirms the same gravity collapse damages each boss when exposed: Spore Queen ceiling hunt, Unwritten Author Ink Rewrite, Other Self Mirror Step, and Unmaking regeneration.
- qa/run_boss_phase_combat_audit.sh combines all sixteen morph attack entrypoints, the four boss-phase immunity audits, individual area/projectile/persistent combat tests, effect lifetime and campaign impact. It runs headlessly, preserves the player's saved progress and controls, and fails on reported Godot script errors.
- All 14 integrated combat test scripts passed on Genesis. The updated boss-protection rules do not disable ordinary combat or bypass any intended protected phase.

### Wind-Up and Golem projectiles respect boss phase transitions (2026-11-21)
- Wind-Up Warrior's ricocheting gear and Golem's piercing head now pass through bosses that currently reject hits during a teleport, regeneration, or other protected transition, instead of deflecting or counting a false attack impact.
- Once a boss returns to a vulnerable state, those same projectiles can connect normally. The Wind-Up gear still rebounds off solid enemies and terrain, and the Golem head still pierces and breaks the Iron Reliquary's forward shield.
- tests/signature_projectile_boss_immunity.gd verifies protected and exposed targets, correct ricochet, piercing, and no repeated impact. Seven targeted regressions passed, including the armored guard behavior.
- Added this test and the signature armor regressions to the shared boss phase combat audit.

### Mixed morph combat stress (2026-11-21)
- tests/concurrent_morph_combat_stress.gd creates five simultaneous combat waves using eleven distinct temporary basic-attack effects per wave, an ordinary target, and a boss-style temporarily protected target.
- Each wave advances all effects through 5.5 simulated seconds, requires clean disposal of every attack node, at least one ordinary enemy hit, and zero hits against the immune boss. Five waves completed with 55 attack instances freed and 120 ordinary hits.
- This is a deterministic stress and lifetime integrity test, not a GPU frame-rate benchmark. It complements the existing isolated attack scripts and protected-phase checks.

### Wolf pounce boss-phase integrity (2026-11-21)
- Wolf's rapid pounce now respects boss can_receive_attack_at checks before recording a hit or consuming that target in its one-hit-per-pounce list.
- A protected boss does not take damage or claim a hit confirmation, while nearby ordinary enemies remain hittable. A boss becoming vulnerable during a continued dash may still take one hit from that same pounce.
- tests/wolf_pounce_boss_immunity.gd covers protected/exposed transitions, nearby enemy hits, and once-per-pounce damage. The combined boss-phase combat audit has been expanded to 20 passing tests.

### All fifteen charged supers against protected boss phases (2026-11-21)
- tests/all_form_super_boss_immunity.gd invokes the actual charged-super input path for each of the fifteen non-Human forms, once while the boss is protected and again while that same boss is exposed.
- Every form's super consumes its individual meter and starts the shared cooldown. Protected bosses receive no damage; ordinary enemies are damaged, and the returning boss receives exactly one damage event from the immediate strike. The test resets delayed super state between independent form trials.
- No production super damage changes were required: the existing shared _strike vulnerability gate was already correct. This adds coverage so that future super revisions cannot accidentally bypass it.
- The combined qa/run_boss_phase_combat_audit.sh now executes 22 scripts, including all 15 charged supers and the shared super cooldown progression. All 22 passed.

### One-command complete playability QA gate (2026-11-21)
- qa/run_playability_gate.sh performs a clean Godot editor import/compile, the 20 boss warning/phase/campaign scripts, and the 22 morph, super, combat and stress scripts. Both headless and visual modes protect saved progress and controls.
- With DISPLAY=:0 and --visual, it also runs all 12 boss GPU warning scripts (31 PNG images validated) and captures all 16 morph action visuals using the actual AMD renderer.
- The headless gate and the full visual gate both completed successfully on Genesis. This is an integration and renderer smoke test, not proof of artistic polish, framerate stability or end-to-end human playability.

### Corridor encounter hazard danger-zone fidelity (2026-11-21)
- Extended corridor hazards previously displayed a narrow decorative arc even though damage covered a 132x210 collision rectangle. Their warning and active outlines now match the exact +/-66 horizontal and +/-105 vertical danger band, with a visible shrinking countdown.
- extended_encounter_hazard.gd now uses danger_contains() as the single collision boundary; this preserves the existing 1.1-second warning, one-hit pulse, 0.52-second active phase, and 2.45-second rest. The same change serves all biome variants.
- tests/encounter_hazard_warning_geometry.gd tests safe boundaries, warning timing, single-hit behavior and transport protection. tests/encounter_hazard_visual_smoke.gd captures warning and active poses on the Spore stage's actual GPU renderer.
- Seven regression scripts passed, including the expanded 11-world hazard test, checkpoint balance, route traversal, campaign flow, and all-form stage combat. The playability gate now includes the new corridor checks.

### Safer high-pressure corridor encounter spacing (2026-11-21)
- Surveyed two expanded hazards in each of eleven on-foot chapters against their nearest enemy, standing-floor platforms and healing checkpoints. Several first-world and Forge combinations put a trap nearly on top of an enemy spawn, reducing reaction time when combat begins.
- Repositioned five existing traps without removing enemies or checkpoints: Living World's first/second, Toybox's first, Spore's first, and Forge's first. Each altered trap remains on solid floor, at least 100px from the nearest enemy and over 165px from any checkpoint.
- Intentionally left remaining tight/complex placements unchanged where moving them risks a platform gap, boss approach or protected checkpoint route. The original trap timings and damage remain in place.
- tests/encounter_spawn_spacing_regression.gd verifies the five placements, supported platforms and safe spawn distances. tests/encounter_spacing_audit.gd prints all chapter proximity information for future balancing decisions.
- Nine targeted world, campaign, checkpoint, armor and hazard regressions passed. The full playability gate now includes a repeatable spawn-spacing check.

### Expanded corridor enemy projectile range (2026-11-21)
- Clockwork bolt pairs, Library ink shards, and drifting Gravity discs still had old chapter-width hardcoded x cutoffs (3760, 3660, 3600). When fired by enemies in the expanded ~5k-wide corridors, those projectiles vanished as soon as they moved, making the encounter artificially easy and undermining their warnings.
- Removed the obsolete world-x bounds for these three projectile classes. Each retains a finite, independent age and/or travel distance limit (Clockwork 5 seconds, Library 2 seconds, Gravity 580px or 2.7 seconds), avoiding persistent offscreen entities while preserving legitimate shots.
- tests/expanded_projectile_lifetime.gd verifies all three types spawn and hit at x4450+, and also expire harmlessly with no target; no other enemy attack timings or damage values were altered.
- Eight targeted combat/world regressions passed. The unified playability gate now includes expanded projectile range coverage.

### Actual late-world ranged enemy integration (2026-11-21)
- Added tests/expanded_ranged_enemy_integration.gd, which loads the actual Clockwork, Library, and Gravity scenes, positions their respective shooter and player beyond the obsolete world-width cutoffs, completes the true attack warning, and advances the created projectiles.
- The real enemies successfully spawned two clockwork bolts, three manuscript shards, and one gravity disc respectively, with none disappearing immediately due to chapter x-position.
- Added this real-scene test to the full playability gate alongside the projectile lifetime test.

### Ranged enemy shot-release animation (2026-11-21)
- After Clockwork shooters fire their two-bolt volley, a 0.32-second golden muzzle spark and mechanical arm recoil now make the release readable instead of instantly ending the attack tell.
- After Library ink wraiths release their three manuscript shards, a 0.38-second organic body recoil and ink-exhale droplets now visibly signal the end of the cast. Neither effect changes volley damage, cooldown or interrupt windows.
- tests/ranged_enemy_release_animation.gd validates exact volley counts, finite recoil states and no duplicate firing. tests/ranged_enemy_release_visual_smoke.gd captures both attack releases using the real chapter scenes and GPU.
- Seven targeted shooting, animation and campaign-impact regressions plus two GPU renders passed. These checks are included in the unified playability gate.

### Upper-Ocean Volt Jelly projectile range (2026-11-21)
- Ocean electric bolts had a hardcoded y<-3320 cleanup cutoff retained from the shorter original underwater chapter, even though the upper ascent now reaches y=-4350 and the final Ocean checkpoint lies near y=-3650. This caused real upper-world Volt Jelly attacks to vanish before reaching players.
- Replaced the obsolete fixed Ocean x/y bounds with existing finite time/range cleanup (1.45 seconds or 490px). Warnings, electric bolt velocity, damage, and committed trajectories remain unchanged.
- tests/upper_ocean_electric_bolts.gd verifies hits at y=-3680 and -4130 and finite off-target lifetime. tests/upper_ocean_jelly_integration.gd instantiates the actual Ocean stage and confirms an upper-area jelly fires two functioning bolts.
- Eight Ocean, boss, campaign and morph attack regressions passed. Both new tests are included in the unified playability gate.

### Living vein projectile future expansion and original painting audit (2026-11-21)
- Living World's heartbeat bolts retained an obsolete x>2970 cleanup bound even though the playable chapter reaches x4380. The current stationary launchers sit in the original area, so this is a future-proof correction for expanded-area projectile positions, not an observed failure of the existing launcher locations.
- Vein pulses now expire by their original finite 2.15-second age budget alone. Their hit detection, 305px/s speed, visual wobble, damage, and the three-beat launcher cadence are unchanged.
- tests/expanded_vein_projectile_lifetime.gd verifies that a bolt can hit at x2850, x3500 and x4080, missed bolts expire, and a launcher can still deliver exactly three heartbeat shots.
- The original Living World painting test was outdated after the level extension: it demanded that the entire platform arrays match. It now verifies every original illustrated platform persists in the larger level while permitting additional terrain. All eight targeted regression scripts pass with this corrected expectation.

### Living World extended biome illustration (2026-11-21)
- The original Living World painting covers only x0..2880, while the playable map extends to x4380. Added an animated, procedural backdrop continuation inside living_world.gd using the painting's right-edge color palette, layered breathing ribs, tendrils, arterial knots and heartbeat lighting to avoid an empty late-chapter horizon.
- This is a visual-only background extension; original painting pixels, platforms, enemies, checkpoint logic, boss attack telegraphs, and collision remain unchanged. The new geometry is drawn behind gameplay in the existing scenery Node2D and creates no new Nodes or physics bodies.
- tests/living_backdrop_extension_audit.gd checks that the rendering/world width covers all five checkpoints, keeps original platform geometry, and the animated scenery does not affect player positioning or colliders.
- tests/living_backdrop_extension_visual_smoke.gd captures the painting seam, late membranes, and two phases of the final-boss approach on Genesis's AMD GPU. All four PNGs rendered; the late-region screenshots contain nontrivial color detail, and the two breathing frames differ.
- Both tests are integrated into the playability gate, with GPU captures only in the optional --visual mode. The procedural continuation is an interim artistic improvement, not a finished hand-painted final background.

### Nine-biome painted pit / real-floor coverage gate (2026-11-21)
- Tests now compare every one of the 1,700 horizontal pixel columns in the long corridor art against real collision platforms for the Spore, Gravity, Library, Clockwork, Mirror, Sugar, Graveyard, Forge and Void stages.
- tests/extended_corridor_gap_diagnostic.gd fails if a painted open pit conceals a solid platform or a painted solid floor conceals a dangerous gap. Every extended biome's two hazard gaps match perfectly, including Forge's shifted gap positions.
- The unchanged, verified shared extension renderer covers the original art shortfalls in these nine worlds. This 9x1,700-column invariant is included in qa/run_playability_gate.sh.

### Volt Jelly post-discharge animation (2026-11-21)
- Ocean Volt Jellies now visibly release their committed two-bolt volleys: a 0.38-second bell contraction, electric muzzle bloom, and radial lavender sparks follow the attack warning.
- This reaction starts only when an actual electric pair is fired. It does not change the original volley count, range, warning duration, damage, or recovery cadence. The animation settles without triggering more shots.
- tests/ocean_jelly_discharge_recovery.gd checks one reaction per pair, cooldown expiration, preserved bolt count and subsequent shots in the real Ocean scene.
- tests/ocean_jelly_discharge_visual_smoke.gd renders the upper-Ocean warning and discharge at the real GPU resolution. Both PNGs pass and show a measurable pixel difference. Seven targeted regressions passed, and both tests are wired into the unified playability gate.

### High-visibility biome pit rims (2026-11-21)
- The nine expanded corridor art variants now outline their real pit boundaries with a brighter region-colored rim, soft descending depth bands, animated edge marks, and falling motes. The Forge keeps its unique shifted gap positions; no floor colliders, hazard damage, traversal widths, or checkpoint placements change.
- Visual pulses help distinguish solid approach ground from the open pit without creating the impression of a bridge over the void.
- tests/extended_pit_rim_visual_smoke.gd renders two animation poses each from real Spore and Forge scenes using Genesis's RX 9070. Four screenshots passed, and the two phases differ measurably.
- Original nine-biome pixelwise pit-floor audit, world-layout, hazard and spawn-spacing regressions all passed. Optional visual captures are included in qa/run_playability_gate.sh --visual.

### Distinct expanded biome silhouettes for Gravity, Mirror and Void (2026-11-21)
- Replaced one shared floating-diamond environmental motif with three distinct non-colliding background languages: massive orbiting stone fragments in Gravity, swaying reflected glass spires in Mirror, and hollow, fading absence-rings in Void.
- Each motif has subtle independent animation and uses the biome palette. Existing platforms, boss attacks, enemy placement, checkpoint saves and real painted gap zones are unchanged.
- tests/distinct_corridor_silhouettes_visual_smoke.gd captures two GPU frames per biome using the real stages. All six renders passed on Genesis, with measurable differences between animation frames.
- Shared pit geometry, expanded stage layouts, hazards and boss warning fairness passed regression checks. The new GPU visual check runs in optional full playability --visual mode.

### Individual silhouettes for Spore, Toybox and Clockwork (2026-11-21)
- The extended corridor renderer formerly reused a living stalk for Spore Empire and the same rotating gear for Toybox and Clockwork. Each now has unique atmospheric props: crowned mushroom caps with gills and drifting spores, suspended articulated toy dolls with striped torsos, and heavy mechanical clock gears with independent pendulum weights.
- All animations remain non-colliding background marks behind the actual terrain. The shared corridor pit outlines and their exact collision gaps remain unchanged.
- tests/organic_toy_clockwork_corridors_visual_smoke.gd renders two animation states in the actual Spore, Toybox, and Clockwork chapters. All six GPU renders passed and each scene has measurable frame differences.
- Four layout, pit, hazard and checkpoint regression scripts passed. The visual smoke test runs as part of the optional full playability gate.

### Library, Sugar, Graveyard, and Forge expanded biome silhouettes (2026-11-21)
- Extended Library gained layered bookshelves, detailed book spines, and individually drifting manuscript pages. Sugar now has oversized animated coiled candy, falling sugar droplets, and ribbon bows.
- Graveyard gained crooked tombstones, cemetery engravings, low spectral flames, and gently swinging censers. Forge gained riveted crucibles, flickering molten furnaces, and rising ember trails.
- All additions use Godot background draw calls; they do not add colliders, traps, platforms, checkpoint changes, or damage. They preserve the existing exact pit warning geometry and biome palettes.
- tests/library_sugar_graveyard_forge_corridors_visual_smoke.gd captures two animation frames in each actual chapter scene. All eight GPU captures passed on Genesis, with independently measured changes in each world.
- Five hazard, floor, layout, enemy spacing, and checkpoint regression scripts passed. The visual smoke test is added to the complete --visual playability gate.

### Heart Regent telegraph test stability (2026-11-21)
- Hardened the shared boss telegraph fairness test to reset the player's damage-invulnerability timer and health before measuring the phase-two Heart Regent slam. This avoids false negatives caused by saved checkpoint/entry state and makes the test focus on the intended 190px attack reach.
- The complete headless playability gate now passes: project import, 20 boss/campaign checks, 22 morph/combat checks, and 13 corridor/animation tests. Boss damage, animation and attack timing are unchanged.

### All eleven grounded chapter biome identity gate (2026-11-21)
- tests/all_biome_identity_audit.gd loads every side-scrolling campaign scene except the vertically structured Ocean chapter and verifies that the expanded corridor scenery uses the correct biome art mode.
- Each chapter must retain a distinctive region-color palette, two bounded pit definitions, a valid 1500px or 1700px extension span, and a negative background render layer. The art must not introduce child collision objects.
- All eleven chapter identities passed. The audit is included in qa/run_playability_gate.sh.

### Bone Rain jaw-shatter counterplay (2026-11-21)
- A Graveyard rattling skull can now have a warned Bone Rain attack interrupted by a hit of at least 31 damage. The skull briefly dislocates its jaw and scatters bright bone splinters as it recovers.
- A finite 0.43-second reaction and 1.55-second interrupt lockout avoid repeated stun-locks; light hits never cancel the warning, and the ordinary Bone Rain damage, range and attack cycle are unchanged after recovery.
- tests/bone_skull_jaw_interrupt.gd verifies weak versus heavy hits, real cancellation, post-recovery casts and lockout behavior. tests/bone_skull_jaw_visual_smoke.gd captures the real Graveyard warning/shatter poses on Genesis GPU.
- Both GPU frames and five focused enemy and campaign regressions passed. The two QA scripts are added to the full playability gate.

### Gumdrop bomb true-radius warning (2026-11-21)
- Sugar gumdrop bombs previously displayed a 48px decorative charge halo despite dealing 22 damage across a 195px radius. Their new warning now outlines the entire blast radius with a restrained translucent fill, a bright countdown ring, and the explicit CANDY BURST / ESCAPE prompt.
- sugar_enemy.gd shares blast_contains() between explosion damage and visual warning geometry. Trigger distance (125px), blast radius (195px), 0.85-second charge, normal damage and heavy-hit defuse mechanism remain unchanged.
- tests/sugar_blast_warning_geometry.gd confirms precise inside/outside explosion edges and damage; tests/sugar_blast_warning_visual_smoke.gd captures early/late charge states on the real Sugar stage.
- Five relevant combat, boss and cupcake-animation regressions and two real GPU warning renders passed. Both tests are integrated into the full playability gate.

### Five-biome actual GPU frame-pacing baseline (2026-11-21)
- Added tests/expanded_biome_frame_pacing.gd, a display-backed diagnostic that loads real Spore, Toybox, Gravity, Forge and Void chapter scenes at their expanded corridor locations and measures 90 post-warmup displayed frames per world.
- On Genesis with Godot 4.7.2 and Radeon RX 9070, observed median frame intervals were 16.70ms, 16.71ms, 16.67ms, 16.68ms and 16.68ms respectively (~59.8–60.0 FPS), consistent with the display's 60Hz synchronization.
- This is a local render-pacing smoke measurement, not a scientific benchmark or proof that crowded full-gameplay scenarios sustain 60 FPS on lower-end hardware. The diagnostic intentionally does not fail on a fixed FPS threshold.

### Supers now display their true range and facing (2026-11-21)
- The previous 0.65-second super pulse was identical across forms and expanded to only ~210px, even when a super's actual immediate strike reached up to 550px. The player's super visual now records the precise reach, direction and omnidirectional flag of the instant strike and displays a fading outer rim at that real attack radius.
- Wolf's forward-only pounce super draws a forward half-disc respecting its facing; all other supers render a radial burst. Delayed aftershocks do not overwrite the initial super reach. Gameplay damage, super meter and recovery remain unchanged.
- tests/super_visual_reach_accuracy.gd verifies all fifteen charged forms facing left and right (30 assertions of actual reach and attack shape). tests/super_visual_reach_smoke.gd renders Wolf 230px, Phoenix 265px and Chimera 550px using real GPU scenes. All three screenshots pass image-integrity checks and are visibly distinct.
- The super immunity, recovery, stage-combat and attack effect lifetime tests passed. Both super-feedback tests are included in the unified playability gate.

### Charged super afterimage remains associated with casting form (2026-11-21)
- Captures a charged super's original form tint at cast time, so immediately switching into Human or another unlocked form does not recolor the still-visible attack.
- Respawn and emergency Morph Break explicitly cancel the obsolete active super afterimage to prevent confusing effects surviving a death or forced transformation. Casting reach, meter cost, cooldown and actual damage remain unchanged.
- tests/super_visual_cast_persistence.gd checks a left-facing Wolf super through a form change and verifies Phoenix effects clear on emergency Morph Break. Included in the full playability gate.

### Five signature super identities (2026-11-21)
- Wolf, Phoenix, Gravity Beast, Chrono Phantom and Chimera Prime now have distinct non-colliding 0.65-second super release art layered over their accurate damage radius: forward claw streaks, radial glowing feathers, orbiting gravitational debris, a moving clock dial and three interwoven inherited energies.
- The effect records the originating form along with its tint, facing, and reach, so changing forms during the afterimage cannot recolor or change the attack signature.
- Cosmetic-only draw calls preserve every super's damage, original immediate hitbox, meter cost and shared cooldown.
- tests/super_visual_reach_accuracy.gd and tests/super_visual_cast_persistence.gd verify 30 form/facing combinations and cast-form persistence. tests/super_visual_reach_smoke.gd captures five real GPU examples (Wolf/Phoenix/Gravity/Chrono/Chimera); all 1152x648 PNG files passed resolution, size and color-contrast checks.

### Complete fifteen-form unique charged super artwork (2026-11-21)
- Every charged transformation now has a different 0.65-second, non-colliding super release signature bound to the casting form: Wolf claws; Golem cracked stone plates; Phoenix feathers; Parasite thorned veins; Wind-Up springs; Leviathan water crests; Spore mycelium; Gravity orbiting stones; Ink curling calligraphy; Chrono clock dial; Mirror glass facets; Glutton snapping teeth; Bone skeletal ribs; Molten fissures; Chimera three interlaced power trails.
- These are visual-only draw calls. All fifteen super reach boundaries, existing immediate hitboxes, energy cost, cooldown, boss invulnerability rules and gameplay damage are preserved.
- tests/super_visual_reach_smoke.gd now generates fifteen real AMD GPU frames and confirms each super's captured form and actual damage radius. All 15 1152x648 PNGs were verified for integrity and detail; all five focused gameplay regressions passed.

### GPU temporal animation check for every super (2026-11-21)
- tests/super_signature_motion_audit.gd captures two different points in each of all 15 charged-super animations with the actual Genesis display renderer, then samples the centered fight region for changed RGB pixels.
- Every super produced substantial motion (74–517 distinct changed sample pixels), confirming the new signatures are animated rather than static overlays.
- This diagnostic is wired into the optional qa/run_playability_gate.sh --visual mode. The 15-super animation and single-frame art checks are visual smoke checks, not a substitute for human judgment of readability or final animation polish.

### Fifteen original generated super sound cues (2026-11-21)
- tools/generate_super_audio.py deterministically synthesizes all fifteen short, original morph-release sounds using the Python standard library. The complete mono 22,050Hz/16-bit PCM sound pack is ~288KB, with form-specific pitches, sweeps and harmonic/noise envelopes. No music, voice replicas, copyrighted samples, internet services or paid APIs are used.
- A single AudioStreamPlayer child on the player handles successful charged-super casts at a restrained -15dB. Sounds are tied to the original casting form; duplicate attacks blocked by shared cooldown do not replay the cue.
- Headless/server tests do not initialize an audio device or hold unnecessary sound resources. Normal desktop sessions load WAVs on demand and the player stops/unloads the active stream when leaving the scene.
- tests/all_super_audio_cues.gd confirms that every form maps to an imported WAV of the expected duration and records only a single successful cast; tests/super_audio_display_smoke.gd verifies all fifteen play through a real desktop AudioStreamPlayer while muted for QA.
- The generated WAV pack was checked for valid mono PCM metadata, unique fingerprints, duration and safe signal levels. Both tests are included in the standard playability gate (desktop test only in --visual mode).

### Scaled visual impact reactions for heavy and crushing hits (2026-11-21)
- The shared non-colliding CombatImpactFX now distinguishes accepted light (<32 damage), heavy (32–69.99 damage), and crushing (70+ damage) hits with angular shock fractures and a second radiant crush wave.
- Existing target scripts still own damage and interrupt logic. This is purely cosmetic: no added stun, hitbox, extra damage or duration, and protected bosses still reject hits before generating any impact visual.
- tests/impact_tier_feedback.gd verifies threshold boundaries, world placement, clean removal, and absence of collision nodes for all tiers.
- tests/impact_tier_visual_smoke.gd captures light/heavy/crushing effects on the real AMD GPU. All three renders passed, with clear pixel differences between tiers.
- Five existing impact, boss immunity, stage combat and effect-lifetime regression scripts passed. Both checks now run through qa/run_playability_gate.sh (visual captures only with --visual).

### Crowded impact burst lifetime stress (2026-11-21)
- tests/crowded_impact_fx_stress.gd spawns four sequential sets of 40 light/heavy/crushing impacts with real Godot processing, a total of 160 effect instances.
- All 160 effects expired after their existing 0.34-second lifespan, and zero impact nodes remained after each wave. No hitboxes or damage are introduced.
- The test now runs in qa/run_playability_gate.sh and helps catch retained effects after wide supers or tightly clustered enemy encounters.

### Living World creature sprite recoil by accepted hit strength (2026-11-21)
- Stalkers, winged Leapers, and crouched Spore creatures now briefly shove and lean away from the player's accepted hit. Light, heavy, and crushing hits use three separate recoil strengths, fading over 0.32 seconds.
- Recoil is applied only to the creatures' draw transform, never to their physics/collision body, patrol origin, velocity, health bar or existing attack-warning timer. Defeated creatures still despawn normally.
- tests/living_enemy_hit_recoil.gd verifies hit-strength thresholds, left/right reaction direction, finite recovery, original movement speed, unchanged attack warning and damage for each of three kinds.
- tests/living_enemy_hit_recoil_visual.gd captures idle, heavy, and crushing poses for all three kinds in the Living World, nine actual AMD GPU frames. All renders passed, and each kind's idle/heavy and heavy/crushing images differ measurably.
- Six targeted combat and art regressions passed. Both tests are included in qa/run_playability_gate.sh, with GPU captures only during --visual mode.

### Toybox tin soldier and stitched doll hit reactions (2026-11-21)
- Tin soldiers now compress and tilt rigidly after a hit, while stitched dolls swing more loosely. Impact strength follows the same light/heavy/crushing categories as the Living World but uses distinct Toybox mechanics and a short 0.34-second recovery.
- Only the visual drawing transform changes. Toybox creature collision bodies, attack clocks, spring-attack recoil, movement and health bars remain unaffected.
- tests/toybox_enemy_hit_recoil.gd tests both creatures and all three strength tiers plus facing and recovery. tests/toybox_hit_recoil_visual.gd renders idle, heavy, and crushing poses for both enemy types in the real Toybox scene.
- Six actual GPU captures passed with measurable visual differences. Four targeted gameplay, campaign and art regressions passed. Both tests are integrated into qa/run_playability_gate.sh.

### Ocean hit reactions (v14.7)
- All four underwater creatures now squash/tilt with distinct damage-scaled artwork recoil, without shifting their gameplay nodes or attack timing.
- Added a headless Ocean recoil regression and wired it into the playability gate.

### Graveyard skull impact reaction
- Damage-scaled loose-bone body recoil responds to light, heavy, and crushing strikes. Bone-rain aim warnings and health UI remain anchored; jaw interrupt behavior is unchanged.
- Added regression coverage for recoil strength, recovery, direction, and invariant target marker.

### Sugar biome hit animation
- The smiling candy enemy now squashes and springs away from light, heavy, and crushing impacts. Its warning radius and actual blast damage remain anchored.
- Added a focused regression for recoil recovery, attacker direction, and invariant blast reach.

### Clockwork impact response
- Mechanical gear enemies rock rigidly while numeral creatures buckle and tilt on light/heavy/crushing hits. Artwork-only transforms reset before aim warnings and health bars.
- Added regression coverage for attack timing, position, direction, and recoil recovery; muzzle and stagger behavior remains unchanged.

### Spore biome hit feedback
- Capcrawlers wobble elastically while spitters hunch under light, heavy, and crushing hits; transforms affect creature artwork only.
- Moved spore aim warnings and flying projectile visuals outside the recoil transform, preserving accurate telegraphs and projectile motion.
- Added focused headless recoil regression to the playability gate.

### Gravity sentry visual hit wobble (2026-11-22)
- Floating royal sentries now recoil with a brief angular body distortion and directional squash for light, heavy and crushing hits. The animation fades over 0.34 seconds.
- The effect is sprite-only: floating patrol center, aiming line, HP bar, disc projectile spawn and 32-damage cast disruption threshold remain unchanged.
- tests/gravity_sentry_hit_wobble.gd verifies tier strength, facing, finite recovery, unchanged hit damage and aim, and the original heavy-hit disruption. tests/gravity_sentry_hit_wobble_visual.gd renders idle, heavy and crushing sentry poses in a real Gravity chapter GPU scene.
- All three GPU frames are distinct, and five targeted Gravity/combat regressions passed. The tests are included in qa/run_playability_gate.sh.

### Forge furnace sentry weighted hit recoil (2026-11-22)
- Added visual shell compression, lateral recoil and short 0.36-second mechanical recovery for light, heavy and crushing accepted hits. This visually distinguishes furnace sentries from Gravity's unstable floating distortion and Spore's organic impacts.
- Forge molten strike aim markers, the original patrol origin, attack clock, physical position, and existing 38-damage pressure vent counterplay remain unchanged.
- tests/forge_furnace_hit_recoil.gd verifies the three damage tiers, recoil recovery, unchanged aim/origin, and original warning interrupt logic.
- tests/forge_furnace_hit_recoil_visual.gd renders three actual Forge GPU frames. All poses visibly differ, and the original pressure vent, creature animation and morph stage-combat tests pass.
- Both Forge and Gravity recoil tests and their renderer captures now run through the combined playability gate.

### Library ink wraith hit recoil (2026-11-22)
- Library ink wraiths now visually deform, lean, and recoil away from the attacker for light/heavy/crushing accepted hits, recovering over 0.32 seconds. Their floating manuscript mantle participates in the motion.
- The hover center, projectile direction, three-shard warning lines, HP bar and existing 26-damage cough-interrupt mechanic are unchanged. The effect uses a drawing transform only and adds no damage or physical movement.
- tests/library_wraith_hit_recoil.gd verifies the three reaction tiers, recovery, aim stability, and preservation of cough counterplay. tests/library_wraith_hit_recoil_visual.gd captures idle/heavy/crushing frames from the real Library stage.
- All three GPU poses and five Library/combat regressions passed. Integrated into the playability gate and its optional visual mode.

### Void fragmented recoil and anchored Reality Rip (2026-11-22)
- Void enemies now visibly shear and lean into light, heavy and crushing recoil for 0.36 seconds after taking damage. Body fragments move via draw transforms only.
- The original hovering origin, fixed Reality Rip marker, damage radius and attack warning remain unchanged. A crushing hit does not incorrectly cancel the attack or move the warning.
- tests/void_fragment_hit_recoil.gd verifies tier strengths, finite recovery and unaltered fixed-target attack. tests/void_fragment_hit_recoil_visual.gd renders idle, heavy and crushing states from the actual Void chapter.
- Three GPU frames and five related combat/animation checks passed. Headless and GPU checks have been added to the combined playability gate.

### Mirror reflection creature hit fracture (2026-11-22)
- Mirror enemies now visually shift, shear and briefly fracture in response to accepted light, heavy and crushing hits. The recoil lasts 0.34 seconds and follows the direction of the attacker.
- The existing post-cast shard recoil is separate; the real/echo attack targeting markers, attack warning time, hover center, damage and health bar stay in their original positions.
- tests/mirror_enemy_hit_fracture.gd validates three impact tiers, recovery, both attacker directions and unchanged twin strike markers. tests/mirror_enemy_hit_fracture_visual.gd captures idle/heavy/crushing reactions from a real Mirror chapter scene.
- Three actual GPU renders and focused Mirror/combat regressions pass. Both checks are integrated into the full playability gate.

### Super motion QA teardown fix (2026-11-22)
- The visual-mode playability run exposed residual Godot object/resource references when tests/super_signature_motion_audit.gd quit immediately after sampling all fifteen super animations.
- The test now releases its real campaign scene and yields one frame before exiting. All fifteen motion checks still pass, and the audit no longer emits resource leaks. Actual combat/super mechanics are unchanged.

### Super reach GPU audio teardown fix (2026-11-22)
- The full visual gate exposed a second existing test teardown issue: tests/super_visual_reach_smoke.gd released its scene while the final Chimera super WAV playback was still referenced by the audio server.
- The test now explicitly stops and unloads its final clip, allows an audio/process frame, and then releases the stage. All fifteen super visual captures still pass, and Godot exits without leaked WAV playback resources. No production super audio or damage logic changed.

### Crowded combat impact readability (2026-11-22)
- Nearby accepted HitImpactFX effects now soften redundant overlapping flashes within 96px, evaluated only once at spawn to avoid expensive per-frame pairwise density scans. The first hit stays fully bright, and later light hits gently fade to a minimum 34% visual opacity.
- Heavier confirmed hits retain a minimum 62% opacity; crushing hits retain at least 82%, so powerful strikes still stand out. Distant attacks remain 100% bright.
- This changes only CanvasItem visual transparency: effects are still spawned, preserve their three damage tiers, do no damage of their own, have no colliders, and expire after the original 0.34 seconds. Godot's automatic duplicate node renaming is handled by identifying impact scripts rather than node names.
- tests/dense_impact_readability.gd validates repeated clustered hits, heavy/crushing visibility floors, distant full-bright effects, queued-for-deletion exclusion, and complete effect cleanup. All five targeted impact and morph-combat regressions passed. The new check is in qa/run_playability_gate.sh.

### Simulated crowded battle live GPU frame pacing (2026-11-22)
- tests/crowded_live_gpu_combat.gd loads a real Living World chapter scene and places fifteen animated Living World enemy sprites around the player. Over 180 displayed frames (~3 seconds at 60Hz), it generates 180 authentic tiered impact effects in repeated volleys and measures the actual GPU-presented frame intervals.
- On Genesis (Godot 4.7.2, Radeon RX 9070), the current observed median was ~16.66ms and 95th-percentile ~16.93ms; as many as 36 simultaneous impact nodes were present. All visuals expired, and a 1152x648 mid-volley screenshot was saved to qa/screenshots/crowded_combat/mid_volley.png.
- This diagnostic exercises actual sprite drawing, Godot rendering, and hit FX lifecycle but intentionally uses scripted volley generation and manually advances enemies. It is **not** a full player-controlled, enemy-AI-on simulation; real crowded gameplay and low-end hardware performance still need separate playtesting.
- The optional qa/run_playability_gate.sh --visual suite now runs this live GPU stress diagnostic; no gameplay damage, attack mechanics, camera shake or timings were changed.

### Real enemy-AI crowded GPU encounter baseline (2026-11-22)
- tests/crowded_real_ai_gpu_combat.gd extends the scripted visual load test with an actual Living World encounter. Twelve Stalker, Leaper, and Spore bodies have their native Godot physics/AI enabled for 240 frames, while the stationary hero absorbs genuine proximity damage and releases Phoenix's actual charged super through the existing input path.
- Both baseline runs on Genesis (Godot 4.7.2, AMD Radeon RX 9070) saw all twelve enemies move, up to eight concurrent attack-warning states, one accepted player damage event (10 HP), and ten enemies struck by the Phoenix super. Median frame intervals were 16.67ms and 16.66ms, with 95th-percentile intervals of 17.06ms and 17.14ms.
- The actual 1152x648 rendered encounter image lives at qa/screenshots/crowded_ai_combat/super_and_ai.png; the file is excluded from Git as a generated QA screenshot. A repeat run reproduced the behavior without parse, assertion, or resource-leak errors.
- The test uses the actual game stage and genuine enemy patrol/attack physics rather than manually advancing enemies, but the hero is stationary and no human control is exercised. Eight overlapping telegraphs are a readability concern for hands-on QA, not grounds to silently reduce enemy difficulty.
- The test runs in qa/run_playability_gate.sh --visual only and reports real mean/median/p95 frame pacing. It does not impose a hardware-specific FPS threshold.

### Moving-player, native-AI crowded GPU combat test (2026-11-22)
- tests/crowded_moving_ai_gpu_combat.gd complements the stationary real-AI baseline by letting the genuine player physics process movement inputs while twelve Living World enemies patrol, leap and cough normally. A Phoenix super is cast through the regular Input action mid-encounter.
- Two consecutive Genesis GPU runs confirmed all twelve enemies moved, eight maximum simultaneous attack-warning states, four accepted player damage events (40 HP lost), and eleven enemies struck by the Phoenix super. The player's tracked horizontal span was ~65.6px; frame-time medians were 16.67ms, with p95 values of 17.43ms and 17.25ms.
- The real frame is saved to qa/screenshots/crowded_moving_ai_combat/moving_super_and_ai.png (generated QA files ignored by Git). This scenario now runs as part of the optional visual playability gate.
- These are automation-controlled movement inputs, not subjective human playtesting. Their acceptance checks require significant movement, genuine enemy warnings, accepted contact damage and a successful multi-target super; no production mechanics were modified.

### Anchored Living World warnings during body recoil (2026-11-22)
- Living World's Leapers and Spore creatures previously drew their attack-warning rings inside a temporary sprite recoil transform. A heavy or crushing impact could shift the visible warning without shifting the actual attack location.
- Their warnings now render after resetting the creature's local draw transform, following the world-space collision body instead of visual recoil. A brighter final pulse emphasizes imminent attacks, while Spore's genuine 120px damage radius remains fully outlined. No attack timing, damage, physics or warning duration is altered.
- tests/living_warning_recoil_anchor.gd verifies original damage, warning timing and collision position through crushing recoil for both warning-producing creature kinds. tests/living_warning_recoil_visual.gd renders two poses for each kind on the real GPU.
- GPU comparisons measured visibly different recoil bodies while all six sampled warning-ring pixels remained identical at a fixed world-space radius for each kind. The headless and optional GPU checks are integrated into qa/run_playability_gate.sh.

### Native crowded dodge and counterattack regression (2026-11-22)
- Added tests/human_dodge_counterattack_window.gd, which verifies the Human Shift dodge grants temporary damage immunity, sustains momentum, becomes vulnerable after the active window, respects its original cooldown, and lets the normal morning-star counterattack connect. No production dodge or combat tuning changed.
- Added tests/crowded_human_dodge_gpu_combat.gd, a 240-frame real GPU encounter with twelve native-physics Living World enemies and the player's real movement, dodge and melee attack input. It tests an accepted collision, temporary dodge immunity, cooldown rejection, post-dodge vulnerability and actual counterattack damage.
- Two successive Genesis GPU runs saw all twelve enemies move, eight peak overlapping telegraphs, four to five observed contact-damage events, and three enemies struck by a Human melee counterattack. The observed median frame interval was approximately 16.65-16.68ms, with p95 of 17.07-17.39ms; these are machine-specific diagnostics rather than guarantees.
- A 1152x648 screenshot is written to qa/screenshots/crowded_dodge_ai_combat/dodge_counter_ai.png, excluded from Git as generated QA output.
- The deterministic headless test runs in qa/run_playability_gate.sh; the moving real-AI GPU scenario runs only in --visual mode. Tests reinforce existing behavior and do not modify gameplay source files.

### Heart Regent dodge and counterattack boss regression (2026-11-22)
- tests/heart_regent_dodge_counterplay.gd directly exercises the real Heart Regent boss and Human's normal Shift dodge and morning-star input (not a boss dummy). The test verifies that the phase-one 160px slam and phase-two 250px pulse are blocked during dodge invulnerability, deal their unchanged 22/17 damage outside the window, and that an enraged slam still deals 29 damage.
- After recovery, Human's first morning-star swing hits the real active boss at its correct 91px attack range. The test follows the boss's actual gravity-driven position so it does not mistake an out-of-range attack for a broken counterattack.
- This adds defensive boss counterplay regression coverage without changing production damage, warning durations, boss AI or dodge balance. Included in qa/run_boss_warning_audit.sh and therefore the complete playability gate.

### First Smith dodge vs. hammer patterns (2026-11-22)
- `tests/first_smith_dodge_damage_regression.gd` uses the real Human dodge state and First Smith attack resolver to verify all three hammer patterns in both phases: dodge immunity, warning overlap, and unchanged 31/29/35 and 39/38/45 damage after invulnerability. Wired into the boss/campaign gate.

### Confectioner dodge vs. candy attacks (2026-11-22)
- `tests/confectioner_dodge_damage_regression.gd` exercises real Human dodge against all three Confectioner attack patterns in both phases, checking warning overlap, invulnerability, and original 28/25/31 and 35/34/41 damage after dodge expires. Included in the permanent boss gate.

### Dollmaker dodge and damage regression (2026-11-22)
- `tests/dollmaker_dodge_damage_regression.gd` verifies Human's actual Shift dodge immunity against both Dollmaker attacks in both phases, and confirms original 19/22 and 26/30 damage after invulnerability expires. It runs in the permanent boss warning/campaign gate.

### Skywhale dodge and damage regression (2026-11-22)
- `tests/skywhale_dodge_damage_regression.gd` checks actual Human dodge protection from both Skywhale attack resolvers in both phases, and unchanged 24/20 and 31/27 damage when protection expires. Included in the boss warning/campaign gate.

### Spore Queen ground/dive dodge regression (2026-11-22)
- `tests/spore_queen_dodge_damage_regression.gd` uses the actual Human dodge and Spore Queen attack handlers to verify phase-one ground patterns (24/20 damage) and the phase-two ceiling dive (35 damage). Each attack is blocked during dodge invulnerability and deals its original damage after protection expires. Added to the permanent boss/campaign gate.

### Inverted Monarch dodge regression (2026-11-22)
- `tests/inverted_monarch_dodge_damage_regression.gd` tests actual Human dodge against both Inverted Monarch attacks in phases one and two, verifying no damage inside the dodge window and original 25/21 and 33/30 damage afterward. Integrated into the boss/campaign gate.

### Unwritten Author dodge regression (2026-11-22)
- `tests/unwritten_author_dodge_damage_regression.gd` confirms actual Human dodge immunity from both Unwritten Author attacks in two phases and intact 26/22 and 34/31 damage afterward. Included in the boss/campaign gate.

### Clockkeeper dodge and temporal snare immunity (2026-11-22)
- `tests/clockkeeper_dodge_damage_regression.gd` verifies Human dodge against all three Clockkeeper attacks in both phases, checking unchanged 27/23/9 and 34/32/13 damage outside dodge. The temporal snare now also respects Human dodge immunity and cannot slow a dodging Human; outside dodge, the slow still applies.

### Final remaining boss dodge regression coverage (2026-11-22)
- `tests/other_self_dodge_damage_regression.gd` exercises all three Other Self mirror attacks in both phases, checking dodge immunity and original 28/24/32 and 36/31/39 damage after dodge.
- `tests/bone_cathedral_dodge_damage_regression.gd` exercises all three Bone Cathedral attacks across both phases, checking dodge immunity and unchanged 29/27/32 and 38/36/43 damage outside dodge.
- `tests/unmaking_dodge_damage_regression.gd` exercises all three Unmaking attacks across both phases, confirming dodge immunity and unchanged 32/30/38 and 42/41/48 damage outside dodge. Existing boss-warning geometry tests continue to cover Unmaking's scripted regeneration.
- Dedicated dodge-and-damage regression scripts now cover all twelve bosses in `qa/run_boss_warning_audit.sh`.

### Human combat animation timing and dodge polish (2026-11-22)
- Human morning-star chain animation now uses the actual .30s attack recovery (or longer when temporally slowed) rather than an unrelated .38s visual timer. Each strike has three fading iron-ball echoes, smooth angular swing easing and matching chain movement.
- Human dodge now has blue directional afterimage arcs and an ending immunity spark; generic attack trails sweep with attack progress instead of showing a stationary slash for the entire recovery. This is visual-only: hitboxes, damage, cooldowns, reach and invulnerability are unchanged.
- `tests/human_combat_animation_polish.gd` checks timing of all three Human chain stages under normal and temporal-slow conditions; this test is integrated into the permanent playability gate.
- `tests/human_combat_animation_visual.gd` verifies early/mid/late morning-star poses and the active/ending dodge in actual GPU frames; wired into the optional `--visual` gate.

### Color-coded boss defeat dissolution (2026-11-22)
- All 12 arena bosses now spawn a detached, palette-matched 0.82-second defeat dissolve: an expanding two-ring shockwave, drifting angled fragments, and a collapsing core. The effect spawns immediately before the existing defeat signal so it survives the boss node being freed, contains no colliders, and leaves rewards/phase logic unchanged.
- `tests/boss_death_dissolve_regression.gd` defeats all twelve actual boss scripts and checks each dissolve spawns once, contains no children, and frees itself after its duration. Integrated into the boss/campaign regression suite.
- `tests/boss_death_dissolve_visual.gd` compares real GPU frames at early, middle and late dissolve times; integrated into the optional `--visual` playability gate.

### Biome-specific atmosphere and depth treatment (2026-11-22)
- All twelve backgrounds retain their hand-painted illustrated backdrops, chapter geometry and existing animated landmarks. A reusable, intentionally subtle `environment_atmosphere.gd` layer adds independent foreground-depth light shafts, deterministic drifting motes, and restrained thematic accents, each with unique matching palettes and motion. Living vessels, nursery dust, rising ocean bubbles, fungal luminescence, gravity arcs, manuscript dust, clockwork brass, mirror glass glints, candy crystals, graveyard ash, rising forge cinders and void fragments remain distinct.
- Attached to the actual world/scenery nodes for Living, Toybox, inverted Ocean, Spore, Gravity, Library, Clockwork, Mirror, Sugar, Graveyard, Forge and Void, without adding physics, input, lights, save flags, or new warnings. Background art and collision gap geometry remain intact.
- `tests/environment_presentation_regression.gd` checks all twelve unique palettes, motion clocks and collision-free layers. `tests/environment_presentation_gpu.gd` captures and compares on/off and animated frames on the actual GPU for all twelve worlds, verifying visible depth and motion. Both run in the permanent playability gate (GPU checks with `--visual`).

### Twelve-world authored environmental motifs (2026-11-22)
- The already-tested atmospheric art layer now adds restrained, original biome-specific architectural line motifs in all twelve regions: Living capillaries, Toybox stitched mobiles, Ocean bubble halos, Spore gills, Gravity crowns, Library books, Clockwork dials, Mirror fractures, Sugar swirls, Graveyard crosses, Forge crucibles, and Void broken rings. Motifs are translucent, slow, and cannot interfere with hitboxes or hazard telegraph geometry.
- Ocean's visual motifs repeat through its tall vertical ascent instead of appearing only near the bottom. `tests/environment_presentation_gpu.gd` now also saves twelve review PNGs under the untracked `qa/screenshots/environment_presentation/` folder, and compares visible moving art on a real GPU.

### Full-length backdrop coverage: Toybox and Ocean (2026-11-22)
- The Toybox illustrated painting covers x=0–2700 while gameplay extends to x=4200. `toybox_scenery.gd` now draws a painted-edge-derived extension and distant stitched curtains, animated porcelain mobiles and subdued wallpaper in the later rooms. The transition never changes playable floor rectangles, enemy hitboxes, or checkpoint logic.
- The Ocean painting starts at TOP=-4400 and ends at -320 while its vertical route continues to BOTTOM=580. `ocean_world.gd` continues the painting's bottom row through the missing 900 units, using restrained sediment bands, drowned-column silhouettes, and drifting bubbles. Floating water pockets and their collision rules stay unchanged.
- `tests/toybox_ocean_backdrop_coverage.gd` checks coverage and collision-free artwork; `tests/toybox_ocean_backdrop_visual.gd` captures four actual GPU frames in transition and late-world areas. Both are integrated into the full gate; screenshots are untracked under `qa/screenshots/backdrop_continuations/`.

### Chapter-end presentation consistency (2026-11-22)
- A shared visual-only `chapter_completion_art.gd` decorates the Toybox through Void completion screens with restrained animated corner filigree, a rotating central chapter crest, floating edge fragments, a twelve-chapter progress constellation, and a distinctive biome palette. It draws behind existing completion text without changing button bindings, chapter destinations, save data, or pause rules.
- `tests/chapter_completion_art_regression.gd` instantiates all eleven actual completion screens to verify art identity, draw order, mouse transparency and paused updates; integrated into the standard playability gate.
- `tests/chapter_completion_art_visual.gd` checks visibility, motion and palette changes using real GPU captures; integrated into the optional `--visual` gate. World I retains its existing dedicated completion screen.

### World I chapter-completion presentation parity (2026-11-22)
- The original Living World completion screen now reuses the shared cosmetic `chapter_completion_art.gd` overlay (chapter zero), giving its Heart Regent victory screen the same corner filigree, animated crest, and chapter markers as the remaining eleven chapters. The existing World I custom completion typography, close signal, save and Toybox navigation remain unchanged.
- Replaced the outdated "NEXT WORLD PLAYABLE PROTOTYPE" victory subtitle with "THE NEXT TRANSFORMATION AWAITS". The actual project remains a development build; this is in-game presentation text only.
- `tests/chapter_completion_art_regression.gd` now tests all twelve chapter end screens including World I's real Toybox transition.

### Biome-themed checkpoint markers (2026-11-22)
- All nine chapters previously reusing Gravity's purple checkpoint now use separate palettes and readable symbols: Toybox doll face, Gravity crown, Library book, Clockwork dial, Mirror fracture, Sugar swirl, Graveyard cross, Forge hammer and Void broken ring. Existing Spore and other chapter-specific checkpoints remain unchanged.
- `gravity_checkpoint.gd` remains the shared visual script, now with a configurable `biome` index and palette. Existing `activated` flags, checkpoint positions, persistence and healing logic are unchanged. The marker adds no collision or input interaction.
- `tests/biome_checkpoint_identity.gd` verifies all nine actual chapter scenes attach the correct visual identifiers and no extra colliders; `tests/biome_checkpoint_visual.gd` validates all nine dormant-versus-activated GPU renders and saves reference screenshots under untracked `qa/screenshots/checkpoint_identity/`. Integrated into standard and optional GPU regression gates.

### Transformation pickup visual presentation (2026-11-22)
- All twelve collectible transformation cores now have palette-matched animated halo rings, slowly orbiting points and fine drifting sparks beneath the existing collectible symbols. The new shared `mutation_pickup_aura.gd` is a child Node2D of each pickup, with no hitboxes, input or unlock logic and a negative draw order behind each original icon.
- `tests/mutation_pickup_aura_regression.gd` verifies all twelve pickup nodes attach the correctly configured cosmetic aura. `tests/mutation_pickup_aura_visual.gd` verifies real GPU visibility and motion, and saves twelve reference PNGs under untracked `qa/screenshots/mutation_pickups/`. Both tests are integrated into the playability gate.

### First-time transformation reveal presentation (2026-11-30)
- Every collectible mutation unlock now triggers a 2.35-second nonblocking animated screen-space reveal, displaying the newly earned form name and J/L combat hints with a distinct matching palette. A brief ring burst, orbiting flecks and a restrained top-third dark panel create a consistent reward moment while leaving the playable floor and controls available.
- The reveal runs only in `unlock_*()` when the form was previously locked. `restore_*()` calls for saved progress, duplicate pickups and ordinary form switching never replay it. The existing unlock flags, saving flow, morph locks, attacks and movement are untouched.
- `tests/mutation_unlock_reveal_regression.gd` checks all twelve first-time/restore/repeated unlock paths and cosmetic-only layer properties; `tests/mutation_unlock_reveal_visual.gd` verifies GPU visibility, motion and form identity. Both are in `qa/run_playability_gate.sh` (GPU under `--visual`).

### Campaign route and checkpoint regression baseline (2026-11-30)
`qa/run_playability_gate.sh` now includes four previously available but
non-mandatory campaign readiness audits. Together they cover eleven expanded
horizontal routes, twelve-stage heal/persistence sequencing, and late-world
boss-entry ordering. The gate checks expected per-world results as well as the
Godot process exit code, preventing silent partial passes. User save and
controls are restored by the existing gate cleanup handler. This change adds
regression coverage only; it does not change game collision, pacing, health or
stage sequencing. It is not a substitute for hands-on difficulty playtesting.

### Standalone Linux playtest build (2026-11-30)
The repo now includes `export_presets.cfg` and `qa/build_linux_playtest.sh`
for creating a Linux x86_64 gameplay test package with zero paid tools or
external export-template installation. Godot's existing local executable is
bundled with a resource PCK. The output defaults to `~/FLESHSHIFT-playtest/`,
contains a `Play-FLESHSHIFT.sh` launcher and `README.txt`, and generates a
shareable `FLESHSHIFT-linux-x86_64-playtest.tar.gz` without any user saves.

The runner uses the directory-local `userdata/` profile to keep playtest
progress separate from the editor and existing development desktop shortcut.
Each build exports into a temporary file, validates the standalone pack with
a short headless startup, then replaces the playable PCK; it never deletes
`userdata/`. The full runtime is bundled (approximately 140 MB unpacked) because
optimized export templates are not installed, so this is a playtest artifact,
not the final redistributable production build. A real graphical title-screen
smoke run was also validated on Genesis at native Godot 4.7.2, and the existing
regular save file was byte-for-byte unchanged.

### Windows x64 playtest package (2026-11-30)
- A `Windows Playtest` export preset and `qa/build_windows_playtest.sh` allow Linux Mint/Genesis to export a Windows-specific PCK and package the official Windows Godot 4.7.2 x64 editor/runtime as `FLESHSHIFT.exe` alongside it. The same-name PCK can be loaded using the included `Play-FLESHSHIFT.bat`, which specifies `--main-pack` explicitly. No paid service or Windows compiler is needed; the official runtime archive is cached under `~/.cache/fleshshift/windows-runtime/`.
- The ZIP is placed at `~/FLESHSHIFT-windows-playtest/FLESHSHIFT-Windows-x64-playtest.zip`. It includes the Godot MIT license, a README, the launcher, an executable, game data, and SHA-256 checksums, and contains no saved games or user data.
- The build verifies the official ZIP, Windows PE32+ executable header, Windows export operation, ZIP integrity, SHA-256 of the executable and PCK, and a cross-platform headless packed-game startup on Linux. **Windows launch and gameplay have not yet been tested on actual Windows hardware.** This is a development playtest package, not a signed production release.

### Offline Windows playtester feedback form (2026-11-30)
- `qa/tester_feedback.html` is packaged alongside the Windows playtest as `FLESHSHIFT-Feedback-Form.html`. It is a responsive offline HTML questionnaire covering technical setup, progression, a five-point enjoyment score, liked/disliked elements, favorites, pacing, difficulty, bugs, save/reload, and recommendations.
- User-directed delivery: the **Email report to Cary** button creates a `mailto:` draft for `cary.ortiz@proton.me`. It does not transmit feedback itself or bypass the tester's email app; the tester must click **Send**. Copy-to-clipboard and locally saved text report are fallback options, especially when the browser has no configured email handler or the report is too long for a mailto link. No server, paid service, analytics, or automatic transmission is involved.
- The Windows package README points testers to the form, and its ZIP inclusion is checked during packaging. Do not assume responses were sent unless the tester's email app confirms this.

### Windows tester build provenance (2026-11-30)
`qa/build_windows_playtest.sh` generates a per-build manifest and injects its
Git revision, dirty/clean source indicator and UTC build time into the HTML
feedback form before packaging. The questionnaire's generated email/copy/text
output automatically includes the build ID. This metadata is generated locally
without network telemetry or tester-identifying information. Review
`BUILD-INFO.txt` alongside incoming bug reports to reproduce their build.

### Checkpoint activation and respawn readability (2026-11-30)
A checkpoint earned in an expanded corridor now briefly displays a green pulse,
particle ring and `CHECKPOINT SAVED +20% HP` cue above the player. On defeat,
the respawn point instead emits a short blue `CHECKPOINT RECOVERED` cue. These
are player-relative visual-only effects; first-stage restores and ordinary
`set_checkpoint()` calls do not report new healing. They do not alter checkpoint
save files, positioning, healing amounts, combat damage or the existing respawn
invulnerability. `tests/checkpoint_feedback_regression.gd` checks mechanics and
nonvisual properties; `tests/checkpoint_feedback_visual.gd` checks actual GPU
rendering and animation. Both run through the normal QA gate (GPU under
`--visual`).

### Clean combat state on checkpoint respawn (2026-11-30)
Death/respawn now cancels all pending player-owned delayed attack cues (Parasite
aftershock, Leviathan second wave) and resets action/animation timers and
hit-confirm pulses so a discarded attack cannot emerge after returning to a
checkpoint. Earned forms, mutation XP/stage and individual super meters remain
intact; existing health refill, Last Stand reset, checkpoint placement and
brief damage immunity are unchanged. `tests/respawn_combat_state_regression.gd`
verifies this behavior and is part of `qa/run_playability_gate.sh`.

### Clean late-world boss retries (2026-11-30)
Nine late-game stages (Spore, Gravity, Library, Clockwork, Mirror, Sugar,
Graveyard, Forge, Void) listen for the player's existing checkpoint respawn
and, **only while a live boss fight is underway**, defer a reload of the
current scene. The last checkpoint is reloaded from saved progress, while the
boss receives full health and fresh entrance/attack/phase state. Ordinary
corridor deaths keep the existing in-place respawn, and defeated bosses are
never resurrected. This prevents half-damaged bosses and lingering boss
telegraphs from continuing offscreen while a player returns from a death.
`tests/boss_retry_after_respawn.gd` verifies ordinary, active-boss and
post-victory paths across all nine chapters; it is mandatory in the normal
boss/campaign QA suite. Tests save and restore the user's progress file.

### Clean first-three-world boss retries and rematches (2026-11-30)
The Living, Toybox and Ocean chapters now subscribe to the player's existing
`respawned` signal. Ordinary corridor deaths continue to respawn immediately.
Dying inside an active, undefeated boss attempt reloads the chapter from its
persisted checkpoint, clearing the old boss HP, cinematic phase and warning
state. Living and Toybox support optional rematches after a permanent victory;
those retries replace the temporary boss in-place rather than reloading the
chapter and losing the rematch. Ocean always spawns a Skywhale encounter even
on saved-victory revisits, so its normal chapter reload is safe. A defeated
boss is never resurrected merely because the player falls later.
`tests/boss_retry_early_worlds.gd` checks six paths (first fight and replay
in all three early worlds), saved progress preservation, unaffected corridor
deaths, and post-victory falls. Its calls are included in the mandatory boss
QA suite; the gate backs up and restores the player's save file.

### Title-screen chapter selection (2026-11-30)
The title menu now has a compact `CHAPTER SELECT` option alongside `CONTINUE`
and `PLAY WORLD I`. Its scrollable chapter list shows all 12 named worlds,
but enables only those up to the highest chapter established by saved
checkpoints, boss victories or earned transformations. Later chapters visibly
remain locked. Selecting an unlocked earlier world loads it without mutating
existing saves; Continue still goes to the latest grounded chapter. Chapter
selection and the controls help panel close one another and Escape closes the
selection panel. The `_open_chapter` guard enforces the same unlock ceiling
as the visible disabled buttons. This is especially useful for returning to
an earlier encounter during beta playtesting, without introducing cheats or
new progression flags.
`tests/title_chapter_select_regression.gd` checks fresh and advanced saves,
locks, panel behavior, earlier-world transitions, and progress preservation.

### Chapter selection keyboard/controller focus (2026-11-30)
Menu startup focuses Continue. Opening Chapter Select now focuses the highest
unlocked world and lets Godot's standard keyboard/controller focus navigation
scroll that entry into view, rather than always starting at World I. Escape
or `ui_cancel` closes the selection/help overlay and returns focus to its
original menu button. Pressing Enter while a menu button is focused no longer
triggers a competing global Continue shortcut. The chapter selection test
asserts correct focus restoration for both fresh and advanced saves.

### Windows playtest diagnostics (2026-11-30)
- `Play-FLESHSHIFT.bat` launches Godot with `--log-file` pointing to `FLESHSHIFT-Last-Run.log` beside the extracted game. This is a local diagnostic aid; it is overwritten by another launch and is not part of the distribution ZIP. A nonzero game exit code displays a troubleshooting reminder.
- `TROUBLESHOOTING-WINDOWS.txt` describes safe reporting, privacy review, and how to use the existing offline feedback form. The form offers an optional excerpt field for reviewed warning/error lines. Logs are **not** transmitted automatically; the tester explicitly emails the report or attaches a reviewed file. Hard crashes are not guaranteed to be captured.
- `qa/verify_windows_diagnostics.py` checks the exact Windows ZIP contents, local-log launch flag, troubleshooting/help text, stamped build ID, recipient, and exclusion of local saves/logs. It cannot validate actual Windows game execution, which requires a Windows tester.

### Living World leaper attack fairness (2026-11-30)
- Leaper enemies previously started the 230 px/s, -420 px vertical lunge **before** displaying their 0.45-second warning; the ring was mostly post-attack decoration. Leapers now hold still and show the visible ring during a full 0.45-second windup, then leap.
- Direction is committed at warning onset so players can dodge to the other side instead of being retargeted after the telegraph. The jump speed, contact damage, ordinary patrol, collision and reward are unchanged.
- `tests/living_leaper_prejump_warning.gd` verifies warning visibility, lack of a premature leap, locked direction, and the actual delayed jump, and runs in `qa/run_playability_gate.sh`.

### Toybox tin soldier attack warning and floor separation (2026-11-30)
Tin Soldiers previously dealt a charged 12-damage strike immediately on
entering the attack lane, including when the player stood on a different
vertical platform. The strike now has a visible gold-ring 0.48-second windup.
The soldier holds still and locks its strike direction until release; moving
behind it or outside its 75-pixel horizontal and 60-pixel vertical attack lane
avoids the charged strike. Ordinary collision contact damage and cooldown,
patrol, health and rewards are unchanged. `tests/toybox_soldier_strike_warning.gd`
checks timing, evasion and vertical separation in the permanent playability
gate. This changes telegraph fairness without changing the charged damage.

### Ocean Barracuda charge aim commitment (2026-11-30)
The fast Barracuda showed a clear red targeting ray during a 0.72-second
warning but unexpectedly reacquired the player's *new* location on release,
making successful dodges look like hits from an incorrect telegraph. The dash
now uses the direction locked at warning onset. Its 760 px/s charge, 24
contact damage, distance cap and recovery state are unchanged.
`tests/ocean_barracuda_committed_aim.gd` verifies the full warning, a player
moving behind the fish, preserved heading on the transition to attack, actual
horizontal travel along the announced line, and avoiding the displaced player.
The test runs in the full playability gate.

### Spore Spitter braced targeting (2026-11-30)
The Spore Spitter now braces in place during its existing 0.9-second aim
warning rather than continuing to patrol at 41 px/s. The reticle remains
at the original target position (it was already a committed shot), making the
aim lane more readable and easier to dodge. Horizontal patrol resumes after
the spore launches. The 365 px/s spore, 14 damage, 3.1-second cooldown,
interruption on heavy damage, and crawler movement are unchanged.
`tests/spore_spitter_stationary_aim.gd` checks the pause, locked aim, launch,
projectile speed, and movement recovery in the full QA gate.

### Gravity Royal Sentry stable cast origin (2026-11-30)
Royal Sentries now pause their hover-path movement during their existing
0.95-second gravity-disc warning. The aim marker and visible ray therefore
remain rooted at the exact position from which the disc is launched, rather
than sliding as the sentry oscillates. Organic orbital and charging visuals
continue animating, and normal hovering resumes after release or an existing
heavy-hit cast interruption. Disc projectile speed/damage, 32-damage cast
interrupt threshold, cooldown, aim commitment and sentry patrol radius are
unchanged. `tests/gravity_sentry_stationary_charge.gd` checks stable origin,
retained target, disc spawn/direction, hover recovery and interrupt recovery.
This runs in the mandatory gameplay gate.

### Library ink-wraith fixed firing origin (2026-11-30)
The Library Wraith now freezes only its bobbing hover path while charging its
existing 0.85-second three-ink-shard volley. All three ray warnings keep a
stable source and remain aligned with their actual launch directions; ink,
chanting, and tendril animations continue normally. The sentry resumes its
usual hover path after release or heavy-hit cough interruption. Original
290 px/s shard speeds, their 15 damage, the three-shot spread, cooldown,
and the 26-damage interrupt threshold remain unchanged.
`tests/library_wraith_stationary_volley.gd` verifies all three actual shard
origins/velocities, mid-warning animation, locked aim, movement recovery,
and post-interruption recovery as part of the playability gate.

### Clockwork fixed firing origins (2026-11-30)
Both mechanical gears and hostile numeral enemies now suspend their bobbing
hover-path displacement during the existing 0.85-second double-bolt charge.
The warning's aim direction and source stay fixed until two projectiles
launch; motor jitter, gears and spring compression continue animating.
Hovering resumes immediately on shot release and after the existing stagger
interruption. The 290 px/s projectile speed, two-shot +/-0.23 rad spread,
damage, 30-damage stagger threshold, and chrono-slow timing remain unchanged.
`tests/clockwork_stationary_bolt_warning.gd` covers both enemy variants,
charge animation, actual shot origins and directions, hover recovery and
stagger recovery in the normal playability gate.

### Mirror stalker steady strike telegraphs (2026-11-30)
Both ordinary and reflected Mirror Stalkers now freeze only their hover path
during the existing 0.92-second spatial strike warning. Their marked strike
centers already stayed fixed in world space, but the tether to the hovering
enemy slid constantly; it now stays anchored to the actual start position.
Fracture, eyelid, and stutter animations continue. The 64-pixel strike radius,
19 direct / 16 mirrored damage, cooldown, strike location, and existing
recovery remain unchanged. `tests/mirror_enemy_stable_strike_warning.gd`
checks committed real and mirrored positions, fixed tether origin, continued
animation, warning completion, dodge safety, damage and hover recovery.

### Sugar Cupcake swept chomp reliability (2026-11-30)
Cupcake Chompers now perform swept horizontal bite detection across the full
lunge movement each frame. Previously, a large delta could jump from one side
of the hero to the other with neither end position inside the 47px jaw range.
The lunge distance is now strictly capped at its remaining 0.36-second travel
window rather than allowing a long frame to overshoot. Original 265px/s
speed, 94px vertical bite allowance, 0.95-second attack warning, direct
facing commitment, one bite attempt, dodge/invulnerability protection, instant
loss and sugar-pile spit-out sequence remain unchanged.
`tests/sugar_cupcake_swept_chomp.gd` covers frame skipping, lane misses,
travel cap and invulnerability in the mandatory full playability gate.

### Graveyard Bone Rain stationary warning (2026-11-30)
Floating skulls now lock only their hover path during their existing
0.9-second Bone Rain warning. The indicated 69px-radius strike center stays
in world space as before, but the skull-to-marker tether no longer drifts
across the screen. Jaw, bone rattle, and ghost-arm animations continue.
The original 20 damage, 69px danger radius, 2.6s cooldown and 31-damage
jaw-break interruption remain unchanged. Hover resumes after the attack or
successful jaw-break. `tests/bone_skull_stationary_rain_warning.gd` checks
warning origin, continued animation, dodge safety and interruption recovery.

### Forge sentry stationary Molten Strike warning (2026-11-30)
Molten sentries suspend their hover path while charging the existing
0.95-second fixed-position 72px Molten Strike circle, so the orange warning
tether no longer moves relative to the actual strike origin. Their piston,
furnace pulse, ember and body animation channels continue through charging;
22 damage, original warning timing and 2.5s cooldown remain unchanged.
A 38-damage hit still vents the furnace and cancels the strike, with its
recovery timer intact. `tests/forge_sentry_stationary_strike_warning.gd`
verifies fixed warning geometry, animation activity, dodge safety, attack
recovery, vent interruption and resumed hover.

### World XII Void Reality Rip anchored warning (2026-11-30)
Void Fragments freeze only their hover path during the existing 0.95-second
Reality Rip telegraph. The purple 70px-radius impact circle was already fixed
in world space, but the enemy's floating origin made the warning tether slide.
The new hover clock pauses during warning; eye flicker, disintegrating shards,
shiver and internal fracture cycles still advance. Original 26 damage,
2.35-second cooldown and the post-strike afterglow are unchanged. A hit to
the body during charging leaves committed targeting intact.
`tests/void_reality_rip_stationary_warning.gd` checks stability, ongoing
animation, dodge safety, damage recoil and resumed floating.

### Living World visual benchmark: late-corridor atmosphere (2026-11-30)
The three animated organic silhouette ridges had ended abruptly near x=3000,
leaving the expanded World I corridors and Heart Regent approach thinner than
the opening painting. They now extend to the actual 4380px world boundary with
the same breathing cadence. A discreet backdrop-only tissue drapery adds twelve
swaying sinew strands with glowing nodules and forty-two softly drifting
blood-light motes in the final stretch. Rendering is intentionally subdued
behind the player/attacks, with zero new nodes, colliders, save state or
platform changes. `tests/living_depth_continuity_audit.gd` verifies full
ridge bounds and unchanged gameplay state in the playability gate.

### World I living platform surface art benchmark (2026-11-30)
`living_platform_finish.gd` paints every actual physical platform (including
expanded traversal corridors) using the exact same rectangle geometry supplied
by `main.gd`. It adds layered dark-tissue pigment, illuminated flesh rims,
subtle muscle seams and softly beating bioluminescent nodules. Its z=-3 depth
keeps all artwork behind players, foes, hit warnings and HUD while above the
background paintings. Geometry remains restricted to solid collision platforms:
the two extended pits remain open. No new physics, light sources or save state.
`tests/living_platform_finish_audit.gd` verifies correspondence to the actual
platform list, clear pit regions, non-collision and no player movement.

### World I painted-to-procedural continuity review (2026-12-01)
Actual GPU screenshots showed a hard vertical edge at the 2880px boundary
between the illustrated opening and the extended corridor. LivingWorld now
mirrors 320px of the authored painting into the approach with a smooth fading
opacity. The Living-specific extended corridor overlay simultaneously fades
in its ground/backdrop tint across exactly the same 320px, avoiding the former
hard opaque rectangle. Other worlds retain their original paint behavior.
Living-only landmarks replace repetitive bright arcs with varied sinew columns,
soft pulsing cores and off-axis membranous growths; all background layers
remain behind the player, platform rims, hazards and attack telegraphs. The
real viewport was rendered at the transition and boss approach to inspect
readability, then `tests/living_painted_seam_blend_audit.gd` was added to
permanent QA to guard alignment and cosmetic-only behavior.

### World I Heart Regent awakening cinematic artwork (2026-12-01)
The 3.2-second scripted reveal now spawns `heart_regent_entrance_fx.gd`, a
world-anchored, low-z atmospheric rupture that remains full-sized while the
heart beast emerges from a compressed pose. Blood-light columns, eight
asynchronously swaying tendons, rising organic motes and three expanding
ring fragments frame the awakening. The Regent's own chest briefly develops
an internal vascular glow during entrance. The FX remains a cosmetic Node2D
with no physics, hitboxes or save dependencies; it self-cleans .65s after
completion or if its owner is removed. Collision re-enables precisely when
the original entrance finishes; no combat attack radius/damage/cooldown changed.
`tests/heart_regent_awakening_audit.gd` safeguards the timing, footprint,
collision safety and cleanup. Actual GPU pose captures for early, middle,
late and final reveal are in `tests/heart_regent_awakening_visual.gd`.

### World I organic recoil visual production (2026-12-01)
Living stalkers, leapers, and spore creatures now tear short asymmetrical
translucent tissue folds outward along their existing hit-recoil direction.
Heavy and crushing impacts add thin detached splinters, with a softer
life-like flutter for small blows. These marks are part of the existing
enemy's CanvasItem draw pass: no physics bodies, collisions, additional
particles, altered attacks, movement, warnings, health, or saves.
The visuals expire alongside the original 0.32s recoil timer and draw behind
the creature, with the original untransformed health/warning geometry on top.
`tests/living_recoil_tissue_audit.gd` protects directional recoil, original
collision children, and finite visual lifetime; existing GPU captures render
the idle/heavy/crushing silhouettes for all three enemy variants.

### World I cinematic environment lighting and anatomy (2026-12-01)
A new World I-only `living_cinematic_lighting.gd` atmosphere pass covers the
complete 4380px route, from painted opening to Regent approach. Seven soft
vertex-alpha blood-light pools and angled haze shafts support a richer depth
hierarchy; seven enormous swaying anatomical spines, forked ribs, highlighted
joints and subtly floating motes bring the environment into one visual language.
The lighting pass is deliberately a low z=-2 CanvasItem, behind every actor,
warning, portal and HUD element, not an actual Light2D or gameplay system.
Four actual GPU captures were inspected to adjust the first prototype's harsh
concentric rings into continuous radial gradients. The new
`tests/living_cinematic_lighting_audit.gd` safeguards full-world coverage,
layer order and absence of any new physics, children, or player movement.

### World I hero silhouette and illustrated platform faces (2026-12-01)
The Living World platform surfaces gain larger interlocking cellular plates,
subtle scalloped ribbing, vein seams, and pulsing organ centers. All polygon
coordinates are strictly inside the actual collision rectangles. The human
hero's authored sprite is now backed by an asymmetrical charcoal cape with
rose-tinted piping; its shape flexes with walking and dodging but never alters
sprite atlas frames, collision or attacks. Actual GPU screenshots were
captured for the opening transition and Human combat poses.
`tests/living_foreground_hero_art_audit.gd` preserves platform correspondence,
noncolliding art and original hero physics nodes.

### Living World organic save altars and dimensional iris (2026-12-01)
All four World I checkpoint arches now have asymmetrical tissue membranes,
scalloped ribs, organic growth and a six-petal living seed surrounding the
original saved/unsaved colors, indicator glyph and label. The dimensional exit
now grows uneven mandibles, ribbed roots and beating nodules around the existing
swirling violet doorway; its sealed state still displays an unmistakable
crossed gateway, while transport remains the same timed beam and interaction.
Artwork is confined to `living_world.gd` and `world_exit.gd` CanvasItem drawing,
with no collision/save/portal transport changes. Captured an actual Godot GPU
image for the late-world portal. `tests/living_gate_visual_safety.gd` verifies
portal state, no physics or extra children, stable player and save state.

### World II Toybox composition foundation (2026-12-01)
A four-screen actual GPU review of the Toybox painted opening, transition,
haunted corridor and final gate identified a visually flat late nursery with
a sudden transition at the original 2700px painting edge. A 320px feathered
reverse-image bridge now gradually fades that authored nursery wall art into
the existing full-route backdrop. `toybox_patchwork_finish.gd` adds broad
stitched fabric panels, pale piping, embroidered crosses, gently breathing
felt button eyes and scalloped seams to all 4200px of actual traversable
platforms, including the extended gaps. The existing Toybox enemy, gate,
train and checkpoints are unchanged. This low-z layer contains no colliders;
`tests/toybox_patchwork_visual_audit.gd` ensures exact platform boundaries,
clear floor gaps and no player motion, and a four-frame GPU composition
script records the scenery for visual reviews.

### Toybox ghost locomotive character pass (2026-12-01)
The periodic haunted locomotive's three carriage windows now contain puppet
passengers with independently rattling heads and shifting white eyes.
Carriage roofs wear uneven flapping fabric and each carriage trails three
loose chains; the leading boiler face grimaces with a pulsing howl, uneven
scars, and spectral drifting sparks. Existing purple flame plume, flyby
randomization, speed, three altitude bands, cooldown and no-collision behavior
are unchanged. `tests/toybox_ghost_train_visual_audit.gd` verifies movement,
all altitude options, no physics and post-flyby reset. GPU captures for the
three lanes are available via `tests/toybox_ghost_train_visual_capture.gd`.

### Toybox Dollmaker haunted marionette theatre (2026-12-01)
A new `dollmaker_entrance_fx.gd` adds a large world-space entrance stage around
the existing 3.5-second Dollmaker descent: two dark opening embroidered
curtains, giant puppet-hand stringwork, independently drifting motes and a
shattered porcelain halo during the landing. The effect remains anchored at
the Dollmaker's actual home position rather than inheriting her scaled,
swaying body transform, and fades .65s after the entrance ends. It has no
colliders, save state or gameplay logic, and the existing entrance completion
signal, original collision reenable timing, attack warning geometry and health
remain unchanged. `tests/dollmaker_curtain_reveal_audit.gd` checks world
anchoring, collision safety and cleanup. Four real GPU captures show early,
middle and final entrance states in
`tests/dollmaker_curtain_reveal_visual.gd`.

### Toybox enemy costume silhouette update (2026-12-01)
The World II tin soldiers now wear asymmetrical pointed epaulets, an enamel
breastplate with rivets and clockwork chain tassels that respond to their
marching clock. Stitched dolls have unequal torn fabric ears, neck bows and
loose skirt stitches that sway independently of their dangling marionette
limbs. These are direct CanvasItem art modifications to the original enemy
sprite drawing and do not alter collision shapes, health, damage, movement,
windup timing or save state. `tests/toybox_character_silhouette_audit.gd`
checks both variants' original hitboxes, health and position; the existing
`tests/toybox_hit_recoil_visual.gd` rendered six GPU poses with the new art.

### World II checkpoint shrines and Clockwork Gate theatre (2026-12-01)
Toybox checkpoint nodes now draw an asymmetric patchwork dollhouse shrine with
stitched side curtains and living button accents around the existing diamond
checkpoint glyph. The changes are conditional on biome=0, leaving all other
chapter checkpoint artwork untouched. The Clockwork Gate's original music-box
chest retains its locked seal, brass key, ring transport and labels but now
adds plum velvet theatrical side curtains, pale embroidered pleats, watching
buttons and an uneven porcelain-tooth brow. These additions are pure CanvasItem
draw commands; progression, collisions and the activation/transport timing
are unchanged. `tests/toybox_checkpoint_gateway_art_audit.gd` is included in
the mandatory QA suite, and a real GPU final-gate screenshot was reviewed.

### World III Ocean: abyssal garden atmosphere (2026-12-01)
World III's existing illustrated inverted ocean now gains twelve banks of
asymmetrical, subtly swaying kelp-like translucent fronds along opposite
edges of the entire vertical ascent. Small green bioluminescent buds pulse
along each branch, eighty-six softly drifting jelly motes deepen the water,
and eight eroded coral arches anchor the last seabed transition. The shapes
are drawn directly inside `ocean_world.gd` before the playable water pockets,
so their bright collision/readability outlines remain unobstructed. The
original six pockets, level geometry, fauna encounters and Skywhale logic
are untouched. A render-stage self-intersection was found and fixed by
triangulating the leaf geometry. `tests/ocean_abyssal_garden_audit.gd`
checks that the work adds no colliders or gameplay nodes. Actual Godot GPU
renders of the seabed and illustrated transition were visually inspected.

### World III Ocean: carved ruined-ledge surfaces (2026-12-01)
All 18 original Ocean platforms now receive strictly rectangle-bound art from
`ocean_ruined_ledge_art.gd`: stratified sea-stone faces, pale illuminated rim,
weathered inset blocks, submerged ornamental arches, slowly glowing teal runes
and small barnacle chips. The original gameplay collision bodies are created
exactly as before, and the new artwork draws at low z=-3 behind actors and
attack warnings, with no new hitboxes or altered swim/pocket geometry.
`tests/ocean_ruined_ledges_audit.gd` verifies exact platform correspondence,
no added collisions, and unchanged player state. Three actual Godot GPU views
were reviewed at seabed, midwater and upper ascent, and a reusable capture
script lives at `tests/ocean_ruined_ledges_visual.gd`.
