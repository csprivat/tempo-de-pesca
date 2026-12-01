"""Import Arthur's supplied 5x5 sheets without altering their pixels or alpha."""
from pathlib import Path
import argparse
import hashlib
import json
import shutil
import re

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
DEST = ROOT / "assets/acts/act_2/characters/arthur"
RESOURCE = DEST / "resources/arthur_ato2_sprite_frames.tres"
CELL = 256
FPS = {"idle": 12.0, "walk": 16.0, "victory": 25.0, "fishing": 12.5, "casting": 12.5, "aim": 12.5, "wait": 12.5, "hook": 50.0}
# Hand grip points measured in the supplied 256px cells (no pixel edits).
FISH_GRIPS = [(157,115),(157,115),(155,115),(153,116),(151,117),(149,118),(148,120),(148,121),(149,122),(151,123),(153,122),(155,120),(156,117),(156,115),(155,115),(153,116),(150,117),(149,119),(148,121),(149,122),(149,123),(152,123),(154,121),(156,119),(156,116)]
AIM_GRIPS = [(158,96)] * 9 + [(158,97)] * 8 + [(157,96)] * 8
WAIT_GRIPS = [(151,123),(151,123),(151,123),(151,123),(151,123),(152,124),(154,124),(155,125),(155,125),(155,125),(152,126),(151,126),(151,126),(151,126),(152,126),(155,126),(156,125),(156,125),(155,125),(151,124),(150,124),(150,124),(151,124),(153,124),(154,123)]
HOOK_GRIPS = [(146,144)] * 5 + [(150,141),(150,137),(168,112),(157,74),(153,58),(140,60),(140,67),(149,83),(152,89),(152,91),(152,91),(152,91),(151,90),(151,90),(151,90),(151,90),(151,90),(151,90),(151,90),(151,90)]
GROUND_Y = {"casting": 207, "hook": 207, "wait": 206}


# Cast uses unarmed drawings so the equipped rod supplies the entire model.
# Each entry identifies the character drawing, palm in 256px units, and rod angle offset.
CAST_POSES = [
    ("aim", 0, 158, 96, 0.0), ("aim", 0, 158, 96, -0.03),
    ("hook", 7, 168, 111, -0.10), ("hook", 7, 168, 111, -0.22),
    ("hook", 8, 160, 72, -0.44), ("hook", 9, 153, 56, -0.68),
    ("hook", 10, 141, 57, -0.95), ("hook", 11, 140, 64, -1.22),
    ("hook", 11, 140, 64, -1.48), ("hook", 10, 141, 57, -1.65),
    ("hook", 9, 153, 56, -1.52), ("hook", 8, 160, 72, -0.82),
    ("aim", 0, 158, 96, 0.0), ("hook", 7, 168, 111, 0.18),
    ("hook", 7, 168, 111, 0.28), ("fishing", 0, 157, 115, 0.32),
    ("fishing", 1, 157, 115, 0.30), ("fishing", 2, 155, 115, 0.28),
    ("fishing", 3, 153, 116, 0.26), ("fishing", 4, 151, 117, 0.24),
    ("fishing", 5, 149, 118, 0.22), ("fishing", 6, 148, 120, 0.20),
    ("fishing", 7, 148, 121, 0.18), ("fishing", 8, 149, 122, 0.16),
    ("wait", 0, 151, 123, 0.15),
]
CAST_GRIPS = [(x, y) for _, _, x, y, _ in CAST_POSES]
CAST_ANGLES = "PackedFloat32Array(" + ", ".join(str(p[-1]) for p in CAST_POSES) + ")"


