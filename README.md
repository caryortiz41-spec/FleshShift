# FLESHSHIFT — playable twelve-world Godot development build

The original v0.1 baseline is preserved in Git. This working project
includes twelve campaign worlds, sixteen playable forms, boss fights,
procedural enemy animations, transformations and saved progression.

Play on Genesis via the existing FLESHSHIFT desktop icon. For the human
QA walk-through and controls, see qa/PLAYTEST.md. Run the visual screenshot
smoke test with ./qa/run_visual_smoke.sh.
Graphics remain procedural placeholder art, not release-ready sprites.
The historical development notes below document how the project evolved.

## Original v0.1 controls and gameplay

First playable mechanics prototype. Run with Godot 4 or the Fleshshift Prototype desktop launcher on Genesis.

Controls: A/D or arrows to move; Space/W/Up to jump; J to attack; K to cycle forms; L for super; R to restart. Controller: left stick/D-pad, A jump, X attack, Y morph, B super, Start restart.

- Human: baseline melee.
- Wolf: faster movement, double jump, forward Primal Fury.
- Golem: high damage, reduced incoming damage, Earthshatter.
- Phoenix: hold jump while descending to glide; broad Inferno burst.

Each creature's meter independently starts full and recharges only while active. Art is procedural placeholder artwork. The first sandbox is complete when all seven hostile spirits are defeated. This is a mechanics test, not the finished game.

## v0.2 Parasite mutation
Reach the glowing green Parasite Mutation above the platform around x=1170 to unlock the fifth form. It auto-equips on collection. Parasite double-jumps, attacks using tendrils, and performs a 245-unit radial Heartquake with L when its super meter is full. Press K to cycle back to Parasite after collecting it. Unlock currently resets when the scene restarts; persistent progression is planned for a later milestone.

## v0.3 persistent progress (development)
- Progress is saved locally with Godot ConfigFile under user://metamorph_progress.cfg; no cloud or paid services.
- Parasite stays unlocked after restarting. Its mutation pickup only appears before it is earned.
- Amber CHECKPOINT arches at approximately x=1000 and x=2110 activate automatically on passing them; the furthest checkpoint persists.
- On defeat or a fall, health and position reset to the latest checkpoint without losing unlocked morphs.
- Press R to reload the stage at your saved checkpoint. Enemy kills do not yet persist.
- The first defeat of the Heart Regent grants +25 permanent maximum health (125 total), persisted between sessions. Boss does not respawn once defeated.
- v0.3 only tracks these three progress fields; multiple save slots, settings menu, stage selection, and full campaign persistence are future work.

## v0.3 usability update
- Player health now uses a compact heart-shaped HUD indicator, with the current percentage centered inside. Red fill drains downward as damage is taken. The permanent +25 HP boss reward is reflected in the percentage against the new max.
- Checkpoints change from amber CHECKPOINT to green ACTIVATED with a checkmark and brief pulse. Activated state is restored from the saved furthest checkpoint.
- The Heart Regent is the stage boss at the far right. Use J to attack, L for a charged morph super, and avoid the large red circle before its slam. Defeat grants a permanent +25 maximum health.

## v0.4 controls and visual polish
- ESC pauses the game and opens the keyboard binding menu. Click any action to capture a physical keyboard key; ESC cancels capture or closes the menu. Duplicate keys are rejected, and Restore defaults returns to the original mapping.
- Bindings persist locally at user://metamorph_controls.cfg and are loaded at game startup. Existing controller bindings remain intact. ESC is reserved for pause/menu access.
- Living World checkpoints are biome-specific organic arches with swaying tendrils, floating light motes, veins and increasingly complex ornamentation. Activated checkpoints remain green, display a check, and pulse on activation.
- The compact heart HUD now has a polished silver/chrome-like multilayer border with white highlights.

## v0.5 Parasite evolution
- Parasite has three stages: Awakening (0-74 XP), Mutation (75-199 XP), Ascension (200+ XP).
- Defeating normal enemies awards 25 mutation XP and the Heart Regent awards 120 XP after Parasite is unlocked. XP persists even if the player is using another form when an enemy dies.
- Later stages change the Parasite's shape, color accents, tendril count, eye count, melee damage and reach, and Heartquake radius and damage. A green evolution flash and temporary message appear when a new stage is earned.
- Current stage and XP are visible in the HUD while Parasite is selected. Progress is saved alongside existing checkpoint/unlock data using the same save file.
- This is the first evolution vertical-slice prototype; it does not yet add new levels or final art.

## v0.6 spectacular evolution prototype
- Parasite has visibly distinct silhouettes: Awakening larva, horned Mutation predator, and Ascension with a crown of spines, enlarged body, and twelve animated tendrils.
- Unlocking stage 2 or 3 triggers a large three-second evolution announcement with green pulse effects.
- Mutation and Ascension gain a third aerial jump: press Jump again after the ordinary double jump for a close-range upward strike (once per landing).
- Ascension's Heartquake has a delayed second area wave, and its Devour passive restores 8 health on every enemy kill while Parasite is selected.
- Attacks that connect display impact sparks and camera shake. Player damage also triggers a brief camera shake.
- Existing saves, controls, and world progression are preserved. Evolution announcements only trigger on newly reached stages, not when loading a saved stage.

## v0.7 The Living World fights back
- Three enemy behaviors now coexist: horned **Stalkers** patrol as before; winged **Leapers** jump aggressively toward players within 280 units; **Spore** creatures warn with a green 120-unit blast ring and release a short-range burst.
- Three pulsing corrosive tissue hazards are placed throughout The Living World. They become red/dangerous in cycles, dealing 14 damage on contact with a one-second cooldown. Jump or change movement timing to avoid them.
- The Heart Regent becomes enraged under 50% health: faster pursuit, stronger and larger slam attacks, and a separate telegraphed 250-unit pink shockwave every few seconds. The boss announces PHASE II above its head.
- Variant foes grant 25/35/30 Parasite evolution XP respectively; existing boss, checkpoint, save, and controller systems remain compatible.
- New enemy/hazard types are still procedural prototypes and will receive deeper art, attack anticipation, and level-tuning passes later.

## v0.8 Heart Regent cinematic presentation
- Approaching the boss arena (x >= 2350) starts an angled, glowing HEART REGENT title sliding in from the left.
- The title rests at screen center, then shrinks/moves to the upper right. The boss becomes active when the title finishes docking.
- A live health meter is drawn ABOVE the docked boss name. When defeated, meter and title shatter into drifting fragments and vanish.
- Misleading static HEART REGENT text has been removed from the background.
- If the boss was previously defeated, go to the far-right arena and press keyboard B to replay it; saved victory and +25 maximum HP remain intact. The same animation plays during replay.
- No purchased art or font assets; lettering is skewed using the native CanvasItem transform.

### v0.8 chrome boss title polish
- HEART REGENT keeps the slanted magenta lettering but gains a layered steel-shadow, silver bevel and bright chrome edge matching the heart health HUD.
- The upper-right boss health meter uses a matching raised silver bezel and small white glints.
- Boss intro movement, docking, defeat fragmentation and stored progress are unchanged.

## v0.9 — Living World chapter finale
- The Heart Regent's death unlocks a beating silver-violet dimensional exit at the extreme right of the stage. Before victory it is visibly sealed.
- Stand near the newly opened exit (x around 2810) and press E to enter. This opens a screen announcing WORLD I COMPLETE and teasing WORLD II: THE FORGOTTEN TOYBOX.
- Enter, Space, or Escape closes the interlude and resumes Living World gameplay. The second playable world has not yet been built.
- Chapter completion is recorded as world_complete=true in the existing backward-compatible local save.
- Existing boss victories already qualify: the exit is available on next load without repeating the fight. Replaying the Heart Regent with B temporarily reseals the doorway until defeated again.
- The completion overlay pauses gameplay while displayed; all existing controls, checkpoints, health rewards, and morph progression are preserved.

### v0.9 portal beam-up effect
- Press E near the unlocked World Exit: the portal creates a tall translucent dark-purple transport beam, animated white motes orbiting in spirals and upward-traveling light rings.
- The current morph is drawn into the center of the beam and rises over a 2.25-second ascent, gradually fading into the light; movement and enemy damage are disabled during transport.
- After the ascent, World I's completion screen opens. Closing it returns the character safely near the portal with full visibility and normal movement.
- The effect is implemented with original procedural graphics; no paid assets or save migration required.

## v1.0 first playable World II — The Forgotten Toybox
- Completing the Living World and closing the chapter-complete screen now loads the **Forgotten Toybox**, a separate Godot scene. Returning is possible with T; the Living World retains its original checkpoints and boss replay.
- The first Toybox prototype is a side-scrolling haunted nursery with giant toy blocks, dangling dolls, eerie wallpaper, a toy train, and handcrafted procedural platforms. The Toybox contains five foes, including two new families: marching Tin Soldiers and leaping Stitched Dolls.
- A glowing wind-up-key collectible near the beginning unlocks **Wind-Up Warrior**, a sixth morph with spring-jump movement, mechanical melee attacks, and the radial **Toy Tantrum** super.
- The Wind-Up unlock is saved under a new backward-compatible config field without altering prior World I completion data. Returning to the Living World preserves access to Wind-Up Warrior via the morph cycle.
- The Toybox is an early playable stage prototype; The Dollmaker boss, stage-specific checkpoints, and final graphics are planned for subsequent iterations.
- Controls: A/D move; Space jump; J attack; K morph; L super; Escape keybindings; T returns to the Living World from the Toybox.

### World II periodic haunted train
- A giant ghost locomotive with a threatening face, red eyes, jagged teeth and trailing phantom carriages flies through the **background** of the Forgotten Toybox.
- Its first appearance happens about five seconds into the world; subsequent passes repeat about every 12–17 seconds. The train approaches from the right and races left, close to the camera's current play region so it stays visible during exploration.
- White-green phantom windows, eerie smoke and a fading violet trail distinguish the train from the existing small toy train in the background.
- This event is scenic and non-colliding. Toybox controls also initialize when World II is opened directly in Godot.

### Haunted train: randomized flybys and spectral exhaust
- The non-colliding haunted locomotive now selects one of three flight heights independently on each pass: high, middle, or low.
- Its trail is a long animated purple flame plume (roughly 540 world pixels), made of layered translucent violet ribbons, flickering tongues, ghost-white cinders, and the existing purple fog.
- The train remains purely scenic for now; low passes do not harm the player. A future hazard version would require a clear warning cue before impact.

### Toybox-specific chapter exit — Clockwork Gate
- The Forgotten Toybox now ends at an enormous haunted **toy chest** with a rotating wind-up key, sinister doll-like eyes, metallic gears, and a spinning purple music-box gateway. It has an entirely different silhouette from the organic portal in World I.
- The chest begins locked. Since The Dollmaker boss is not built yet, defeating the five Toybox foes temporarily unlocks the gate. This will become the boss-clear condition when The Dollmaker is added.
- Stand near the far-right gate (x=2580) and press **E**. The player is pulled into rotating brass rings and luminous clockwork sparks; then a World II completion screen previews **The Ocean Above**. This is a preview, not an implemented third level.
- Press Enter/Escape/Space to return to the Toybox; **T** still returns to The Living World. All effects are original procedural drawings and no new saved-game schema is needed.

## v1.1 — The Dollmaker boss
- World II now has an actual boss: **The Dollmaker**, a looming cracked porcelain doll with control strings, glowing eyes, unnaturally long puppet arms and a stitched grin.
- It awakens when the player enters the far-right arena. A silver-chrome outlined **THE DOLLMAKER** title flies in, docks at the upper-right corner with a metallic health meter, and shatters when the boss falls, reusing the established shared boss presentation.
- Telegraphs distinguish two combat attacks: a forward puppet-string lash that can be avoided by getting behind the doll, and an encircling string trap that demands moving away.
- At 50% health, the Dollmaker enters **Phase II — Broken Strings**, becoming faster, attacking more often and dealing more damage, with its own phase transition flourish.
- Defeating the Dollmaker unlocks the Toybox's **Clockwork Gate** permanently and grants **+15 permanent maximum health** (125 to 140 after Heart Regent). This victory is saved in the existing local progress configuration and restored in both worlds without resetting any prior game data.
- Existing Toybox enemy cleanup is no longer required to open the gate; the gate is tied to the Dollmaker's defeat. Press **B** in the Toybox's far-right arena after victory to replay the boss without duplicating the reward; the gate reseals during the replay.
- The Clockwork Gate still leads to a World III preview, as The Ocean Above has not been implemented yet.

