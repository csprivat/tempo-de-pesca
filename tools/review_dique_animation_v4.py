"""Prepare review-only frames from the updated AutoSprite sheet and MP4."""
from pathlib import Path
import hashlib
import json
import cv2
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
SOURCE = Path(r"D:\Tempo de Pesca\Matriz\Sprites\ATO I")
OUT = ROOT / ".validation/dique_animation_v4"
OUT.mkdir(parents=True, exist_ok=True)
sheet = Image.open(SOURCE / "l3_shore_sparse_v2-spritesheet.png")
assert sheet.mode == "RGBA" and sheet.size == (4800, 2080)
refs, playback, previews, bounds = [], [], [], []
for i in range(25):
    x, y = i % 5 * 960, i // 5 * 416
    frame = sheet.crop((x, y, x + 960, y + 416))
    bounds.append(frame.getchannel("A").getbbox())
    frame.save(OUT / f"frame_{i:02d}.png")
    refs.append(f'[ext_resource type="Texture2D" path="res://.validation/dique_animation_v4/frame_{i:02d}.png" id="f{i}"]')
    playback.append('{"duration": 1.0, "texture": ExtResource("f%d")}' % i)
    bg = Image.new("RGBA", frame.size, (45, 50, 55, 255))
    bg.alpha_composite(frame)
    previews.append(bg.convert("RGB"))
previews[0].save(OUT / "sheet_preview.gif", save_all=True, append_images=previews[1:], duration=80, loop=0)
(OUT / "preview_frames.tres").write_text('[gd_resource type="SpriteFrames" load_steps=26 format=3]\n' + '\n'.join(refs) + '\n[resource]\nanimations = [{"frames": [' + ', '.join(playback) + '], "loop": true, "name": &"breeze", "speed": 12.5}]\n', encoding="utf-8")
video = cv2.VideoCapture(str(SOURCE / "l3_shore_sparse_v2.mp4"))
fps = video.get(cv2.CAP_PROP_FPS)
count = int(video.get(cv2.CAP_PROP_FRAME_COUNT))
for i in range(count):
    ok, frame = video.read()
    assert ok
    if i in [0, count // 2, count - 1]:
        Image.fromarray(cv2.cvtColor(frame, cv2.COLOR_BGR2RGB)).save(OUT / f"video_{i:02d}.png")
video.release()
report = {"sheet_size": sheet.size, "frame_size": [960,416], "sheet_frames":25, "alpha_bounds":bounds, "video_frames":count, "video_fps":fps, "video_size":[960,416], "video_has_alpha":False, "source_sha256":hashlib.sha256((SOURCE / 'l3_shore_sparse_v2-spritesheet.png').read_bytes()).hexdigest()}
(OUT / "report.json").write_text(json.dumps(report, indent=2), encoding="utf-8")
print(json.dumps(report))
