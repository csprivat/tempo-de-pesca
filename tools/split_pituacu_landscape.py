"""Cut the sky from the original panorama while keeping the landscape pixels."""
from pathlib import Path
import cv2
import numpy as np

root = Path(__file__).resolve().parents[1]
directory = root / 'assets/acts/act_3/landscape/pituacu/parallax'
panorama = directory / 'pituacu_far_lagoon_v1.png'
if not panorama.is_file():
    panorama = root / 'arquivo/Matriz' / panorama.relative_to(root)
source = cv2.imread(str(panorama))
if source is None:
    raise FileNotFoundError(f'Não foi possível ler o panorama de Pituaçu em {panorama}')
b, g, r = (source[:, :, i].astype(np.float32) for i in range(3))
candidate = ((b > r * 1.10) & (b > g * 1.025)) | ((r > 170) & (g > 175) & (b > 175))
candidate[760:, :] = False
_, labels = cv2.connectedComponents(candidate.astype(np.uint8))
top = np.unique(labels[0, :])
mask = np.isin(labels, top[top != 0]).astype(np.uint8) * 255
# Trace the roofs explicitly: building colors overlap the blue sky and clouds.
# Coordinates refer to the 2x review crop at source origin (3150, 380).
roofs = [
    [(145,310),(145,274),(172,274),(172,254),(218,250),(231,254),(261,254),(264,308)],
    [(288,310),(288,230),(322,224),(322,218),(361,220),(398,231),(400,310)],
    [(420,310),(420,219),(433,211),(454,210),(454,204),(470,211),(473,224),(499,220),(529,229),(534,310)],
    [(504,290),(504,176),(533,172),(533,159),(561,155),(590,151),(590,161),(628,161),(635,170),(635,290)],
    [(672,288),(672,212),(693,207),(693,193),(730,183),(755,182),(755,188),(781,187),(799,199),(806,288)],
]
building_mask = np.zeros_like(mask)
for roof in roofs:
    polygon = np.array([(3150 + x / 2, 380 + y / 2) for x, y in roof], dtype=np.int32)
    cv2.fillPoly(building_mask, [polygon], 255)
# Keep tree crowns in the landscape, in front of the independent skyline.
vegetation = (g > r * 1.10) & (g > b * 1.12)
building_mask[vegetation] = 0
buildings = cv2.cvtColor(source, cv2.COLOR_BGR2BGRA)
buildings[:, :, 3] = cv2.GaussianBlur(building_mask, (3, 3), 0)
cv2.imwrite(str(directory / 'pituacu_buildings_v1.png'), buildings)
mask[building_mask > 0] = 255
mask = cv2.GaussianBlur(mask, (3, 3), 0)
cutout = cv2.cvtColor(source, cv2.COLOR_BGR2BGRA)
cutout[:, :, 3] = 255 - mask
# Only the continuous forest/lake belongs in this plane; discard detached debris.
_, components, stats, _ = cv2.connectedComponentsWithStats((cutout[:, :, 3] > 127).astype(np.uint8))
main_component = 1 + np.argmax(stats[1:, cv2.CC_STAT_AREA])
connected = (components == main_component).astype(np.uint8) * 255
cutout[:, :, 3] = cv2.GaussianBlur(connected, (3, 3), 0)
cv2.imwrite(str(directory / 'pituacu_far_landscape_cutout_v1.png'), cutout)