## v1.2 — World III: The Ocean Above (vertical prototype)
- **World III is playable** through the Clockwork Gate after defeating The Dollmaker. At the World II chapter-complete interlude, press **Enter** to ascend into the new vertical level, or **Escape** to remain in the Toybox.
- The stage progresses **bottom-to-top**, with player-controlled movement and a following vertical Camera2D rather than a compulsory scrolling timer. It opens amid drowned ruins and rises through five overlapping floating water pockets, skyward waterfalls, broken elevated ledges and the inverted sea overhead.
- **Water movement:** Swim in all four directions in turquoise water pockets (A/D horizontal, W or Space upward, S downward); leaving the pocket restores normal gravity, jumping and morph combat. Existing Worlds I and II retain their original movement.
- **Five giant randomly passing sea creatures**, drawn procedurally far behind the level, appear at irregular intervals, heights, scales, directions and speeds: Hollowjaw, Bellmother, Ribcage Titan, Many-Eyed Manta and Lantern Angler. Each has a separate readable silhouette. The monsters are intentionally atmospheric and **cannot damage** the player.
- **Vertical checkpoints:** Two milestone checkpoints save to the backward-compatible local progress config. The player can resume World III from their latest checkpoint without altering the previous worlds' progress.
- On reaching the inverted sea at the top, press **E** to finish the vertical prototype and preview the future Skywhale encounter. Enter/Escape returns to the Toybox. **T** returns to the Toybox while exploring.
- This is the first *playable slice* of World III. The Abyssal Leviathan morph, new enemies, the Skywhale boss and final art/sound are later milestones.
- Automated tests validated upward movement, intersecting swim volumes, all five ambient creatures, checkpoint persistence, chapter completion, and Toybox-to-Ocean scene transition.

## v1.3 — Skywhale foreground breach and first boss encounter
- Reaching the upper ocean in World III triggers the **Skywhale's staged breach**. Its tiny underwater shadow swells through the translucent ocean background, then its colossal body pushes into the foreground with expanding spray rings, mist and glowing droplets. The camera reframes the emergence and briefly locks player movement so the moment is visible.
- After the 3.1-second breach, the familiar cinematic chrome boss title appears with a matching cyan/silver meter. Attacks begin only after the boss-title introduction finishes.
- The Skywhale has two telegraphed attack patterns: a long horizontal pressure wave and a surrounding whirlpool shockwave. At 50% HP, it accelerates into a more dangerous second phase.
- Defeating the Skywhale permanently records its victory in the existing backward-compatible save config. The final **E** completion prompt only becomes available after victory, then the Ocean Above chapter completion screen returns to the Toybox.
- Five previously implemented ambient sea giants remain unrelated, background-only and non-colliding.
- **Later polish milestone:** Revisit the Heart Regent and Dollmaker entrance animations so each boss has a distinctive environmental reveal comparable to the Skywhale's dramatic breach, without altering their working fight mechanics.
- Headless gameplay tests verified shadow scaling, foreground emergence, lock and unlock timing, boss intro, phase changes, victory persistence and returning from the World III chapter ending.

## v1.4 — Abyssal Leviathan aquatic transformation
- World III now contains the **Abyssal Pearl** at x=690, y=-125, near the opening water pocket. Collect it by swimming close to it to transform into the **Abyssal Leviathan**, the seventh playable form.
- The Leviathan has a unique teal/blue abyssal silhouette with luminous gills, fins, and a swaying aquatic tail; 43 base melee damage and 145 reach.
- Inside World III's floating water pockets, the Leviathan swims about 1.75× faster horizontally, with stronger vertical acceleration, swimming thrust, and buoyancy. Land movement keeps normal rules.
- **Tsunami Drop** (L when the super meter is full) creates a broad 155-damage shockwave with 375 reach, followed by a delayed 78-damage afterwave. While underwater it also drives the character downward. A distinctive turquoise ripple burst shows both waves.
- The unlock is saved permanently as `leviathan=true` in the existing version-one config, so World I, World II, and World III all restore the form; no save reset or schema migration.
- Existing six morphs, other chapters' controls, and boss encounters remain available. Headless tests verified pearl collection, unlock persistence, aquatic acceleration, both super hits, and startup of all three world scenes.

## v1.5 — Lime Bomb (all worlds)
- A rare, highly visible **Lime Bomb** flies through the gameplay viewport **once per stage visit**, at a randomized time (9–21 seconds after entering, not including boss-blocked time), height, speed, and direction. The green lime bobs as it flies with a stem, leaf, and "LIME BOMB!" label.
- Touch/catch the moving lime (roughly 68-pixel radius) before it flies offscreen. A spectacular full-screen chartreuse **lime-juice explosion** erupts with sprays, radial splashes, green flash and an enemy-defeat tally.
- The juice **instantly defeats only ordinary enemies currently inside the visible camera viewport**; foes outside the screen are unaffected, and no boss can ever be damaged. Enemy deaths use their existing damage/defeat callbacks, preserving normal experience rewards.
- **Boss safety:** The Lime Bomb is not spawned during any boss encounter in the Living World, Forgotten Toybox, or Ocean Above. Any flyby already in progress is immediately canceled when a boss encounter begins, and it cannot respawn. The effect is cosmetic when no normal enemies are visible (as in the current World III prototype).
- **Exactly one flyby per stage visit**, whether caught or missed. Restarting/re-entering a stage begins a new visit and re-arms the event. This is run-local, so no save-file fields or existing progress are modified.
- Automated checks verified spawning in all three worlds, boss suppression, no respawn, on-screen-only elimination, boss immunity, and the lime-juice animation.

## v1.6 — Ocean Above foreground enemies and expanded Skywhale hit detection
- World III gains **16 ordinary enemies**, spread through the vertical ascent in four distinct aquatic types:
  - **Razorfin** — pursuing predatory fish with biting contact attacks.
  - **Volt Jelly** — glowing jellyfish that signal a dangerous electric pulse with an expanding warning ring.
  - **Bonefish** — skeletal fish that accelerate toward the player.
  - **Barracuda** — a needle-toothed, high-speed predator. It lines up with a visible orange attack ray and eye flash for 0.72 seconds, then commits to an approximately 760-pixel-per-second straight dart. It pauses to recover before attacking again, giving the player time to dodge.
- All four are real combat enemies with health, damage and defeat signals. Defeating them grants existing parasite evolution XP when the Parasite is unlocked.
- All four types are eligible for the **Lime Bomb**, which now has useful regular targets in World III. The bomb still only eliminates enemies visible within the current camera view; bosses and offscreen enemies are immune.
- **Skywhale melee fix:** the player's attack targeting now supports large bosses with multiple hit regions. The Skywhale's head, torso, towering fins, and tail register attacks within actual melee/super range rather than only at its center. Outside-range attacks still miss.
- The five giant passing background creatures remain environmental scenery, separate from these new combat enemies.
- Automated tests verified four enemy families (16 total), damage and death, Barracuda telegraph and high-speed charge, Skywhale head/fin/tail hit regions, actual player melee, and the Lime Bomb's onscreen-only kills with boss immunity. Original save data preserved.


## Future / deferred ideas
See **`LATER_LIST.md`** for planned but unimplemented additions: at least one secret in each of the twelve regular worlds, an unlisted psychological-thriller secret **Level 13: The Thirteenth Floor**, alternative secret-portal discovery concepts, distinctive entrances for the Heart Regent and Dollmaker, and emerald-aurora art polish. These are roadmap notes only; they do not alter gameplay or saves.

### Later: Level 13 New Game+ reward
Beating the hidden Thirteenth Floor is planned to award a major, permanent replay power-up (working concept: **The Thirteenth Key**). Its possible boosts, Reality Break ability, and protected New Game+ save slot are described in `LATER_LIST.md`. This is a deferred concept, not yet playable.

## v1.7 — Emerald aurora over The Ocean Above
- World III's background now renders **animated green aurora borealis curtains**: four large distant flowing ribbons, plus three smaller banks spanning the ascent, each with layered transparency, moving wave fronts and subtle illuminated edges. All effects are original Godot procedural drawing; no external textures or paid assets.
- Green light flickers gently across the tops of the floating water pockets.
- The aurora glows brighter when the **Skywhale breaches** and during its cinematic introduction; brightness returns to normal after boss defeat. The original background sea monsters remain visible.
- Rendering and existing 16 aquatic foes were verified headlessly. This is the first art pass; additional scene-specific polish remains in the Later List.

## v1.8 — Keybinding reset clarity
- The pause-menu controls list now labels each key as **[default]** (green) or **[changed]** (yellow), with a live count of customized bindings.
- **Restore defaults** really restores the standard keyboard mapping (A/D movement, W **and** Space jump/swim upward, J attack, K morph, L super, R restart), updates the display immediately and saves it to the local controls file.
- The confirmation reports which key assignments changed, e.g. "Attack: H -> J." Pressing Restore defaults again clearly says the controls are **already at defaults**, instead of implying another change.
- Failed disk saves report an error instead of falsely claiming success. Gamepad bindings remain untouched.
- The feedback text area was enlarged so the actual changes are readable.
- A headless menu test changed Attack to H, confirmed visible custom highlighting, restored J plus both jump keys, verified the saved config, and verified the already-default message. Existing user controls config was backed up and restored during testing.

## v1.9 — Skywhale replay fix
- A saved Skywhale victory previously suppressed the boss on repeat World III visits. It now spawns every visit and performs its complete background-water breach, title and combat sequence.
- The World III exit unlocks only once the boss is beaten on that visit. Existing saved victories and other progress remain preserved; no duplicate unlock reward.
- Headless integration test confirmed spawn despite a saved victory, breach, fight, re-defeat and final exit. Original save was restored after testing.

## v1.10 — Citrus-shaped Lime Bomb
- Replaced the round orb graphic with a visibly elongated lime fruit, gently tapered lemon-like ends, dark-green peel, bright lime-green center, shaded lower rind, peel speckles, highlight and small stem/leaf.
- The lime keeps its existing motion, readable label, collection radius, once-per-level appearance, and full-screen enemy-clearing lime-juice explosion. Only its rendering changed.
- Checked loading all three playable world scenes headlessly.

## v1.11 — User-referenced Lime Bomb art
- Adjusted the Lime Bomb's hand-drawn procedural fruit to match the supplied reference: an upright slightly asymmetrical pear/egg-shaped bright lime with green mottling, dark green curved lower-right shading, short brown stem and a prominent broad green leaf angled right.
- Maintains readable "LIME BOMB!" label, random flight, catch detection, once-per-stage limit, and unchanged lime-juice detonation.

## v1.12 — Smaller Lime Bomb visual
- Reduced the illustrated lime, stem and leaf to 82% of their previous dimensions. Flying behavior, catch radius and lime-juice explosion are unchanged.

## v2.0 — World IV: The Spore Empire (first playable slice)
- **New stage:** `spore.tscn`, a 3400-pixel sideways fungal cavern with massive canopy mushrooms, drifting bio-luminescent spores, branching mycelium, glowing mushroom shelf platforms, and poisonous green spore cloud hazard zones.
- **New enemies:** Five capcrawlers (close-range patrol bites) and four spore spitters (telegraphed spore-burst attacks), with health and evolution rewards. The shared once-per-level Lime Bomb can clear ordinary foreground foes but remains disabled during the boss encounter.
- **New morph:** Spore Titan is the **eighth permanent transformation**, earned from the Spore Core at a raised mushroom shelf near x900. The Titan has a heavy mushroom-crowned silhouette, strong melee attacks, **immunity to spore cloud environmental damage**, and a visually distinct charged **Mycelium Uprising** (L) root eruption with 185 base damage across 340 reach.
- **New boss:** Spore Queen at the far right, with a giant living mushroom cap, wide correctly targeted hit regions, cinematic boss title and health meter, an escalating phase 2, and telegraphed area attacks.
- **Progression:** Two saving checkpoints and permanent unlock/victory fields added to the existing version-1 save format, retaining backward compatibility. World III's completion screen now offers ENTER to play World IV and ESC to return to Toybox. World IV's completion screen previews the planned World V and returns to Ocean Above.
- A morph-cycling fix also skips unearned forms instead of blocking access to later earned forms.
- All four worlds start without script errors. Integration tests verified the core pickup and save, nine enemies, poison immunity, checkpoints, boss intro and phase 2, victory save, player melee against the boss silhouette, Lime Bomb immunity for bosses/offscreen foes, and preserved Leviathan unlock from the user's original saved game.

## v2.1 — World IV playability and hero quick-select
- **Default direct hero selection:** 1 Human, 2 Wolf, 3 Golem, 4 Phoenix, 5 Parasite, 6 Wind-Up Warrior, 7 Abyssal Leviathan, 8 Spore Titan. The number row and numpad are supported on all four worlds. Locked heroes ignore selection; **K still cycles** unlocked heroes. Keybinding menu includes an always-visible numbered hero legend and reserves those keys when remapping ordinary controls.
- **Smaller Lime Bomb:** its artwork is now rendered at 72% of the original v1.11 illustrated size (approximately 12% smaller than v1.12). Its flight timing, collection radius, and effects remain unchanged.
- **World IV Spore Spitter polish:** orange targeting warning and a visible, traveling, glowing spore projectile replace the old invisible distance-based damage. Players can jump or move out of its fixed trajectory during the warning. Collision checks use a swept segment to avoid tunneling.
- **Checkpoint visibility:** two mushroom lanterns activate as saved checkpoints are reached, and accurately light up when previously reached checkpoints are loaded.
- The new input, saved checkpoint markers, spitter projectile dodging/hits and all four world start-ups were tested headlessly; the existing save file was restored after gameplay tests.

## v2.2 — Toybox haunted marble launchers
- World II now features **three haunted jack-in-the-box launchers** alongside its original soldiers and stitched dolls. They use a pink warning line and reticle to lock the player's position, then launch glowing cursed marbles in a fixed, dodgeable ballistic arc.
- Glass marbles visibly **ricochet off shelves and the floor** with decreasing energy, expire after a short flight, and use swept collision to prevent skipped hits. Moving after the warning is a reliable way to dodge.
- Launchers are destructible regular enemies, award Parasite mutation XP, and can be cleared by the Lime Bomb if visible. Boss combat, the haunted train, saved progress and all hero controls are unchanged.
- Godot gameplay tests verified three active launchers, targeting warnings, projectile release, dodging, player hit detection, defeating launchers and bouncing off solid terrain. Original progress file was backed up and restored while testing.

