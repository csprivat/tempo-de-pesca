"""Fixed production-art crops for an AutoSprite water-contact review."""
from pathlib import Path
from PIL import Image

root = Path(__file__).resolve().parents[1]
image = Image.open(root / "assets/acts/act_2/landscape/itacimirim/surface/parallax/itacimirim_mid_coast_v1.png")
out = root / ".validation/autosprite_coast_waves"
out.mkdir(exist_ok=True)
for name, x in [("left",1000),("right",2840)]:
    image.crop((x-384,628,x+384,1012)).save(out / f"coast_{name}_reference.png")
print(out)
