"""Integrate supplied fountain jets, preserving original shoreline reflection."""
from pathlib import Path
import json
import hashlib
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
SOURCE = Path(r"D:\Tempo de Pesca\Matriz\Sprites\ATO I\fountain-spritesheet.png")
DEST = ROOT / "assets/acts/act_1/landscape/dique/statues/fountain_animation_v1"
DEST.mkdir(exist_ok=True)
sheet = Image.open(SOURCE)
assert sheet.size == (2720,3680) and sheet.mode == "RGBA"
refs, frames = [], []
for i in range(25):
    x, y = i % 5 * 544, i // 5 * 736
    # Fixed crop excludes the mostly empty lower cell and stray export pixels.
    image = sheet.crop((x,y,x+544,y+384))
    image.save(DEST / f"fountain_{i:02d}.png")
    refs.append(f'[ext_resource type="Texture2D" path="res://assets/acts/act_1/landscape/dique/statues/fountain_animation_v1/fountain_{i:02d}.png" id="f{i}"]')
    frames.append('{"duration": 1.0, "texture": ExtResource("f%d")}' % i)
(DEST / "fountain_frames.tres").write_text('[gd_resource type="SpriteFrames" load_steps=26 format=3]\n'+'\n'.join(refs)+'\n[resource]\nanimations = [{"frames": ['+', '.join(frames)+'], "loop": true, "name": &"flow", "speed": 12.5}]\n', encoding="utf-8")
(DEST / "manifest.json").write_text(json.dumps({"source":str(SOURCE), "sha256":hashlib.sha256(SOURCE.read_bytes()).hexdigest(), "grid":[5,5], "cell":[544,736], "fixed_crop":[0,0,544,384], "waterline_anchor":[272,365], "fps":12.5, "frames":25, "loop_seconds":2, "reflection":"original fountain.png region y=225..453 retained"},indent=2),encoding="utf-8")
print("FOUNTAIN_IMPORT_OK")
