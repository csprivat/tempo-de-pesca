"""Install the supplied Cristian ACT III 5x5 sprite sheets."""

from pathlib import Path
import shutil

from PIL import Image


ROOT = Path(__file__).resolve().parents[1]
SOURCE = Path(r"D:\Tempo de Pesca\Matriz\Sprites\Cristian")
DEST = ROOT / "assets/acts/act_3/characters/cristian"
CELL = 512
SHEETS = {
    "idle": "Cristian - ATO III-idle-v1.png",
    "walk": "Cristian - ATO III-walk-v1.png",
    "aim": "Cristian - ATO III-aim.png",
    "casting": "Cristian - ATO III-casting.png",
    "wait": "Cristian - ATO III-wait.png",
    "enrosco": "Cristian - ATO III-enrosco.png",
    "frustrated": "Cristian - ATO III-frustrated-v1.png",
}


def main() -> None:
    externals = []
    atlases = []
    frame_refs = {}
    for name, filename in SHEETS.items():
        source = SOURCE / filename
        with Image.open(source) as image:
            assert image.size == (2560, 2560) and image.mode == "RGBA", source
            for index in range(25):
                x, y = index % 5 * CELL, index // 5 * CELL
                assert image.crop((x, y, x + CELL, y + CELL)).getchannel("A").getbbox(), (source, index)
        dest = DEST / "frames" / f"cristian_ato3_{name}_sheet.png"
        shutil.copyfile(source, dest)
        path = "res://" + dest.relative_to(ROOT).as_posix()
        externals.append(f'[ext_resource type="Texture2D" path="{path}" id="sheet_{name}"]')
        refs = []
        for index in range(25):
            atlas_id = f"Atlas_{name}_{index:02d}"
            x, y = index % 5 * CELL, index // 5 * CELL
            atlases.append(
                f'[sub_resource type="AtlasTexture" id="{atlas_id}"]\n'
                f'atlas = ExtResource("sheet_{name}")\n'
                f'region = Rect2({x}, {y}, {CELL}, {CELL})\n'
                'filter_clip = true\n'
            )
            refs.append(f'{{"duration": 1.0, "texture": SubResource("{atlas_id}")}}')
        frame_refs[name] = refs

    celebration = "res://assets/acts/act_3/characters/cristian/frames/cristian_ato3_celebrating_right_v1.png"
    externals.append(f'[ext_resource type="Texture2D" path="{celebration}" id="legacy_celebrating"]')

    animations = []
    specs = [
        ("waiting", frame_refs["idle"], True, 10.0),
        ("walking", frame_refs["walk"], True, 14.0),
        ("aim", frame_refs["aim"], True, 10.0),
        ("casting", [frame_refs["aim"][0], frame_refs["aim"][12]] + frame_refs["casting"], False, 30.0),
        ("fishing", frame_refs["wait"], True, 10.0),
        ("snagged", frame_refs["enrosco"], False, 10.0),
        ("frustrated", frame_refs["frustrated"], False, 10.0),
        ("recovering", [frame_refs["casting"][24], frame_refs["casting"][8], frame_refs["wait"][0]], False, 2.3076923),
        ("celebrating", ['{"duration": 1.0, "texture": ExtResource("legacy_celebrating")}'], True, 1.0),
    ]
    for name, frames, loop, speed in specs:
        animations.append(
            '{\n"frames": [' + ", ".join(frames) + '],\n'
            f'"loop": {str(loop).lower()},\n"name": &"{name}",\n"speed": {speed}\n' + '}'
        )

    resource = DEST / "resources/cristian_ato3_sprite_frames.tres"
    resource.write_text(
        f'[gd_resource type="SpriteFrames" load_steps={1 + len(externals) + len(atlases)} format=3]\n\n'
        + "\n".join(externals) + "\n\n"
        + "\n".join(atlases) + "\n[resource]\nanimations = ["
        + ", ".join(animations) + "]\n",
        encoding="utf-8",
    )
    print("Cristian ACT III: seven 25-frame sheets installed; legacy celebration retained.")


if __name__ == "__main__":
    main()
