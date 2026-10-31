"""Extract the user-supplied AutoSprite sheet, preserving RGBA pixels."""
from pathlib import Path
import hashlib
import json
import shutil
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
SOURCE = Path(r"D:\Tempo de Pesca\Matriz\Sprites\ATO I\l3_shore_sparse_v2-spritesheet.png")
DEST = ROOT / "assets/acts/act_1/landscape/dique"
image = Image.open(SOURCE)
assert image.mode == "RGBA" and image.size == (2560, 2560)
frames_dir = DEST / "shore_sparse_frames_v3"
frames_dir.mkdir(exist_ok=True)
shutil.copyfile(SOURCE, DEST / "l3_shore_sparse_v3_spritesheet.png")
resources, playback, records = [], [], []
for i in range(25):
    x, y = i % 5 * 512, i // 5 * 512
    frame = image.crop((x, y, x + 512, y + 512))
    bounds = frame.getchannel("A").getbbox()
    assert bounds and bounds[3] == 449, (i, bounds)
    filename = f"shore_sparse_{i:02d}.png"
    frame.save(frames_dir / filename)
    resources.append(f'[ext_resource type="Texture2D" path="res://assets/acts/act_1/landscape/dique/shore_sparse_frames_v3/{filename}" id="f{i}"]')
    playback.append('{"duration": 1.0, "texture": ExtResource("f%d")}' % i)
    records.append({"index": i, "region": [x, y, 512, 512], "alpha_bounds": bounds})
(DEST / "l3_shore_sparse_v3_frames.tres").write_text('[gd_resource type="SpriteFrames" load_steps=26 format=3]\n\n' + '\n'.join(resources) + '\n\n[resource]\nanimations = [{\n"frames": [' + ', '.join(playback) + '],\n"loop": true,\n"name": &"breeze",\n"speed": 6.25\n}]\n', encoding="utf-8")
(DEST / "l3_shore_sparse_v3_manifest.json").write_text(json.dumps({"source": str(SOURCE), "sha256": hashlib.sha256(SOURCE.read_bytes()).hexdigest(), "cell": [512,512], "grid": [5,5], "order": "row-major", "fps": 6.25, "duration_seconds": 4, "frames": records}, indent=2), encoding="utf-8")
print("DIQUE_SPARSE_IMPORT_OK: 25 frames, 6.25 FPS, 4-second loop")
