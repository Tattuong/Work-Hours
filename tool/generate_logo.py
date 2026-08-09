"""Generate Work Hours app icon — premium minimal gold ring, 1024x1024."""
from __future__ import annotations

import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

OUT = 1024
SCALE = 2
SIZE = OUT * SCALE
ROOT = Path(__file__).resolve().parents[1]
LOGO = ROOT / "assets" / "logo.png"
FOREGROUND = ROOT / "assets" / "icon_foreground.png"

BG = (8, 8, 10)
BG_WARM = (22, 18, 12)
G1 = (255, 215, 100)
G2 = (232, 185, 60)
G3 = (200, 155, 40)
G4 = (140, 105, 30)
G5 = (90, 68, 22)
WHITE = (255, 255, 255)


def lerp(a: float, b: float, t: float) -> float:
    return a + (b - a) * t


def lerp3(a: tuple[int, ...], b: tuple[int, ...], t: float) -> tuple[int, int, int]:
    return (int(lerp(a[0], b[0], t)), int(lerp(a[1], b[1], t)), int(lerp(a[2], b[2], t)))


def background() -> Image.Image:
    img = Image.new("RGBA", (SIZE, SIZE))
    px = img.load()
    cx = cy = SIZE / 2
    for y in range(SIZE):
        for x in range(SIZE):
            t = y / SIZE
            c = lerp3(BG, BG_WARM, t * 0.45)
            d = math.hypot(x - cx, y - cy) / (SIZE * 0.58)
            glow = max(0.0, 1.0 - d) ** 2.8
            c = lerp3(c, G5, glow * 0.35)
            px[x, y] = (*c, 255)
    return img


def gold_color(t: float) -> tuple[int, int, int, int]:
    """t 0..1 along arc highlight."""
    if t < 0.35:
        return (*lerp3(G4, G3, t / 0.35), 255)
    if t < 0.7:
        return (*lerp3(G3, G2, (t - 0.35) / 0.35), 255)
    return (*lerp3(G2, G1, (t - 0.7) / 0.3), 255)


def draw_gradient_arc(
    layer: Image.Image,
    cx: float,
    cy: float,
    radius: float,
    start: float,
    sweep: float,
    width: int,
) -> None:
    steps = max(120, int(abs(sweep) * 2))
    for i in range(steps):
        t = i / max(steps - 1, 1)
        ang = math.radians(start + sweep * t)
        col = gold_color(t)
        x = cx + radius * math.cos(ang)
        y = cy + radius * math.sin(ang)
        dot = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
        d = ImageDraw.Draw(dot)
        r = width / 2
        d.ellipse([x - r, y - r, x + r, y + r], fill=col)
        layer.alpha_composite(dot)


def draw_tick(
    d: ImageDraw.ImageDraw,
    cx: float,
    cy: float,
    ang_deg: float,
    r1: float,
    r2: float,
    w: int,
    color: tuple[int, int, int, int],
) -> None:
    a = math.radians(ang_deg - 90)
    d.line(
        [(cx + r1 * math.cos(a), cy + r1 * math.sin(a)), (cx + r2 * math.cos(a), cy + r2 * math.sin(a))],
        fill=color,
        width=w,
    )


def emblem() -> Image.Image:
    layer = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    cx, cy = SIZE / 2, SIZE / 2

    # Soft bloom
    bloom = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    ImageDraw.Draw(bloom).ellipse([cx - 360 * SCALE, cy - 360 * SCALE, cx + 360 * SCALE, cy + 360 * SCALE], fill=(*G2, 22))
    layer.alpha_composite(bloom.filter(ImageFilter.GaussianBlur(70 * SCALE)))

    ring_r = 230 * SCALE
    track_w = 34 * SCALE

    # Dim track
    draw_gradient_arc(layer, cx, cy, ring_r, -90, 360, track_w)
    track = layer.copy()
    track = Image.eval(track, lambda p: int(p * 0.22) if p > 0 else 0)
    layer = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    layer.alpha_composite(track)

    # Hero arc ~78% — clockwise from top
    draw_gradient_arc(layer, cx, cy, ring_r, -90, 280, track_w)

    # Inner specular ring
    d = ImageDraw.Draw(layer)
    inner_r = 168 * SCALE
    d.ellipse([cx - inner_r, cy - inner_r, cx + inner_r, cy + inner_r], fill=(12, 12, 14, 255))
    d.ellipse(
        [cx - inner_r + 5 * SCALE, cy - inner_r + 5 * SCALE, cx + inner_r - 5 * SCALE, cy + inner_r - 5 * SCALE],
        outline=(*G4, 70),
        width=2 * SCALE,
    )

    # 4 minimal ticks (12, 3, 6, 9)
    for deg in (0, 90, 180, 270):
        draw_tick(d, cx, cy, deg, inner_r - 28 * SCALE, inner_r - 8 * SCALE, 5 * SCALE, (*G2, 220))

    # Hands — 10:10 classic watch marketing angle, elegant
    def hand(angle_deg: float, length: float, width: int, color: tuple[int, int, int, int], round_tip: bool = True) -> None:
        a = math.radians(angle_deg - 90)
        x2 = cx + length * math.cos(a)
        y2 = cy + length * math.sin(a)
        d.line([(cx, cy), (x2, y2)], fill=color, width=width)
        if round_tip:
            rr = width * 0.45
            d.ellipse([x2 - rr, y2 - rr, x2 + rr, y2 + rr], fill=color)

    hand(10 * 30 + 10 * 0.5, 62 * SCALE, 14 * SCALE, (*WHITE, 250))
    hand(10 * 6, 88 * SCALE, 9 * SCALE, (*G1, 255))

    # Center cap
    for r, c in [(18 * SCALE, G4), (13 * SCALE, G2), (7 * SCALE, G1), (3 * SCALE, WHITE)]:
        d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(*c, 255))

    # Arc endpoint sparkle
    end_ang = math.radians(-90 + 280)
    sx = cx + ring_r * math.cos(end_ang)
    sy = cy + ring_r * math.sin(end_ang)
    spark = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    sd = ImageDraw.Draw(spark)
    sd.ellipse([sx - 20 * SCALE, sy - 20 * SCALE, sx + 20 * SCALE, sy + 20 * SCALE], fill=(*WHITE, 180))
    layer.alpha_composite(spark.filter(ImageFilter.GaussianBlur(10 * SCALE)))

    return layer


def downscale(img: Image.Image) -> Image.Image:
    return img.resize((OUT, OUT), Image.Resampling.LANCZOS)


def render_full() -> Image.Image:
    base = background()
    base.alpha_composite(emblem())
    return downscale(base)


def render_fg() -> Image.Image:
    return downscale(emblem())


def main() -> None:
    LOGO.parent.mkdir(parents=True, exist_ok=True)
    render_full().save(LOGO, format="PNG", optimize=True)
    render_fg().save(FOREGROUND, format="PNG", optimize=True)
    print(f"Saved {LOGO} ({OUT}x{OUT})")
    print(f"Saved {FOREGROUND} ({OUT}x{OUT})")


if __name__ == "__main__":
    main()
