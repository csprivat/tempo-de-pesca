"""Import all 25 shore frames with fixed framing and no image resampling."""
import argparse
import hashlib
import json
from pathlib import Path
import shutil

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
DEST = ROOT / "assets/acts/act_1/landscape/dique"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    args = parser.parse_args()
    image = Image.open(args.source).convert("RGBA")
    assert image.size == (2560, 2560)
    shutil.copyfile(args.source, DEST / "l3_shore_spritesheet.png")
    frames_dir = DEST / "shore_frames"
    frames_dir.mkdir(exist_ok=True)
    external, frames, regions = [], [], []
    for index in range(25):
        x, y = index % 5 * 512, index // 5 * 512
        frame = image.crop((x, y, x + 512, y + 512))
        assert frame.getchannel("A").getbbox()
        path = frames_dir / f"l3_shore_{index:02d}.png"
        frame.save(path)
        resource_path = "res://" + path.relative_to(ROOT).as_posix()
        external.append(f'[ext_resource type="Texture2D" path="{resource_path}" id="frame_{index:02d}"]')
        frames.append('{"duration": 1.0, "texture": ExtResource("frame_%02d")}' % index)
        regions.append([x, y, 512, 512])
    (DEST / "l3_shore_sprite_frames.tres").write_text(
        '[gd_resource type="SpriteFrames" load_steps=26 format=3]\n\n' + '\n'.join(external) +
        '\n\n[resource]\nanimations = [{\n"frames": [' + ', '.join(frames) +
        '],\n"loop": true,\n"name": &"shore",\n"speed": 12.5\n}]\n', encoding="utf-8")
    manifest = {"source": str(args.source), "sha256_source": hashlib.sha256(args.source.read_bytes()).hexdigest(),
        "sheet_size": [2560, 2560], "frame_size": [512, 512], "regions": regions,
        "fps": 12.5, "loop": True, "duration_seconds": 2.0, "playback": "animated",
        "framing": "fixed native cells; no per-frame crop, alignment, or resampling",
        "world_scale": [3.781640625, 1.6394736842105264], "offset_y": 0.45505617977528345,
        "ground_world_y": 541.05,
        "note": "ShoreLeft and ShoreRight use AnimatedSprite2D autoplay; original depth material and mirroring preserved. Static l3_shore.png is no longer used by the scene."}
    (ROOT / "art_review/act1-shore/source-update/import-manifest.json").write_text(json.dumps(manifest, indent=2), encoding="utf-8")
    print("Imported shore: 25 frames, 12.5 FPS, 2 second loop.")


if __name__ == "__main__":
    main()
