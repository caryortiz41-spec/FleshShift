# FLESHSHIFT — World Bible
Creative direction approved 2026-11-21

## Pillars
- Transformation is the core reward, combat language and traversal mechanic.
- Surreal and bizarre settings, grotesque and powerful mutations, dramatic tonal contrast.
- All twelve worlds are part of the full-game vision; each has a distinct visual identity, traversal mechanic, enemy family and major boss.
- Each new morph has a different silhouette, combat style, traversal role and one rechargeable super move.
- Morph evolution has three conceptual tiers: Awakening, Mutation, Ascension.
- Preserve v0.1 Human/Wolf/Golem/Phoenix as mechanics-test forms; final unlock progression is TBD.

## Future discovery / hidden content
- **At least one secret in each of the 12 canonical worlds.** Design proposals and fair-clue guidelines live in `LATER_LIST.md`.
- **Secret, unlisted Level 13: THE THIRTEENTH FLOOR.** A hidden psychological thriller drawing on the superstition of skipped thirteenth floors. Its exact portal discovery, gameplay reward and possible boss are intentionally undecided. Treat it as optional extra content, not a publicly listed thirteenth canonical world. Details and four possible entry mechanisms are in `LATER_LIST.md`.
- **Secret Level 13 victory grants a major New Game+ power-up** for a second playthrough (working idea: The Thirteenth Key, boosted super recharge and a rechargeable Reality Break); keep the original completed save intact. See `LATER_LIST.md`.
- These are future ideas only; don't change live scene transitions, saves or menus until we explicitly implement them.

## Canonical 12 worlds
| # | World | Signature rule | Signature morph | Super | Boss seed |
|---|---|---|---|---|---|
| 1 | The Living World | Land is the body of a giant organism; breathing platforms and pulsing veins | Parasite | Heartquake | The Heart Regent |
| 2 | The Forgotten Toybox | Colossal abandoned toys and possessed mechanisms | Wind-Up Warrior | Toy Tantrum | The Dollmaker |
| 3 | The Ocean Above | Oceans suspended overhead; floating water pockets | Abyssal Leviathan | Tsunami Drop | The Skywhale |
| 4 | The Spore Empire | Fungal growth, infection and shifting pathways | Spore Titan | Mycelium Uprising | The Spore Queen |
| 5 | The Upside-Down Kingdom | Gravity reverses and city hangs from the sky | Gravity Beast | Gravity Collapse | The Inverted Monarch |
| 6 | The Library of Lost Realities | Books open different physical rules; ink forms pathways | Ink Demon | Rewrite Reality | The Unwritten Author |
| 7 | The Clockwork Wasteland | Fractured time and overlapping eras | Chrono Phantom | Time Fracture | The Last Clockkeeper |
| 8 | The Mirror Dimension | Reflections mimic, diverge and attack | Mirror Wraith | Shatterstorm | The Other Self |
| 9 | The Sugar Apocalypse | Candy-bright surfaces hide predatory horrors | Glutton Beast | Sugar Rush | The Confectioner |
| 10 | The Walking Graveyard | Levels move on colossal walking skeletons | Bone Colossus | Grave Awakening | The Bone Cathedral |
| 11 | The Forge of Gods | Cosmic engines manufacture stars and weapons | Molten Juggernaut | Starfall | The First Smith |
| 12 | The End of Everything | Previous worlds collide; rules and morphs combine | Chimera Prime | Fleshshiftosis | The Unmaking |

Names, boss concepts and mechanics above are design seeds, not finished or implemented content.

## World III — The Ocean Above: vertical ascent and background leviathans
- **Vertical progression:** A player-controlled bottom-to-top platforming world, not forced autoscrolling. The camera tracks upward from drowned ruins through floating water pockets and inverted waterfalls to the ocean suspended above the sky. Occasional rising-water challenges can add urgency.
- **Signature traversal:** Airborne pools of water allow free-direction swimming while ordinary platforms retain grounded movement. The Abyssal Leviathan morph swims and launches upward through water, with **Tsunami Drop** as its super.
- **Ambient sea monster parade:** Multiple *distinct*, colossal and unsettling sea creatures appear at **random intervals, heights, directions, scales and distances**, floating or swimming across the deep parallax background. These are not only palette swaps:
  - **The Hollowjaw:** an immense eel with an unhinged, glowing-toothed mouth that passes close enough to eclipse scenery
  - **The Bellmother:** a monstrous translucent jellyfish, trailing luminous tendrils and dangling indistinct shapes
  - **The Ribcage Titan:** a skeletal whale/ancient carcass with hollow ribs and strange lights moving inside
  - **The Many-Eyed Manta:** an impossibly wide ray covered in blinking eyes that briefly watches the player
  - **The Lantern Angler:** a distant black shape whose enormous lure appears long before its body
- **Presentation:** Strong silhouettes, different movement signatures, slow far-off crossings and occasional sudden near-background glides. Some emerge only partly from clouds or water so their size remains unknowable. Sparse glowing highlights and muffled ambience distinguish the creatures from the small foreground enemies.
- **Fairness:** These crossings are atmospheric and **non-colliding by default**, like the Toybox ghost train. If a creature ever becomes a hazard, make it a separate, clearly warned scripted encounter with reliable dodge windows rather than surprise random damage.
- **Boss:** The Skywhale must remain visually identifiable and distinct from the ambient monsters. The final ascent culminates in a dramatic boss confrontation at the inverted ocean.

## Scope targets
- Full vision: 12 worlds, approximately 3 distinct morphs per world (36 total), each with one rechargeable super; minimum 12 major bosses.
- v0.1 already playable: four sandbox forms, 7 spirits, simple HUD and side-scrolling controls.
- v0.2 priority: preserve working movement, responsive morph FX, distinct attack/super feedback, first boss prototype, Living World environmental prototype.
- Next vertical slice: one cohesive Living World stage, three earned morphs and a boss, with checkpoint and clear completion path.
- Build shared systems once (morph data, effects, hazards, enemy state, boss phases, save/unlocks) and populate worlds via data rather than copying logic.

