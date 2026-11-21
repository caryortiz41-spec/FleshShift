# Metamorph v0.2 development build

The original v0.1 baseline is preserved in Git branch `v0.1-baseline`. Current work is on `develop/v0.2`. The test arena has the first Living World visual pass: breathing hills, ribs, flesh platforms, spores and pulsating landmarks. The original morphs now have distinct combat and transformation visual effects. The prototype arena includes the Heart Regent boss at the far right. Watch for its red radius telegraph and dodge before the slam. These are placeholder procedural visuals, not finished sprite art. All twelve planned worlds are documented in `WORLD_BIBLE.md`.

## Original v0.1 controls and gameplay

First playable mechanics prototype. Run with Godot 4 or the Metamorph Prototype desktop launcher on Genesis.

Controls: A/D or arrows to move; Space/W/Up to jump; J to attack; K to cycle forms; L for super; R to restart. Controller: left stick/D-pad, A jump, X attack, Y morph, B super, Start restart.

- Human: baseline melee.
- Wolf: faster movement, double jump, forward Primal Fury.
- Golem: high damage, reduced incoming damage, Earthshatter.
- Phoenix: hold jump while descending to glide; broad Inferno burst.

Each creature's meter independently starts full and recharges only while active. Art is procedural placeholder artwork. The first sandbox is complete when all seven hostile spirits are defeated. This is a mechanics test, not the finished game.

## v0.2 Parasite mutation
Reach the glowing green Parasite Mutation above the platform around x=1170 to unlock the fifth form. It auto-equips on collection. Parasite double-jumps, attacks using tendrils, and performs a 245-unit radial Heartquake with L when its super meter is full. Press K to cycle back to Parasite after collecting it. Unlock currently resets when the scene restarts; persistent progression is planned for a later milestone.
