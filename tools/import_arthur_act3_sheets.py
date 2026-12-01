"""Import supplied ACT III sheets and their measured hand/ground anchors."""
import argparse
import hashlib
import json
from pathlib import Path
import shutil

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
DEST = ROOT / "assets/acts/act_3/characters/arthur"
REVIEW = ROOT / "art_review/arthur/act3-source-update"
CELL = 512
SCALE = 0.7875
GROUND_WORLD = 122.4
FPS = {"idle": 12.5, "walk": 16.0, "aim": 12.5, "casting": 12.5,
       "wait": 12.5, "hook": 50.0, "fishing": 12.5, "catch": 25.0, "victory": 12.5}
GROUNDS = {"idle": 436, "walk": 430, "aim": 436, "casting": 437,
           "wait": 434, "hook": 433, "fishing": 434, "catch": 436, "victory": 436}
GRIPS = {
    "aim": [(304,194)] * 8 + [(303,193)] * 6 + [(302,194)] * 6 + [(303,194)] * 5,
    "wait": [
        (306, 235), (306, 235), (306, 237), (305, 241), (305, 243), (304, 247), (304, 249),
        (304, 250), (304, 251), (304, 250), (305, 249), (305, 247), (306, 244), (306, 241),
        (307, 238), (307, 236), (307, 233), (307, 233), (307, 233), (307, 233), (306, 235),
        (306, 237), (305, 241), (305, 244), (304, 248),
    ],
    "casting": [
        (354, 185), (354, 185), (354, 185), (354, 185), (351, 186), (347, 191), (330, 204),
        (310, 215), (290, 220), (170, 217), (156, 207), (156, 187), (172, 156), (204, 124),
        (339, 152), (344, 104), (391, 158), (388, 188), (380, 207), (375, 214), (375, 214),
        (374, 214), (374, 213), (374, 212), (374, 212),
    ],
    "hook": [
        (318, 266), (319, 263), (318, 253), (315, 245), (311, 239), (308, 233), (306, 224),
        (306, 217), (307, 211), (308, 199), (309, 186), (310, 174), (308, 156), (308, 149),
        (307, 145), (306, 145), (305, 144), (305, 144), (305, 144), (304, 145), (304, 145),
        (304, 145), (304, 146), (304, 146), (304, 146),
    ],
    "fishing": [
        (326, 210), (326, 210), (327, 210), (327, 210), (327, 210), (326, 211), (321, 212),
        (317, 214), (315, 216), (311, 218), (309, 220), (308, 221), (308, 221), (309, 221),
        (311, 221), (315, 219), (320, 216), (324, 214), (327, 212), (327, 211), (327, 210),
        (327, 210), (327, 210), (327, 210), (327, 210),
    ],
}
CAST_ANGLES = [0,0,0,0,-0.05,-0.1,-0.2,-0.35,-0.5,-1.0,-1.25,-1.5,-1.8,-2.0,-1.1,-0.5,0,0.1,0.15,0.2,0.2,0.2,0.2,0.2,0.2]


def offset(name):
    return GROUND_WORLD / SCALE - (GROUNDS[name] - CELL / 2)


def install_scene_properties(path, node_marker, properties):
    scene = path.read_text(encoding="utf-8")
    start = scene.index(node_marker)
    end = scene.find("\n[node ", start + len(node_marker))
    if end < 0:
        end = len(scene)
    block = [line for line in scene[start:end].splitlines()
             if not any(line.startswith(prop + " =") for prop in properties)]
    block.extend(f"{prop} = {value}" for prop, value in properties.items())
    path.write_text(scene[:start] + "\n".join(block) + "\n" + scene[end:], encoding="utf-8")


