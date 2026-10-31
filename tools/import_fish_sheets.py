"""Import supplied 5x5 fish sheets as lossless Godot atlas regions."""
import json
import re
import shutil
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
SOURCE = Path(r'D:\Tempo de Pesca\Matriz\Sprites\Peixes')
NAMES = {'tilapia': 'Tilápia', 'carpa': 'Carpa', 'tambaqui': 'Tambaqui',
         'tucunare': 'Tucunaré', 'carapicu': 'ATO II - Carapicu',
         'corre_costa': 'ATO II - Corre costa', 'pampo_galhudo': 'ATO II - Pampo',
         'bagre_bandeira': 'ATO II - Bagre', 'tainha': 'ATO III - Tainha',
         'traira': 'ATO III - Traíra'}

def main():
    data_path = ROOT / 'assets/data/fish.json'
    data = json.loads(data_path.read_text(encoding='utf-8'))
    for species in data['species']:
        name = NAMES[species['id']]
        resource = ROOT / species['sprite'].removeprefix('res://')
        old_text = resource.read_text(encoding='utf-8')
        old_image = ROOT / re.search(r'path="res://([^"]+\.png)"', old_text)[1]
        old_width = species.get('presentation_reference_width', Image.open(old_image).width)
        sheets, bounds = {}, []
        for animation, suffix in [('swim', 'sw*'), ('fight', 'fight')]:
            source = next(SOURCE.rglob(f'{name}-{suffix}.png'))
            image = Image.open(source)
            assert image.mode == 'RGBA' and image.size == (2560, 2560)
            cells = []
            for i in range(25):
                cell = image.crop((i % 5 * 512, i // 5 * 512, i % 5 * 512 + 512, i // 5 * 512 + 512))
                box = cell.getchannel('A').getbbox()
                assert box and min(box[:2]) > 0 and max(box[2:]) < 512, (source, i, box)
                bounds.append(box)
                cells.append((cell, box))
            destination = resource.parent / f'{species["id"]}_{animation}_sheet.png'
            shutil.copyfile(source, destination)
            sheets[animation] = (destination, cells)
        left, top = min(b[0] for b in bounds), min(b[1] for b in bounds)
        right, bottom = max(b[2] for b in bounds), max(b[3] for b in bounds)
        width, height = right-left, bottom-top
        lines = ['[gd_resource type="SpriteFrames" load_steps=53 format=3]', '']
        for animation, (path, _) in sheets.items():
            lines.append(f'[ext_resource type="Texture2D" path="res://{path.relative_to(ROOT).as_posix()}" id="{animation}"]')
        offsets = {}
        for animation, (_, cells) in sheets.items():
            offsets[animation] = []
            for i, (cell, box) in enumerate(cells):
                alpha = cell.getchannel('A')
                # Leading opaque edge follows the mouth as each pose deforms.
                tip_x = box[2] - 2
                ys = [y for y in range(box[1], box[3]) if alpha.getpixel((tip_x, y)) > 32]
                tip_y = sum(ys)/len(ys) if ys else (box[1]+box[3])/2
                offsets[animation].append(f'Vector2({tip_x-left-width/2}, {tip_y-top-height/2})')
                lines.extend(['', f'[sub_resource type="AtlasTexture" id="{animation}_{i}"]',
                              f'atlas = ExtResource("{animation}")',
                              f'region = Rect2({i%5*512+left}, {i//5*512+top}, {width}, {height})'])
        lines.extend(['', '[resource]', 'animations = ['])
        for animation in sheets:
            frames = ', '.join(f'{{"duration": 1.0, "texture": SubResource("{animation}_{i}")}}' for i in range(25))
            lines.append(f'{{"frames": [{frames}], "loop": true, "name": &"{animation}", "speed": {12.0 if animation == "fight" else 10.0}}},')
        lines.append(']')
        for animation in sheets:
            lines.append(f'metadata/{animation}_mouth_offsets = [{", ".join(offsets[animation])}]')
        resource.write_text('\n'.join(lines)+'\n', encoding='utf-8')
        species['presentation_reference_width'] = old_width
        species['presentation_scale_correction'] = old_width / width
        species['mouth_anchor_source_offset'] = [width/2-2, 0.0]
        print(species['id'], '50 frames', width, height)
    data_path.write_text(json.dumps(data, ensure_ascii=False, indent=2)+'\n', encoding='utf-8')

if __name__ == '__main__':
    main()
