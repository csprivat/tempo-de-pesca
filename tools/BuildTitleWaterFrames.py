"""Extract the supplied opening video into opaque, native-resolution atlases."""
import hashlib
import json
import subprocess
import tempfile
import argparse
import re
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser()
parser.add_argument("--source", type=Path, default=Path(r"D:\Tempo de Pesca\Matriz\Sprites\tela inicial\Tela de abertura.mp4"))
parser.add_argument("--output", default="assets/shared/ui/backgrounds/title_water_frames_v2")
parser.add_argument("--resource-name", default="title_water_frames_v2.tres")
parser.add_argument("--vram", action="store_true")
parser.add_argument("--atlas-prefix", default="title_water_atlas")
parser.add_argument("--animation-name", default="water")
args = parser.parse_args()
SOURCE = args.source.resolve()
OUTPUT = (ROOT / args.output).resolve()
if not OUTPUT.is_relative_to(ROOT):
    raise ValueError("Output must be inside the project")
OUTPUT.mkdir(parents=True, exist_ok=True)
probe = json.loads(subprocess.check_output([
    "ffprobe", "-v", "error", "-select_streams", "v:0", "-show_streams", "-of", "json", str(SOURCE)
], text=True))["streams"][0]
width, height = probe["width"], probe["height"]
num, den = map(int, probe["avg_frame_rate"].split("/"))
fps = num / den
# Two pixels of duplicated border protect filtering from neighbouring cells.
gutter = 2
cell_w, cell_h = width + gutter * 2, height + gutter * 2
columns, rows = 4096 // cell_w, 4096 // cell_h
capacity = columns * rows
records, pages = [], []
with tempfile.TemporaryDirectory(prefix="title_water_") as scratch:
    subprocess.run([
        "ffmpeg", "-hide_banner", "-loglevel", "error", "-i", str(SOURCE),
        "-map", "0:v:0", "-fps_mode", "passthrough", str(Path(scratch) / "%04d.png")
    ], check=True)
    files = sorted(Path(scratch).glob("*.png"))
    for start in range(0, len(files), capacity):
        batch = files[start:start + capacity]
        page_id = len(pages)
        atlas = Image.new("RGB", (columns * cell_w, ((len(batch) + columns - 1) // columns) * cell_h))
        for local, path in enumerate(batch):
            image = Image.open(path).convert("RGB")
            x = local % columns * cell_w + gutter
            y = local // columns * cell_h + gutter
            atlas.paste(image, (x, y))
            atlas.paste(image.crop((0, 0, width, 1)).resize((width, gutter)), (x, y-gutter))
            atlas.paste(image.crop((0, height-1, width, height)).resize((width, gutter)), (x, y+height))
            atlas.paste(image.crop((0, 0, 1, height)).resize((gutter, height)), (x-gutter, y))
            atlas.paste(image.crop((width-1, 0, width, height)).resize((gutter, height)), (x+width, y))
            for sx, sy, dx, dy in [(0,0,-gutter,-gutter), (width-1,0,width,-gutter), (0,height-1,-gutter,height), (width-1,height-1,width,height)]:
                atlas.paste(image.getpixel((sx,sy)), (x+dx,y+dy,x+dx+gutter,y+dy+gutter))
            records.append({"page": page_id, "region": [x, y, width, height]})
        name = f"{args.atlas_prefix}_{page_id:02d}.png"
        atlas.save(OUTPUT / name)
        pages.append(name)
        if args.vram:
            template_path = ROOT / "assets/shared/ui/backgrounds/title_water_upscale_v3/title_water_atlas_00.png.import"
            template = template_path.read_text(encoding="utf-8")
            old_source = "res://assets/shared/ui/backgrounds/title_water_upscale_v3/title_water_atlas_00.png"
            new_source = "res://" + (OUTPUT / name).relative_to(ROOT).as_posix()
            old_cache = re.search(r'path(?:\.bptc)?="([^"]+)"', template).group(1)
            new_cache = f'res://.godot/imported/{name}-{hashlib.md5(new_source.encode()).hexdigest()}.bptc.ctex'
            template = re.sub(r'^uid=.*\n', '', template, flags=re.MULTILINE)
            template = template.replace(old_cache, new_cache).replace(old_source, new_source)
            template = template.replace('"vram_texture": false', '"vram_texture": true')
            template = template.replace('compress/mode=0', 'compress/mode=2').replace('compress/high_quality=false', 'compress/high_quality=true')
            (OUTPUT / (name + '.import')).write_text(template, encoding="utf-8")

resource = f'res://{OUTPUT.relative_to(ROOT).as_posix()}'
lines = [f'[gd_resource type="SpriteFrames" load_steps={len(pages)+len(records)+1} format=3]', ""]
for i, page in enumerate(pages):
    lines += [f'[ext_resource type="Texture2D" path="{resource}/{page}" id="p{i}"]']
for i, frame in enumerate(records):
    x, y, w, h = frame["region"]
    lines += ["", f'[sub_resource type="AtlasTexture" id="f{i}"]', f'atlas = ExtResource("p{frame["page"]}")', f'region = Rect2({x}, {y}, {w}, {h})', 'filter_clip = true']
lines += ["", "[resource]", "animations = [{", '"frames": [']
lines += [f'{{"duration": 1.0, "texture": SubResource("f{i}")}}' + ("," if i < len(records)-1 else "") for i in range(len(records))]
lines += [f'], "loop": true, "name": &"{args.animation_name}", "speed": {fps}', "}]", ""]
(OUTPUT / args.resource_name).write_text("\n".join(lines), encoding="utf-8")
manifest = {"source": str(SOURCE), "source_sha256": hashlib.sha256(SOURCE.read_bytes()).hexdigest(), "frame_size": [width,height], "frame_count": len(records), "fps": fps, "duration_seconds": len(records)/fps, "opaque": True, "pages": pages, "frames": records}
(OUTPUT / "manifest.json").write_text(json.dumps(manifest, ensure_ascii=False, indent=2), encoding="utf-8")
print(json.dumps({key: manifest[key] for key in ["frame_size", "frame_count", "fps", "duration_seconds", "pages"]}))