## v2.3 — Living World vein launchers
- World I now includes three rooted **Vein Launchers**, biological sentries with pulsing organic sacs, glowing red telegraphs, and three-shot heartbeat volleys. Their energy pulses move across the stage with a distinctive wobble and cannot track the player after the target warning locks.
- Projectiles are visible and avoidable, have bounded lifetimes and use swept hit detection. Vein Launchers can be defeated with normal attacks or the Lime Bomb and award mutation XP when appropriate.
- The original world hazards, enemies, Heart Regent, saved progress and unlocks remain intact.
- Verified three launchers, targeting warnings, all three shots spawning, successful dodging, projectile collision damage, launcher defeat, and clean startup of all four worlds. Existing save file was restored after testing.

## v2.4 — Human Last Stand / Morph Break (playtest prototype)
- **A transformed character's first lethal combat hit does not immediately respawn them.** Their transformation bursts apart in a blue-white emergency shockwave and they revert to Human with **35 HP**, approximately **1.8 seconds** of damage invulnerability, and a visible **9-second morph lockout**.
- **Human now has Shift Dodge:** a fast horizontal 0.32-second evasive burst with matching short invulnerability and a 1.3-second cooldown, useful when choosing Human voluntarily or recovering during Last Stand. Shift is reserved in the controls menu.
- While the Last Stand lockout is active, both direct hero keys (1–8) and K cycling cannot change back into morphs. The UI explains the countdown and Shift Dodge.
- Only one Last Stand rescue is available per life; the next lethal hit while Human sends the player back to the checkpoint, restores their ordinary health, and replenishes the rescue. Falling into a pit always sends the player back to the checkpoint immediately.
- Existing morph unlocks, progression and saved checkpoints remain unchanged. This is **a gameplay prototype for balancing**, not a final design decision.
- Godot headless tests verified lethal Morph Break, 35 HP, cooldown lock, no bypass by direct selection, Human death/respawn, no infinite rescues, re-morphing when the lock expires, dodge invulnerability, and successful rescue/respawn behavior in all four worlds. The saved-game file was backed up and restored during testing.

## v2.5 — Ocean Above: telegraphed electric jelly projectiles
- All existing World III **Volt Jellies** now charge their lightning for 0.9 seconds with a bright violet ring and visible split aiming guides. They release **two angled electric bolts** that travel through the world, rather than applying an instant invisible proximity hit.
- Lightning bolts have violet zigzag trails, fixed trajectories after launch, bounded flight distance and lifetime, and swept collision for reliable high-speed hits. The attack can be dodged by changing position during the warning or passing between the split shots.
- Existing Razorfin, Bonefish, Barracuda, Skywhale, inverted ocean ascent, green aurora, permanent save data, and Lime Bomb behavior are unchanged.
- Godot tests covered all 16 existing sea enemies, jelly charge and locked aim, two projectile spawns, motion, dodging, reliable damage collisions, Skywhale preservation, and clean startup across all four worlds. Save data was preserved while testing.

## v3.0 — World V: The Upside-Down Kingdom (playable prototype)
- New playable scene `gravity.tscn` with original purple-and-silver inverted palace skyline, suspended royal towers, upward-pulling gravity fields, floating checkpoint crowns and nine patrolling **Gravity Sentries**.
- Sentries telegraph their direction before releasing **slow curving gravity discs**; shots remain dodgeable because their route does not track the player.
- Collect the **Gravity Crown** near x840 to permanently unlock the **ninth morph, Gravity Beast**, with lightweight falling physics, a stronger jump and the **Gravity Collapse** (L) charged radial super. Select it directly with **9** (top row or numpad), or cycle with K.
- **The Inverted Monarch** guards the end of the stage. Its wide silhouette is hittable by melee attacks; two alternating, signaled attacks accelerate once the Monarch reaches phase two. Normal enemies can be cleared by the level's one-time Lime Bomb, which is blocked during the boss fight.
- Checkpoints and the new morph and victory are saved using additional keys in the existing save version, preserving old worlds and saves. World IV's completion screen now offers ENTER to World V and ESC to return to World III. World V concludes with a teaser for World VI, the Library of Lost Realities.
- World V is a first playable game slice, not the finished gravity art/mechanics pass. Playtest gravity-field traversal, fight readability and boss difficulty before tuning or building World VI.
- All five worlds pass startup tests. Integration tests covered nine enemies, boss spawning, the ninth form, pickup persistence, gravity-field activation, aimed projectiles and dodging, checkpoint saving, Monarch silhouette, phase two, victory saving and world completion. Save backup restored after testing.

## v3.1 — Inverted Monarch cinematic entrance
- World V's Monarch is hidden before the player reaches the boss arena at x2880. The kingdom fractures with floating palace debris and luminous gravity rings as the Monarch falls from the inverted ceiling.
- Over a 3.3-second arrival, the massive royal silhouette begins **upside down and distant**, rotates through 180 degrees, grows to full scale, then lands with a violet gravitational shockwave.
- Only after the Monarch lands does the existing chrome **THE INVERTED MONARCH** title animate and dock. The boss remains invulnerable and unable to attack throughout the cinematic and title, then begins its original two-phase fight.
- Arrival triggers again on fresh visits; saved boss victories, checkpoints, form unlocks, Lime Bomb behavior and existing attacks remain unchanged.
- Tests confirmed pre-encounter hidden state, start trigger, suspended combat during descent and title, correct landing position/orientation, impact effect, boss activation and saved defeat. Saved progress was backed up and restored.

## v3.2 — Spore Queen emerges from the fungal floor
- The Spore Queen in World IV now begins hidden underground. Approaching the arena triggers a 3.5-second, original cinematic: giant glowing roots grow through the floor, luminescent spores rise in clouds, and the Queen's mushroom crown expands as she emerges.
- A final root shockwave signals the completed arrival. Only then does the existing chrome title **THE SPORE QUEEN** animate and dock; combat begins after the title, avoiding unavoidable damage during the spectacle.
- No attacks can harm the Queen before the entrance and boss title complete. Her original two combat patterns, faster second phase, checkpoints, Lime Bomb rules, save data, and World V transition are preserved.
- Headless Godot tests verified hidden state, triggering, arrival trajectory, visual-impact trigger, boss-title timing, pre-combat invulnerability, combat activation, phase two, and victory persistence. Saved progress was restored after testing.

## v3.3 — Heart Regent and Dollmaker bespoke entrances
- **World I / Heart Regent:** the boss begins concealed beneath the living stage and gradually emerges through pulsing tissue. Veins rise, crimson motes swirl upward, and a large heartbeat ring spreads across the arena before the classic chrome title appears.
- **World II / Dollmaker:** the enormous porcelain puppeteer descends from the nursery ceiling on luminous strings, rocking and growing to full size before a violet-pink impact ring and her chrome title animation.
- Both bosses remain hidden and non-colliding until their entrance begins. They cannot attack or be damaged during their entrance or the title presentation; combat starts only after the boss title docks. Heart Regent's replay (B) replays its arrival.
- Headless tests verified hidden state, attack immunity, entrance trigger and duration, return to full orientation, title ordering, combat activation and victory in both worlds, including when World I's boss was already defeated in saved progress. All five world scenes start without reported errors. Actual visible playtest remains useful for final visual tuning.

## v4.0 — World VI: Library of Lost Realities (first playable slice)
- New playable `library.tscn`: dark book towers, drifting magical pages and text, ink-glowing corridors, nine Ink Scribes which telegraph three-way ink-shard volleys, and the giant Unwritten Author boss.
- **Unique arrival requested for this world:** a fat, googly-eyed ink creature waddles in from the left, retches, **pukes the hero onto the stage**, then flees. Before control returns, the hero shakes off its ink coating **like a wet dog**, with rapid body wobble and flying purple-black droplets. The player is hidden before being spat out and cannot move until both the shake and the blob's retreat finish.
- Collect the Ink Tome near x860 to permanently unlock **Ink Demon**, the tenth transformation, with a special charged **Rewrite Reality** area attack. Select directly with **0** (number row or numpad), or cycle with K; existing 1–9 choices remain intact.
- The Unwritten Author forms from suspended book pages before the chrome boss name docks and the two-phase fight begins. Saved checkpoint, Ink Demon unlock and boss-victory keys have been added backward-compatibly.
- Finishing World V now offers **ENTER to World VI** and **ESC to return to World IV**. A first-visit desktop shortcut is also available on Genesis. World VI currently ends with a teaser for World VII.
- Godot tests validated intro timing, spitting, ink shake, running away, movement lock and release, ink pickup and tenth form, boss entry/phase two/victory, plus startup of all six worlds. Existing save backed up and restored during testing; visual pacing remains subject to playtest.

## v4.1 — Camera ink splatter foreshadows exploding ink enemies
- In World VI, the hero's post-puke shake launches a thick black-violet ink splat directly into the player's camera. Animated blobs and droplets briefly obstruct the view, then drip down the glass and fade away over about **2 seconds**. The effect ignores pointer events and never permanently blocks the interface.
- The same reusable camera ink effect is now a combat hazard. Four **Ink Bombers** are placed across the Library: these rotund, googly-eyed enemies begin swelling with a bright "POP!" warning when approached (122 px), then detonate after 0.85 seconds. Their explosion splashes the camera only within a 186 px radius, dealing modest damage.
- Ink Bombers can be killed before they explode; retreating beyond splash distance avoids the screen-blind. Unlike an ordinary hit, the short visual disruption remains possible during a temporary damage-invulnerability window. It wears off automatically and does not trap the player.
- The opening scene functions as environmental tutorialization: players first see ink strike and melt away harmlessly during the shake, then recognize the same splatter when meeting a proximity bomber.
- Automated tests verified the shake-triggered camera splatter, normal controls returning while it drips, auto-clear after about 2 seconds, four bomber spawns, visible proximity warnings, explosion-to-camera coupling, safe-distance behavior and killing a bomber before detonation. Existing progress was restored after the test.

## v4.2 — Smaller Lime Bomb
- Reduced the flying Lime Bomb fruit and leaf from 72% to 62% of its original drawn size, about 14% smaller than v4.1. The lime-shaped silhouette, visual label, catch radius, flight, explosion effects and enemy-clearing behavior remain unchanged.

## v4.3 — Living World organic atmosphere pass
- Deep World I background now includes translucent membranes that gently flex, slow-moving organ silhouettes and inner rib arcs, floating cellular life, and soft vessel rings that follow a double-heartbeat rhythm.
- The heartbeat gradually strengthens on approach to the Heart Regent, and surrounding veins flare briefly when the player changes morphs. Platform edges and enemy attacks remain legible against the darker, low-opacity layers.
- Everything is original procedural 2D drawing behind gameplay: no new collision, hazards, save data, assets or paid dependencies.
- Verified the near-boss heartbeat response, the morph reaction and its fade, pulse clock, unchanged platform coordinates and successful startup of all six scenes. Visible playtesting is recommended for final contrast and pacing.

## v4.4 — Heart Regent heartbeat climax
- The Living World's low-frequency double-heartbeat now grows brighter and noticeably faster during the Heart Regent's scripted entrance.
- The triggering organ swells with a crimson backlight and expanding vascular shockwave behind combat, then the effect gradually fades back to ordinary stage ambience. The appearance is still readable and non-colliding.
- The boss arrival replays the same environmental surge on the existing B replay route; no mechanics, save data, platforms or attack timings have changed.
- Automated tests verified triggering, gradual decay, exit from entrance intensity, title sequencing and existing collision terrain; all six scenes still launch without reported errors. Visual playtest recommended to fine-tune impact and contrast.

## v4.5 — Library books rewrite real, traversable bridges
- World VI has two glowing **Unwritten Page** tomes near missing floor spans. Approach within 95 pixels and press **E**: ink draws itself across the gap, creating a solid, walkable bridge of bound manuscript pages.
- Books visibly hint at the missing page with dashed outlines, glow while idle, and mark themselves **PAGE WRITTEN** after activation. A short on-screen message confirms that reality changed.
- Each book can be used once per visit. Newly written bridges remain solid until leaving or restarting the stage, with no save-format changes. The original jump routes and checkpoints remain available.
- Integration tests confirmed both independently positioned bridge collision bodies, initial inactive state, proximity detection, single activation, animation completion and intact checkpoint state. All six worlds passed Godot startup checks. Recommended visual playtest for prompt readability and platform spacing.

## v4.6 — The Falling Page temporarily rewrites gravity
- World VI now has a new readable, reusable **Falling Page** manuscript near x1550. Approach within 102px and press **E** to activate a glowing violet gravity field across the next library shelf.
- For **6.5 seconds**, the marked region reverses normal gravity in mid-air, including for heroes other than the Gravity Beast; normal physics resumes immediately outside the area or at the end of the effect.
- The book displays its remaining active time, visible upward-flowing runes and particles, plus a short **2.2-second recharge** before it can be used again. It has no collision of its own and cannot lock the player inside the effect.
- The two existing books that write solid bridges still work, and no existing save format or unlock data was changed. The area can be crossed normally without activating the book.
- Integration tests verified activation, field-only gravity changes, exit/timeout restoration, cooldown/reactivation, existing bridge creation and checkpoint persistence. All six world scenes passed Godot startup checks. The user should visually playtest the upward acceleration and area placement.

