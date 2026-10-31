"""Import supplied Fabio idle/walk sheets, preserving native pixels and alpha."""
import argparse
import hashlib
import json
from pathlib import Path
import re
import shutil

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
DEST = ROOT / "assets/acts/act_2/characters/fabio"
REVIEW = ROOT / "art_review/fabio/source-update"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    args = parser.parse_args()
    (DEST / "resources").mkdir(exist_ok=True)
    REVIEW.mkdir(parents=True, exist_ok=True)
    externals, sections, animations, records = [], [], [], {}
    for name, fps, ground in [("idle", 12.5, 500), ("walk", 16.0, 486)]:
        source = args.source / f"Fabio-{name}.png"
        sheet = Image.open(source).convert("RGBA")
        assert sheet.size == (2560, 2560) and sheet.getpixel((0, 0))[3] == 0
        dest = DEST / f"fabio_{name}_sheet.png"
        shutil.copyfile(source, dest)
        path = "res://" + dest.relative_to(ROOT).as_posix()
        externals.append(f'[ext_resource type="Texture2D" path="{path}" id="sheet_{name}"]')
        refs, regions, previews = [], [], []
        contact = Image.new("RGB", (1280, 1400), (42, 47, 52))
        draw = ImageDraw.Draw(contact)
        for index in range(25):
            x, y = index % 5 * 512, index // 5 * 512
            frame = sheet.crop((x, y, x + 512, y + 512))
            bounds = frame.getchannel("A").getbbox()
            assert bounds and bounds[0] > 0 and bounds[1] > 0 and bounds[2] < 512 and bounds[3] < 512
            frame_id = f"Fabio_{name}_{index:02d}"
            sections.append(f'[sub_resource type="AtlasTexture" id="{frame_id}"]\natlas = ExtResource("sheet_{name}")\nregion = Rect2({x}, {y}, 512, 512)\nfilter_clip = true\n')
            refs.append('{"duration": 1.0, "texture": SubResource("' + frame_id + '")}')
            regions.append([x, y, 512, 512])
            preview = frame.resize((256, 256), Image.Resampling.LANCZOS)
            contact.paste(preview, (index % 5 * 256, index // 5 * 280), preview)
            draw.text((index % 5 * 256 + 8, index // 5 * 280 + 260), f"{name} {index + 1:02d}", fill="white")
            background = Image.new("RGBA", (256, 256), (42, 47, 52, 255))
            background.alpha_composite(preview)
            previews.append(background.convert("RGB"))
        contact.save(REVIEW / f"{name}-contact.png")
        previews[0].save(REVIEW / f"{name}.gif", save_all=True, append_images=previews[1:], duration=round(1000 / fps), loop=0, disposal=2)
        animations.append('{\n"frames": [' + ', '.join(refs) + '],\n"loop": true,\n"name": &"' + name + f'",\n"speed": {fps}\n' + '}')
        records[name] = {"source": str(source), "sha256": hashlib.sha256(source.read_bytes()).hexdigest(),
                         "texture": path, "regions": regions, "ground_y": ground, "fps": fps, "loop": True}
    (DEST / "resources/fabio_sprite_frames.tres").write_text(
        '[gd_resource type="SpriteFrames" load_steps=53 format=3]\n\n' + '\n'.join(externals) +
        '\n\n' + '\n'.join(sections) + '\n[resource]\nanimations = [' + ', '.join(animations) + ']\n', encoding="utf-8")
    scene_path = ROOT / "scenes/Itacimirim.tscn"
    scene = scene_path.read_text(encoding="utf-8")
    scene = re.sub(r'^\[ext_resource [^\n]+id="25_fabio_idle"\]$',
        '[ext_resource type="SpriteFrames" path="res://assets/acts/act_2/characters/fabio/resources/fabio_sprite_frames.tres" id="25_fabio_idle"]', scene, flags=re.M)
    if 'id="fabio_visual"' not in scene:
        first_sub = scene.index('[sub_resource')
        scene = scene[:first_sub] + '[ext_resource type="Script" path="res://scripts/FabioVisual.gd" id="fabio_visual"]\n\n' + scene[first_sub:]
    scene = re.sub(r'\[sub_resource type="AtlasTexture" id="FabioIdleFrame\d+"\]\n.*?(?=\n\[)', '', scene, flags=re.S)
    scene = re.sub(r'\[sub_resource type="SpriteFrames" id="FabioIdleFrames"\]\n.*?(?=\n\[)', '', scene, flags=re.S)
    marker = '[node name="Idle" type="AnimatedSprite2D" parent="Fabio"]'
    start = scene.index(marker)
    end = scene.index('\n[node ', start + len(marker))
    scene = scene[:start] + marker + '\nposition = Vector2(322.816, 1900.012)\nscale = Vector2(4.5188, 4.5188)\ntexture_filter = 4\nscript = ExtResource("fabio_visual")\nsprite_frames = ExtResource("25_fabio_idle")\nanimation = &"idle"\nautoplay = "idle"\ncentered = false\noffset = Vector2(-256, -500)\n' + scene[end:]
    load_steps = len(re.findall(r'^\[(?:ext_resource|sub_resource) ', scene, flags=re.M)) + 1
    scene = re.sub(r'load_steps=\d+', f'load_steps={load_steps}', scene, count=1)
    scene_path.write_text(scene, encoding="utf-8")
    manifest = {"sheet_size": [2560, 2560], "cell_size": [512, 512], "animations": records,
                "idle_native_scale": 4.5188, "walk_native_scale": 5.0382023, "parent_transform_configured_in": "scenes/Itacimirim.tscn:Fabio",
                "parent_local_ground_anchor": [322.816, 1900.012],
                "runtime": "idle when stationary; walk follows horizontal parent displacement; no autonomous route"}
    (REVIEW / "manifest.json").write_text(json.dumps(manifest, indent=2), encoding="utf-8")
    print("Fabio imported: idle and walk, 25 native frames each, grounded at the existing scene location.")


if __name__ == "__main__":
    main()
