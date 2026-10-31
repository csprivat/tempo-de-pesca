"""Read-only verification of literal production dependencies after cleanup."""
from pathlib import Path
import re

root = Path(__file__).resolve().parents[1]
missing = []
count = 0
for directory in ['scripts', 'scenes', 'shaders', 'assets']:
    for path in (root / directory).rglob('*'):
        if not path.is_file() or path.suffix not in {'.gd', '.tscn', '.tres', '.gdshader', '.json'}:
            continue
        content = path.read_text(encoding='utf-8-sig', errors='replace')
        for target in re.findall(r'res://([^"\s\)\]]+)', content):
            target = target.rstrip("',;")
            if '%' in target or '{' in target:
                continue
            count += 1
            if not (root / target).exists():
                missing.append((path.relative_to(root).as_posix(), target))
print(f'Checked {count} resource references; missing: {len(missing)}')
for source, target in missing:
    print(f'{source}: {target}')
raise SystemExit(bool(missing))