## v4.7 — The Missing Chapter and the Thirteenth Floor clue
- World VI contains an optional misfiled bookshelf near x1985. Press E beside the subtly violet book to shift the shelf aside and enter **The Missing Chapter**, a safe, elevated hidden room, with a separate E-triggered exit.
- A secret **Memory Fragment** permanently records its discovery and restores health and the currently selected morph's super meter. The fragment cannot be farmed by re-entering the chamber, and prior saves remain compatible through the optional `library_secret_found` key.
- Collecting the fragment also reveals **13** on a luminous page and the cryptic text **“THE FLOOR THEY ERASED / STILL REMEMBERS YOU.”** This is foreshadowing for the planned secret thirteenth floor, not a playable Level 13 transition yet.
- Gameplay tests verified the concealed entrance, solid room floor, transport and re-entry, one-time fragment reward, checkpoint isolation and compatibility with the bridge and gravity books. World VI loads without reported script errors; normal six-world regression startup will be verified in the final run.

## v4.8 — Lost Pages journal remembers the Thirteenth Floor clue
- Press **P** from any of the six playable worlds to open a lightweight pause-and-read **The Lost Pages** notebook. Press **P** or **ESC** to close and resume.
- Before the Library's hidden Memory Fragment is discovered, the notebook reads **No lost pages recovered** and never spoils the number.
- After collecting the fragment in **The Missing Chapter**, the first recovered page displays **13**, **“The floor they erased still remembers you.”**, and an added marginal hint about an untrustworthy elevator.
- The journal is registered once globally, reloads the existing local save when opened and works after crossing between worlds; no new progress keys, paid tools or active secret-floor portal have been added.
- Automated tests verified no spoilers before discovery, pause/unpause and reentrancy, persistent clue visibility, a world change and save readback. All six scenes start cleanly.

## v4.9 — The Forgotten Lift teases the secret Thirteenth Floor
- World V now contains a decaying **Forgotten Lift** near x1875. Its old floor indicator skips directly from **12** to **14** and the panel has an obviously missing thirteenth button.
- Press **E** nearby to inspect. Without the Library's missing-chapter Memory Fragment, the lift simply reports no record of floor 13. With that saved discovery, the empty button briefly displays a ghostly **13** and the message **“The button is missing. But something on the other side heard you.”**
- This is a deliberately optional, non-colliding mystery prop, not an unfinished transport or hidden softlock. It does not open Level 13 yet, change current world, start the boss or modify save data.
- Automated tests checked proximity, the absent/present clue states, repeat interactions, no transport/combat triggers and unchanged player state. All six world startup checks remain in the release process.

## v5.0 — World VII: The Clockwork Wasteland (first playable build)
- Seven worlds now load. The **Clockwork Wasteland** features broken clock towers, giant rotating brass gears, rusted platforms, two golden time-fracture fields, nine new enemies and the **Last Clockkeeper** boss.
- Five rolling/spinning **Gear Sentries** and four unusual **Living Numbers** (3, 7, 9, 12) patrol the level. Both types telegraph paired clockwork bolt attacks. Golden fields slow enemy/projectile clocks to 35% speed while leaving player inputs responsive.
- The **Chrono Relic** unlocks **Chrono Phantom**, an amber clock-faced new morph; press **F** to select after discovery (1-9 and 0 continue to work). Its super, **Time Fracture**, delivers a broad temporal blast and forward dash.
- The Clockkeeper assembles from suspended rotating gears in a 3.4-second unique entrance, then receives the normal chrome title before combat. It has two phases and three attack patterns, including **Clock Snare**, a telegraphed golden radius which imposes 55% player movement speed and slower attacks for 2.3–2.7 seconds if it connects. The Chrono Phantom resists the debuff's duration.
- World VI's completed end card now sends ENTER to World VII; ESC still returns to World V. World VII's completed card previews World VIII and returns to the Library. Existing saved progress remains backward-compatible via chrono, clockwork_checkpoint and last_clockkeeper_defeated.
- Automated tests verified enemy variety, the Chrono Phantom pickup and slot, enemy clock slowdown, boss intro/title synchronization, Clock Snare application and avoidance, boss phase two and victory save. All seven world scenes passed headless startup checks. Save was backed up and restored after gameplay tests. Visual playtesting remains recommended.

## v5.1 — Clock Snare readability and recovery polish
- The Last Clockkeeper's signature move now winds up with a longer, distinct golden warning: 1.2 seconds in phase one and 1.05 seconds in phase two. The danger radius is visibly marked with twelve clock ticks, a sweeping hand, and an overhead countdown.
- An expanding golden ring marks the actual impact even when the player evades it. Affected characters display a local spinning clock halo and a remaining-time counter; the World VII HUD also explains the temporary slow.
- Once movement and attack speed return to normal, a short greenish recovery pulse clears the effect unmistakably. Chrono Phantom still resists part of its duration. No save schema changes.
- Gameplay tests passed for wind-up, hit, countdown, recovery, safe-distance escape and Chrono Phantom resistance.

## v6.0 — World VIII: The Mirror Dimension (first playable build)
- The eighth world is a surreal palace of towering fractured mirrors, reflections that drift out of alignment, suspended blue-white glass shards, and cold crystalline flooring.
- Nine Reflection Stalkers copy the player's position into a telegraphed strike. Inside the two glowing reflection fields, each attack can also land at a second mirrored position; both danger circles are shown before the attack. Staying mobile avoids the echo.
- Collect the **Mirror Heart** to permanently unlock the new **Mirror Wraith** form. Press **G** to select it (1–9, 0 and F retain their existing slots). Its charged **Shatterstorm** super throws a ring of crystalline blades around the player.
- Unique boss **The Other Self** emerges through a folding glass portal, receives a chrome title before the fight, and uses sweeping shards, a radius attack and **Echo Strike** which targets a fixed copy of where the player stood at the start of the warning. In the second phase it attacks more often.
- World VII completion now leads to World VIII on ENTER; ESC still returns to the Library. World VIII's completed card teases World IX: The Sugar Apocalypse, returning to Clockwork for now.
- New optional save keys `mirror`, `mirror_checkpoint`, and `other_self_defeated` are backward-compatible. The separate Thirteenth Floor clue and Lost Pages journal remain unchanged.
- Headless integration tests verified new enemies and reflection zones, Mirror Heart unlock and G shortcut, mirrored attack mode, ordered boss intro/title, dodgeable Echo Strike, phase two and victory persistence. Existing save backed up and restored during tests.

## v7.0 — World IX: The Sugar Apocalypse with Cupcake Chompers
- World IX combines cheerful candy skies, smiling haunted lollipops, dripping pink flooring and subtly sinister candy decorations. The level's deliberately bright palette conceals a dangerous confectionery factory.
- Eleven **Smiling Sugar Bombs** are close-range gumdrop enemies that swell with a bright warning and burst if the player lingers nearby.
- Four rarer **Cupcake Chompers** appear with striped wrappers, fluffy icing, a cherry and a sweet face. When approached, their icing splits to reveal a mouth full of sugar teeth. A large directional arrow and a 0.95-second **CHOMP!** telegraph precede a short horizontal lunge. Unlike Sugar Bombs, cupcakes survive their bites and must be defeated in combat. Cupcakes are useful to teach spacing and reaction rather than surprise explosions.
- The **Glutton Crown** unlocks **Glutton Beast** as the 13th selectable form, on **H**; its **Sugar Rush** super unleashes an area shockwave and short rapid dash. Prior hero selection keys and cycle continue to work.
- The **Confectioner** boss descends from a collapsing candy sky, with a separate introductory title, a cracked-hat phase two, sweeping sugar attacks and **Sugar Crash** markers that indicate where a strike will land.
- World VIII's victory card now sends ENTER to playable World IX; ESC goes back to World VII. World IX concludes with a preview of World X: The Walking Graveyard, returning to Mirror for now.
- Backward-compatible save keys: glutton, sugar_checkpoint and confectioner_defeated. The secret Thirteenth Floor remains optional and unrelated to the new playable stage.
- Automated tests verified 11 gumdrops, four cupcake enemy spawns, cupcake telegraph/lunge/damage/recovery and defeat, Glutton Beast unlock, boss entrance and title, dodgeable Sugar Crash, boss phase two and victory save. Gameplay tests backed up and restored the current save.

## v7.1 — Cupcake Chomper special sugar-pile death
- World IX's Cupcake Chompers now have an exclusive defeat gag when their **lethal bite** eats the hero. The player visibly shrinks into the opened icing jaws, the cupcake gulps with closed happy eyes, then spits out a glittering mound of sugar and crystalline sprinkles.
- Animated callouts **GULP!**, **PTOOEY!**, and **SUGAR'D!** reinforce the joke. A brief spectator camera tracks the cupcake; the player cannot move or take further damage during the animation. After about 2.55 seconds, the player reappears safely at their last checkpoint with normal respawn health and unlocked forms preserved.
- Nonlethal cupcake bites still apply the ordinary 23 damage. The cupcake stays alive after swallowing somebody and remains a normal defeatable enemy before the lethal bite. No save format or world progression changes.
- Automated gameplay tests verified lethal swallowing/visibility lock, gulp timing, sugar-pile spawning, delayed checkpoint respawn, cupcake survival, and ordinary damage from nonlethal bites.

## v8.0 — World X: The Walking Graveyard (first playable build)
- The tenth world opens in a dark necropolis carried by the immense articulated skeletons of forgotten giants. Four enormous skeletal carriers sway and stride in the scenery behind tombstones, mist, and low graveyard walls; the terrain's playable collision remains stationary for predictable jumping in this first build.
- Twelve **Rattling Skulls** patrol the graveyard and announce **Bone Rain** with a visible green target ring. Their target position is locked during the warning, so moving away avoids damage.
- The **Bone Heart** unlocks the giant ivory **Bone Colossus** morph, selectable by **V**. Its charged **Grave Awakening** super tears through surrounding enemies with a broad radial burst of bone pillars.
- **The Bone Cathedral** boss descends as the surrounding skeletons seem to awaken, then begins fighting only after the boss title. Its body is built from rib-vaults, skulls and gothic arches. It has two phases and distinct telegraphed attacks, including the avoidable **Bone Spire** marker.
- World IX completion now sends ENTER to World X, with ESC retaining the return to the Mirror Dimension. World X completion teases World XI: The Forge of Gods and returns to the Sugar Apocalypse for now.
- Backward-compatible progress keys: `bone`, `graveyard_checkpoint` and `bone_cathedral_defeated`. Earlier unlocks, the optional secret Thirteenth Floor clue and original checkpoint data remain intact.
- Automated gameplay tests verified 12 enemies, V shortcut registration, Bone Heart unlock and persistent save, avoidable Bone Rain, boss entrance then title, dodgeable Bone Spire, phase two and victory save. Existing save backed up/restored for test runs. Visual playtesting of skeleton silhouettes and reachability recommended.


## v8.1 — Cupcake Chomper is now an instant-defeat enemy
- **Any landed cupcake CHOMP instantly defeats the hero**, even from full health, while morphed or with Last Stand still available. The cupcake remains a deadly rare enemy rather than dealing ordinary damage.
- The existing 0.95-second directional warning still provides a fair chance to jump, move away, or dodge. Current invulnerability frames and protected transitions remain effective, so the bite never defeats the player while already invulnerable.
- A successful bite plays the full shrinking swallow, satisfied **GULP!**, **PTOOEY!**, and sparkling sugar-pile spit-out sequence; then the normal checkpoint respawn restores health and leaves previously unlocked forms/progress intact.
- Tests cover full-health instant defeat, morph/Last Stand bypass, invulnerability protection, missed lunges and post-animation respawn. No new save fields or content dependencies.

## v9.0 — World XI: The Forge of Gods (first playable build)
- The eleventh playable world features an enormous cosmic foundry with chained crucibles, incandescent furnace windows, obsidian platforms and drifting sparks.
- Twelve Molten Sentries telegraph fiery strikes at a fixed position, allowing the player to escape the warning circle before it fires.
- The Molten Core unlocks **Molten Juggernaut**, selectable on **N**. Its **Starfall** super blasts a wide radius with incandescent meteors.
- The boss, **The First Smith**, descends from the forge's upper machinery before its chrome title. A giant smithing hammer and molten armor form its silhouette; phase two splits the hammer with visible hot fissures. **Star Hammer** locks onto a marked place and can be dodged.
- World X now leads to World XI on ENTER and retains ESC to Sugar Apocalypse. World XI previews the planned World XII: The End of Everything; ESC or ENTER returns to the Walking Graveyard.
- Save keys `molten`, `forge_checkpoint`, and `first_smith_defeated` are optional and compatible with previous saves. Existing cupcake instant-defeat and secret Thirteenth Floor content are unchanged.
- Headless gameplay tests verified twelve enemies, the N shortcut, the Molten Core unlock, enemy strike escape, Smith entrance/title sequence, Star Hammer dodge, second phase and victory save. The user's current save was backed up and restored after testing. Visual playtest is still recommended.