## Scope guard
The 12 worlds are a creative commitment, not a claim that all content is implemented. Ship and playtest one small vertical slice before scaling production. Zero paid dependencies.

## Boss entrance presentation pass (future polish)
- Skywhale (World III): first implemented environmental entrance is a colossal breach from the background inverted ocean, with depth-scaling shadow, breaking water and foreground surfacing before battle.
- Heart Regent (World I) and Dollmaker (World II): revisit later. Give each an original entrance that emerges from its level environment, while keeping existing chrome name/title sequences and current boss mechanics. Do not rework these entrances during the World III gameplay build.


## v2.0 — World IV playable prototype: The Spore Empire
- World IV is a horizontal fungal cavern (3400-pixel playable corridor): huge mushroom caps, breathing mycelium, distant canopy, drifting luminescent spores, and glowing shelf platforms.
- Enemies: **Capcrawlers** roam and bite; **Spore Spitters** telegraph ranged spore bursts. Lethal spore cloud zones punctuate traversal, with visible green motes.
- New **Spore Titan** morph is an earned, permanently saved eighth form. It ignores environmental spore clouds and uses **Mycelium Uprising** as its charged super, a broad crushing spore-root shockwave. Other existing morphs still work.
- **Spore Queen** confronts players near the end of the level, with an oversized mushroom cap, visible health meter, cinematic boss title, and two telegraphed attack patterns that accelerate in phase 2.
- A Lime Bomb flyby is included, subject to the same once-per-visit and boss-exclusion rules as other worlds.
- Two intermediate checkpoints persist locally without discarding prior progress. The final exit becomes usable after defeating the Spore Queen; the world-complete overlay previews World V.
- World III's completion overlay now offers ENTER to World IV and ESC to return to Toybox. Revisiting World III still respawns the Skywhale.
- This is a first playable design slice, subject to visual polish, enemy balancing, and user playtesting.

## Approved combat pillar: varied world-specific ranged enemies
The World IV Spore Spitter establishes the desired style: visible telegraphs and moving projectiles that reward jumping, dodging and positioning. Every world should contain a distinct ranged archetype, with different patterns (including three-way spreads, timed volleys, arcing shots, rare tracking attacks or charged beams) and visually clear warnings. Avoid invisible instant hits and repetitive reskins. Detailed implementation ideas and fairness rules are recorded in `LATER_LIST.md`.

## World II ranged enemy — haunted marble launcher (v2.2)
Three jack-in-the-box sentries fire bouncing cursed marbles after a clear pink targeting warning. Unlike the World IV Spore Spitters' fast direct shots, Toybox marbles follow gravity, ricochet off platforms and decay over time. Their aim commits before launch, allowing intentional evasive movement.

## World I ranged enemy — rooted Vein Launcher (v2.3)
Three stationary vascular turrets give a red aiming warning, then pump a three-beat volley of wobbling crimson projectiles. Their attacks are patterned and avoidable, contrasting with Toybox's bouncing marbles and Spore Empire's single aimed shots.

## v2.4 — Human Last Stand prototype
To give Human a meaningful survival identity, lethal combat damage while transformed can trigger one emergency Morph Break per life: Human returns with 35 HP, a temporary 9-second transformation lock and 1.8 seconds of invulnerability. Human gains a short Shift Dodge with a 1.3-second cooldown. If Human then dies, a normal checkpoint respawn resets the rescue. Falls never trigger Morph Break. Playtest balance, player comprehension and boss difficulty before treating these values as final.

## World III ranged enemy — Volt Jelly electric pair (v2.5)
Violet Volt Jellies announce a ranged attack with glowing rings and twin aiming guides. After the charge, two angled, crackling lightning bolts travel along fixed paths through water or air. The player can evade using vertical swimming, lateral movement or timing. This contrasts with Living World's heartbeat volleys, Toybox's ballistic ricochets and the Spore Empire's targeted spore shots.

## v3.0 — World V: The Upside-Down Kingdom
First playable horizontal traversal prototype under an inverted royal city, with upward gravity currents, floating architecture, curving sentry projectiles and the Inverted Monarch's two telegraphed attacks. The Gravity Beast (ninth morph) has a higher jump, low gravity, and the charged Gravity Collapse radial attack. The Monarch is defeatable on each visit; the victory flag, new morph and checkpoints persist. Enter from World IV's completion screen. World VI remains planned, not playable.

## v3.1 — Inverted Monarch entrance
The upside-down throne seems part of the castle ceiling until the player's arrival. The ceiling breaks, crown and armor rotate right-side-up during a long fall, and the giant Monarch slams into the courtyard. Expanding violet gravity rings punctuate the landing, then the chrome boss title flies in and docks. Combat begins after the title—not during the spectacle. This establishes the standard for bespoke World V boss presentation.

## v3.2 — Spore Queen cinematic entrance
The Queen is buried beneath her Empire until the player approaches. Roots erupt across the arena, spores fill the air, and a colossal mushroom crown blossoms from the ground. A luminous shockwave seals her emergence. Her chrome name appears only after she finishes growing; the fight begins once that title docks, not before. World IV now has an environmental boss arrival comparable to World III and World V.

## v3.3 — Classic world boss arrivals
**Heart Regent (World I):** the living ground pulses and bursts into veined tendrils as the Regent grows from the earth, ending with a crimson heartbeat wave. **Dollmaker (World II):** the puppeteer lowers from the nursery's upper darkness on shining strings, sways into the courtyard and sends out a porcelain-pink landing ring. Both environmental entrances happen before the corresponding chrome title sequence and regular boss fight; bosses are invulnerable until combat is active.

## v4.0 — World VI opening: the ink beast disgorges the hero
The player does not simply spawn on screen. A comically gross, fat ink blob waddles out of the left margin and gags, then spits the hero into the library. The hero lands coated in black-violet ink, shakes vigorously like a wet dog and sprays ink droplets in every direction while the embarrassed blob scuttles away. The scene then gives control to the player. The Library's first playable chapter also introduces the Ink Demon, Rewrite Reality, triple-shot Ink Scribes, and the Unwritten Author boss, whose body assembles from floating manuscript pages before its title reveal.

