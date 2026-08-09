"""Build logo.png and icon_foreground.png from the master app icon."""
from pathlib import Path

from PIL import Image

SIZE = 1024
ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "assets" / "app_icon_3d_v1.png"
LOGO = ROOT / "assets" / "logo.png"
FOREGROUND = ROOT / "assets" / "icon_foreground.png"


def _dist(c1, c2):
    return sum((a - b) ** 2 for a, b in zip(c1, c2)) ** 0.5


def main() -> None:
    img = Image.open(SRC).convert("RGBA")
    img = img.resize((SIZE, SIZE), Image.Resampling.LANCZOS)
    img.save(LOGO, format="PNG", optimize=True)

    fg = img.copy()
    px = fg.load()
    bg = (10, 22, 40)
    for y in range(SIZE):
        for x in range(SIZE):
            r, g, b, a = px[x, y]
            d = _dist((r, g, b), bg)
            if d < 42:
                px[x, y] = (r, g, b, 0)
            elif d < 72:
                fade = int((d - 42) / 30 * 255)
                px[x, y] = (r, g, b, min(a, fade))

    fg.save(FOREGROUND, format="PNG", optimize=True)
    print(f"Saved {LOGO}")
    print(f"Saved {FOREGROUND}")


if __name__ == "__main__":
    main()
