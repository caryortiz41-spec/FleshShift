# FLESHSHIFT — December 17, 2026 player feedback priorities

## P0 — Progression blocker (fixed in stable release)
World II Dollmaker could chase left into the pit outside its final platform and become unreachable. Keep the boss fully over the existing 3875–4200px arena floor and cover left/right pursuit and defeat in `tests/dollmaker_arena_containment.gd`. Never change attack damage, timing, or arena traversal geometry.

## P1 — First-impression overhaul
Replace the cheap-feeling opening menu with a cohesive premium illustrated main-menu layout: professional hierarchy, highly legible accessible focus/selection states, consistent background and motion, restrained typography, and responsive sizing. Screenshot before/after at game resolution. Preserve Continue, Chapter Select, How to Play, Practice and keyboard/controller navigation and saves.

## P1 — Boss art quality
Audit all twelve bosses at native scale, using Wolf as the visual quality benchmark. Prioritize silhouettes, authored poses, layered anatomical/mechanical materials, expressive attack anticipation, signature entrances and defeats. Avoid solving poor underlying art with particles alone; keep telegraphs, arena progression and collision intact.

## P1 — Special attacks
Each morph's signature special should be unmistakably different and dramatic. Evaluate windup, cast, contact, aftermath, audiovisual sync and clean end-of-effect. Preserve damage, cooldown and gameplay contracts unless separately approved. Include performance/contrast and spell-readability tests.

## P1 — Enemy art
Across all worlds, replace cheap/repetitive procedural silhouettes with coherent authored enemy art, silhouette variation, real attack and hit poses and better animation. Maintain original combat, collisions and readability.

## P1 — Original soundtrack and SFX
Inventory every current music loop and sound event, identify repetitions and weak samples, compose or license usable original assets with verified rights, and implement coherent world-specific ambient music, combat transitions, boss themes, transformation, impact, checkpoint and UI cues. Normalize loudness, avoid clipping, make volume configurable, and check event overlap, mixing and loop seams. Do not copy unlicensed commercial music.

## Production acceptance gate
Review actual gameplay on Genesis (not concept art), at gameplay zoom and across 16:9/windowed modes; gather hands-on listening feedback in addition to automated tests. Ship builds only after no progression regressions, preserved save data, readable warnings and verified music rights.
