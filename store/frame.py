"""Turns Coo's raw screens into store screenshots with a caption and Nestiy, and makes the Google Play
icon and feature graphic.

    STORE_SHOTS=store/raw flutter test test/store_screenshots_test.dart
    python3 store/frame.py

Writes store/appstore/{iphone-large,iphone,ipad}/, store/play/screenshots/, store/play/app-icon-512.png
and store/play/feature-graphic-1024x500.png. The look follows My Wallet's store/frame.py.
"""
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parent.parent
RAW = ROOT / "store" / "raw"
POSES = ROOT / "assets" / "nestiy"
FONT = ROOT / "assets" / "fonts"

# file: (headline, subline, Nestiy pose, background)
SHOTS = {
    "01-journey": ("Know what’s\nnext, every week", "From planning to the first day of school", "pointing", "sun"),
    "02-feeding": ("Log a feed\nin one tap", "And see which side was last", "coo-bottle", "peach"),
    "03-step": ("Clear steps,\nready to tick off", "Add your own tasks and dates", "idea", "teal"),
    "04-vault": ("Every record\nin one place", "Check-ups, growth, milestones, documents", "coo-folder", "lilac"),
    "05-calendar": ("The year ahead,\nall planned", "Steps and appointments, month by month", "working", "pink"),
    "06-growth": ("Watch them\ngrow", "Feeds, weight and height in simple charts", "coo-ruler", "sun"),
    "07-welcome": ("Try it with a\nsample family", "No account needed to start", "coo-heart", "peach"),
    "08-dark": ("Light and\ndark themes", "Easy on the eyes for night feeds", "sleeping", "dark"),
}

DEVICES = {
    "iphone-large": dict(out="appstore/iphone-large", screen_w=1050, pad=110, radius=96, h1=92, h2=44, nestiy=260, s=3),
    "iphone": dict(out="appstore/iphone", screen_w=960, pad=100, radius=88, h1=84, h2=40, nestiy=240, s=3),
    "ipad": dict(out="appstore/ipad", screen_w=1540, pad=120, radius=56, h1=124, h2=58, nestiy=350, s=2),
    "android": dict(out="play/screenshots", screen_w=830, pad=80, radius=56, h1=74, h2=34, nestiy=205, s=2.7),
}

BG = {
    "sun": ((255, 241, 200), (255, 250, 236)),
    "peach": ((255, 222, 211), (255, 244, 239)),
    "teal": ((206, 239, 232), (240, 250, 247)),
    "lilac": ((222, 225, 255), (244, 245, 255)),
    "pink": ((255, 222, 232), (255, 245, 248)),
    "dark": ((28, 44, 37), (14, 22, 19)),
}
INK, GREEN = (33, 33, 33), (30, 110, 58)


def font(weight, size):
    return ImageFont.truetype(str(FONT / f"PlusJakartaSans_{weight}.ttf"), size)


def gradient(size, name):
    w, h = size
    a, b = BG[name]
    col = Image.new("RGB", (1, h))
    for y in range(h):
        t = y / (h - 1)
        col.putpixel((0, y), tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3)))
    return col.resize(size)


def status_bar(screen, device, s, dark):
    """The time matches the sample family's 10:00."""
    d = ImageDraw.Draw(screen)
    col = (255, 255, 255) if dark else (20, 20, 20)
    w = screen.width
    phone = device.startswith("iphone")
    y = (22 if phone else 7) * s
    d.text(((52 if phone else 20) * s, y), "10:00", font=font("700Bold", round((17 if phone else 14) * s)), fill=col)
    if device == "android":
        bx = w - 24 * s
        d.rounded_rectangle((bx, y + 2 * s, bx + 8 * s, y + 15 * s), radius=1.5 * s, fill=col)
        wx = bx - 17 * s
        d.pieslice((wx - 9 * s, y + 3 * s, wx + 9 * s, y + 21 * s), 225, 315, fill=col)
        sx = bx - 43 * s
        d.polygon([(sx, y + 15 * s), (sx + 13 * s, y + 15 * s), (sx + 13 * s, y + 2 * s)], fill=col)
        return
    bx = w - (56 if phone else 46) * s
    d.rounded_rectangle((bx, y + 4 * s, bx + 25 * s, y + 16 * s), radius=4 * s, outline=col, width=max(2, round(s)))
    d.rounded_rectangle((bx + 2.5 * s, y + 6.5 * s, bx + 22.5 * s, y + 13.5 * s), radius=2 * s, fill=col)
    d.rectangle((bx + 26 * s, y + 8 * s, bx + 27 * s, y + 12 * s), fill=col)
    wx, wy = bx - 16 * s, y + 16 * s
    for r in (12, 8, 4):
        d.arc((wx - r * s, wy - r * s, wx + r * s, wy + r * s), 225, 315, fill=col, width=round(2.2 * s))
    if phone:
        sx = wx - 34 * s
        for i in range(4):
            h = (4 + i * 3) * s
            d.rounded_rectangle((sx + i * 5 * s, y + 16 * s - h, sx + i * 5 * s + 3 * s, y + 16 * s), radius=s, fill=col)