## v9.1 — The First Smith's collapsing-floor second phase
- **A second arena is now playable in World XI.** Depleting The First Smith to 50% health makes the upper arena floor crack apart, breaking its collision. The player and the boss descend together into **The Heart of the Forge**, an underground chamber of black pillars and molten stone. The 2.6-second fall is cinematic: combat pauses, the camera follows the fall, and both land before the fight resumes.
- Phase-one damage is clamped at half health to prevent a powerful super or burst attack from skipping the encounter transition. The animation triggers only once, then the Smith resumes fighting in its more aggressive phase two.
- The lower chamber has its own solid floor and a temporary checkpoint so a player defeated during phase two does **not** restart at the top of the forge. The lower fall boundary is raised to accommodate the room, without changing other worlds' physics.
- The second arena adds randomized **fire geysers** in six possible floor lanes. Each eruption first displays a bright golden floor marker with an obvious **FIRE!** warning for **1.0 second**, then flames rise for **0.72 seconds**. A strike deals **25 damage at most once per eruption**, only if the hero remains in the lane near floor level. Each next lane differs from the previous one; there is a brief cooldown between hazards and a landing grace period. Players can dodge sideways or jump above the flame.
- Geysers stop immediately on boss victory. All prior progression and saves are compatible, and no additional save keys were introduced.
- Automated integration tests verified half-health trigger, phase-skip prevention, disabled upper-floor collision, simultaneous drop, lower-room checkpoint, resumed boss combat, geyser targeting, no damage during warnings, one-hit-only eruptions, differing randomized lanes, dodge safety and fire shutdown at victory. All eleven worlds passed headless startup checks. The scene should still receive an in-person visual/balance playtest.

## v9.2 — First Smith's cinematic hammer slam causes the arena collapse
- The First Smith's **50% HP transition** now starts a real hammer-slam animation rather than instantly breaking the floor. The Smith becomes temporarily invulnerable and cancels ordinary attacks, raising the hammer for **0.53 seconds**, holding its charged head overhead for **0.22 seconds**, and bringing it down in a **0.14-second strike**.
- A new `slam_impact_triggered` signal tells the World XI scene precisely when the hammer hits. The visible impact produces an ember burst, expanding ring, camera rumble, and **0.43 seconds of glowing cracks spreading across the floor** before the collision gives way.
- The pre-existing 2.6-second cinematic drop, lower-room checkpoint, stronger phase-two boss patterns, randomized warned fire geysers, and victory fire shutdown remain unchanged. Attacks never resume or geysers activate until after both combatants land.
- Automated encounter tests verified that the floor remains solid during the wind-up and charged hold, that the slam impact starts the cracks, that the floor collision disables only after the crack delay, that both fighters reach the underforge, that fire still deals damage and that victory extinguishes the hazards. Prior save was backed up and restored; no save-format changes.

## v10.0 — World XII: The End of Everything (first playable finale)
- All **twelve planned main worlds** are now represented by playable Godot scenes. The End of Everything is a dark fractured realm where floating shards of older worlds drift through a fading sky.
- Twelve **Reality Fragments** stalk the final stage and target the hero's previous position with readable, dodgeable Reality Rip markers.
- The **Chimera Seed** unlocks the 16th playable form, **Chimera Prime**, assembled from fragments of earlier transformations. Press **M** to select it. Its super, **Fleshshiftosis**, launches a powerful prismatic radial burst.
- **The Unmaking** is the final main-route boss, emerging from the collapsing sky and introduced through a dramatic boss title. It has two combat phases and three telegraphed attack patterns, including **Erase**, which targets a fixed location.
- The final victory scene credits the defeat of The Unmaking and closes the main story while deliberately preserving the optional mystery of the **13th Floor**. It does not transport the player into an unbuilt bonus level.
- World XI's completion screen now sends ENTER into World XII (ESC returns to World X); World XII returns to World XI on its end screen.
- Backward-compatible keys `chimera`, `void_checkpoint`, and `unmaking_defeated` were added. Existing saves and unlocks remain supported, and no paid assets or services were needed.
- Automated tests verified enemy count, form unlock and M shortcut, dodgeable projectiles, boss entrance/title/combat, second phase, saved victory and finale screen. Save was backed up and restored after the gameplay test. Visual and balance playtesting across worlds is still needed.

## v10.1 — The Unmaking's one-time Reality Restoration
- World XII's final boss **The Unmaking** now casts **Reality Restoration** exactly once, immediately when its health reaches 50% (525 of 1050 HP). A single huge attack cannot kill it before the scripted transformation.
- The boss cancels normal attacks, becomes briefly invulnerable, and charges for **1.15 seconds** with green prismatic sigils and an obvious HUD warning. Its HP then regenerates smoothly to **75% maximum health** over **1.45 seconds**, with the total sequence lasting 2.6 seconds.
- After regeneration the boss stays in **phase two** permanently, even though its health is back above 50%. Falling below 50% again will not trigger another heal. The spell does not add save keys or alter unlocked morphs.
- Automated tests verified the threshold, immunity during casting, gradual healing, healing cap, HUD text, permanent phase-two aggression, no repeat cast, ordinary boss defeat and victory saving. The saved progress file was backed up and restored after testing.

## v10.2 — Visible pits and campaign transition audit
- Fixed misleading scenery in Worlds IV–XII: nine later worlds previously painted solid ground straight across actual collision gaps. Each gap is now rendered as an obvious dark open pit with contrasting edge posts and depth streaks. The terrain collision, jump widths, checkpoints and difficulty settings remain unchanged.
- Verified the visual pit coordinates are derived exactly from each world's ground collision rectangles: **18 pit spans across nine scenes**, all matching the corresponding real gaps. These are render-only updates; no save data was modified.
- Audited the 11 main campaign stage-to-stage code links from World I through World XII. All intended forward scene filenames are present. This does not replace a full manual end-to-end playthrough with controller/keyboard input, but catches missing or mistyped destinations.
- All scene startup checks were run for affected worlds; the existing Floor 13 secret remains a separate future feature.

## v10.3 — Campaign progression and persistent unlock regression tests
- Added reproducible Godot headless integration tests in `tests/` for the complete main-campaign **Enter** handoff from World I through World XII, **Escape** backtracking on Worlds III–XII, and cancelling the World II exit gate. These tests exercise real scene transitions, pause/unpause behavior and completion handlers, not just scene filenames.
- Validated each checkpoint on Worlds IV–XII: activation and save writes at checkpoints 1 and 2, death respawn location, and loading a new scene from the persisted checkpoint. The Library's scripted opening must finish before its checkpoint logic is exercised.
- Fixed a real bug in the **Library, Clockwork, Mirror, Sugar, Graveyard, and Forge**: later Chimera Prime restore code had accidentally taken ownership of each stage's pickup/spawn guard. Every world now independently uses its own unlock key (ink, chrono, mirror, glutton, bone, molten) to decide whether to spawn its unique collectible. All later morphs still restore as expected.
- Added saved/unlocked and fresh/locked scenarios for all six affected pickups. A final Chimera Prime unlock cannot hide an earlier-world collectible, and replaying a world with its own form already saved cannot spawn a duplicate.
- Updated the Toybox HUD to remove an obsolete “World III coming later” claim.
- Tests modify a local progress file, so the caller must back up and restore `user://metamorph_progress.cfg` when running them. The player's actual progress was backed up and restored throughout this development pass.

## v10.4 — Shared super recovery / combat balance
- Every transformation still has its own fully rechargeable 100-point super meter, but casting a charged super now starts a **2.4-second global recovery** before any other form can cast another. This prevents cycling through many precharged forms to burst down late-game bosses while retaining each form's meter and its normal nine-points-per-second recharge.
- The super recovery timer appears next to the action hints in Worlds IV–XII. Transformation, normal attacks, jumping and dodging remain available while the shared super cooldown is active.
- The shared recovery resets on checkpoint respawn. No new persistent save fields were added and the Cupcake Chomper's instant-defeat animation remains unchanged.
- Added a headless gameplay regression `tests/combat_super_recovery.gd` checking first cast, form swapping, cooldown expiry, second form cast and respawn behavior. The existing campaign flow, backtracking, checkpoint and morph persistence tests remain intact.

## v10.5 — Five boss mobility styles
- **World IV, Spore Queen:** At half health, the Queen flips onto the ceiling and crawls across the upper arena to track the player, then marks a destination for 1.05 seconds before diving down. The impact inflicts 35 damage only within the marked landing region. After a 1.1-second vulnerable recovery on the floor, she returns to the ceiling. The overhead crawl is invulnerable; the player gets a brief punish window after dodging the dive.
- **World VI, Unwritten Author:** Periodically casts **Ink Rewrite**, leaving an obvious 0.9-second portal marker before blinking sideways to another position. The Author cannot be struck while writing its teleport, then is vulnerable after reappearing.
- **World VIII, Other Self:** Performs **Mirror Step**, announcing its landing with a glass circle and a 0.68-second windup. Its teleport frequency increases in phase two and remains bounded inside the boss arena.
- **World XI, First Smith:** After the scripted hammer slam, floor collapse and underforge landing, the Smith begins advancing on distant players and retreating when too close. It does not stride during a hammer warning, its collisionless cinematic fall or the pre-phase-two sequences.
- **World XII, The Unmaking:** Periodically uses **Reality Warp** with a glowing 0.83-second destination portal; it warps more often after its one-time healing spell. Movement is suspended while it regenerates.
- Each new behavior has a clear warning or readable motion, respects arena bounds and preserves the existing boss title, phase transitions and death/victory signals.
- Added integration coverage in `tests/boss_movement.gd` for five mobility styles, their timing and protected cinematics. Save file backed up and restored.

## v10.6 — Creature animation foundation and innocent Cupcake greeting
- World IX's **Cupcake Chomper** now shuffles its wrapper feet, gently breathes through its frosting, wobbles its cherry, drools while idle, and animates its chewing wrapper during the existing sugar-pile instant-defeat sequence.
- At a safe distance of 151–275 pixels, the cupcake presents an innocent **“Hi!” speech bubble**, waves a frosting hand, and plays an original, high-pitched **procedurally synthesized greeting chirp**. It cannot trigger the hidden chomp from the greeting alone; its existing .95-second bite telegraph, instant defeat and checkpoint respawn remain intact. The chirp is a synthetic voice-like sound rather than an intelligible spoken-word recording, and can later be replaced with an actual voice performance.
- Sugar gumdrops shuffle and bounce softly, then tremble much faster with excited candy spikes during the burst warning.
- World IV's capcrawlers animate limping legs and breathing fungal caps, while spore-spitters pant, cough and release visual spore puffs.
- The **Spore Queen** visibly breathes through her cap, drags segmented roots, coughs a cloud of spores, and moves her dangling legs more urgently during her ceiling-crawl phase.
- Added `audio/cupcake_hi.wav`, a small original, offline-generated mono WAV; the Godot editor asset import must be run when first adding this file to a new local clone.
- Added `tests/creature_animation.gd` to verify greeting range/audio, warned chomp, sugar-pile respawn, fungal breathing and Queen's overhead dive. The player save was backed up and restored during tests.

## v10.7 — World VI ink-creature animation pass
- **Ink Scribes** now breathe through distorting bodies, drag five independent ink tentacles and gag through a dark expanding mouth during their three-shard firing telegraph.
- **Ink Bombers** rhythmically pulse, ooze four sliding ink droplets, and swell their separate body nodules as the explosion approaches.
- **The giant Library entrance blob** expands and contracts, shuffles on five amorphous ink feet, and visibly constricts its throat during the retch before spitting the player into the level.
- **The Unwritten Author** animates breathing robes, trailing ink threads, a blinking face, a quill-arm that rises during attack windups, and circling particles during its existing Ink Rewrite teleport.
- These animations are procedural and deliberately leave combat timing, projectile counts, scene progression, checkpoint files and telegraphed danger zones unchanged.
- Added `tests/library_creature_animation.gd`: verifies that the entrance spit event, Ink Scribe triple volley, Ink Bomber warning and Author ink teleport still function with the new motion.

## v10.8 — World VII clockwork animation polish
- Gear enemies now animate alternating piston legs, snapping spring-loaded arms, rotating teeth and a secondary inner gear; attack preparation winds the spring tighter and accelerates the outer teeth.
- Numeral enemies twitch between broken-digit poses, flex their mechanical arms and legs, and glitch more rapidly while charging twin clock bolts.
- The Last Clockkeeper now has giant independent pistons, animated legs, a pumping bellows-shaped body, a rotating secondary gear and clock hands that step in discrete ticks; electricity sparks around it while attacks charge.
- All changes are procedural drawing animation. Enemy patrol movement, dual-bolt attacks, time dilation, Clock Snare, damage and boss phases remain unchanged.
- Added `tests/clockwork_creature_animation.gd` to verify both types' animation clocks, the two-bolt volleys, the Clockkeeper's windup and slow effect, and the phase-two health transition. Existing save backed up/restored during testing.

## v10.9 — World VIII: Mirror Realm creature animation
- **Reflection Stalkers** display three offset, semi-transparent trailing silhouettes; crooked, jerky reflective body panels; independently twitching eyes and jointed arms which rise sharply during attack windups. A brief burst of crystalline motes accompanies their existing delayed strike.
- **The Other Self** now breathes as mismatched glass slabs, blinks out of rhythm, twitches its asymmetric glass eyes, and gestures with five independently moving arms. Each **Mirror Step** leaves fading fractured copies behind at its new location for 0.65 seconds.
- These changes deliberately preserve the existing fixed-position echo attack markers, Mirror Step windup, arena boundaries and second-phase health transition.
- Added `tests/mirror_creature_animation.gd` to verify the motion clocks, dodgeable strike warning, teleport afterimage and preserved boss phase changes.