## v4.1 — Ink on the lens: foreshadowing through the opening
When the hero shakes off the ink beast's vomit, several large droplets fly onto the *player's screen* rather than just into the world. These viscous shapes blot out parts of the view for roughly two seconds before dripping down and disappearing. This amusing, harmless introduction teaches the visual language of the Library's recurring **Ink Bomber** enemy. Its rotund body flashes and swells with an unmistakable warning when approached, then explodes in an ink splash that briefly obscures the camera; moving away or defeating it first avoids the blast. Player controls are never disabled by the ink effect.

## v4.3 — Living World breathing-organ ambience
The first world is the interior of an immense living organism. Distant translucent membranes flex at different rates, huge organ shadows slowly drift behind rib arcs, bio-cells pass through the air, and a double-heartbeat lights deep vascular rings. Veins brighten briefly when forms change and beat more intensely near the Heart Regent. This pass is background-only; the combat plane remains visually readable and unchanged.

## v4.4 — The Heart Regent intensifies the Living World
The double heartbeat is an environmental cue, not just scenery. Approaching the boss heightens vascular activity, and the Regent's entrance produces a strong crimson internal glow and a broad, fading shockwave behind the arena. The accelerated pulse settles as the chrome title docks, leaving enemy telegraphs and movement readable.

## v4.5 — Library reality rewriting: books become bridges
Early World VI gameplay now demonstrates its rule mechanically. The player encounters glowing manuscripts labelled **UNWRITTEN PAGE** by floor gaps. Pressing E nearby causes illuminated lines to spread from a book, writing a physical paper-and-ink bridge into previously empty air. The collision exists only after the writing action. The result is optional, avoids softlocks, and teaches the larger promise that a book can rewrite the physical world. Later levels can build on this with more elaborate alternate realities.

## v4.6 — The Falling Page: a temporary law of motion
World VI's second book-rewriting rule is physical, not cosmetic. Activating an engraved manuscript temporarily inverts gravity inside a narrow, visibly glowing region next to a shelf; ink motes drift upward, runes show the affected area and a countdown warns when ordinary gravity will return. Its charge refreshes after a short cooldown. The mechanic demonstrates that the Library can rewrite how the world works, not only where floors exist. Old routes remain open, and it cannot trap the player.

## v4.7 — The Missing Chapter: first clue to Level 13
A bookshelf in the Library of Lost Realities contains a subtly misplaced violet volume. Pressing E rewrites its arrangement, revealing a doorway into a safe elevated side chamber titled **The Missing Chapter**. A glowing Memory Fragment restores health and super energy and records a one-time discovery. Only after it is collected does a previously empty page illuminate with the number **13** and the line **“The floor they erased still remembers you.”** This is an optional fair clue that can pay off at a future mysteriously incomplete elevator; it does not unlock a currently nonexistent Level 13, which remains deliberately absent from the standard world menu. The intended eventual access path is a later secret elevator code / missing-floor revelation, not an immediate portal.

## v4.8 — The Lost Pages journal
A tiny, game-wide journal retains secrets that would otherwise be easy to forget across worlds. **P** opens it, pausing gameplay; P or Escape closes it. Before a discovery, only atmospheric hints appear. Finding the Library's Memory Fragment causes the first page to emerge, bearing the number **13** and the phrase **“The floor they erased still remembers you.”**, with a marginal note about an elevator. This does not unlock an unfinished Level 13; it prepares the player for a future pay-off without making the secret mandatory.

## v4.9 — World V: The Forgotten Lift
The Upside-Down Kingdom contains an old elevator abandoned between the inverted palace's corridors. Its dial conspicuously skips **13**; the corresponding button is a blank, damaged recess. An uninitiated visitor receives only an out-of-service notice. After finding the Memory Fragment in World VI, the protagonist can revisit the lift and press E: a spectral 13 briefly appears and something behind the walls seems to acknowledge the player. No immediate secret-level transition occurs. This is a second environmental clue rewarding attention and memory without turning the planned hidden thirteenth floor into ordinary mainline content.

## v5.0 — World VII: The Clockwork Wasteland
A ruined machine-realm of suspended brass gears and clock towers fractured by time. Ordinary Gear Sentries fire telegraphed clock bolts, while rare sentient numbers (3, 7, 9 and 12) take form as glowing numeral entities. Two time-fracture zones visibly slow hazards and enemies without slowing the player's input. The Chrono Relic yields the amber, dial-faced Chrono Phantom and the super **Time Fracture**. The Last Clockkeeper enters through a cascade of broken rotating gears; after its chrome title it attacks with sweeping arcs, shock rings and **Clock Snare**—a readable expanding golden warning followed by a short, avoidable movement-and-attack slowdown. Phase two increases pressure. It is a mechanic to dodge, not a loss of control. The Thirteenth Floor mystery remains optional and separate from normal level progression.

## v5.1 — Clock Snare visual language
The Last Clockkeeper's temporal curse is a predictable attack rather than a surprise movement debuff. A golden circular warning shows the exact affected radius, and twelve luminous tick marks surround a winding clock hand and numeric countdown. The cast produces a single shock ring; on hit, a small dial and countdown surround the protagonist until the slowdown wears off. A brief green recovery flash signals the restoration of ordinary movement. It never disables inputs.

## v6.0 — World VIII: reflections that move without their owners
The Mirror Dimension is a cold crystalline hall in which huge panes split and drift out of alignment. **Reflection Stalkers** imitate where the hero was standing when their attack began, and in special reflection fields their attacks also appear at a second visibly marked mirrored point. Careful movement beats these deceptive strikes. Collecting the Mirror Heart allows the **Mirror Wraith** form and its radial **Shatterstorm** super. The boss, **The Other Self**, assembles from shards, then attacks with glass sweeps, expanding rings and **Echo Strike**, an area marker fixed to the protagonist's past location. None of these attacks track after their warning begins. World VIII leads toward the planned candy-horror World IX; the secret Thirteenth Floor remains optional and undisclosed in ordinary progression.