def rounded(img, radius):
    mask = Image.new("L", img.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, img.width - 1, img.height - 1), radius=radius, fill=255)
    out = img.convert("RGBA")
    out.putalpha(mask)
    return out


def pose(name):
    im = Image.open(POSES / f"{name}.webp").convert("RGBA")
    return im.crop(im.getchannel("A").point(lambda a: 255 if a > 8 else 0).getbbox())


def frame(device, name):
    cfg = DEVICES[device]
    raw = Image.open(RAW / device / f"{name}.png").convert("RGB")
    W, H = raw.size
    headline, sub, pose_name, bg = SHOTS[name]
    dark = bg == "dark"
    canvas = gradient((W, H), bg).convert("RGBA")
    d = ImageDraw.Draw(canvas)
    sw = cfg["screen_w"]
    x, y = (W - sw) // 2, cfg["pad"]
    h1, h2 = font("800ExtraBold", cfg["h1"]), font("600SemiBold", cfg["h2"])
    gap = round(cfg["h1"] * 0.12)
    d.multiline_text((x, y), headline, font=h1, fill=(240, 248, 242) if dark else INK, spacing=gap)
    box = d.multiline_textbbox((x, y), headline, font=h1, spacing=gap)
    sub_y = box[3] + round(cfg["h2"] * 0.55)
    d.text((x, sub_y), sub, font=h2, fill=(134, 239, 172) if dark else GREEN)
    end = d.textbbox((x, sub_y), sub, font=h2)
    assert end[2] <= x + sw + 8, f"subline too long: {device} {name}"
    sy = end[3] + round(cfg["h2"] * 1.3)

    room = x + sw - box[2] - round(cfg["h1"] * 0.2)
    n = min(cfg["nestiy"], room, sub_y - y - round(cfg["h2"] * 0.2))
    pic = pose(pose_name)
    pic.thumbnail((n, n), Image.LANCZOS)

    status_bar(raw, device, cfg["s"], dark)
    sh = round(H * sw / W)
    screen = rounded(raw.resize((sw, sh), Image.LANCZOS), cfg["radius"])
    shadow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle((x, sy + 24, x + sw, sy + sh + 24), radius=cfg["radius"], fill=(70, 50, 40, 150 if dark else 70))
    canvas = Image.alpha_composite(canvas, shadow.filter(ImageFilter.GaussianBlur(40)))
    ImageDraw.Draw(canvas).rounded_rectangle((x - 8, sy - 8, x + sw + 8, sy + sh + 8), radius=cfg["radius"] + 8, fill=(58, 72, 64) if dark else (255, 255, 255))
    canvas.alpha_composite(screen.crop((0, 0, sw, min(sh, H - sy))), (x, sy))
    canvas.alpha_composite(pic, (x + sw - pic.width, y + max(0, (sub_y - y - pic.height) // 2)))
    out = ROOT / "store" / cfg["out"] / f"{name}.png"
    out.parent.mkdir(parents=True, exist_ok=True)
    canvas.convert("RGB").save(out, optimize=True)


def play_art():
    icon = Image.open(ROOT / "assets/icon/coo_icon.png").convert("RGB")
    icon.resize((512, 512), Image.LANCZOS).save(ROOT / "store/play/app-icon-512.png")
    icon.resize((1024, 1024), Image.LANCZOS).save(ROOT / "store/appstore/app-icon-1024.png")
    W, H = 1024, 500
    art = Image.new("RGBA", (W, H))
    left, right = (255, 226, 214), (226, 242, 236)
    for px in range(W):
        t = px / (W - 1)
        ImageDraw.Draw(art).line((px, 0, px, H), fill=tuple(round(left[i] + (right[i] - left[i]) * t) for i in range(3)) + (255,))
    # The journey, left to right: planning, expecting, baby, toddler, school.
    row = [("coo-heart", 175), ("coo-egg", 195), ("coo-bottle", 225), ("coo-blocks", 205), ("coo-schoolbag", 195)]
    pics = []
    for name, h in row:
        p = pose(name)
        pics.append(p.resize((round(p.width * h / p.height), h), Image.LANCZOS))
    gap = 12
    px = (W - sum(p.width for p in pics) - gap * (len(pics) - 1)) // 2
    floor = 440
    for p in pics:
        sh = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        ImageDraw.Draw(sh).ellipse((px + p.width * 0.12, floor - 12, px + p.width * 0.88, floor + 12), fill=(90, 60, 50, 60))
        art = Image.alpha_composite(art, sh.filter(ImageFilter.GaussianBlur(7)))
        art.alpha_composite(p, (px, floor - p.height))
        px += p.width + gap
    d = ImageDraw.Draw(art)
    d.text((W // 2, 62), "Coo", font=font("800ExtraBold", 76), fill=GREEN, anchor="mt")
    d.text((W // 2, 148), "From first dream to first day of school", font=font("700Bold", 31), fill=INK, anchor="mt")
    art.convert("RGB").save(ROOT / "store/play/feature-graphic-1024x500.png")


if __name__ == "__main__":
    for device in DEVICES:
        for name in SHOTS:
            frame(device, name)
    play_art()