## v11.0 — World X: Graveyard creature animation
- **Rattling skull enemies** now clatter their jaws, swing disjointed spectral bone arms, lurch while hovering and release a brief burst of rattling fragments after the existing Bone Rain attack. Their locked targeting circle and hit timing are unchanged.
- **The Bone Cathedral** now expands and contracts through breathing ribcages, shambles on alternating heavy bone legs, drags huge skeletal arms and finger claws, flexes its jaw and shudders its tallest spire during its attack windups. The animation speeds up during phase two.
- All motion is procedural drawing; health values, warning periods, damage, group signals, progression, checkpoint and stored morphs remain untouched.
- Added `tests/graveyard_creature_animation.gd` to check animation timing and preservation of the dodgeable Bone Rain/Bone Spire attack markers and second-phase health threshold.

## v11.1 — World XI: The Forge animation polish
- Molten sentries now walk on articulated heavy clamp legs, compress and extend two furnace pistons, breathe with expanding molten cores, and shed sparks as their pressure rises before a **Molten Strike**. The existing marked blast and damage timing are unchanged.
- The First Smith now pumps visible bellows inside its living furnace armor, drags heavy feet while stalking the Underforge, flexes enormous shoulder pistons before hammer strikes, vents soot and embers, and carries a shimmering, furnace-hot hammer with independent sparks.
- The Smith's cinematic phase transition retains its original **50% health floor-collapse trigger**, hammer slam, fall to the Underforge, player movement, and fire-geyser hazards; the added visuals do not override the scripted hammer animation.
- Added `tests/forge_creature_animation.gd` validating molten enemies' animation clocks, dodgeable attacks, the boss's new motion, scripted floor collapse, and lower-chamber stalking.

## v11.2 — World XII: The End of Everything animation polish
- Void creatures now breathe with out-of-phase silhouettes, flicker their eyes at different times, twist dissolving limbs, leave trailing loose fragments, and spray fading reality splinters after their existing Reality Rip attack. The fixed target marker and hit timing remain untouched.
- **The Unmaking** now continuously unravels and reforms: its chest expands irregularly, eight independently twisting arms dissolve into floating fragments, each eye flickers separately, and temporary broken silhouettes linger after its **Reality Warp** teleport.
- Its one-time **Reality Restoration** healing spell now visibly stitches scattered body chunks back toward the center with converging energy lines while the existing runes and health-value display remain visible.
- Combat health thresholds, spell timing, warp safety, phase-two permanence, attack ranges and checkpoint files are unchanged.
- Added `tests/void_creature_animation.gd` covering motion channels, dodgeable Reality Rip, teleport afterimage, half-health regeneration, return to 75% health and prevention of recasting.

## v11.3 — World I: The Living World creature animation pass
- Stalkers drag independently swaying clawed arms and pant through expanding, contracting torsos. Bone-winged leapers tense and spread their wings while airborne and shed a brief shimmer during lunges. Spore creatures pulse, inflate clusters and periodically cough clouds of loose spores.
- Living Vein Launchers animate breathing root muscles, twitching anchor veins, leaking droplets and a pressurizing heart sac before the original three-pulse shot volley.
- The Heart Regent breathes through living ribs, raises dragging claws during slam windups, and beats its exposed organ faster in phase two. Existing encounter entrance, ground-slam range, 50% phase-two trigger and pulse attack remain unchanged.
- Added tests/living_creature_animation.gd to verify creature animation channels, three-beat launcher volley and the boss entrance/second phase, including replay testing on profiles that already defeated the boss.

## v11.4 — Three-world animation completion: Toybox, Ocean and Gravity
- World II **Toybox**: tin soldiers march on jerking, ratcheted knees with rotating wind-up keys and snapping arms; stitched dolls swing asymmetrical rag limbs and twitch through their seams. Jack-in-the-box turrets rotate their cranks, compress springs, shudder their lids and rattle after firing. The Dollmaker now jerks on restless puppet threads, tilts her head and pulls her arms into striking poses before each attack.
- World III **Ocean**: Razorfin and bonefish move fins independently; jellyfish breathe through expanding bells and leave ascending bubbles; barracudas trail streaming wake lines as they accelerate. The Skywhale opens and closes its jaws/gills, sweeps giant fins and tail, and pushes bubbles upward while the original breach cinematic and attack markers play.
- World V **Gravity**: floating royal sentries orbit flickering reflections and stretch angular bodies through unstable gravitational fields before firing their existing discs. The Inverted Monarch has independent floating arms, breathing armor, swirling gravity particles and shifting crown pieces as it charges attacks.
- No attack damage, attack timing, player collision boxes, checkpoint progression or boss health mechanics changed.
- Added tests/three_world_animation.gd to verify all three worlds' animation clocks, their existing telegraphed attacks, entrance sequences and boss second phases. User progress was backed up/restored for each test.

## v11.5 — Full-campaign playability audit: first controls fix
- Reviewed the 12-world build and identified a concrete control-remapping conflict: the key-binding UI previously allowed custom action keys to steal the fixed F/G/H/V/N/M direct-transformation shortcuts, and checked only the first assigned event for a conflicting action (missing the default secondary W jump binding).
- The remapping UI now reserves all named direct-hero keys, rejects duplicate assignments against **every** physical-key event bound to another action, and also rejects invalid mappings loaded from the saved controls configuration. Human Shift dodge, numbered hero shortcuts, Space/W default jump, remapping, and ESC closing remain usable.
- Added `tests/controls_audit.gd` to exercise reserved hero keys, the secondary W jump alias, Shift dodge, number shortcuts, normal custom saves, and ESC menu closure. The regression harness backs up/restores both the saved progress and the player's own control preferences.
- This begins the full-campaign polish stage. Visual quality and difficulty still require real-time interactive playtesting; headless scene checks and assertions alone do not certify them.

## v11.6 — Boss attack telegraph fairness audit
- The Dollmaker's thread lash now commits its facing direction when its warning starts. Moving behind her during the windup no longer makes the entire warned lash instantly reverse; the onscreen warning lines and actual damaging direction are identical.
- The Skywhale's pressure-water blast now draws its rectangular warning across the full real hit area (x ±490, y ±88 relative to the boss), correcting an earlier visual under-warning by 13 vertical pixels.
- The Heart Regent now draws its phase-two floor-slam line all the way to its actual 190-pixel hit radius instead of the phase-one 160-pixel span.
- All attack damage values, health thresholds, windup durations, movement speeds, unlocks and existing save files are unchanged.
- Added tests/boss_telegraph_fairness.gd verifying the doll's locked lash, the whale's inside/outside damage boundary, and the Heart Regent's phase-two slam radius.

## v11.7 — Transformation and combat feel: visual feedback
- All unlocked forms now show a subtle animated ring when their own super meter is full **and** the global super recovery has ended. The transition to ready produces a one-time expanding pulse; it does not restart every frame.
- Successful attacks produce short, discrete contact sparks around the hero, scaled modestly to the number of targets hit (capped at six). Existing hit reactions and camera impact shake remain intact.
- Form selection triggers a distinctive radial burst. Existing transformation rings now clamp their visual progress and opacity correctly for both 0.4- and 0.5-second morph intervals, avoiding backward/negative growth and overbright blending.
- No change to damage, reach, attack recovery, separate form meters, 2.4-second shared super recovery, locked forms, progression, or saved profiles.
- Added tests/transform_feedback.gd checking the readiness threshold, one-shot pulse, form burst, successful hit confirmation, original combat stats, and respawn rules.

## v11.8 — Playable quality assurance and rendered world captures
- Introduced qa/run_visual_smoke.sh, a real-window Godot render harness that opens all 12 playable scenes, captures a 1152×648 PNG of each, and verifies that each is nonblank.
- The wrapper restores the player's current saved progress and control preferences even if the capture fails. PNG outputs are kept locally in qa/screenshots/ and excluded from Git.
- Created qa/PLAYTEST.md with practical Genesis launch instructions and manual testing checks for all twelve worlds, morphs, combat, checkpoints and boss transitions.
- Updated the README introduction to describe the current playable campaign rather than only the old v0.2 prototype. The existing Genesis FLESHSHIFT desktop launcher is still the normal way to play.
- This is a visual startup QA baseline, not a claim that all twelve worlds have passed human playtesting, difficulty balancing, or final visual acceptance.

## v11.9 — Shared HUD readability polish
- Toybox, Ocean, Spore and Gravity now share compact dark bordered HUD panels, with consistent caption sizes, typography colors and wrapping.
- The shared presentation rules live in hud_style.gd.
- Verified fresh 1152×648 rendered screenshots of all twelve worlds on Genesis, without gameplay changes.
- Added tests/hud_style_audit.gd to validate four early-world HUD layouts.
- Art, balance and remaining unique world overlays still require interactive review.

## v12.0 — Hero silhouette redesign: core four forms
- Replaced starter Human, Wolf, Golem and Phoenix silhouettes with original layered Godot procedural artwork in player.gd using dedicated draw methods.
- Human now has articulated legs, armored gloves, shoulder plates, a scarf, luminous chest and an electric-blue visor.
- Wolf now has digitigrade legs, clawed arms, fangs, a swept muzzle, moving tail and pointed ears.
- Golem has giant fists, huge rocky shoulders, reinforced torso and glowing gold rune fractures.
- Phoenix has sweeping flame wings, feather etchings, a crest, tail, talons and drifting embers.
- Tests/hero_art_gallery.gd captures each form at 3.2x camera zoom on the real Living World backdrop. Screenshots are excluded from Git.
- Art changes do not affect speed, jumps, damage, hitboxes, reach, supers, checkpoints or saves. The other twelve forms retain their existing procedural design for future art passes.

## v12.1 — Parasite, Wind-Up, Leviathan and Spore Titan hero redesign
- Parasite receives a pulsing organic ribcage and increasingly numerous independently wriggling tentacles. Stage 2 develops sharp horns; Stage 3 adds an imposing luminous flesh crown, long claw tips, and a ring of bioluminescent energy.
- Wind-Up Warrior is now a wind-up toy automaton: compressing spring legs, heavy mechanical fists, a turning chest gear, brass shell, and rotating double-loop winding key.
- Abyssal Leviathan has enormous animated manta fins, serpentine tail with a broad trailing fin, an armored aquatic torso, bioluminescent gills, exposed teeth and rising bubbles.
- Spore Titan has branching root-legs, enormous fungal fists, a breathing cap with pale spotting, breathing gill ridges, glowing eyes and constantly floating spores.
- All additions are original procedural Godot artwork rendered in player.gd, with no paid asset requirements, collision or damage changes. The 1x silhouettes and close-up captures can be reviewed inside the game and qa/screenshots.
- Extended tests/hero_art_gallery.gd to capture all eight redesigned characters and added tests/hero_redesign_audit.gd to validate three Parasite evolution states, the new form renders, and unchanged combat-stat arrays.

## v12.2 — Gravity Beast, Ink Demon, Chrono Phantom, Mirror Wraith art pass
- Gravity Beast is now a floating, split-body royal creature, with a glowing singularity at its center, suspended inverted limbs, a crown and independently counter-orbiting pieces of reality.
- Ink Demon has a ragged liquid-ink mantle, flowing clawed arms, a hood with bright scratches for eyes, revolving written glyphs and dripping ink trails.
- Chrono Phantom features a large animated mechanical clock face, moving clock hands, layered drifting fragments, hooded cloak and broken clockwork coattails.
- Mirror Wraith is a tall, angular reflective creature: floating glass shards, asymmetrically reflective torso halves, fractured arms, bright mirrored seams and fading offset silhouettes.
- All artwork is original procedural Godot rendering and does not change hitboxes, stats, attack timing, player control or saved profiles.
- Extended tests/hero_art_gallery.gd to render the first twelve transformed character silhouettes at 3.2x zoom. Added tests/supernatural_hero_audit.gd to verify every new form visual state and combat-stat preservation.

## v12.3 — All sixteen transformation silhouettes redesigned
- Glutton Beast now disguises a grotesque expanding, double-rowed tooth-filled jaw beneath cheerful pink frosting, cartoon-bright eyes, bright candies, gelatinous legs and sugary grasping arms.
- Bone Colossus has a massive horned skull, articulated clacking jaw, hollow eye sockets, visible breathing ribs and spine, huge skeletal claw hands and bony feet.
- Molten Juggernaut sports enormous layered volcanic shoulders, angular obsidian crown, heavy block fists and boots, luminous glowing seams, erupting embers and a bright furnace heart.
- Chimera Prime visibly combines the histories of multiple transformations into its own coherent silhouette: Phoenix-like swept wings, Leviathan tail, giant Golem arms, skeletal claw tips, Parasite energy tendrils, a many-eyed crowned head and orbiting reality shards.
- These are additional original procedural Godot sprites rendered by dedicated methods in player.gd, without buying or downloading assets. Gameplay stats, collision, attack timing, saves and super recharge remain unchanged.
- Extended tests/hero_art_gallery.gd to render all sixteen character close-ups. Added tests/final_hero_art_audit.gd to verify the final four visual states, unchanged collision shape and unmodified movement/combat arrays.

