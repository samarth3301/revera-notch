#!/usr/bin/env python3
"""Revera app icon: a Liquid-Glass squircle carrying the brand notch motif."""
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
        x = cx + hw * math.copysign(abs(c) ** (2.0 / n), c)
        y = cy + hh * math.copysign(abs(s) ** (2.0 / n), s)
        pts.append((x, y))
    return pts


def vgrad(size, top, bottom, box):
    g = Image.new("RGB", size, bottom)
    d = ImageDraw.Draw(g)
    x0, y0, x1, y1 = box
    h = max(1, y1 - y0)
    for y in range(int(y0), int(y1)):
        t = (y - y0) / h
        d.line([(x0, y), (x1, y)], fill=lerp(top, bottom, t))
    return g


def radial_glow(size, center, radius, color):
    g = Image.new("L", size, 0)
    d = ImageDraw.Draw(g)
    cx, cy = center
    d.ellipse([cx - radius, cy - radius, cx + radius, cy + radius], fill=255)
    g = g.filter(ImageFilter.GaussianBlur(radius * 0.45))
    layer = Image.new("RGBA", size, color + (0,))
    layer.putalpha(g)
    return layer


img = Image.new("RGBA", (S, S), (0, 0, 0, 0))

# Body geometry: centered squircle, lifted slightly to seat a soft shadow.
margin = int(S * 0.085)
cx = S / 2
cy = S / 2 - int(S * 0.012)
hw = (S / 2) - margin
hh = hw
body = squircle(cx, cy, hw, hh)

mask = Image.new("L", (S, S), 0)
ImageDraw.Draw(mask).polygon(body, fill=255)

# Base vertical gradient: pale sky -> brand blue -> deep indigo.
box = (cx - hw, cy - hh, cx + hw, cy + hh)
base = vgrad((S, S), (200, 227, 255), (58, 74, 214), box).convert("RGBA")

# Warm amber bloom in the lower corner ties the icon to the brand accent.
base.alpha_composite(radial_glow((S, S), (cx + hw * 0.55, cy + hh * 0.72), hw * 0.8, (255, 200, 97)))
# Cyan highlight bloom upper-left for glass depth.
base.alpha_composite(radial_glow((S, S), (cx - hw * 0.5, cy - hh * 0.55), hw * 0.75, (170, 240, 255)))

glass = Image.new("RGBA", (S, S), (0, 0, 0, 0))
glass.paste(base, (0, 0), mask)

# Top glossy sheen: bright, soft, clipped to the upper third.
sheen = Image.new("L", (S, S), 0)
ImageDraw.Draw(sheen).ellipse(
    [cx - hw * 1.1, cy - hh * 1.35, cx + hw * 1.1, cy - hh * 0.05], fill=120)
sheen = sheen.filter(ImageFilter.GaussianBlur(S * 0.02))
sheen = ImageChops.multiply(sheen, mask)
white = Image.new("RGBA", (S, S), (255, 255, 255, 0))
white.putalpha(sheen)
glass.alpha_composite(white)

# Rim light: a bright hairline along the top edge, dark along the bottom.
rim = Image.new("RGBA", (S, S), (0, 0, 0, 0))
rd = ImageDraw.Draw(rim)
rd.line(body, fill=(255, 255, 255, 150), width=max(2, int(S * 0.0045)), joint="curve")
inner = squircle(cx, cy + S * 0.01, hw * 0.99, hh * 0.99)
rd.line(inner, fill=(20, 30, 90, 90), width=max(2, int(S * 0.0035)), joint="curve")
rim_clip = Image.new("RGBA", (S, S), (0, 0, 0, 0))
rim_clip.paste(rim, (0, 0), mask)
glass.alpha_composite(rim_clip)

# The notch: the brand mark. A wide, shallow black pill high on the face, amber hairline.
nw = hw * 0.56
nh = hh * 0.205
nx = cx
ny = cy - hh * 0.56
notch_box = squircle(nx, ny, nw, nh, n=3.6)

glow = Image.new("L", (S, S), 0)
ImageDraw.Draw(glow).polygon(squircle(nx, ny, nw * 1.02, nh * 1.04, n=3.6), fill=255)
glow = glow.filter(ImageFilter.GaussianBlur(S * 0.004))
amber = Image.new("RGBA", (S, S), (255, 200, 97, 0))
amber.putalpha(glow)
amber_clip = Image.new("RGBA", (S, S), (0, 0, 0, 0))
amber_clip.paste(amber, (0, 0), mask)
glass.alpha_composite(amber_clip)

notch = Image.new("RGBA", (S, S), (0, 0, 0, 0))
nd = ImageDraw.Draw(notch)
nd.polygon(notch_box, fill=(12, 14, 20, 255))
# Dark glass top sheen on the pill.
nsheen = Image.new("L", (S, S), 0)
ImageDraw.Draw(nsheen).ellipse(
    [nx - nw, ny - nh * 1.4, nx + nw, ny + nh * 0.1], fill=90)
nsheen = nsheen.filter(ImageFilter.GaussianBlur(S * 0.01))
pill_mask = Image.new("L", (S, S), 0)
ImageDraw.Draw(pill_mask).polygon(notch_box, fill=255)
nsheen = ImageChops.multiply(nsheen, pill_mask)
nwhite = Image.new("RGBA", (S, S), (150, 190, 255, 0))
nwhite.putalpha(nsheen)
notch.alpha_composite(nwhite)
glass.alpha_composite(notch)

img.alpha_composite(glass)
img = img.resize((1024, 1024), Image.LANCZOS)
img.save(OUT)
print("wrote", OUT)