def install_anchors():
    properties = {"use_custom_grip_positions": "true"}
    for state, source in [("aim", "aim"), ("cast", "casting"), ("wait", "wait"),
                          ("hook", "hook"), ("fight", "fishing")]:
        points = [((x - 256) * SCALE, (y - 256 + offset(source)) * SCALE)
                  for x, y in GRIPS[source]]
        properties[f"custom_{state}_grip_right"] = "Vector2(%.6f, %.6f)" % points[0]
        properties[f"{state}_grips_by_frame"] = "PackedVector2Array(" + ", ".join("%.6f, %.6f" % p for p in points) + ")"
    properties["cast_angle_offsets_by_frame"] = "PackedFloat32Array(" + ", ".join(map(str, CAST_ANGLES)) + ")"
    install_scene_properties(ROOT / "scenes/Pituacu.tscn",
        '[node name="EquipmentRig" type="Node2D" parent="Arthur/FishingAdapter"]', properties)
    install_scene_properties(ROOT / "scenes/Pituacu.tscn",
        '[node name="FishingAdapter" type="Node" parent="Arthur"]', {"animate_hook_on_success": "true"})
    states = ["idle", "walk", "aim", "casting", "wait", "hook", "fishing", "catch"]
    install_scene_properties(ROOT / "scenes/ArthurAct3Visual.tscn",
        '[node name="ArthurAct3Visual" type="Node2D"]', {
            "walk_fps": "16.0", "state_texture_scale_factors": "PackedFloat32Array(" + ", ".join(["3.9375"] * 8) + ")",
            "state_ground_offsets_source_px": "PackedFloat32Array(" + ", ".join(f"{offset(n):.6f}" for n in states) + ")",
            "catch_hides_rod": "true", "cast_release_frame": "16"})
    install_scene_properties(ROOT / "scenes/ArthurAct3Visual.tscn",
        '[node name="Sprite" type="AnimatedSprite2D" parent="VisualRig"]', {
            "scale": "Vector2(0.7875, 0.7875)", "offset": f"Vector2(0, {offset('idle'):.6f})"})


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    args = parser.parse_args()
    REVIEW.mkdir(parents=True, exist_ok=True)
    externals, sections, animations = [], [], []
    records = {}
    for name, fps in FPS.items():
        source = args.source / f"Arthur - ATO III-{name}.png"
        image = Image.open(source).convert("RGBA")
        assert image.size == (2560, 2560) and image.getpixel((0, 0))[3] == 0
        dest = DEST / f"frames/arthur_ato3_{name}_sheet.png"
        shutil.copyfile(source, dest)
        texture_path = "res://" + dest.relative_to(ROOT).as_posix()
        externals.append(f'[ext_resource type="Texture2D" path="{texture_path}" id="sheet_{name}"]')
        # Wait holds a neutral pose, avoiding the wrist rotation of generated loops.
        # Victory frame 7 is visibly clipped at the top of its source cell.
        indices = [i for i in range(25) if not (name == "victory" and i == 6)]
        frames, previews, regions = [], [], []
        contact = Image.new("RGB", (1280, 1400), (42, 47, 52))
        draw = ImageDraw.Draw(contact)
        for i in indices:
            x, y = i % 5 * CELL, i // 5 * CELL
            frame = image.crop((x, y, x + CELL, y + CELL))
            bounds = frame.getchannel("A").getbbox()
            assert bounds and 0 < bounds[0] < bounds[2] < CELL and 0 < bounds[1] < bounds[3] < CELL, (name, i, bounds)
            frame_id = f"Atlas_{name}_{i:02d}"
            sections.append(f'[sub_resource type="AtlasTexture" id="{frame_id}"]\natlas = ExtResource("sheet_{name}")\nregion = Rect2({x}, {y}, {CELL}, {CELL})\nfilter_clip = true\n')
            frames.append('{"duration": 1.0, "texture": SubResource("' + frame_id + '")}')
            regions.append([x, y, CELL, CELL])
            small = frame.resize((256, 256), Image.Resampling.LANCZOS)
            contact.paste(small, (i % 5 * 256, i // 5 * 280), small)
            draw.text((i % 5 * 256 + 8, i // 5 * 280 + 260), f"{name} source {i + 1:02d}", fill="white")
            background = Image.new("RGBA", (256, 256), (42, 47, 52, 255))
            background.alpha_composite(small)
            previews.append(background.convert("RGB"))
        contact.save(REVIEW / f"{name}-contact.png")
        previews[0].save(REVIEW / f"{name}.gif", save_all=True, append_images=previews[1:], duration=round(1000 / fps), loop=0, disposal=2)
        loop = name not in ["casting", "hook", "catch", "victory"]
        aliases = {"casting": ["cast", "casting"], "fishing": ["fight", "fishing"]}.get(name, [name])
        for animation in aliases:
            animations.append('{\n"frames": [' + ', '.join(frames) + '],\n"loop": ' + str(loop).lower() + f',\n"name": &"{animation}",\n"speed": {fps}\n' + '}')
        records[name] = {"source": str(source), "texture": texture_path,
            "sha256": hashlib.sha256(source.read_bytes()).hexdigest(), "playback_source_indices": indices,
            "regions": regions, "fps": fps, "loop": loop, "ground_y": GROUNDS[name], "offset_y": offset(name)}
    (DEST / "resources/arthur_ato3_sprite_frames.tres").write_text(
        f'[gd_resource type="SpriteFrames" load_steps={1 + len(externals) + len(sections)} format=3]\n\n' +
        '\n'.join(externals) + '\n\n' + '\n'.join(sections) + '\n[resource]\nanimations = [' + ', '.join(animations) + ']\n', encoding="utf-8")
    manifest = {"sheet_size": [2560, 2560], "cell_size": [CELL, CELL], "world_scale": SCALE,
                "ground_world": GROUND_WORLD, "hand_grips_native_px": GRIPS,
                "cast_release_frame_zero_based": 16, "animations": records}
    (DEST / "resources/arthur_ato3_sheet_manifest.json").write_text(json.dumps(manifest, indent=2), encoding="utf-8")
    install_anchors()
    print("ACT III imported: full wait loop; clipped victory frame 7 excluded.")


if __name__ == "__main__":
    main()