## v7.0 — World IX: The Sugar Apocalypse
The candy-colored world presents a deceptive paradise: the hills are frosting, the ground is coated in sugar, and smiling lollipops peer from the scenery. Its common **Smiling Sugar Bombs** swell and burst, while rarer **Cupcake Chompers** feature frilly cake wrappers and cherries. The cupcakes' glossy icing unfolds into a frightening tooth-lined jaw, announces **CHOMP!** with a directional arrow, and lunges, then needs time to recover; it never explodes on contact. The Glutton Crown unlocks the candy-armored **Glutton Beast** and its **Sugar Rush** super. The boss **The Confectioner** has a dramatic entrance, corrupted chef's hat, a marked Sugar Crash and an aggressive second phase. World X, the Walking Graveyard, is teased but remains unbuilt.

## v7.1 — The Cupcake Chomper's uniquely humiliating defeat
A Cupcake Chomper that lands the **finishing bite** swallows the protagonist whole instead of simply causing a generic death. The hero visibly shrinks into the tooth-lined frosting, the creature pauses with smug half-closed eyes to gulp, then dramatically spits out a sparkling **pile of sugar**. The sugar mound lingers while the hero reappears at the most recent checkpoint. Nonlethal attacks remain ordinary bites. This is a playful, readable one-off defeat animation with no permanent penalty beyond the usual respawn.

## v8.0 — World X: The Walking Graveyard
The player crosses a dark graveyard supported by enormous walking skeletons whose ribcages dominate the distant skyline. For now their movement is atmospheric, not moving terrain. **Rattling Skulls** fire clearly telegraphed Bone Rain at a fixed point, making movement the counterplay. The **Bone Colossus** transformation is earned from the Bone Heart and attacks with massive ivory limbs and the area super **Grave Awakening**. Its boss, **The Bone Cathedral**, is an impossible gothic church of bones animated into one monster, with a dramatic descent, delayed chrome title, rib-wave attacks and Bone Spires that target the ground. Phase two produces a luminous green spectral halo. World XI, The Forge of Gods, is teased next, while the Thirteenth Floor secret remains optional.


## v8.1 — Cupcake Chompers must be feared
World IX's rarer Cupcake Chomper is now an **instant-defeat enemy**. Unlike its nearby exploding gumdrop cousins, the cupcake's successful directional lunge swallows a hero at any health level and in any morph, overriding the usual Last Stand rescue. Its readable CHOMP! tell remains nearly one second long; dodge frames and temporary invulnerability protect the player. The full gulp-and-spit sugar-pile defeat gag remains the reward for failing to react. There is no permanent progress loss after the normal checkpoint respawn.

## v9.0 — World XI: The Forge of Gods
World XI's celestial forge glows with furnaces, gigantic chained crucibles and rising embers. Molten Sentries mark where the hero was standing before raining heated metal on that spot. The Molten Core awards the hulking obsidian-and-lava Molten Juggernaut and radial **Starfall** super. Its boss, the **First Smith**, descends from the divine foundry and enters a two-phase fight after the familiar chrome boss reveal; its giant hammer marks its landing for an avoidable Star Hammer smash. World XII, The End of Everything, is teased on completion.

## v9.1 — The First Smith shatters the arena at half health
The Forge of Gods boss fight is now staged across **two rooms**. At fifty percent health, the First Smith's hammer breaks the fighting platform, sending it and the protagonist falling into the **Heart of the Forge**, an underground furnace chamber. The boss is untouchable and attacks are paused during the collapse, so the reveal cannot be skipped by overpowered hits. On landing, phase two begins with a brief opportunity to orient. The lower forge periodically erupts in **randomly selected lanes** of fire; each erupts only after a readable floor warning. The player must divide attention between the Smith's attacks and the fiery floor. The eruptions are entirely dodgeable, are never instant death, and cease after the Smith falls. A lower-room respawn checkpoint avoids repeated cutscene frustration.

## v9.2 — The Smith deliberately breaks the floor
The dramatic second-phase break is now explicitly caused by **The First Smith**. At half health, the god-smith braces, raises its massive forge hammer high and charges the metal with molten energy, holds for a moment, then drives it into the platform. The hammer impact—not merely reaching the HP threshold—triggers a blast of sparks, a glowing pressure wave and branching fissures that travel outward across the floor. After one last rumble the arena shatters and both boss and hero descend together into the Heart of the Forge. The transition can't be interrupted by damage or skipped by overpowered attacks. Fire geysers remain dormant until the lower-room battle actually starts.

## v10.0 — World XII: The End of Everything
The finale takes place where every previous world is falling apart. Suspended fragments of the Living World, Toybox, ocean, spores, time, mirrors and forge drift through a single impossible void. Reality Fragments attack where the hero stood moments earlier, rewarding movement. The final morph is **Chimera Prime**, a synthesis of multiple past bodies; its super **Fleshshiftosis** unleashes an overwhelming, multicolored shockwave. The main-route antagonist **The Unmaking** emerges from the sky and unleashes three large, readable reality-destroying attacks across two phases, with the second phase becoming significantly more aggressive. Defeating it saves the worlds for now. The ending intentionally leaves the erased Thirteenth Floor as an unresolved optional mystery, not a fake continuation link.

## v10.1 — Reality Restoration: The Unmaking refuses to end
At precisely half health, the final antagonist performs its signature healing incantation: **Reality Restoration**. Its attacks cease while emerald sigils coil inward, broken reality stitches itself together, and the health meter visibly rises from half to three-quarters full. After the ritual it moves and attacks in its faster second phase. This dramatic recovery can only happen once; returning below the half-health threshold does not begin an endless regeneration loop. The boss is briefly invulnerable during the ritual so the set-piece cannot be skipped.

## v10.2 — Fair level readability
The ground should never lie. The later worlds now explicitly depict every missing ground collision segment as a dark pit with high-contrast ledges and a little interior depth. The gaps and required jumps are mechanically unchanged; this is a readability improvement intended to make falling feel like an avoidable player decision. The complete twelve-world navigation chain was also audited for broken forward destination links.

## v10.3 — Protecting transformations across the full campaign
Completion of the last world must never erase or misrepresent earlier transformations. World-specific relics now use their own saved unlock flags instead of the status of Chimera Prime. The entire twelve-world progression chain has repeatable tests of end-screen navigation, Escape behavior and checkpoint reloads, with separate regression scenarios for all later morph pickups. Gameplay encounters and the secret 13th Floor are otherwise unchanged.

