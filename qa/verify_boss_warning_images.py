#!/usr/bin/env python3
"""Check the genuine GPU PNG frames aren't missing, tiny or visually flat."""
from pathlib import Path
from PIL import Image, ImageStat
root = Path(__file__).resolve().parent / "screenshots"
groups = {
    "heart_regent": ["rib_slam.png", "heart_pulse.png"],
    "dollmaker_warnings": ["attack_0.png", "attack_1.png"],
    "skywhale_warnings": ["attack_0.png", "attack_1.png"],
    "spore_queen": [f"pattern_{i}.png" for i in range(3)],
    "inverted_monarch": [f"pattern_{i}.png" for i in range(2)],
    "unwritten_author": [f"pattern_{i}.png" for i in range(2)],
    "clockkeeper": [f"pattern_{i}.png" for i in range(3)],
    "other_self": [f"pattern_{i}.png" for i in range(3)],
    "confectioner": [f"pattern_{i}.png" for i in range(3)],
    "bone_cathedral": [f"pattern_{i}.png" for i in range(3)],
    "first_smith": [f"pattern_{i}.png" for i in range(3)],
    "unmaking": [f"pattern_{i}.png" for i in range(3)],
}
passed = 0
for group, files in groups.items():
    for name in files:
        path = root / group / name
        assert path.is_file() and path.stat().st_size > 2500, f"Missing/tiny PNG: {path}"
        with Image.open(path) as im:
            im.verify()
        with Image.open(path) as im:
            rgb = im.convert("RGB")
            assert rgb.width >= 640 and rgb.height >= 360, f"Bad resolution: {path}"
            thumb = rgb.resize((80, 50))
            colors = len(set(thumb.getdata()))
            deviation = sum(ImageStat.Stat(thumb).stddev) / 3.0
            assert colors > 40 and deviation > 7, (
                f"Flat or suspicious render: {path} ({colors} colors; {deviation:.2f} deviation)"
            )
        passed += 1
        print(f"PNG {group}/{name}: PASS")
print(f"ALL {passed} BOSS WARNING IMAGES VERIFIED")
