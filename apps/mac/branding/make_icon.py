#!/usr/bin/env python3
"""Revera app icon: a true notch on liquid glass, lit by its signature edge gauge."""
import math, sys
from PIL import Image, ImageDraw, ImageFilter, ImageChops

SS = 2
S = 1024 * SS
OUT = sys.argv[1] if len(sys.argv) > 1 else "icon_master.png"


def lerp(a, b, t):
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(len(a)))


def squircle(cx, cy, hw, hh, n=5.0, steps=720):
    pts = []
    for i in range(steps):
        th = 2 * math.pi * i / steps
        c, s = math.cos(th), math.sin(th)
        pts.append((
            cx + hw * math.copysign(abs(c) ** (2.0 / n), c),
            cy + hh * math.copysign(abs(s) ** (2.0 / n), s),
        ))
    return pts


def vgrad(size, top, bottom, box):
    g = Image.new("RGB", size, bottom)
    d = ImageDraw.Draw(g)
    x0, y0, x1, y1 = box
    h = max(1, y1 - y0)
    for y in range(int(y0), int(y1)):
        d.line([(x0, y), (x1, y)], fill=lerp(top, bottom, (y - y0) / h))
    return g


def bloom(size, center, radius, color, strength=255):
    g = Image.new("L", size, 0)
    ImageDraw.Draw(g).ellipse(
        [center[0] - radius, center[1] - radius, center[0] + radius, center[1] + radius],
        fill=strength)
    g = g.filter(ImageFilter.GaussianBlur(radius * 0.5))
    layer = Image.new("RGBA", size, color + (0,))
    layer.putalpha(g)
    return layer


img = Image.new("RGBA", (S, S), (0, 0, 0, 0))

margin = int(S * 0.085)
cx = S / 2
cy = S / 2
hw = (S / 2) - margin
hh = hw
body = squircle(cx, cy, hw, hh)
box = (cx - hw, cy - hh, cx + hw, cy + hh)

mask = Image.new("L", (S, S), 0)
ImageDraw.Draw(mask).polygon(body, fill=255)

# Deep glass base, lit by three coloured blooms for a liquid-glass depth.
base = vgrad((S, S), (40, 30, 86), (9, 8, 20), box).convert("RGBA")
base.alpha_composite(bloom((S, S), (cx - hw * 0.5, cy - hh * 0.55), hw * 0.95, (150, 110, 255)))
base.alpha_composite(bloom((S, S), (cx + hw * 0.62, cy + hh * 0.08), hw * 0.8, (90, 200, 255)))
base.alpha_composite(bloom((S, S), (cx + hw * 0.05, cy + hh * 0.72), hw * 1.0, (255, 190, 110)))

glass = Image.new("RGBA", (S, S), (0, 0, 0, 0))
glass.paste(base, (0, 0), mask)

# Top sheen for the glass.
sheen = Image.new("L", (S, S), 0)
ImageDraw.Draw(sheen).ellipse(
    [cx - hw * 1.1, cy - hh * 1.5, cx + hw * 1.1, cy - hh * 0.15], fill=90)
sheen = ImageChops.multiply(sheen.filter(ImageFilter.GaussianBlur(S * 0.02)), mask)
white = Image.new("RGBA", (S, S), (255, 255, 255, 0))
white.putalpha(sheen)
glass.alpha_composite(white)

# The notch: black, hanging from the top edge, rounded only at the bottom.
nhw = hw * 0.46
ntop = cy - hh - S * 0.05
nbottom = cy - hh + hh * 0.52
nrad = S * 0.055
notch = Image.new("RGBA", (S, S), (0, 0, 0, 0))
ImageDraw.Draw(notch).rounded_rectangle(
    [cx - nhw, ntop, cx + nhw, nbottom], radius=nrad, fill=(8, 9, 13, 255))
notch_clipped = Image.new("RGBA", (S, S), (0, 0, 0, 0))
notch_clipped.paste(notch, (0, 0), mask)
# Soft inner sheen on the notch glass.
ns = Image.new("L", (S, S), 0)
ImageDraw.Draw(ns).rounded_rectangle(
    [cx - nhw, ntop, cx + nhw, nbottom - hh * 0.3], radius=nrad, fill=60)
ns = ImageChops.multiply(ns.filter(ImageFilter.GaussianBlur(S * 0.01)), mask)
nsheen = Image.new("RGBA", (S, S), (120, 140, 210, 0))
nsheen.putalpha(ns)
notch_clipped.alpha_composite(nsheen)
glass.alpha_composite(notch_clipped)

# Signature edge gauge: a glowing line hugging the notch's bottom edge.
gy = nbottom + S * 0.022
gx0, gx1 = cx - nhw * 0.82, cx + nhw * 0.82
fill = 0.66
gxfill = gx0 + (gx1 - gx0) * fill
thick = S * 0.024

strip = Image.new("RGBA", (S, S), (0, 0, 0, 0))
sd = ImageDraw.Draw(strip)
sd.rounded_rectangle([gx0, gy - thick / 2, gx1, gy + thick / 2], radius=thick / 2,
                     fill=(255, 255, 255, 36))
grad = Image.new("RGB", (S, 1))
for x in range(S):
    t = (x - gx0) / max(1, gxfill - gx0)
    t = min(max(t, 0), 1)
    grad.putpixel((x, 0), lerp((255, 190, 97), (124, 196, 255), t) if t < 1 else (124, 196, 255))
grad = grad.resize((S, S))
fillmask = Image.new("L", (S, S), 0)
ImageDraw.Draw(fillmask).rounded_rectangle(
    [gx0, gy - thick / 2, gxfill, gy + thick / 2], radius=thick / 2, fill=255)
strip.paste(grad, (0, 0), fillmask)

glow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
gd = ImageDraw.Draw(glow)
gd.rounded_rectangle([gx0, gy - thick / 2, gxfill, gy + thick / 2], radius=thick / 2,
                     fill=(255, 196, 120, 255))
glow = glow.filter(ImageFilter.GaussianBlur(S * 0.028))
glass.alpha_composite(glow)
glass.alpha_composite(glow)
glass.alpha_composite(strip)

# Rim light: bright top edge, dark bottom edge.
rim = Image.new("RGBA", (S, S), (0, 0, 0, 0))
rd = ImageDraw.Draw(rim)
rd.line(body, fill=(255, 255, 255, 150), width=max(2, int(S * 0.004)), joint="curve")
rd.line(squircle(cx, cy + S * 0.012, hw * 0.992, hh * 0.992),
        fill=(10, 8, 24, 110), width=max(2, int(S * 0.0035)), joint="curve")
rim_clip = Image.new("RGBA", (S, S), (0, 0, 0, 0))
rim_clip.paste(rim, (0, 0), mask)
glass.alpha_composite(rim_clip)

img.alpha_composite(glass)
img = img.resize((1024, 1024), Image.LANCZOS)
img.save(OUT)
print("wrote", OUT)
