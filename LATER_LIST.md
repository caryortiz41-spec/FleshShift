# FLESHSHIFT — LATER LIST
Ideas deliberately deferred until the core gameplay and the twelve main worlds are stable. These are **design concepts, not implemented features**.

## 1. At least one meaningful secret in every world
**Status:** Later / approved direction. **Goal:** Minimum 12 independently discoverable secrets, one in each canonical world; optional extra secrets if production allows.

Design principles:
- Reward curiosity, pattern recognition, or mastery of a transformation—not random invisible-wall checking.
- Give each secret a subtle, fair clue in the environment and a small moment of discovery.
- Secret content should feel unique to that world's rules. Potential rewards: alternate rooms, lore fragments, rare visual transformations, remix challenges, or an unusual cosmetic. Never make finding secrets mandatory to finish the main 12 worlds.
- Track discoveries in a future save-compatible collectible system, with a secrets menu or map indicator only after discovery. No implementation or save migration yet.
- Consider whether some discoveries form an optional breadcrumb trail toward secret Level 13, without requiring all of them for ordinary game completion.

World-by-world **candidate secrets (not final designs):**
1. **Living World:** A pulsing vein beats in a different rhythm. Match its timing to open a hidden chamber inside the organism.
2. **Forgotten Toybox:** Wind up a broken music box while a ghost train passes to reveal a false-bottom toy chest.
3. **Ocean Above:** Follow a distant sea monster's moving shadow to a hidden air pocket behind an upward waterfall.
4. **Spore Empire:** Stand perfectly still as harmless spores settle on the player and sketch an otherwise invisible doorway.
5. **Upside-Down Kingdom:** Use gravity reversal on an object that should not fall, opening a room on the *wrong* ceiling.
6. **Library of Lost Realities:** Arrange page fragments into a sentence that causes a missing room to be written into existence.
7. **Clockwork Wasteland:** Freeze time during a specific clock chime to reveal a staircase trapped between seconds.
8. **Mirror Dimension:** Turn away from the reflection; it continues moving and opens a passage that does not exist in the real room.
9. **Sugar Apocalypse:** A candy display hides a darker flavor; following tiny sour-lime clues reveals an underground confectionery.
10. **Walking Graveyard:** A quiet crypt opens only as its giant skeleton takes a particular step.
11. **Forge of Gods:** Place a seemingly worthless scrap in an active star forge to reveal a secret creation.
12. **End of Everything:** Revisit a recognizable fragment of an earlier world and notice a detail that has inexplicably changed; resolve it with a cross-world morph ability.

## 2. Secret Level 13 — THE THIRTEENTH FLOOR
**Status:** Later / concept approved. **Visibility:** Do **not** show Level 13 on the normal 12-world map, level count, chapter select, achievements, or introductory material. It is an optional hidden discovery.

### Core experience
A surreal, psychological, mind-bending thriller inspired by the superstition that hotels and office towers skip the 13th floor. The level should feel like the game is quietly violating its own rules, while staying safely within the game's fiction.

Possible opening image: a seemingly ordinary elevator lists floors **11, 12, 14**. There is no 13 button. On one descent, the elevator stops anyway. A soft voice says, "Thirteenth floor." The doors open on a hallway that is longer on the inside than the tower could possibly contain.

Potential mechanics:
- **Impossible spaces:** Walking through a door returns you to the same room, but a single object is different. Notice and act on the changes to escape.
- **Unreliable geography:** Stairs count backward, rooms shift positions while offscreen, and a familiar exit leads to a different reality. Use fair, learnable patterns rather than unavoidable randomness.
- **Uncanny doubles:** An apparent duplicate of the player waits at the far end of a hallway and performs actions a few seconds before the player does.
- **Perceptual contradictions:** The player's shadow moves independently, background characters notice the camera rather than the avatar, and signage insists that floor 13 does not exist.
- **Subtle sound design:** Muffled elevator chimes, distant footsteps that do not match the player's movement, interrupted ambience, and strategic silence.
- **Thriller pacing:** Build dread with anticipation and clever reveals, not a constant stream of jump scares. Include a logical path to completion and explicit escape/pause controls; don't fake OS/system errors or risk actual save data.