## v12.4 — Reliable transformation presentation across unlocks and controls
- Fixed a visual inconsistency in the core gameplay loop: K morph-cycling and the original Parasite, Wind-Up Warrior, Abyssal Leviathan and Spore Titan unlock scripts previously assigned the active form directly, bypassing the burst, charge-sync and readiness logic used by direct character selection.
- All these form changes now use select_hero, giving them matching, compact color-coded transformation bursts and the correct per-form super meter. Leviathan retains its 0.5-second cinematic transformation rather than the default 0.4 seconds.
- Switching forms now clears readiness effects inherited from the previous form; a new readiness pulse can occur only for the newly selected hero when its own meter becomes usable.
- Morph burst streaks are slightly shorter and less opaque to reduce obstruction of attacks and the newly enlarged late-game character silhouettes.
- No damage, collision, movement, cooldown, progression flags or saved data values changed.
- Added tests/morph_transition_consistency.gd covering all four unlock effects, meter switching, readiness reset, actual K-cycle input and preserved combat-stat arrays.

## v12.5 — Playable demo title screen
- The default FLESHSHIFT desktop shortcut now opens a polished, animated game title menu rather than dropping straight into combat. The actual World I scene and all twelve campaign chapters remain unchanged and can still be launched directly for development.
- Continue resolves the most recently evidenced chapter using saved checkpoints, acquired forms and boss victories. It never clears or overwrites progress; Play World I deliberately replays the first chapter using the existing profile.
- How To Play shows a compact keyboard reference. Enter can continue, and Quit exits normally. No destructive New Game option is offered.
- The title's background, animated shards and Chimera-inspired silhouette are original procedural Godot artwork, with no paid assets. Added automated title navigation and 1152x648 rendered screenshot tests in tests/title_screen_audit.gd and tests/title_screen_capture.gd.

## v12.6 — First original illustrated art direction (title screen)
- Replaced the previous polygon-only title monster, orbit rings and default-font heading with an original layered raster illustration and separate textured FLESHSHIFT wordmark. The art uses a dark biomechanical Chimera silhouette, contrasting teal/crimson wings, skeletal horns, claws, glowing chest core and atmospheric dust in a violet-black environment.
- Godot now imports assets/title/title_painting.png at 1152x648 and assets/title/fleshshift_logo.png at 575x85, and displays them directly in title_screen.gd. Only light glimmers remain drawn procedurally to give the still artwork a sense of life.
- The image sources are original and reproducible with python3 tools/generate_title_art.py using Pillow on Genesis, without downloaded assets, subscriptions or paid APIs.
- All original title functionality remains: Continue using saved progression, non-destructive World I replay, How To Play, and Quit. This is the first illustrated replacement, not a complete final-art overhaul.
- Strengthened the title capture smoke test to check the correct menu script and both textures. Added tests/title_art_audit.gd to validate imported dimensions, displayed logo and backdrop contrast.

## v12.7 — The Living World painted environment begins
- Replaced the old flat Living World sky-gradient and simple eclipse disks with a new original 2880x990 layered illustration, imported as a full-width Godot texture. It depicts eclipsed distant organs, receding breathing towers, dark organic ridges, drifting spores and atmospheric mist in the game's violet-and-crimson visual palette.
- Existing animated scenery, ribs, heartbeat effects, platforms, enemies, hazards, checkpoints, boss telegraphs and on-screen controls continue drawing above the illustrated backdrop. This is an environmental-art improvement, not a collision, progress or balance rewrite.
- Source image reproducibly generated on Genesis with Pillow via tools/generate_living_world_art.py; no purchased or downloaded art assets.
- Added tests/living_art_audit.gd verifying painting dimensions, draw order and preserved platform bounds; visual smoke tests still capture all twelve worlds.

## v12.8 — Original illustrated Toybox and Ocean backgrounds
- World II Toybox now imports a 2700x980 original haunted-nursery illustration behind its animated clocks, toys, ghost train, platforms and warnings. It adds skewed painted shelves, patterned wallpaper, puppet strings, looming nursery arches, dusty curtains and abandoned toy silhouettes. Existing gameplay drawings remain on top.
- World III Ocean now imports a full-height 1280x4080 illustrated abyss under its moving auroras, inverted ocean pockets, waterfalls, atmospheric sea monsters and navigation ledges. It adds shafts of deep teal light, layered distant ruins, underwater cliffs, silhouettes of distant marine life and bioluminescent particles.
- Both images were generated locally with Pillow from tools/generate_toybox_ocean_art.py, with no downloaded artwork or paid services. No existing level geometry, collision, progress, enemy attacks or timers were changed.
- Added tests/painted_worlds_audit.gd to validate imported texture sizes, scene composition behind gameplay and unchanged level/platform bounds. The original visual smoke test continues to render all twelve stages.

## v12.9 — Spore Empire and Inverted Kingdom illustrated environments
- Spore Empire imports a new 3400x900 original illustrated fungal backdrop with massive spotted mushroom canopies, organic trunks, distant mycelium filaments and luminous spores. Existing animated fungi, gameplay markers, ledges and precisely exposed pits remain in front.
- Inverted Kingdom imports a new 3500x1060 painted upside-down palace landscape, with hanging inverted towers, broken spatial rings, floating architectural fragments, receding city structures and violet starry particles. Existing gravity lifts, sentries and marked pits remain above the painting.
- Both generated locally with Pillow from tools/generate_spore_gravity_art.py with no purchased or downloaded art. Level geometry, attacks, saved progression and hazard warning timings are unchanged.
- Added tests/spore_gravity_art_audit.gd to verify texture imports, the precise original gap bounds and negative scenery draw order. All twelve worlds remain accessible.

## v13.0 — The Unwritten Library and Clockwork Wasteland painted environments
- World VI now imports an original 3560x995 haunted-library illustration with receding Gothic archways, ornamental rose windows, deep book galleries, floating tomes and dust-filled atmosphere. Existing animated bookcases, spell projectiles, enemies, checkpoint platforms and visible pitfalls remain in the foreground.
- World VII now imports an original 3700x1060 mechanical-city painting with distant clock towers, enormous meshing gear silhouettes, aged smokestacks, bronze piping, drive belts and drifting embers. Existing animated gears, time-distortion hazards, boss mechanics and gameplay architecture remain on top.
- All imagery was generated on Genesis with Pillow from tools/generate_library_clockwork_art.py; no outside assets or paid services. Geometry, combat timing, platform gaps and saved progression are unchanged.
- Added tests/library_clockwork_art_audit.gd to validate imported dimensions, background draw order and original gap dimensions, alongside all twelve rendered world captures. Further level-title and HUD-overlap polish is still needed.

## v13.1 — Mirror Realm and Sugar Nightmare illustrated backdrops
- Mirror Realm now imports an original 3750x1120 fractured palace background featuring impossible Gothic reflections, deep crystalline windows, hanging diamond mirrors, floating mirror splinters and cold blue mist.
- Sugar Nightmare now imports an original 3750x1100 false-sweet candy citadel of giant cake terraces, ruined candy canes, frosted gingerbread towers and disturbingly watchful sugary architecture, supporting the world's trickster monsters.
- Both paintings are original local Pillow-generated assets using tools/generate_mirror_sugar_art.py. Moving mirror panels, sentries, cupcakes, combat markers, checkpoints, level geometry and visible pits continue unchanged in the foreground.
- Added tests/mirror_sugar_art_audit.gd to verify dimensions, dangerous gap coordinates, and backdrop ordering.

## v13.2 — All twelve campaign worlds now have original illustrated backdrops
- Graveyard receives a full-width (3900x1040) original necropolis painting: distant funerary spires, crumbling mausoleums, giant rib bridges, unsettling green eye lights and drifting skeletal dust.
- Forge receives a full-width (3900x1090) original industrial underworld painting: vast crucible towers, chain-supported furnace architecture, huge mechanical cogs, iron halls and floating molten embers.
- Void receives a full-width (3900x1100) final-realm painting with torn shards from all earlier environments, impossible rings and multicolored suspended world fragments.
- All three generated locally using Pillow in tools/generate_final_world_art.py, without purchased or downloaded imagery. Original foreground procedural animations, collision gaps, boss fights, cinematics and save progression remain unchanged.
- This completes the first in-engine painted backdrop pass for all twelve worlds; it is a major visual-development milestone, not final sprite art or completed human gameplay QA.
- Added tests/final_world_art_audit.gd to verify imported textures, source dimensions, unchanged pit bounds and paint ordering.

## v13.3 — World I enemy silhouette and idle animation upgrade
- World I's three enemies no longer share the same simplified body. Stalker is a hunched, skeletal crawler with a moving torn mantle, exposed ribs, dragging uneven arms, finger claws and an opening tooth-lined jaw.
- Leaper is now a distinct batlike predator with long jointed membrane wings, bony struts, hooked talons, digitigrade legs and sharp fangs. Wing poses respond to upward velocity and the existing lunge warning.
- Spore creature becomes a squat cluster of fungi, with multiple growing caps, luminous pustules, swollen breathing, three glassy eyes and airborne spores when coughing. The existing 120-pixel burst-warning ring is preserved.
- This is detailed procedural in-game art and motion, not yet hand-painted frame animation. All three remain bound to the original 30x38 enemy hitbox, patrol speed, lunge mechanics, poison timing, health, damage and XP rewards.
- Added tests/living_enemy_art_audit.gd to check that all three enemy types still spawn with expected original hitboxes and combat stats. The ordinary 12-world visual smoke capture continues to work.

## v13.4 — Toybox and Ocean enemy anatomy polish
- Toybox wind-up Tin Soldiers are more rigid and mechanical, with exposed working brass keys, riveted armor, geared joints, square boots, ceremonial plumes and distinct marching footwork. Stitched Dolls instead have loose string-pulled arms, patchwork skirts, mismatched button eyes, heavy fabric seams and erratic jerky locomotion.
- Ocean's four existing enemies now have additional separately animated anatomy: Razorfin shows plated scales, gills and sharper teeth; Volt Jelly features a pulsing energy organ, layered translucent bell and stinging tentacle beads; Bonefish shows vertebrae, sutured skull and skeletal spikes; Barracuda gains segmented armored plates, a dorsal saw and gill vents.
- All enhancements are original procedural visual art drawn in-engine, without paid assets or changes to mechanics. Existing electrified-projectile warning rays, Barracuda dash trails, Toybox jumping and spring recoil, original health, collision and timing remain.
- Added tests/toybox_ocean_creature_art_audit.gd for six enemy types, existing Toybox hitbox dimensions and health invariants. This is continued gameplay art polish, not final hand-painted sprite animation.

## v13.5 — Spore, Gravity and Library enemy art pass
- Spore Capcrawlers now sport hard plated fungal shells, articulated rooting feet, extra eye-stalks, raised shell ridges and visible belly segmentation. The Spitters retain distinct swelled infectious throats, capped fungal chimneys and the original clearly warned aimed spore projectile.
- The Inverted Kingdom's royal Gravity Sentries now have fracture-spiked crowns, asymmetrically swaying ceremonial mantles, long spectral fingered arms, articulated face masks and floating dimensional crystals. Their old orbiting disc and target-aim warning remain unchanged.
- Library ink wraiths now have ragged floating manuscript mantles, rotating lettered pages, quill-like crowns, multiple illuminated eyes, and a mouth that opens as the established three-ink-shard attack charges.
- These are original procedural in-engine creature visuals. Existing collision shapes, cooldowns, health, ranged attack timings, and campaign progression are unchanged. Added tests/spore_gravity_library_creature_art_audit.gd for all four creature types and unchanged Spore hitboxes.

## v13.6 — All twelve worlds' enemy silhouette art pass complete
- Clockwork Gear and living Numeral are distinct clock-driven creatures. The Gear gains moving clock hands, exposed coils, rotating exterior teeth and segment plates; the Numeral has jointed brass calliper hands and moving dial ticks.
- Mirror Stalkers now wear a divided glass face, fractured moving jaws, angular floating mirror pieces and refracted light during their existing aimed strike.
- Sugar Nightmare's false-innocent candy creatures now have dripping frosting, bright sprinkles, blushing cheeks, small sugar horns and a second serrated mouth revealed by their attack state; original triggers and blast warnings remain.
- Bone enemies gain independent rib arches, forehead cracks, ossified horns and flexing skeletal claws. Forge enemies gain piston arms, hammerlike claws, shell plates, moving vent cracks and furnace seams. Void enemies gain a broken humanoid crown, long skeletal spectral arms, snapping jaws and orbiting fragments.
- All artwork remains original in-engine procedural anatomy, preserving existing attack timings, contact rules, projectile behavior, boss states, collisions, progression and save files. This completes the first individual enemy-design pass across all 12 campaign worlds; further painted sprite animation and quality assurance remain.
- Added tests/final_six_enemy_art_audit.gd to check the remaining 6 world types, clockwork's separately animated Numeral enemy, original combat health and defeat signals.

