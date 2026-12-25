"""App Store featuring artwork, without words: store/appstore/featuring/header-5244x2950.png and
search-results-3840x1646.png. Five approved Nestiy poses from docs/look/masters stand on soft hills, one for each
part of the journey: planning, expecting, baby, toddler, school. Sizes follow My Wallet's store/feature_art.py.

    python3 store/feature_art.py
"""
import math
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageMath

ROOT = Path(__file__).resolve().parent.parent
MASTERS = ROOT / "docs" / "look" / "masters"
OUT = ROOT / "store" / "appstore" / "featuring"


def gradient(w, h):
    stops = [(255, 214, 203), (255, 234, 214), (255, 246, 228)]
    col = Image.new("RGB", (1, h))
    for y in range(h):
        t = y / (h - 1) * 2
        a, b, u = (stops[0], stops[1], t) if t < 1 else (stops[1], stops[2], t - 1)
        col.putpixel((0, y), tuple(round(a[i] + (b[i] - a[i]) * u) for i in range(3)))
    return col.resize((w, h)).convert("RGBA")


def soft(canvas, draw, color, alpha, blur):
    """Draws a shape as a blurred mask of one colour, at a quarter size (it's blurred anyway)."""
    w, h = canvas.size
    mask = Image.new("L", (w // 4, h // 4), 0)
    draw(ImageDraw.Draw(mask), 0.25)
    mask = mask.filter(ImageFilter.GaussianBlur(blur / 4)).resize((w, h), Image.BICUBIC).point(lambda v: v * alpha // 255)
    canvas.paste(Image.new("RGBA", (w, h), color + (255,)), (0, 0), mask)


def ellipse(cx, cy, rx, ry):
    return lambda d, k: d.ellipse(((cx - rx) * k, (cy - ry) * k, (cx + rx) * k, (cy + ry) * k), fill=255)


def hill(canvas, cx, top, rx, ry, light, dark):
    """A puffy hill: lighter along its top, with a soft shadow behind it."""
    w, h = canvas.size
    soft(canvas, ellipse(cx, top + ry - h * 0.012, rx, ry), (150, 110, 90), 45, h * 0.02)
    mask = Image.new("L", (w, h), 0)
    ImageDraw.Draw(mask).ellipse((cx - rx, top, cx + rx, top + 2 * ry), fill=255)
    fill = Image.new("RGB", (1, h))
    for y in range(h):
        t = min(1, max(0, (y - top) / (h - top)))
        fill.putpixel((0, y), tuple(round(light[i] + (dark[i] - light[i]) * t) for i in range(3)))
    canvas.paste(fill.resize((w, h)).convert("RGBA"), (0, 0), mask.filter(ImageFilter.GaussianBlur(1.5)))


def heart(d, cx, cy, s, color):
    pts = []
    for i in range(120):
        t = math.tau * i / 120
        x = 16 * math.sin(t) ** 3
        y = 13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)
        pts.append((cx + x * s / 32, cy - y * s / 32))
    d.polygon(pts, fill=color)


def star(d, cx, cy, s, color):
    pts = []
    for i in range(160):
        t = math.tau * i / 160
        pts.append((cx + s * math.copysign(abs(math.cos(t)) ** 3, math.cos(t)), cy + s * math.copysign(abs(math.sin(t)) ** 3, math.sin(t))))
    d.polygon(pts, fill=color)


def clean_edge(im):
    """The masters' cut-out edge has a thin purple fringe, seen only this large. The outer pixels take the colour of
    the ones just inside, and the outline is trimmed by a pixel or two and smoothed."""
    alpha = im.getchannel("A")
    inside = alpha.point(lambda a: 255 if a > 200 else 0).filter(ImageFilter.MinFilter(9))
    core = Image.new("RGBA", im.size, (0, 0, 0, 0))
    core.paste(im, (0, 0), inside)
    # Spread the inside colours outwards: small steps first, on top.
    spread = Image.new("RGBA", im.size, (0, 0, 0, 0))
    for r in (12, 6, 3):
        weight = inside.filter(ImageFilter.GaussianBlur(r))
        bands = [
            ImageMath.lambda_eval(
                lambda a: a["convert"](a["min"](a["c"] * 255 / a["max"](a["w"], 1), 255), "L"),
                c=ImageChops.multiply(core.getchannel(b), inside).filter(ImageFilter.GaussianBlur(r)),
                w=weight,
            )
            for b in "RGB"
        ]
        spread.paste(Image.merge("RGB", bands), (0, 0), weight.point(lambda v: 255 if v > 24 else 0))
    out = Image.composite(im.convert("RGB"), spread.convert("RGB"), inside.filter(ImageFilter.GaussianBlur(1)))
    trimmed = alpha.filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(1.6))
    out.putalpha(trimmed.point(lambda a: max(0, min(255, round((a - 90) * 255 / 110)))))
    return out


def nestiy(name, height):
    im = clean_edge(Image.open(MASTERS / f"{name}.png").convert("RGBA"))
    im = im.crop(im.getchannel("A").point(lambda a: 255 if a > 8 else 0).getbbox())
    k = height / im.height
    print(f"  {name}: {k:.2f}x the master")
    return im.resize((round(im.width * k), round(height)), Image.LANCZOS)


def render(w, h, name, scale):
    print(name)
    c = gradient(w, h)
    u = h * scale  # the scene's unit; the scene stays in the middle, stores crop the sides
    mid = w / 2
    floor = h * 0.80
    soft(c, ellipse(mid, h * 0.42, u * 0.62, u * 0.40), (255, 255, 250), 215, h * 0.11)
    for x, y, s in ((-0.86, 0.17, 1.0), (0.80, 0.13, 1.15), (-0.30, 0.10, 0.7)):
        def cloud(d, k, x=x, y=y, s=s):
            for dx, dy, r in ((-0.075, 0.012, 0.036), (-0.03, -0.012, 0.052), (0.03, -0.004, 0.046), (0.075, 0.014, 0.032)):
                cx, cy, rr = mid + (x + dx * s) * h, (y + dy * s) * h, r * s * h
                d.ellipse(((cx - rr) * k, (cy - rr) * k, (cx + rr) * k, (cy + rr) * k), fill=255)
        soft(c, cloud, (255, 255, 255), 210, h * 0.007)
    hill(c, mid - h * 0.72, h * 0.60, h * 0.80, h * 0.50, (222, 225, 255), (196, 201, 246))
    hill(c, mid + h * 0.74, h * 0.59, h * 0.82, h * 0.50, (255, 236, 178), (250, 214, 130))
    hill(c, mid, h * 0.665, h * 1.75, h * 0.72, (205, 238, 222), (150, 212, 186))

    deco = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(deco)
    for x, y, s in ((-0.40, 0.25, 0.030), (0.45, 0.27, 0.036), (0.17, 0.12, 0.024), (-0.70, 0.36, 0.022), (0.74, 0.38, 0.024)):
        star(d, mid + x * h, y * h, s * h, (255, 255, 255, 255))
    for x, y, s in ((-0.53, 0.33, 0.050), (0.31, 0.19, 0.040), (-0.17, 0.20, 0.034), (0.60, 0.22, 0.032)):
        heart(d, mid + x * h, y * h, s * h, (255, 138, 122, 235))
    c = Image.alpha_composite(c, deco)

    # (pose, centre, height, how far in front), the ones at the back first
    cast = [("coo-heart", -0.625, 0.285, -0.050), ("coo-schoolbag", 0.705, 0.285, -0.050), ("coo-egg", -0.345, 0.335, 0.0),
            ("coo-blocks", 0.372, 0.330, 0.0), ("coo-bottle", 0.0, 0.430, 0.050)]
    for pose, x, size, front in cast:
        im = nestiy(pose, u * size)
        base = floor + front * u
        cx = mid + x * u
        soft(c, ellipse(cx, base - u * 0.006, im.width * 0.42, u * 0.022), (60, 110, 90), 120, u * 0.014)
        c.alpha_composite(im, (round(cx - im.width / 2), round(base - im.height)))
    OUT.mkdir(parents=True, exist_ok=True)
    c.convert("RGB").save(OUT / f"{name}.png", optimize=True)


if __name__ == "__main__":
    render(5244, 2950, "header-5244x2950", 1.0)
    render(3840, 1646, "search-results-3840x1646", 1.2)
