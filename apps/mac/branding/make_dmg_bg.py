#!/usr/bin/env python3
"""Revera DMG background: a soft branded wash with an arrow from the app to Applications."""
import math, sys
from PIL import Image, ImageDraw, ImageFilter, ImageFont

W, H, SS = 640, 400, 2
OUT = sys.argv[1] if len(sys.argv) > 1 else "dmg_bg.png"


def lerp(a, b, t):
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))


def font(size, bold=False):
    names = (["HelveticaNeue-Bold", "Helvetica-Bold"] if bold else ["HelveticaNeue", "Helvetica"])
    for n in names:
        try:
            return ImageFont.truetype(f"/System/Library/Fonts/{n}.ttc", size)
        except OSError:
            try:
                return ImageFont.truetype(f"/System/Library/Fonts/Supplemental/{n}.ttf", size)
            except OSError:
                continue
    return ImageFont.load_default()


w, h = W * SS, H * SS
img = Image.new("RGB", (w, h), (244, 245, 247))
px = img.load()
top, bottom = (233, 241, 251), (247, 238, 228)
for y in range(h):
    row = lerp(top, bottom, y / h)
    for x in range(w):
        px[x, y] = row

# Diagonal brand wash: cool blue upper-left, warm amber lower-right.
wash = Image.new("RGB", (w, h), (0, 0, 0))
wp = wash.load()
for y in range(h):
    for x in range(w):
        t = (x / w + (h - y) / h) / 2
        wp[x, y] = lerp((150, 190, 255), (255, 200, 120), 1 - t)
wash = wash.filter(ImageFilter.GaussianBlur(w * 0.03))
img = Image.blend(img, wash, 0.14)

draw = ImageDraw.Draw(img)

# Arrow between the two icons.
ax, ay = w * 0.5, h * 0.47
al = w * 0.055
col = (120, 130, 150)
draw.line([(ax - al, ay), (ax + al, ay)], fill=col, width=int(w * 0.006))
draw.polygon([(ax + al, ay - w * 0.016), (ax + al + w * 0.026, ay), (ax + al, ay + w * 0.016)], fill=col)

title = font(int(w * 0.044), bold=True)
sub = font(int(w * 0.021))
ink, soft = (34, 40, 54), (108, 118, 136)
t = "Install Revera"
tb = draw.textbbox((0, 0), t, font=title)
draw.text(((w - (tb[2] - tb[0])) / 2, h * 0.095), t, font=title, fill=ink)
s = "Drag the app onto the Applications folder"
sb = draw.textbbox((0, 0), s, font=sub)
draw.text(((w - (sb[2] - sb[0])) / 2, h * 0.80), s, font=sub, fill=soft)

hi = img
lo = img.resize((W, H), Image.LANCZOS)
lo.save(OUT)
hi.save(OUT.replace(".png", "@2x.png"))
print("wrote", OUT, lo.size, "and @2x", hi.size)
