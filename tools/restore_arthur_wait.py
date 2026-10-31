"""Update installed wait resources without reimporting other character states."""
from pathlib import Path
import importlib.util
import re

ROOT = Path(__file__).resolve().parents[1]
for act in (2, 3):
    spec = importlib.util.spec_from_file_location('importer', ROOT / f'tools/import_arthur_act{act}_sheets.py')
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    if act == 2:
        points = [((x-128)*1.575, (y-128-0.285714)*1.575) for x,y in module.WAIT_GRIPS]
    else:
        points = [((x-256)*module.SCALE, (y-256+module.offset('wait'))*module.SCALE) for x,y in module.GRIPS['wait']]
    scene = ROOT / ('scenes/Itacimirim.tscn' if act == 2 else 'scenes/Pituacu.tscn')
    value = 'PackedVector2Array(' + ', '.join(f'{x:.6f}, {y:.6f}' for x,y in points) + ')'
    scene.write_text(re.sub(r'wait_grips_by_frame = [^\n]+', 'wait_grips_by_frame = '+value, scene.read_text(encoding='utf-8')), encoding='utf-8')
    resource = ROOT / f'assets/acts/act_{act}/characters/arthur/resources/arthur_ato{act}_sprite_frames.tres'
    text = resource.read_text(encoding='utf-8')
    for i in range(1, 25):
        if f'id="Atlas_wait_{i:02d}"' not in text:
            section = f'[sub_resource type="AtlasTexture" id="Atlas_wait_{i:02d}"]\natlas = ExtResource("sheet_wait")\nregion = Rect2({i % 5 * 512}, {i // 5 * 512}, 512, 512)\nfilter_clip = true\n\n'
            text = text.replace('[resource]', section + '[resource]')
    text = re.sub(r'load_steps=\d+', 'load_steps=' + str(1 + text.count('[ext_resource ') + text.count('[sub_resource ')), text, count=1)
    frames = ', '.join('{"duration": 1.0, "texture": SubResource("Atlas_wait_%02d")}' % i for i in range(25))
    text = text.replace('"frames": [{"duration": 1.0, "texture": SubResource("Atlas_wait_00")}]', '"frames": ['+frames+']')
    resource.write_text(text, encoding='utf-8')