Possible final reveal: the player is not exploring the thirteenth floor—the floor has been observing the player across earlier worlds, and **some environmental details from those levels were evidence of its presence**. Make this payoff coherent rather than a disconnected twist.

### Secret portal discovery — options to prototype later
**Do not lock one in yet**; the mystery is better if the entry is surprising but discoverable.
- **A. The missing elevator button:** A subtly misplaced elevator in one world has buttons 12 and 14. After an unusual interaction, a scratched "13" appears between them.
- **B. Twelve anomalies:** Each world hides a symbol, a floor number or a tiny architectural impossibility. Discovering enough clues makes the secret elevator appear. Prefer hints over a compulsory 12-item grind.
- **C. The impossible doorway:** One seemingly ordinary door across the campaign begins opening onto a hotel corridor when revisited under specific, hinted conditions.
- **D. A portal that doesn't appear on maps:** One of the established world portals sometimes casts the shadow of a **thirteenth** opening; interacting with that shadow under the right circumstances reveals the hidden level.

Recommended initial direction: **combine B and A**—optional mysteries scattered throughout the 12 worlds reveal clues to a missing elevator, but require only a few well-signposted discoveries so Level 13 remains a surprising reward rather than a tedious checklist. Keep alternatives open until playtesting.

### Defeating Floor 13 — powerful New Game+ reward
**Status:** Later; precise mechanics and name undecided. Defeating the secret Level 13 boss should unlock a **substantial permanent replay advantage** throughout the twelve ordinary worlds, not just a decorative prize.

**Working idea: The Thirteenth Key / Reality Unbound.** Start New Game+ retaining the reward and earned morphs. Gain meaningfully faster super recharging and some extra survivability, plus a spectacular rechargeable **Reality Break** super: distort the surrounding room, slow or stagger ordinary enemies, and unleash a broad spectral attack. Keep bosses challenging rather than making them instant kills.

Another possibility is a **Floorwalker morph** that briefly steps outside the world's normal rules, unveiling shortcuts and newly discoverable secrets on replay. We can combine that with Reality Break or choose one after playtesting.

**Save safety:** New Game+ must be a deliberate menu choice using a separate run/slot, preserving the player's original completed campaign. Leave enemy scaling, final visual design and exact numbers for later; do not implement these mechanics now.

### Design guardrails
- The thirteenth floor is optional and does not replace the intended ending of World XII.
- Its boss is TBD. An especially powerful New Game+ reward is approved as a direction, while the final mechanics are open.
- Preserve normal pause, restart, accessibility options and real saved progress. Psychological tension comes from fictional space and rules, not from deceiving the user about their actual computer.
- Prototype a single impossible corridor first, then test whether its spatial puzzles are understandable without instructions.

## 3. Revisit earlier boss introductions
**Status: Implemented in v3.3; awaiting visual playtesting.**
- Heart Regent: emerges from pulsing flesh beneath the Living World arena, surrounded by rising veins, blood-red motes, and a final expanding heartbeat impact.
- Dollmaker: descends from the nursery's dark ceiling on luminous puppet strings, swaying theatrically with floating particles and a final landing effect.
- Both arrivals precede the familiar chrome boss titles; neither boss can attack or take damage until its entrance and title finish. The Heart Regent's replay also repeats the entrance. Gameplay-tested with previous victories present.
- **Future polish:** inspect timing, scale and dramatic impact in visible play; keep existing attack patterns, save progression and title animation.

## 4. World III final art and atmosphere
- Preserve and refine the **emerald aurora borealis**, with moving ribbons, changes in brightness, and reflections in suspended water. The aurora could intensify during the Skywhale breach.
- Polish monster silhouettes, waterfall depth, sound and environmental pacing after the stage mechanics settle.

## 5. World I — The Living World: memorable background effects
**Status:** First procedural atmosphere pass implemented in v4.3, awaiting visual playtesting and further polish. The Living World now has breathing background membranes, large slowly moving organs, drifting cells, double-heartbeat vessel lighting, and brief morph-reactive pulses. This is non-colliding scenery, not a gameplay change. The original organic-world goal remains an ongoing art direction.

