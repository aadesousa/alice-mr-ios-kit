#!/usr/bin/env python3
"""Draws the app icon (own drawing, no game art) into icons/. Needs Pillow; run only to change it."""
from math import cos, pi, sin
from pathlib import Path

from PIL import Image, ImageDraw

N = 1024
SIZES = {"AppIcon60x60@2x.png": 120, "AppIcon60x60@3x.png": 180,
         "AppIcon76x76@2x~ipad.png": 152, "AppIcon83.5x83.5@2x~ipad.png": 167}
RED, DARK, PALE = (150, 16, 34), (26, 10, 18), (240, 228, 208)

image = Image.new("RGB", (N, N), DARK)
draw = ImageDraw.Draw(image)
for y in range(N):  # dark at the top, red at the bottom
    draw.line([(0, y), (N, y)], fill=tuple(round(a + (b - a) * y / N) for a, b in zip(DARK, RED)))


def at(angle, radius, center=(512, 560)):
    """A point on the watch face, with the angle in twelfths of a turn from the top."""
    return (center[0] + radius * sin(angle * pi / 6), center[1] - radius * cos(angle * pi / 6))


# A pocket watch, a little before twelve.
draw.ellipse([432, 70, 592, 230], outline=PALE, width=30)
draw.rounded_rectangle([462, 200, 562, 260], 16, fill=PALE)
draw.ellipse([172, 220, 852, 900], fill=PALE)
draw.ellipse([212, 260, 812, 860], fill=DARK)
draw.ellipse([232, 280, 792, 840], fill=PALE)
for hour in range(12):
    draw.line([at(hour, 262), at(hour, 200 if hour % 3 == 0 else 232)], fill=DARK,
              width=30 if hour % 3 == 0 else 16)
draw.line([at(5.8, 50), at(11.8, 140)], fill=RED, width=40)
draw.line([at(4.8, 60), at(10.8, 215)], fill=RED, width=24)
draw.ellipse([472, 520, 552, 600], fill=DARK)

folder = Path(__file__).parent / "icons"
folder.mkdir(exist_ok=True)
for name, size in SIZES.items():
    image.resize((size, size), Image.LANCZOS).save(folder / name, optimize=True)
