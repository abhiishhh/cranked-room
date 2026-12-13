import math
import os
import random
import struct
import wave

from PIL import Image

from sprites import *

HERE = os.path.dirname(os.path.abspath(__file__))
ASSETS = os.path.join(HERE, "..", "assets")


def out(*parts):
    path = os.path.join(ASSETS, *parts)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    return path


def hex_to_rgba(h):
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (255,)


def draw_frame(rows, palette):
    """Half sprite rows -> full mirrored 12x12 image."""
    half = len(rows[0])
    img = Image.new("RGBA", (half * 2, len(rows)), (0, 0, 0, 0))
    for y, row in enumerate(rows):
        for x, ch in enumerate(row):
            if ch == ".":
                continue
            colour = hex_to_rgba(palette[ch])
            img.putpixel((x, y), colour)
            img.putpixel((half * 2 - 1 - x, y), colour)
    return img


def make_sheet(frames, palette, name):
    imgs = [draw_frame(f, palette) for f in frames]
    sheet = Image.new("RGBA", (sum(i.width for i in imgs), imgs[0].height), (0, 0, 0, 0))
    x = 0
    for i in imgs:
        sheet.paste(i, (x, 0))
        x += i.width
    sheet.save(out("sprites", name))


make_sheet([HERO_A, HERO_B], HERO_PAL, "hero.png")
make_sheet([GRUNT_A, GRUNT_B], GRUNT_PAL, "grunt.png")
make_sheet([BAT_A, BAT_B], BAT_PAL, "bat.png")
make_sheet([BRUTE_A, BRUTE_B], BRUTE_PAL, "brute.png")

BULLET = ["..y..", ".yoy.", "yowoy", ".yoy.", "..y.."]
bullet_pal = {"y": "ffd23f", "o": "ff7a1a", "w": "ffffff"}
b = Image.new("RGBA", (5, 5), (0, 0, 0, 0))
for y, row in enumerate(BULLET):
    for x, ch in enumerate(row):
        if ch != ".":
            b.putpixel((x, y), hex_to_rgba(bullet_pal[ch]))
b.save(out("sprites", "bullet.png"))

icons = Image.new("RGBA", (16, 8), (0, 0, 0, 0))
for ox, rows in ((0, SKULL), (8, BOLT)):
    for y, row in enumerate(rows):
        for x, ch in enumerate(row):
            if ch == "#":
                icons.putpixel((ox + x, y), (255, 255, 255, 255))
icons.save(out("sprites", "icons.png"))

sheet = Image.new("RGBA", (12 * len(ABILITY_ICONS), 12), (0, 0, 0, 0))
for i, rows in enumerate(ABILITY_ICONS):
    for y, row in enumerate(rows):
        for x, ch in enumerate(row):
            if ch != ".":
                sheet.putpixel((i * 12 + x, y), hex_to_rgba(ICON_PAL[ch]))
sheet.save(out("sprites", "abilities.png"))


CHARS = " ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789.:!?/-+',>=%"
font = Image.new("RGBA", (5 * len(CHARS), 7), (0, 0, 0, 0))
for i, ch in enumerate(CHARS):
    glyph = FONT.get(ch)
    if not glyph:
        continue
    for y, row in enumerate(glyph):
        for x, c in enumerate(row):
            if c == "#":
                font.putpixel((i * 5 + x, y), (255, 255, 255, 255))
font.save(out("fonts", "pixel_font.png"))


rng = random.Random(1234)
GW, GH = 320, 180
floor = Image.new("RGBA", (GW, GH), (0, 0, 0, 0))
walls = Image.new("RGBA", (GW, GH), (0, 0, 0, 0))
scan = Image.new("RGBA", (GW, GH), (0, 0, 0, 0))


def grey(v):
    v = max(0.0, min(1.0, v))
    c = int(v * 255)
    return (c, c, c, 255)


for y in range(24, 168):
    for x in range(16, 304):
        checker = ((x - 16) // 12 + (y - 24) // 12) % 2
        v = 0.40 if checker == 0 else 0.33
        n = rng.random()
        if n < 0.04:
            v += 0.08
        elif n < 0.08:
            v -= 0.06
        if (x - 16) % 12 == 0 or (y - 24) % 12 == 0:
            v -= 0.12
        floor.putpixel((x, y), grey(v))

for _ in range(26):
    cx, cy = rng.randint(18, 300), rng.randint(26, 164)
    for _ in range(rng.randint(3, 7)):
        floor.putpixel((min(max(cx, 16), 303), min(max(cy, 24), 167)), grey(0.14))
        cx += rng.randint(-1, 1)
        cy += 1

for y in range(16, 176):
    for x in range(8, 312):
        if 16 <= x < 304 and 24 <= y < 168:
            continue
        brick_row = (y - 16) // 4
        offset = 0 if brick_row % 2 == 0 else 4
        bx = (x + offset) % 8
        v = 0.62 + rng.random() * 0.10
        if (y - 16) % 4 == 0 or bx == 0:
            v = 0.28
        elif (y - 16) % 4 == 1:
            v += 0.10
        walls.putpixel((x, y), grey(v))

for y in range(GH):
    for x in range(GW):
        a = 0.07 if y % 2 == 1 else 0.0
        dx = (x - GW / 2) / (GW / 2)
        dy = (y - GH / 2) / (GH / 2)
        d = (dx * dx + dy * dy) * 0.5
        a += d * d * 0.5
        scan.putpixel((x, y), (0, 0, 0, int(min(a, 0.9) * 255)))

floor.save(out("room", "floor.png"))
walls.save(out("room", "walls.png"))
scan.save(out("room", "scanlines.png"))


RATE = 22050


def save_wav(name, samples):
    with wave.open(out("audio", name), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(b"".join(struct.pack("<h", int(max(-1, min(1, s)) * 32767)) for s in samples))


def sweep(f0, f1, dur, vol, kind):
    n = int(RATE * dur)
    phase = 0.0
    samples = []
    for i in range(n):
        p = i / n
        phase += (f0 + (f1 - f0) * p) / RATE
        if kind == "square":
            s = 1.0 if (phase % 1.0) < 0.5 else -1.0
        elif kind == "noise":
            s = rng.uniform(-1, 1)
        else:
            s = math.sin(phase * math.tau)
        samples.append(s * vol * (1 - p) ** 1.5)
    return samples


def music_loop():
    notes = [110, 110, 165, 110, 131, 110, 196, 147]
    per = int(RATE * 0.2)
    samples = []
    for k, f in enumerate(notes):
        phase = 0.0
        for i in range(per):
            p = i / per
            phase += f / RATE
            s = 1.0 if (phase % 1.0) < 0.5 else -1.0
            v = s * 0.22 * (1 - p) ** 0.7
            if k % 2 == 1 and p < 0.15:
                v += rng.uniform(-1, 1) * 0.25 * (1 - p / 0.15)
            samples.append(v)
    return samples


save_wav("dash.wav", sweep(500, 1200, 0.12, 0.35, "square"))
save_wav("kill.wav", sweep(700, 200, 0.12, 0.40, "square"))
save_wav("level_up.wav", sweep(200, 1400, 0.50, 0.40, "square"))
save_wav("die.wav", sweep(400, 40, 0.80, 0.50, "noise"))
save_wav("start.wav", sweep(300, 900, 0.20, 0.35, "sine"))
save_wav("music_loop.wav", music_loop())

print("done - assets written to", os.path.normpath(ASSETS))
