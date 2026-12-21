# Tempo de Pesca — Maré Mansa Cutscene Visual Package v1

Status: **visual package approved by Cristian on 2026-08-06**. Integration into Godot is authorized, provided the approved assets and motion contract below are preserved exactly.

## Purpose

Production assets for the ATO II cutscene in which Fábio gives Arthur the **Maré Mansa** rod at night in Itacimirim.

## Canvas and style

- Background and all parallax/effect layers: `1920x1080`.
- Characters and prop: high-resolution RGBA PNGs with transparent backgrounds.
- Painterly 2.5D side-view style matching the approved Tempo de Pesca character and cutscene references.

## Back-to-front layer order

1. `background_layers/layer_05_sky_stars_moon.png`
2. `background_layers/layer_04_clouds.png`
3. `background_layers/layer_03_mountains_islands.png`
4. `background_layers/layer_02_ocean_reflections.png`
5. `background_layers/layer_01_village_palms_lights.png`
6. `background_layers/layer_00_beach_foreground.png`
7. Characters and rod, according to the cutscene shot
8. `background_layers/layer_07_village_light_glow_overlay.png`
9. `background_layers/layer_06_particles_overlay.png`

## Intended motion contract

- Sky, moon and stars: static.
- Clouds: slow horizontal drift; seamless duplication/wrapping may be handled in Godot.
- Mountains/islands: nearly static; only minimal camera-relative parallax.
- Ocean/reflection: continuous subtle wave movement; gentle moon-reflection oscillation.
- Village/palms: static.
- Village light overlay: restrained alpha pulse or additive shimmer; the village base must not pulse.
- Particles: slow, sparse drift with small opacity variation.
- Foreground beach: static.

The background animation must remain subtle and must not compete with Fábio and Arthur during the rod handoff.

## Validation previews

- `background_master_1920x1080.png`: clean art-direction master.
- `background_layers_preview.png`: composite rebuilt only from the separated layers, including the light and particle overlays.
- `characters_props_preview.png`: visual sheet of the isolated character and rod assets.
- `reference/cutscene_approved_board.png`: approved narrative and visual reference board.

## Character/prop usage

- `characters/fabio_presenting_mare_mansa_v1.png`: Fábio presenting the complete rod.
- `characters/fabio_observing_v1.png`: neutral observing pose.
- `characters/fabio_celebration_v1.png`: Bagre/catch celebration pose.
- `characters/arthur_receive_mare_mansa_v1.png`: attentive receiving pose.
- `characters/arthur_reward_reaction_v1.png`: happy reward reaction pose.
- `res://assets/acts/act_2/equipment/mare_mansa/rod_fabio_mare_mansa_v1.png`: isolated rod and reel for reward UI or independent animation.

## Scope boundary

This package contains final visual sources and previews only. It intentionally contains no Godot scenes, scripts, shaders, UI code or integration instructions.