## v10.4 — Powers need breathing room
The player's morphs continue to have unique special moves and independent rechargeable meters, but a 2.4-second shared super recovery prevents swapping through an inventory of fully charged morphs to trivialize a major encounter. During recovery, normal attacks, movement and morph switching remain active. The recovery is visible in the HUD and clears at a checkpoint respawn. The change emphasizes pacing and positioning rather than restricting transformation creativity.

## v10.5 — Bosses should move like distinct creatures
The world bosses are no longer all static arena fixtures. The Spore Queen becomes an overhead predator that crawls and dive-bombs the marked location, and is vulnerable after landing. The Unwritten Author edits itself out of the page and appears through an ink portal, while The Other Self shatters its position via a cold Mirror Step. The First Smith stalks and retreats in the dangerous lower forge, and The Unmaking uses purple reality portals to reposition faster in phase two. These movement styles emphasize readable telegraphs and distinctive personality rather than unpredictable unavoidable strikes.

## v10.6 — Creatures act alive even when idle
Animation follows anatomy and personality. The innocent-faced Cupcake Chomper waves and chirps **“Hi!”** before it is close enough to bite, deliberately creating a deceptive moment of safety. Its frosting breathes, wrapper feet shuffle, and after a lethal chomp it visibly chews and spits out a pile of sugar. Gumdrop enemies hop and quiver before exploding. Fungal capcrawlers limp; spore-spitters breathe and cough little clouds; the Spore Queen coughs spores, expands her great fungal crown with each breath and kicks multiple roots faster during her ceiling hunt. These are procedural Godot drawing animations intended as a foundation for future, creature-specific idle/move/attack/hurt/death animation passes throughout all twelve worlds.

## v10.7 — Library of Lost Realities: living ink
In the Library of Lost Realities, every ink thing is uncomfortably alive. Ink Scribes breathe and slowly drag their trailing tentacles, gagging before throwing three written shards. Ink Bombers drip and inflate as the ink explosion comes due. The giant entrance blob heaves, retches and skitters away in shame after spitting the player into the library. The Unwritten Author has restless robes, a breathing body, slowly blinking eyes and an animated quill arm raised in warning before its page-erasing spells; circular motes of script gather during its Ink Rewrite portal. All attacks retain their previously readable telegraphs and normal timing.

## v10.8 — Clockwork Wasteland: rhythms of broken machinery
Clockwork foes should never breathe or wobble like flesh. Their feet stomp in alternating piston cycles while arms retract with visible spring tension and spinning teeth speed up during attacks. The malignant living numerals bend and twitch between crooked poses like damaged display digits, with frantic errors when launching clock bolts. The Last Clockkeeper itself pumps huge bellows, moves its pistons and ticks its clock hands forward in little mechanical jumps. Its snare windup collects electrical sparks while preserving its precise countdown and dodgeable radius.

## v10.9 — World VIII's unstable reflections
Everything in the Mirror Realm should look slightly asynchronous. Reflection Stalkers leave weak copies of themselves in prior positions, break rhythm with crooked limbs, and blink at mismatched times before snapping into their striking pose. The Other Self moves like several competing images of the same creature: five clawed glass arms reach independently and its mirror body pulses and twitches. After each Mirror Step, overlapping glass silhouettes persist briefly before fading. All afterimages are visual only; the actual boss and its previously telegraphed attacks retain their established gameplay rules.

## v11.0 — Graveyard: anatomy of the undead
The floating skulls rattle, float with an uneven lurch, click their jaws and drag broken, independently swinging skeletal arms, shivering with bone splinters just after a supernatural attack. The great Bone Cathedral should feel like an impossibly heavy walking monument: enormous ribs inhale apart, bone legs shamble at different times, flying-buttress arms scrape the battlefield and finger claws stretch in anticipation of its attack. The jaw clenches and its highest spire shudders before a bone spell. It becomes faster and more agitated after dropping below half health. Gameplay tells and damage remain unchanged.

## v11.1 — Forge: heavy breathing in molten metal
Forge creatures should move with crushing weight and internal heat. Molten sentries piston on hard feet, their shells strain and swell around a burning core, and embers pour from pressure vents as attacks reach the breaking point. The First Smith's furnace body expands like iron lungs; its heavy boots drag, shoulder pistons pull on its giant hammer, and heat shivers across the bright head while sparks orbit its strike. The existing story event, in which its enormous half-health hammer strike shatters the floor and drops both combatants into the Underforge, must remain synchronized and protected from animation-only changes.

## v11.2 — World XII: reality falling apart
At the End of Everything, a creature's body does not need to obey anatomy. Small void horrors flicker between different unstable shapes, drift through translucent copies of themselves, grow loose twisting limbs, and shed particles of their bodies as they move. The Unmaking is an enormous failed idea of a living thing: eight restless arms unravel at the tips, unstable eyes blink at separate times and its chest deforms with each pulse. Reality Warp leaves fading silhouettes behind. At half health, during the one-time Reality Restoration spell, scattered fragments converge and stitch back onto the monster's core, visibly reconstructing its body as its life rises to 75%. Its second phase remains permanent.

## v11.3 — Living World: a nervous kingdom of flesh
The first enemies should immediately teach the player that the game world is alive. Stalkers breathe heavily and swing limp, clawed arms when dragging their feet toward prey. Leapers inflate before springing and spread their exposed bone-wings as they soar; coughing spore creatures swell and shed pale clouds before their infectious shock. Rooted Vein Launchers twitch their anchoring tendons and pump blood into a swollen chamber as their three shots approach. The Heart Regent breathes through distended ribs, lifts its crooked claws before pounding the ground and beats its naked heart furiously when enraged. No animation may conceal a dangerous attack warning.

