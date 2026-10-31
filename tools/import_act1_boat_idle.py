"""Import the supplied boat idle without redrawing or resizing its frames."""
import argparse
import hashlib
import json
from pathlib import Path
import re
import shutil

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
DEST = ROOT / "assets/acts/act_1/characters/arthur/idle"
REVIEW = ROOT / "art_review/arthur/act1-boat-idle"
SCALE = 0.54
OFFSET_Y = -16.3333333333333


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    args = parser.parse_args()
    image = Image.open(args.source).convert("RGBA")
    assert image.size == (2560, 2560)
    REVIEW.mkdir(parents=True, exist_ok=True)
    frames_dir = DEST / "boat_idle_frames"
    frames_dir.mkdir(exist_ok=True)
    shutil.copyfile(args.source, DEST / "boat_idle_spritesheet.png")
    externals, references, tips, regions, previews = [], [], [], [], []
    for index in range(25):
        x, y = index % 5 * 512, index // 5 * 512
        frame = image.crop((x, y, x + 512, y + 512))
        bounds = frame.getchannel("A").getbbox()
        assert bounds and bounds[0] > 0 and bounds[1] > 0 and bounds[2] < 512 and bounds[3] < 512
        dest = frames_dir / f"boat_idle_{index:02d}.png"
        frame.save(dest)
        path = "res://" + dest.relative_to(ROOT).as_posix()
        externals.append(f'[ext_resource type="Texture2D" path="{path}" id="boat_idle_{index:02d}"]')
        references.append('{"duration": 1.0, "texture": ExtResource("boat_idle_%02d")}' % index)
        # Visually inspected rod-only region: the far-right opaque endpoint
        # is the tip. Hull and Arthur are outside this source-space ROI.
        rod_pixels = [(px, py) for px in range(330, 480) for py in range(90, 250)
                      if frame.getpixel((px, py))[3] >= 128]
        assert rod_pixels
        tip_x = max(p[0] for p in rod_pixels)
        end_pixels = [p for p in rod_pixels if p[0] >= tip_x - 1]
        tip_y = sum(p[1] for p in end_pixels) / len(end_pixels)
        tips.append([(tip_x - 256) * SCALE, (tip_y - 256 + OFFSET_Y) * SCALE])
        regions.append([x, y, 512, 512])
        background = Image.new("RGBA", (512, 512), (42, 47, 52, 255))
        background.alpha_composite(frame)
        previews.append(background.convert("RGB"))
    previews[0].save(REVIEW / "boat_idle.gif", save_all=True, append_images=previews[1:], duration=80, loop=0, disposal=2)
    scene_path = ROOT / "scenes/FishingSpot.tscn"
    scene = scene_path.read_text(encoding="utf-8")
    scene = re.sub(r'^\[ext_resource[^\n]*id="boat_idle_\d+"\]\n', '', scene, flags=re.M)
    first_sub = scene.index('[sub_resource')
    scene = scene[:first_sub] + '\n'.join(externals) + '\n\n' + scene[first_sub:]
    sprite_start = scene.index('[sub_resource type="SpriteFrames" id="SpriteFrames_boat_boy"]')
    resource_end = scene.index('\n[node ', sprite_start)
    block = scene[sprite_start:resource_end]
    block, count = re.subn(r'"frames": \[.*?\],\s*"loop": (?:true|false),\s*"name": &"idle",\s*"speed": [0-9.]+',
        '"frames": [' + ', '.join(references) + '],\n"loop": true,\n"name": &"idle",\n"speed": 12.5', block, count=1, flags=re.S)
    assert count == 1
    scene = scene[:sprite_start] + block + scene[resource_end:]
    marker = '[node name="FishingSpot" type="Node2D"]'
    start = scene.index(marker)
    end = scene.index('\n[node ', start + len(marker))
    properties = {"boat_idle_visual_scale": "0.54", "boat_idle_visual_offset": f"Vector2(0, {OFFSET_Y:.8f})",
                  "boat_idle_rod_tips": "PackedVector2Array(" + ', '.join('%.6f, %.6f' % tuple(p) for p in tips) + ")"}
    root_block = [line for line in scene[start:end].splitlines() if not any(line.startswith(prop + " =") for prop in properties)]
    root_block.extend(f"{prop} = {value}" for prop, value in properties.items())
    scene = scene[:start] + '\n'.join(root_block) + '\n' + scene[end:]
    marker = '[node name="BoatVisual" type="AnimatedSprite2D" parent="Boat/PullRig"]'
    start = scene.index(marker)
    end = scene.index('\n[node ', start + len(marker))
    visual_block = re.sub(r'^scale = .*$', 'scale = Vector2(0.54, 0.54)', scene[start:end], flags=re.M)
    visual_block = re.sub(r'^offset = .*\n?', '', visual_block, flags=re.M)
    visual_block = visual_block.rstrip() + f'\noffset = Vector2(0, {OFFSET_Y:.8f})\n'
    scene = scene[:start] + visual_block + scene[end:]
    load_steps = len(re.findall(r'^\[(?:ext_resource|sub_resource) ', scene, flags=re.M)) + 1
    scene = re.sub(r'load_steps=\d+', f'load_steps={load_steps}', scene, count=1)
    scene_path.write_text(scene, encoding="utf-8")
    manifest = {"source": str(args.source), "sha256": hashlib.sha256(args.source.read_bytes()).hexdigest(),
                "sheet_size": [2560, 2560], "cell_size": [512, 512], "regions": regions,
                "fps": 12.5, "loop": True, "world_scale": SCALE, "offset_y": OFFSET_Y,
                "hull_reference_y": 370, "hull_reference_world_y": (370 - 256 + OFFSET_Y) * SCALE,
                "rod_tips_world_local": tips, "legacy_action_scale": 0.18}
    (REVIEW / "manifest.json").write_text(json.dumps(manifest, indent=2), encoding="utf-8")
    print("Boat idle imported: 25 native frames, 12.5 FPS, scale/offset and rod-tip anchors configured.")


if __name__ == "__main__":
    main()