def install_hand_anchors():
    scene_path = ROOT / "scenes/Itacimirim.tscn"
    scene = scene_path.read_text(encoding="utf-8")
    marker = '[node name="EquipmentRig" type="Node2D" parent="Arthur/FishingAdapter"]'
    start = scene.index(marker)
    end = scene.index('\n[node ', start + len(marker))
    block = scene[start:end]
    properties = ["use_custom_grip_positions", "custom_aim_grip_right", "custom_cast_grip_right", "custom_wait_grip_right", "custom_fight_grip_right", "custom_hook_grip_right", "aim_grips_by_frame", "cast_grips_by_frame", "wait_grips_by_frame", "fight_grips_by_frame", "hook_grips_by_frame", "cast_angle_offsets_by_frame"]
    block = '\n'.join(line for line in block.splitlines() if not any(line.startswith(p + " =") for p in properties))
    def world(points, offset):
        return [((x - 128) * 1.575, (y - 128 + offset) * 1.575) for x, y in points]
    cast = world(CAST_GRIPS, -1.285714)
    fishing = world(FISH_GRIPS, -2.285714)
    aim = world(AIM_GRIPS, -2.285714)
    waiting = world(WAIT_GRIPS, -0.285714)
    hook = world(HOOK_GRIPS, -1.285714)
    def vec(point):
        return "Vector2(%.6f, %.6f)" % point
    def packed(points):
        return "PackedVector2Array(" + ", ".join("%.6f, %.6f" % p for p in points) + ")"
    block += '\nuse_custom_grip_positions = true\n'
    for prop, point in [("aim", aim[0]), ("cast", cast[0]), ("wait", waiting[0]), ("fight", fishing[0]), ("hook", hook[0])]:
        block += f"custom_{prop}_grip_right = {vec(point)}\n"
    for prop, points in [("aim", aim), ("cast", cast), ("wait", waiting), ("fight", fishing), ("hook", hook)]:
        block += f"{prop}_grips_by_frame = {packed(points)}\n"
    block += f"cast_angle_offsets_by_frame = {CAST_ANGLES}\n"
    scene_path.write_text(scene[:start] + block + scene[end:], encoding="utf-8")