## v11.4 — Living toys, restless oceans and inverted gravity
Toybox movement must feel deliberately *made*: mechanical soldiers march in stuttering steps with wound keys; stitched dolls drag rag limbs by loose seams; a jack-in-the-box strains its spring before shooting. The Dollmaker is a porcelain puppet who can barely hide the twitching strings pulling at her joints.
The Ocean is fluid and predatory. Fins propel fish at their own cadence, jellyfish squeeze and release glowing membranes, barracuda wakes emphasize sudden bursts, and the Skywhale's immense fins and gills shift great volumes of water.
Gravity creatures seem to disagree with the location of their own bodies. Sentries pull offset spectral doubles through counter-rotating orbits. The Inverted Monarch's many pieces float against opposing forces, its enormous arms twist upward, and a halo of particles tracks its distortion. All three worlds retain their previously telegraphed gameplay.

## v11.5 — Keep transformation and movement controls dependable
Direct transformation shortcuts must remain unique, even when a player remaps their normal attack and movement keys. The fixed late-game F/G/H/V/N/M and number-form selectors must not silently trigger competing actions. Both default jump keys, Space and W, count as occupied when checking for conflicts. The menu rejects unavailable keys with a clear explanation but allows nonconflicting custom bindings, saves them, and closes with Escape. This usability principle applies across all twelve worlds.

## v11.6 — Honest danger signals
A boss's warning must describe the attack that actually occurs, not only approximate it. When the Dollmaker begins a directional thread lash, its direction is committed and does not flip if the player dodges behind her. The Skywhale's horizontal surge indicator fills the same region its water can damage. The Heart Regent's enraged slam marker grows to the full increased reach. Maintain this contract for future boss designs: visual telegraphs, collision ranges, attack locks and strike timing must agree.

## v11.7 — Every transformation should feel powerful
Changing bodies is the heartbeat of FLESHSHIFT, not merely switching weapon statistics. A brief outward bloom of the chosen form's color marks a transformation, and a restrained orbiting aura tells the player when that form's signature super is available again. The exact moment the meter becomes usable deserves a stronger single pulse. Successful strikes should produce short impact flecks and the existing camera jolt to affirm contact, without masking enemies, hiding warning circles, or altering the underlying attack rules. Effects must be responsive and fade quickly enough to keep movement readable.

## v12.0 — Core transformations become unmistakable at game scale
Human is an armored adventurer with jointed steel, protective visor and blue chest light. Wolf must look like a creature instead of a humanoid costume, with an elongated head, clawed arms, bent animal legs, fangs and a swishing tail. Golem reads as a heavy living stone monument with immense fists, boots and gold cracks in layered armor. Phoenix is a flame-winged bird with active feathers, angular crest, ember trail and taloned feet. These are rendered directly in Godot and preserve all existing physics. The remaining twelve forms should receive the same degree of distinction in later passes.

## v12.1 — Four more radically different forms
The Parasite is not a costume but a three-stage biological takeover: a larval ball with grasping tendrils, a horned predator, then a crowned Ascension that bristles with long living limbs. Wind-Up Warrior should sound and look assembled from toys: bright brass, actual rotating winding key, square piston fists, and concertina coil legs. Leviathan must look truly amphibious rather than a person wearing fish armor — wide manta fins, long eel tail, aquamarine light and cruel teeth. Spore Titan is a wandering mushroom forest, with an enormous spotted cap, exposed gills, root-legs and spore clouds. Existing movement, attacks and defensive abilities remain mechanical truths independently from the silhouette.

## v12.2 — Four supernatural transformations
The Gravity Beast is assembled by a force rather than bones: a floating imperial crest, dislocated joints and luminous central singularity, surrounded by fragments rotating in opposite directions. Ink Demon looks like written nightmares melting into a pool of ink, its ragged outline constantly dripping and its face almost hidden in flowing calligraphy. Chrono Phantom wears time as a face: a ticking clock heart and fragmenting spectral hood, constantly drifting out of sync with its own clockwork tails. Mirror Wraith is a shard of a broken reflection: asymmetric glass facets, floating splinters, multiple offset silhouettes and a luminous mirrored seam. These are distinct silhouettes even when the player has not yet charged the special move.

## v12.3 — The final transformations complete the metamorphosis
Glutton Beast is visually comic until its jaw opens far too wide: glossy candy shell, large innocent eyes, colorful frosting, sharp double teeth and swinging syrup arms. Bone Colossus reads as a towering skeletal beast with independent bones, clawed hands, green-lit skull sockets and spreading ribs. Molten Juggernaut should appear almost immovable, a fused fortress of obsidian stone and furnace-hot lava, with visible leaking cracks and constantly drifting soot. Chimera Prime, the ultimate form, is not simply large: it is the previous journey stitched into one supernatural body. Its tail remembers Leviathan, its wings echo Phoenix, its fists and horns carry Golem and Bone, and the living light at its center belongs to Parasite and the final Void. All sixteen now have their own dedicated visual silhouette; continue playtesting at 1x camera scale before final art acceptance.

## v12.4 — A new form must announce itself every time
The experience of becoming a new creature matters just as much when a player earns a form through a pickup as it does when they use the cycle button or direct form shortcut. Transformations should have a consistent, brief form-colored burst and immediately expose the selected form's own super-energy state. Old readiness effects must not linger across different bodies. The Abyssal Leviathan retains its slightly longer initial morph because its aquatic anatomy should feel like a complete bodily restructuring. These effects must stay compact enough to preserve view of danger markers and nearby enemies.

## v12.5 — A proper threshold into the campaign
The FLESHSHIFT title screen is the player's first glimpse of the final metamorphosis: a restrained Chimera-derived silhouette surrounded by slowly orbiting fragments and a soft luminous heart. Its four deliberate options are Continue, Play World I, How to Play and Quit. Continue respects the world's checkpoint and victory history, while World I replay never overwrites that history. This is an entryway, not an invitation to reset the progress the player has earned.

## v12.6 — Initial title art language
The first cohesive title illustration features a multi-formed Chimera emerging from an industrial-organic darkness: armored chitin, skeletal horns, hooked talons, teal bioluminescence and crimson membrane wings. Keep controls and saved progress readable against a left-hand shadow field, and let floating motes subtly animate the image. This is an in-engine art-direction replacement, not yet release-ready character and world artwork.