## v13.7 — First three major bosses receive new anatomy layers
- World I's Heart Beast now has a multi-rib breathing cage, barbed horn tips, separate beating organ chambers, vascular tendrils, a split jaw and additional supernatural growths during phase II.
- Toybox Dollmaker now sports fractured porcelain teeth and cheek plates, string-pulled elbow buttons, longer independently moving finger joints, ragged dress segments, jagged needle-crown hair and orbiting porcelain shards when its strings break in phase II.
- Ocean Skywhale now has layered back scales, flexible gill ribs, massive articulated flippers, luminous organ sacs, enhanced tooth rows and escaping bioluminescent vent bubbles in its second phase. These details render in the existing cinematic breach transform rather than using a separate static image.
- Original boss mechanics, hitboxes, saved checkpoints, health values, entrances, attack windups, warning rings and phase thresholds are unchanged. New detailed procedural methods are called from the current live boss drawing passes; this is an early boss-art polish pass, not the final fully painted character animation.
- Added tests/first_three_boss_art_audit.gd for all three bosses, their new art hooks, original phase transitions and encounter health.

## v13.8 — Spore Queen, Inverted Monarch and Unwritten Author boss anatomy
- Spore Queen gains several pairs of articulated ceiling-crawling fungal limbs, cap ridges and pores, breathing gill sacs, three lit eyes, a predatory maw, and falling spores during the original ceiling-walk state. Existing ceiling-drop and attacks are unchanged.
- The Inverted Monarch gains orbiting broken crown fragments, gold-inlaid royal chest plates, gravity-distorted cloak ribbons, a multi-socket faceplate and biting jaw. The original gravity fields, pulse and attack warnings remain on top.
- Unwritten Author gains a ring of floating annotated parchment, articulated manuscript sleeves and claws, a crown of living quills, an ink-black expanding mouth and illuminated third eye. Its teleport/ink-rewrite warning is untouched.
- All changes are additional original in-engine drawings, not replacements for collision, audio, health, saved progression or attack timing. Added tests/midworld_boss_art_audit.gd covering entrance, art hooks, and phase II thresholds.

## v13.9 — Clockkeeper, Other Self and Confectioner boss anatomy
- Last Clockkeeper now has enormous bell-shaped shoulder armor, iron gripping claws, a face of watching illuminated eyes, counter-rotating parasite gears and age-old chimes. Its exact Clock Snare, bolt and zone telegraphs remain unchanged.
- Other Self's mirror-double body now has fracture plates, a disjointed glass jaw with teeth, misaligned glowing eyes, draped reflective shards and orbiting splinters in phase II, while retaining its original Mirror Step and afterimage rules.
- Confectioner keeps a cartoon-friendly chef silhouette but receives batter-smeared articulated arms, sharp pastry claws, icing drip seams, bright candy buttons and a giant double-rowed predator mouth. The chef hat sprouts additional glowing decorations during phase II.
- The new methods are original procedural visuals only; all phase transitions, attack hitboxes, health, save progression and enemy warnings retain their existing implementation. tests/clockwork_mirror_sugar_boss_art_audit.gd checks their entrance, art hooks and phase transition.

## v14.0 — All twelve bosses receive their first detailed anatomical art pass
- Bone Cathedral has a Gothic skeleton of shifting rib arches, bone buttresses, overhead femur spires, luminous skull sockets, clattering jaw and extra spectral light during its second phase.
- First Smith receives a gigantic layered steel helmet, integrated forge pistons, horned crown, furnace mouth grille, glowing heat vents, smoke wisps and a plated industrial torso. Its original devastating hammer-charge floor collapse, Underforge transition and associated warnings are preserved.
- The Unmaking has asymmetrical multi-limbed antlered anatomy, a fractured mask of four eyes, a toothed void jaw, glowing central energy chamber and orbiting body fragments. Its existing half-health self-regeneration to 75% health, teleport attack and green regeneration sigils remain intact and draw on top of this detail.
- All boss appearances are additional original procedural Godot drawings, leaving collision shapes, attacks, encounter health, checkpoint save files and scripted cinematics untouched. This completes all 12 bosses' *first-pass* anatomical upgrade; final sprite art, movement refinement and human QA remain future milestones.
- tests/final_three_boss_art_audit.gd verifies these bosses' imported art hooks, preserved health, entrances, warnings, floor-smash animation and regeneration presentation.

## v14.1 — Kinetic movement and transformation presentation
- All 16 forms now use a shared, restrained in-engine motion language: speed-scaled horizontal afterimage ribbons, sharper racing claw trails for Wolf and Chimera, and context-sensitive vertical air streams during rising/falling. Phoenix and Leviathan gain form-colored atmospheric particles while airborne.
- Each morph change now adds an animated shell of expanding, rotating breakaway energy segments, offset crystalline shards and fading transformation arcs on top of the already existing morph and super effects.
- All motion effects use the player velocity and existing timers only. No physics, health, hitboxes, attack reach, super cooldown, save state or gameplay timers are changed; the drawings are noncollidable.
- Added tests/kinetic_hero_animation.gd, which renders normal, running, airborne, morphing and Chimera states on the game camera and compares real image pixels, and checks that all 16 forms' movement and damage arrays are unchanged.
- This is presentation polish for the working procedural character animations, not a finished hand-drawn sprite animation pipeline.

## v14.2 — Shared combat hit reaction particles (Worlds I–III)
- The first three world enemies and their bosses now emit original fast, physical noncolliding combat-impact visuals on real damage: a radial impact ring, high-contrast outward shock shards, contact glow and rapid afterimage fade.
- Burst size and color are scaled to target class: World I organic scarlet, Toybox porcelain, Ocean bioluminescent teal, and significantly larger Heart Beast / Dollmaker / Skywhale impacts.
- Effects are parented directly to the world, so the visible shock sparks persist for 0.34 seconds even if a defeated foe immediately despawns. They never alter health, velocity, hitboxes, attack timing, saved game or enemy-target groups; everything is purely cosmetic.
- Added combat_impact_fx.gd as a reusable noncolliding effect and tests/combat_impact_fx_audit.gd to verify real damage, visible FX spawning, automatic cleanup and independent death flashes.
- tests/combat_impact_render.gd additionally compares real GPU frames before and during the impact to verify visible pixel changes, then ensures the visual cleans itself up after its 0.34-second life.

## v14.3 — Campaign-wide hit-impact coverage (all twelve worlds)
- The world-space combat_impact_fx.gd is now triggered by accepted enemy and boss damage across Spore Empire, Inverted Kingdom, Unwritten Library, Clockwork Wasteland, Mirror Realm, Sugar Nightmare, Graveyard, Forge and Void in addition to Worlds I–III.
- Impact bursts retain each world's color vocabulary and scale by opponent size; boss strikes are larger. The same independent 0.34-second fade works if the target dies immediately.
- Hit effects are created only after the original damage acceptance gate. Spore Queen ceiling immunity, Author Ink Rewrite invulnerability, Mirror Step immunity, First Smith's scripted health floor and The Unmaking's protected regeneration remain authoritative.
- tests/campaign_combat_impact_audit.gd runs all nine additional stages, attacks live enemies and bosses, and verifies effect creation and the absence of false effects in protected states. No combat, collision, AI or progression rules changed.

## v14.4 — Readable Library and Clockwork HUD
- Library and Clockwork now use the shared chapter-HUD visual style rather than bare default panels and unconstrained instruction labels. Both have a dark translucent framed panel, consistent form/ability typography and a bounded 420-pixel-wide status area.
- Longer boss and puzzle instructions wrap into legible lines beneath the panel instead of stretching across active scenery and covering enemies. This also refines the width of the reusable status style already used by several earlier worlds.
- The UI changes do not alter inputs, inventory, progression, health, level geometry, boss phases or save files. tests/library_clockwork_hud_readability.gd audits actual UI nodes and lengthy boss warning messages in both live scenes.

## v14.4 — HUD consistency and art direction
- The Library and Clockwork chapter HUDs now use the same translucent framed panel, consistent form label and ability text as other campaign stages.
- Shared chapter status hints now have a deliberately constrained 420px wrap area below the main HUD. The HUD's instruction text remains unchanged; only its presentation/layout is improved.
- The art bible now captures the requested original visual blend: tactile dark fantasy pixel animation inspired by Blasphemous 2, and colorful painterly depth and flowing motion inspired by Afterimage. No copyrighted assets or exact character designs will be reused.
- tests/library_clockwork_hud_readability.gd checks both chapter layouts and line wrapping for long encounter hints.

## v14.5 — First authored character sprite-sheet pilot
- The Human form now draws from an original ten-frame 800x100 RGBA pixel-art atlas at assets/hero/human_reliquary_atlas.png rather than the earlier shape-by-shape _draw_human_art. Frames: 2 idle, 4 walk, 1 airborne, 2 sword attack, 1 damage reaction.
- The visual concept is an original reliquary wanderer with navy layered armor, segmented steel pauldrons, a crimson scarf, luminous teal visor, worn plated boots and a fractured sacred blade. Palette and hard-pixel silhouette follow the requested original gothic-dark-fantasy direction without copying existing games or characters.
- tools/generate_human_pixel_sprites.py provides deterministic transparent source frames. Godot selects sprite indices from existing animation timers and velocity; mirroring is visual-only. The 28x48 hitbox, 16-form stats, boss logic, progression and movement are unchanged. The original _draw_human_art remains available for reference.
- tests/human_sprite_pilot_audit.gd checks 10 nonempty frames, idle/walk/attack/injury pose selection, real GPU differences and original stats and hitbox. This is a first authored-art benchmark, not complete professional sprite animation for every playable form.

## v14.6 — Original authored Wolf sprite animation pilot
- The Wolf metamorph now draws an original ten-frame 1120x108 transparent pixel-art atlas from assets/hero/wolf_revenant_atlas.png rather than the earlier procedural _draw_wolf_art, which remains for reference.
- Art direction: a dark-blue quadrupedal revenant with a hunched shoulder silhouette, large ragged tail, plated pale muzzle, crimson neck-fur, raised ears, distinct running paws, luminous eyes, claw lunge and open-jaw bite frames. No external art or copyrighted characters.
- Frame layout follows Human: 2 idle, 4 moving, 1 airborne, 2 strikes and 1 hurt. The original acceleration, 28x48 collision, damage, reach, super energy and saves remain unchanged.
- tools/generate_wolf_pixel_sprites.py reproduces the transparent atlas locally. tests/wolf_sprite_pilot_audit.gd checks all 10 frames, real rendered attack pose differences, and unchanged game mechanics.

## v14.7 — Original Golem pixel-art animation pilot
- Golem now uses a distinct original ten-frame 1000x112 transparent sprite sheet instead of only procedural drawing. Its enormous carved stone body, rune-lit chest, jagged horn crown, layered shoulders, fist plates and separate heavy leg steps distinguish its movement from the Human and Wolf.
- Frames follow idle x2, walking x4, airborne x1, massive punch x2 and hurt x1. The original damage resistance, movement stats, strike reach, super meter, and all hitboxes are unchanged.
- tools/generate_golem_pixel_sprites.py creates its original asset locally. tests/golem_sprite_pilot_audit.gd validates all poses and active rendered punch frames.

### Phoenix authored sprite milestone (2026-11-21)
- Added original ten-pose Phoenix Ascendant pixel-art atlas and generator.
- Phoenix renders authored wingbeat, running, flight, attack, and damage states.
- Phoenix sprite audit validates 10 non-empty poses and unchanged combat/movement arrays.

### Parasite authored sprite milestone (2026-11-21)
- Parasite now uses a 30-pose original atlas: ten actions in each of Awakening, Mutation, and Ascension.
- The evolution stage selects a distinct sprite row without changing movement, damage, reach, or existing stage mechanics.
- Parasite audit validates all thirty frames and action-state selectors.

### Wind-Up Warrior authored sprite milestone (2026-11-21)
- Added ten original Wind-Up Warrior sprite poses with clockwork movement, spring jump, punch, and injury states.
- Sprite regression verifies pose coverage and unchanged gameplay parameters.

### Abyssal Leviathan authored sprite milestone (2026-11-21)
- Added ten original wide sea-dragon/manta sprite poses, including swimming strokes, attack and injury.
- The Leviathan sprite audit checks swimming and combat action state selection while preserving existing mechanics.

### Spore Titan authored sprite milestone (2026-11-21)
- Introduced ten mushroom-guardian poses with cap breathing, rooted gait, spore leap, and heavy slam.
- Verified ten sprite frames and unchanged movement/combat parameters in headless Godot.
- Updated legacy Wolf and Golem sprite audits to use deterministic atlas pixel checks rather than unavailable headless viewport captures.

### Gravity Beast authored sprite milestone (2026-11-21)
- Introduced ten original floating Gravity Beast poses with orbiting shards, singularity core, attacks, and injury.
- Verified ten sprite frames and unchanged movement/combat arrays in headless Godot.

### Signature basic attack prototype (2026-11-21)
- Golem: primary attack bowls a detachable stone head horizontally through multiple foes; each enemy can be hit only once per projectile. The head disappears from the character sprite during flight and automatically returns.
- Wind-Up Warrior: primary attack throws spinning brass gears that rebound from walls and enemies for trick-shot combat. Bounce count and lifetime limit the projectile.
- The original form-specific super attacks remain independent of the signature basic attacks.
- `tests/signature_basic_attacks.gd` checks piercing, hit deduplication, enemy rebound, and physics-wall reflection. Existing combat cooldown and hero sprite audits also pass.

### Human chain morning star combat milestone
- Human basic strike replaced by three-step chained morning-star swings, increasing reach and damage with a resettable combo window.
- Live chain links and a spiked ball are rendered in idle and attack frames; the sword was removed from the authored sprite atlas.
- Combat tests assert rising damage, reach difference, combo timeout and forward-only hits.
