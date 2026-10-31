# Tempo de Pesca — Maré Mansa Cutscene Visual Package v2

Status: **awaiting Cristian's final visual approval before Godot reintegration**.

This package corrects the rejected v1 staging. It replaces independently positioned character and rod sprites with one precomposed transparent actor plate per shot.

## Dramatic contract

- Arthur remains on the right and faces left toward Fábio in every shot.
- Fábio and Arthur maintain direct emotional eye contact.
- The Maré Mansa is always physically supported by hands; it is never a separately floating runtime prop.
- Shot scale progresses from a wide presentation, to an intimate shared handoff, to a warm reward reaction.
- The reward UI must use negative space and must not separate or cover the characters.

## Runtime actor plates

1. `actor_plates/shot_01_fabio_presents_to_arthur_v2.png`
   - Wide presentation.
   - Fábio securely holds the complete rod.
   - Arthur reaches toward it while facing Fábio.
2. `actor_plates/shot_02_shared_handoff_v2.png`
   - Closer handoff.
   - Both characters simultaneously touch and hold the same cork grip.
3. `actor_plates/shot_03_emotional_reward_v2.png`
   - Arthur holds the rod with both hands.
   - Fábio rests a hand on Arthur's shoulder.

Each plate is a single RGBA texture. Do not separate, mirror, redraw, puppet, or reconstruct the characters or rod in Godot.

## Cloud correction

`background_layers/layer_04_clouds_overscan_v2.png` is a 2400×1350 RGBA overscan version of the approved cloud layer.

Runtime rules:

- center it on the 1920×1080 reference canvas;
- use only restrained horizontal drift within `±100 px` from its centered position;
- do not duplicate, tile, wrap, or jump its position;
- do not expose the texture's external borders inside the reference canvas.

This leaves at least 140 px of horizontal safety beyond the visible canvas during the permitted motion.

## Previews

The three files in `previews/` are flattened visual references only. They must not be imported as runtime textures.

## Frozen v1 content

All other approved v1 background, ocean, mountain, village, beach, glow, particle, dialogue, narrative, save, and progression content remains unchanged unless a later approved integration prompt explicitly says otherwise.