## v12.7 — Living World environment painting
The first world now has its own original illustrated landscape beneath the animated scene. It should feel like crossing a ruined organism under blood eclipses: skeletal towers, stretched membrane silhouettes, receding fungal ridges and thin layers of magenta mist. Maintain strict distinction between richly painted non-colliding background and the brighter edges of dangerous solid platforms; avoid hiding checkpoint activations, telegraphs or the player. Subsequent background art can follow this model while respecting each world's unique palette and traversal.

## v12.8 — Toybox and Ocean painted backgrounds
Toybox's abandoned playroom is now a grand ruined nursery of crooked shelving, giant eyes, doll strings and dusty theatrical drapery. The foreground remains deceptively playful while background scale implies a child's world built for enormous, sinister caretakers. Ocean takes the opposite spatial approach: a tall inverted sea with dim ancient towers, deep teal light shafts, receding ruins and distant, near-silent leviathan silhouettes. Painted backgrounds stay below the moving train, sea creatures, platforms, attacks and UI; no decorative feature can interrupt navigation or collision readability.

## v12.9 — Fungal Empire and inverted royal skies
World IV now contains an original layered illustrated forest of mushroom cathedrals, lit spores and towering fungal pillars. The atmosphere may feel overgrown but must never obscure the visually open lethal ground gaps. World V is instead a broken palace hung from the ceiling of its own world: inverted towers, fractured gravity rings, floating crystalline debris and endless violet space. The painted backdrops remain behind stage architecture, enemies, boss attacks, and player UI, preserving the procedural systems until later full-art replacements.

## v13.0 — Impossible libraries and broken-time cities
World VI is the Unwritten Library, an archive too large for sensible architecture. Receding ogival arches, repeating deep shelves, orbiting manuscript fragments and muted violet light imply that entire realities may be catalogued here. Its collidable platforms and warnings remain distinct from background volumes. World VII is a wrecked city whose machinery still runs without obeying a common clock: suspended gear skeletons, tall clock houses, iron cables, brass windows and clouds of clockwork soot. Painted assets support, rather than obscure, moving gear attacks, time zones, pits and traversal.

## v13.1 — Mirrors that lie and sweets that bite
Mirror Realm now extends into a frozen palace made from asymmetrical reflections, crystalline ribs and great diamond-shaped mirrors that appear to disagree with the architecture behind them. Sugar Nightmare presents a reassuring confectionery city of cake formations, candy canes and pink pastry towers, with unsettling faces and dark windows to foreshadow the lethal treats. Both paintings stay behind combat geometry and do not conceal pits or attack telegraphs.

## v13.2 — All twelve worlds have illustrated backgrounds
The Graveyard stretches beyond the horizon into a forest of gothic mausoleums threaded through giant fossilized ribs, with a cold atmosphere of bone ash and unquiet green light. Forge is a cosmic factory: towering black furnaces, burning crucible windows, enormous rusted gears and molten iron grit. Void collapses memories from all previous worlds into a single unstable dark gulf, surrounded by broken dimensional rings and shards of foreign environments. Each uses a separate original painted texture behind existing interactive platforms, enemies and attack telegraphs. All twelve worlds now have individualized illustrated atmosphere. This is the first art-direction milestone, not the final acceptance pass.

## v13.3 — Living World bestiary silhouette language
The Stalker should feel like a hungry and exhausted scavenger: it hunches, drags claws, rattles an exposed ribcage and opens a crooked jaw. The Leaper is a fast airborne ambush predator with a radically different broad-winged silhouette, spring-loaded legs and pale hungry eyes. The Spore creature is small but visually unstable, overgrown by multiple fungal caps and glowing pustules that swell before the poison cough. For player fairness, its circular poison warning remains visible and exactly timed as before. The three species now look distinct even without reading any UI labels.

## v13.4 — Toybox and Ocean bestiary art clarity
Toybox's Wind-up Soldier should have crisp straight metal edges, a winding mechanism, rigid marching legs and a face that barely moves; the Stitched Doll is its opposite, with limp thread-tugged limbs, patchwork skin and mismatched eyes. Ocean's four threats must read from shape: plated sharklike Razorfin, pulsing bell-shaped electrical jelly, hollow segmented Bonefish and needle-long saw-backed Barracuda. Retain every existing attack telegraph clearly visible over the anatomical detail, so increased beauty never makes fighting unfair.

## v13.5 — Kingdom, fungal forest and book-wraith bestiary
Spore Crawler is a nimble, crab-legged walking fungus with an overlapping mushroom shell. The Spitter is its more rooted, infection-bloated cousin; a visibly dilating throat and parasitic fungal chimneys signal a dangerous ranged discharge. Gravity's Royal Sentry should resemble a fallen monarch whose limbs and crystal regalia float at incompatible orbital rates. Library's Ink Wraith should look like a possessed volume erupting into a face, mouths, sharp quills and flapping pages. Preserve each enemy's existing bright, specific combat telegraph and original hitbox.

## v13.6 — Enemy design language across all worlds
Clockwork enemies now read as brass mechanisms animated by stubborn, broken time, with separate Numeral and Gear silhouettes. Mirror's fractured enemies embody distorted doubles that are never aligned with their own faces. Sugar's deceptive candies present an inviting frosted shell that splits to reveal jagged teeth. Graveyard's bone-raiders remain decayed and articulated; Forge's enemies are oppressive furnace-driven machines; Void's entities have anatomies stitched from incompatible dimensions. Each keeps readable existing attack warnings. This completes the first pass on the individual enemies of all twelve stages, not the final painted-sprite or boss-art polish.

## v13.7 — First three boss design upgrades
Heart Beast is a walking anatomical catastrophe, with bone arches suspended over a living vascular heart and a crown of predatory tusks; the torso grows barbs when enraged but slam and pulse danger ranges must always remain readable. Dollmaker combines music-box innocence with a looming broken porcelain face, strings, giant button-jointed fingers and a shredded ceremonial skirt; her second phase sheds literal ceramic fragments. Skywhale is a colossal cold-biological leviathan emerging from the reversed sea, showing huge jointed fins, layered ocean plating, breathing gills, ribbed luminous belly sacs and multiple rows of teeth. All changes serve the existing playable encounter logic.