def main():
    global CELL
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("--prefix", default="Arthur-")
    parser.add_argument("--fishing-file", default=None)
    parser.add_argument("--cell", type=int, choices=[256, 512], default=256)
    parser.add_argument("--review", default="art_review/arthur/act2-source-update")
    args = parser.parse_args()
    CELL = args.cell
    ratio = CELL / 256
    review = ROOT / args.review
    review.mkdir(parents=True, exist_ok=True)
    # Validate the entire batch before replacing any installed resource.
    sources = {name: args.source / (args.fishing_file if name == "fishing" and args.fishing_file else f"{args.prefix}{name}.png") for name in FPS}
    for source in sources.values():
        with Image.open(source) as image:
            assert image.mode == "RGBA" and image.size == (CELL * 5, CELL * 5), source
            assert image.getpixel((0, 0))[3] == 0, source
            for i in range(25):
                bounds = image.crop((i % 5 * CELL, i // 5 * CELL, (i % 5 + 1) * CELL, (i // 5 + 1) * CELL)).getchannel("A").getbbox()
                assert bounds and 0 < bounds[0] < bounds[2] < CELL and 0 < bounds[1] < bounds[3] < CELL, (source, i)
    kept = []
    sections = []
    animations = []
    records = {}
    for name, fps in FPS.items():
        source = sources[name]
        image = Image.open(source).convert("RGBA")
        assert image.size == (CELL * 5, CELL * 5)
        assert image.getpixel((0, 0))[3] == 0
        output = DEST / f"frames/arthur_{name}_sheet.png"
        shutil.copyfile(source, output)
        path = "res://" + output.relative_to(ROOT).as_posix()
        kept.append(f'[ext_resource type="Texture2D" path="{path}" id="sheet_{name}"]')
        frames = []
        previews = []
        regions = []
        contact = Image.new("RGB", (CELL * 5, (CELL + 24) * 5), (42, 47, 52))
        draw = ImageDraw.Draw(contact)
        for index in range(25):
            x, y = index % 5 * CELL, index // 5 * CELL
            frame = image.crop((x, y, x + CELL, y + CELL))
            bounds = frame.getchannel("A").getbbox()
            assert bounds and 0 < bounds[0] < bounds[2] < CELL and 0 < bounds[1] < bounds[3] < CELL
            frame_id = f"Atlas_{name}_{index:02d}"
            sections.append(f'[sub_resource type="AtlasTexture" id="{frame_id}"]\natlas = ExtResource("sheet_{name}")\nregion = Rect2({x}, {y}, {CELL}, {CELL})\nfilter_clip = true\n')
            frames.append('{"duration": 1.0, "texture": SubResource("' + frame_id + '")}')
            regions.append([x, y, CELL, CELL])
            contact.paste(frame, (x, index // 5 * (CELL + 24)), frame)
            draw.text((x + 8, index // 5 * (CELL + 24) + CELL + 4), f"{name} {index + 1:02d}", fill="white")
            background = Image.new("RGBA", frame.size, (42, 47, 52, 255))
            background.alpha_composite(frame)
            previews.append(background.convert("RGB"))
        contact.save(review / f"{name}-contact.png")
        selected_indices = list(range(25))
        playback_frames = [frames[i] for i in selected_indices]
        playback_previews = [previews[i] for i in selected_indices]
        if name == "casting":
            playback_frames = []
            playback_previews = []
            for pose, i, *_ in CAST_POSES:
                playback_frames.append('{"duration": 1.0, "texture": SubResource("Atlas_%s_%02d")}' % (pose, i))
                with Image.open(sources[pose]) as pose_sheet:
                    x, y = i % 5 * CELL, i // 5 * CELL
                    frame = pose_sheet.crop((x, y, x + CELL, y + CELL))
                    background = Image.new("RGBA", frame.size, (42, 47, 52, 255))
                    background.alpha_composite(frame)
                    playback_previews.append(background.convert("RGB"))
        playback_previews[0].save(review / f"{name}.gif", save_all=True, append_images=playback_previews[1:], duration=round(1000 / fps), loop=0, disposal=2)
        loop = name not in ["victory", "casting", "hook"]
        records[name] = {"source": str(source), "sha256": hashlib.sha256(source.read_bytes()).hexdigest(), "texture": path, "regions": regions, "fps": fps, "loop": loop}
        records[name]["playback_source_indices"] = selected_indices
        if name == "casting":
            del records[name]["playback_source_indices"]
            records[name]["playback_source_frames"] = [[pose, i] for pose, i, *_ in CAST_POSES]
        names = {"victory": ["catch", "victory"], "fishing": ["fight", "fishing"], "casting": ["cast", "casting"]}.get(name, [name])
        for animation in names:
            animations.append('{\n"frames": [' + ', '.join(playback_frames) + '],\n"loop": ' + str(loop).lower() + f',\n"name": &"{animation}",\n"speed": {fps}\n' + '}')
    RESOURCE.write_text(f'[gd_resource type="SpriteFrames" load_steps={1 + len(kept) + len(sections)} format=3]\n\n' + '\n'.join(kept) + '\n\n' + '\n'.join(sections) + '\n[resource]\nanimations = [' + ', '.join(animations) + ']\n', encoding="utf-8")
    manifest = {"sheet_size": [CELL * 5, CELL * 5], "cell_size": [CELL, CELL], "order": "row-major, left to right, top to bottom", "anchor": [128 * ratio, 208 * ratio], "uniform_scale_to_legacy_source": 7.875 / ratio, "legacy_ground_y": 1380, "animations": records}
    manifest["hand_grips_native_px"] = {"casting": CAST_GRIPS, "fishing": FISH_GRIPS, "aim": AIM_GRIPS, "wait": WAIT_GRIPS, "hook": HOOK_GRIPS}
    manifest["hand_grips_native_px"] = {name: [[x * ratio, y * ratio] for x, y in points] for name, points in manifest["hand_grips_native_px"].items()}
    manifest["casting_release_frame_zero_based"] = 12
    manifest["ground_anchor_by_source"] = {name: [128 * ratio, GROUND_Y.get(name, 208) * ratio] for name in FPS}
    (DEST / "resources/arthur_ato2_sheet_manifest.json").write_text(json.dumps(manifest, indent=2), encoding="utf-8")
    install_hand_anchors()
    visual_path = ROOT / "scenes/ArthurAct2Visual.tscn"
    visual = visual_path.read_text(encoding="utf-8")
    offsets = [-2.285714, -2.285714, -2.285714, -1.285714, -0.285714, -1.285714, -2.285714, -2.285714]
    visual = re.sub(r"^state_ground_offsets_source_px = .*$", "state_ground_offsets_source_px = PackedFloat32Array(" + ", ".join(str(v * ratio) for v in offsets) + ")", visual, flags=re.M)
    visual = re.sub(r"^state_texture_scale_factors = .*$", "state_texture_scale_factors = PackedFloat32Array(" + ", ".join([str(7.875 / ratio)] * 8) + ")", visual, flags=re.M)
    visual = re.sub(r"^scale = Vector2\(.*$", f"scale = Vector2({1.575 / ratio}, {1.575 / ratio})", visual, flags=re.M)
    visual = re.sub(r"^offset = Vector2\(.*$", f"offset = Vector2(0, {-2.285714 * ratio})", visual, flags=re.M)
    visual_path.write_text(visual, encoding="utf-8")
    print("Imported all eight Arthur ACT II sheets: 25 RGBA frames each; source bytes preserved.")


if __name__ == "__main__":
    main()
