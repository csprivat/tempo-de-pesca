from __future__ import annotations

import argparse
from pathlib import Path

import cv2
import numpy as np
from PIL import Image


CELL_SIZE = (360, 620)
GROUND_Y = 610
MIN_COMPONENT_AREA = 10_000
PRODUCTION_SIZE = (1024, 1536)
PRODUCTION_GROUND_Y = 1340
PRODUCTION_SCALE = 2.08


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser()
    parser.add_argument("source", type=Path)
    parser.add_argument("output_dir", type=Path)
    return parser.parse_args()


def extract_components(source: Image.Image) -> list[tuple[int, int, int, int, int]]:
    rgb = np.asarray(source.convert("RGB"))
    foreground = (rgb.max(axis=2) > 2).astype(np.uint8)
    count, labels, stats, _ = cv2.connectedComponentsWithStats(foreground, 8)
    components = [
        (
            int(stats[index, cv2.CC_STAT_LEFT]),
            int(stats[index, cv2.CC_STAT_TOP]),
            int(stats[index, cv2.CC_STAT_WIDTH]),
            int(stats[index, cv2.CC_STAT_HEIGHT]),
            index,
        )
        for index in range(1, count)
        if stats[index, cv2.CC_STAT_AREA] >= MIN_COMPONENT_AREA
    ]
    components.sort(key=lambda component: component[0])
    if len(components) != 7:
        raise RuntimeError(f"Expected 7 walk poses, found {len(components)}")
    return components, labels


def make_frame(
    source: Image.Image,
    labels: np.ndarray,
    component: tuple[int, int, int, int, int],
) -> Image.Image:
    x, y, width, height, label = component
    source_rgba = np.asarray(source.convert("RGBA"))[y : y + height, x : x + width].copy()
    component_mask = labels[y : y + height, x : x + width] == label
    source_rgba[:, :, 3] = np.where(component_mask, 255, 0).astype(np.uint8)
    source_rgba[~component_mask, :3] = 0
    crop = Image.fromarray(source_rgba, "RGBA")

    frame = Image.new("RGBA", CELL_SIZE, (0, 0, 0, 0))
    offset_x = (CELL_SIZE[0] - width) // 2
    offset_y = GROUND_Y - height
    frame.alpha_composite(crop, (offset_x, offset_y))
    return frame


def main() -> None:
    args = parse_args()
    args.output_dir.mkdir(parents=True, exist_ok=True)
    frames_dir = args.output_dir / "frames"
    frames_dir.mkdir(parents=True, exist_ok=True)
    production_frames_dir = args.output_dir / "production_frames"
    production_frames_dir.mkdir(parents=True, exist_ok=True)

    source = Image.open(args.source).convert("RGBA")
    components, labels = extract_components(source)
    frames = [make_frame(source, labels, component) for component in components]

    for index, frame in enumerate(frames, start=1):
        frame.save(frames_dir / f"arthur_walk_user_order_{index:02d}.png")

        scaled_size = (
            round(CELL_SIZE[0] * PRODUCTION_SCALE),
            round(CELL_SIZE[1] * PRODUCTION_SCALE),
        )
        scaled_frame = frame.resize(scaled_size, Image.Resampling.LANCZOS)
        production_frame = Image.new("RGBA", PRODUCTION_SIZE, (0, 0, 0, 0))
        production_x = (PRODUCTION_SIZE[0] - scaled_size[0]) // 2
        scaled_bounds = scaled_frame.getchannel("A").getbbox()
        if scaled_bounds is None:
            raise RuntimeError(f"Production frame {index} is empty")
        production_y = PRODUCTION_GROUND_Y - scaled_bounds[3]
        production_frame.alpha_composite(scaled_frame, (production_x, production_y))
        production_frame.save(
            production_frames_dir / f"arthur_walk_user_order_{index:02d}_production.png"
        )

    sheet = Image.new("RGBA", (CELL_SIZE[0] * len(frames), CELL_SIZE[1]), (0, 0, 0, 0))
    for index, frame in enumerate(frames):
        sheet.alpha_composite(frame, (index * CELL_SIZE[0], 0))
    sheet.save(args.output_dir / "arthur_walk_user_order_7f_sheet.png")

    preview_frames = []
    for frame in frames[:6]:
        background = Image.new("RGBA", CELL_SIZE, (9, 18, 31, 255))
        background.alpha_composite(frame)
        preview_frames.append(background)
    preview_frames[0].save(
        args.output_dir / "arthur_walk_user_order_6f_loop.gif",
        save_all=True,
        append_images=preview_frames[1:],
        duration=125,
        loop=0,
        disposal=2,
        optimize=False,
    )

    print("ARTHUR_WALK_USER_SHEET_OK: 7 poses; 6-frame loop")


if __name__ == "__main__":
    main()