## v13.8 — Spore, Gravity and Library boss anatomy
The Spore Queen is a fungal cathedral that hunts along ceilings with insectile limbs under a luminous forest of mushroom ribs and caps. The Inverted Monarch is an immense inverted, broken king: splintered floating crown, engraved royal plate armor, spectral ribbon mantle and a mask whose bite suggests the laws of space are failing. The Unwritten Author is an impossible ink deity, with orbiting manuscript pages, a hall of quills on its head and an extra eye among its text-born features. Their attack geometries, telegraphs and phase thresholds remain the current mechanical source of truth.

## v13.9 — Clockkeeper, Other Self, Confectioner
The Last Clockkeeper is a living cathedral clock made from violent engine pistons, bell armor, miniature gears and luminous eyes. The Other Self should remain a nightmare imitation of the player's body: asymmetrical reflective plates, faces that fracture at different times, and a sharp toothed maw among orbiting shards. The Confectioner starts with confectionery charm, then reveals sugary claws, flowing frosting, a horrendous jaw and phase-II candle flames. Preserve every original telegraph and movement rule.

## v14.0 — Graveyard, Forge and Void boss anatomy complete
Bone Cathedral is not a skull floating over a rib cage but a colossal walking ossuary with spires and Gothic flying buttresses made from living bones. First Smith must read as a furnace-powered industrial god, its metal body and mask directing all attention toward the hammer that physically destroys the first arena floor. The Unmaking is a wrong assemblage of the entire journey: crown-antlers, too many reaching arms, clustered eyes, a jagged reality-biting jaw and an unnatural energy organ. Its signature resurrection remains green and impossible to mistake, while the final world deforms around it. All twelve bosses now have distinct first-pass procedural art; the final illustrated animation pipeline is still ahead.

## v14.1 — Kinetic language of metamorphosis
Transformation should feel like a new body violently breaking out of an old shell. A rapid rotating chrysalis of light breaks away in a new form's color, then fades without halting the player's movement. Bodies moving quickly should communicate speed with small trailing wisps, a ripping-claw streak for Wolf and Chimera, and vertical wind or luminous plumes during a jump or fall. The effects are physically noninteractive and should never obscure telegraphs. This is the first universal motion-presentation pass; higher-detail frame animation will follow.

## v14.2 — Universal combat contact language, starting in Worlds I–III
Attacks that genuinely connect now produce a localized radial shock with sharp, quickly fading visual shards. Never substitute these sparks for damage confirmation or fabricate a hit when the enemy's existing damage method did not accept it. The impact is small for ordinary enemies, large and elemental for bosses, and lasts only an instant. Defeated enemies should leave the impact behind in the world briefly, even as their corpse disappears. This first implementation covers the Heart Beast, Dollmaker, Skywhale and their early-world minions; other worlds can adopt the effect after verification.

## v14.3 — Hit effects across every campaign world
The contact language begun in Worlds I–III now reaches the entire campaign. Fungal green, shattered violet, spectral book ink, mechanical amber, reflective cyan, deceptively sweet pink, ghostly bone-white, magma-orange and dimensional purple sparks differentiate the worlds without affecting damage math. A successful hit produces a fleeting radial fracture. An invulnerable phase produces no impact. The same standard applies to regular foes and all twelve bosses.

## Art direction reference — Blasphemous 2 + Afterimage (2026-11-21)
The player specifically likes the visual approach of Blasphemous 2 and Afterimage. The intended FLESHSHIFT identity combines the strengths of those references while remaining original:
- Blasphemous 2 reference traits: deliberate, readable dark fantasy pixel-art silhouettes; detailed grotesque anatomy; dramatic high-contrast weapon contact; tactile frame-driven character animation; mysterious gothic architecture and foreground framing.
- Afterimage reference traits: painterly multi-plane environments with richly varied color; airy long-distance depth; organic plant/fantasy texture; expressive flowing traversal; colorful particles and atmospheric light.
- Distinct FLESHSHIFT identity: striking new biological metamorphoses as the emotional center, 16 forms with different silhouettes and moves, a range from hauntingly beautiful to grotesquely playful, and world-specific art palettes. No copied assets, characters, layouts, unique designs, text or animations.
- Production priority: replace procedural placeholder body geometry with authored sprite sheets and matching animation frames, maintain readable telegraphs, add foreground/midground/background parallax, and preserve 1152x648 gameplay while choosing an intentional sprite pixel density. Human gameplay review is needed before calling any visual pass final.
- Use the player-provided reference preferences to guide subsequent art approval; preserve a more colorful, lush tone in select realms to offset the oppressive horror.

## v14.5 — Reliquary Wanderer sprite pilot
The first true authored playable sprite is the Human's hooded reliquary wanderer. Rather than the simple procedural humanoid, it uses distinct sprite frames with aged navy armor, narrow cyan illuminated eye bar, a pale worn jaw, swaying crimson scarf, steel joint plates, and an angular devotional weapon. We want the material weight and hand-composed pixel silhouette associated with gothic action games, while keeping original design details and readable action frames. Benchmark: idle x2, walking x4, airborne x1, sword strike x2, hurt x1. Character sprite and physical hitbox remain independent. Rollout to the sixteen forms requires visual acceptance and a consistent pixel density.

## v14.6 — Wolf Revenant authored animation
Wolf must look unmistakably transformed: quadrupedal, jagged fur, loping limbs, pallid armored muzzle, two threatening ears, enormous feathered tail, and a snarling bite pose. The palette connects to the reliquary wanderer via cool steel-blue and a faint blood-red neck ruff, but the anatomy is entirely different. The first atlas supports idle, sprint, jump, bite and pain states at the same authored-pixel treatment as Human. Further interpolation, real playtest timing, and artist refinements remain.

## v14.7 — Authored Golem form
Golem looks like an ancient stone guardian brought back as a living relic. It must have enormous segmented fists, heavy hooved boots, dark inlaid joints, fissures of warm light and a clear active rune at the heart. Its 10-frame pixel art preserves bodily weight through slow walking cycles and strong extending punches. Wolf, Human and Golem are now the first three hand-authored-frame metamorph prototypes.