Concepts to prototype:
- **Deep parallax anatomy:** distant rib-like structures, massive tendons and translucent membranes shifting at different depths.
- **Slow heartbeat lighting:** low-frequency red/rose light pulses travel along veins and faintly illuminate the environment; optionally intensify near the Heart Regent.
- **Breathing terrain:** subtle background-only expansion and contraction of fleshy walls and enormous sleeping organs.
- **Bio-luminescent life:** drifting spores, glowing motes, and occasional organisms moving far behind the stage.
- **Huge unsettling silhouettes:** something massive occasionally moves behind a semitransparent membrane, never interfering with combat.
- **Environmental reactions:** background vessels briefly pulse when the player morphs, uses a super, or approaches the boss arena.

Implementation guidance for later: layer procedural Godot 2D drawing with gentle shader effects where useful; favor atmospheric depth and strong silhouettes over visual clutter. Keep foreground enemies/platform edges readable and effects performant on Genesis. Preserve World I's gameplay and save progression. Select and tune effects after a visual playtest.

## 6. Ranged-enemy variety throughout all worlds
**Status:** Approved design direction; implement as levels are built and during existing-world combat passes.

Ranged enemies are a recurring combat feature. Keep the player moving, jumping, and positioning rather than relying on melee charges. Each world should express ranged combat differently:
- **Living World:** pulsing vein-launchers spit organic projectiles or sweeping tendril volleys, with visible rhythmic tells.
- **Forgotten Toybox:** haunted toys launch wind-up pellets, bouncing marbles, or a clearly telegraphed three-way spread.
- **Ocean Above:** electric jellies and aquatic hunters release readable arcs of electricity or water bolts without overwhelming vertical movement.
- **Spore Empire:** retain the successful targeted Spore Spitter projectiles as the baseline; later add an uncommon three-way spore spread.
- **Future worlds:** use different recognizable patterns (burst volleys, arcing trajectories, slow homing shots, charged beams, sweeping lines), matched to each world's fiction.

**Combat guardrails:** visible wind-up/telegraph, readable projectile speed and collision, space to dodge, fair cooldowns, and distinct enemy silhouettes; rare stronger enemies may combine patterns. Do not let offscreen enemies spam invisible damage, and keep boss/normal-enemy attack identities distinct. Build reusable projectile and telegraph logic when expanding combat systems. Keep the original eight-hero controls and game progress intact.

## 7. Give the Human form a meaningful gameplay purpose — "Last Stand"
**Status:** v2.4 prototype implemented after user approval; **needs user playtesting and balancing**. The user observes that normal Human currently feels useless compared with powered morphs. Evaluate whether to add positive reasons to choose Human and/or let losing all health eject the player from a morph instead of immediately respawning at a checkpoint.

**Preferred prototype: "Morph Break" / Human Last Stand**
- While transformed, the **first lethal hit** in an encounter shatters the current morph instead of immediately returning to a checkpoint.
- Flash a spectacular transformation-break effect and return the player to **Human with ~30–35 HP**, briefly invulnerable (~1.5–2 seconds).
- To prevent instantly pressing a number key and negating the consequence, briefly restrict re-transforming (initial prototype ~8–10 seconds), shown by a clear indicator; tune this for fun, not frustration.
- If the unprotected Human loses that remaining health, **then respawn at the current checkpoint**. The emergency rescue is once per life/checkpoint attempt, not endlessly renewable. Health recovery or a newly obtained morph must not enable infinite Last Stand loops.
- Human should have an *active survival identity*, not just feel like a punishment: prototype a quick **dodge roll / evasive burst**, possibly slightly faster general-purpose movement or faster meter recovery. Keep damage modest; focus on escaping danger and earning the next morph.
- Give an optional, positive reason to deliberately choose Human in ordinary play (e.g. precision dodge/parry or an emergency meter-recovery perk) rather than only being forced into it.

**Design alternatives to compare:**
1. Keep existing checkpoint-on-death behavior and only give Human a useful ability.
2. Use Morph Break without a Human-exclusive ability (probably too punishing / not enough incentive).
3. Use Last Stand plus useful Human evasive ability (**recommended first playtest**).

**Constraints:** Keep unlocks and existing checkpoint/save data intact; don't create unavoidable extra deaths during boss fights; support number-key hero shortcuts and K cycling; ensure armor/health upgrades interact predictably with Morph Break; clearly telegraph the fallback and recovery. Playtest difficulty and whether the extra life makes the game too easy before adopting across all worlds.
