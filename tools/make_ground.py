#!/usr/bin/env python3
"""Tekstur tanah (abu-abu/putih, diwarnai game) dan hiasan tanah.
Rumput bukan ubin: ground_grass.png berisi potongan yang disebar acak oleh scripts/world/ground.gd."""
import random
from PIL import Image, ImageDraw
N = 128

def tile(name, base, paint, seed):
    random.seed(seed)
    im = Image.new("L", (N, N), base)
    def put(x, y, v): im.putpixel((x % N, y % N), max(0, min(255, v)))
    def blob(x, y, rx, ry, v):
        for j in range(-ry, ry + 1):
            for i in range(-rx, rx + 1):
                if (i / (rx + .3)) ** 2 + (j / (ry + .3)) ** 2 <= 1: put(x + i, y + j, v)
    paint(put, blob, lambda: (random.randrange(N), random.randrange(N)))
    im.resize((N * 2, N * 2), Image.NEAREST).convert("RGB").save(f"assets/sprites/ground_{name}.png")

def rock(put, blob, at):
    for _ in range(70): x, y = at(); blob(x, y, random.randint(3, 9), random.randint(2, 6), random.choice([206, 240]))
    for _ in range(110):
        x, y = at(); rx = random.randint(1, 3)
        blob(x + 1, y + 1, rx, 1, 168); blob(x, y, rx, 1, 250)
    for _ in range(18):
        x, y = at()
        for _ in range(random.randint(8, 18)):
            put(x, y, 165); put(x, y + 1, 245); x += 1; y += random.choice([-1, 0, 0, 1])

def dirt(put, blob, at):
    for _ in range(80): x, y = at(); blob(x, y, random.randint(2, 7), random.randint(1, 4), random.choice([216, 242]))
    for _ in range(600): x, y = at(); put(x, y, random.choice([190, 205, 255]))
    for _ in range(60): x, y = at(); blob(x + 1, y + 1, 1, 1, 175); blob(x, y, 1, 1, 255)

def cobble(put, blob, at):
    for x, y in [(i, j) for j in range(0, N, 1) for i in range(0, N, 1)]:
        row = y // 10; cx = (x + (row % 2) * 8) % 16; cy = y % 10
        edge = cx in (0, 15) and cy in (0, 1, 9) or cx == 0 or cy == 0
        put(x, y, 165 if edge else 255 if cy == 1 or cx == 1 else 205 if cy == 9 or cx == 15 else 232 - (row * 7 + (x + (row % 2) * 8) // 16 * 13) % 3 * 10)

def water(put, blob, at):
    for _ in range(50): x, y = at(); blob(x, y, random.randint(6, 14), random.randint(1, 3), 215)
    for _ in range(70):
        x, y = at()
        for i in range(random.randint(4, 11)): put(x + i, y - (1 if 2 < i < 7 else 0), 255)

for args in (("rock", 222, rock, 2), ("dirt", 228, dirt, 3),
             ("cobble", 230, cobble, 4), ("water", 232, water, 5)):
    tile(*args)

# ---------- Potongan rumput (putih + alfa, warna diberikan game) ----------
# Baris 0: bagian gelap 8 rumpun (16x16); baris 1: bagian terang rumpun yang sama.
# Di bawahnya 6 bercak 64x48 bertepi bergerigi (2 kolom x 3 baris).
def grass_atlas():
    rng = random.Random(11)
    im = Image.new("RGBA", (128, 176))
    def put(x, y): im.putpixel((x, y), (255, 255, 255, 255))
    # (x, y) relatif; d = gelap, l = terang
    shapes = [
        ["d...d", "dl.ld", ".dld.", "..d.."],
        ["..l..", "l.d.l", "d.d.d", ".ddd."],
        [".l...l.", "ld..ld.", ".d.ld..", "..dd..."],
        ["ll.ll", "lldll", "ddldd", "..d.."],      # semanggi
        ["l...", "d.l.", "..d."],
        ["...l.....", "l..d...l.", "d..d.l.d.", ".d.d.d.d.", "..ddddd.."],
        [".ll.....", "lld..ll.", ".d..lld.", ".....d.."],  # semanggi ganda
        ["d.....", "......", "....d.", ".d...."],   # bintik
    ]
    # Tiap sel berisi 2-3 rumpun berbeda supaya padat tanpa menambah panggilan gambar.
    for i in range(8):
        parts = [(i, 0, 1), ((i + 3) % 8, 7, 10)]
        if i % 2 == 0: parts.append((4 if i % 4 else 7, 10, 2))
        for k, px, py in parts:
            for y, row in enumerate(shapes[k]):
                for x, c in enumerate(row):
                    if c != "." and px + x < 16 and py + y < 16: put(i * 16 + px + x, py + y + (16 if c == "l" else 0))
    for n in range(6):
        ox, oy = (n % 2) * 64, 32 + (n // 2) * 48
        lobes = [(32 + rng.randint(-14, 14), 24 + rng.randint(-8, 8), rng.randint(9, 17), rng.randint(6, 12)) for _ in range(6)]
        for y in range(48):
            for x in range(64):
                d = min(((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 for cx, cy, rx, ry in lobes)
                if d < 0.8 or (d < 1.25 and rng.random() < 0.3): put(ox + x, oy + y)
    im.save("assets/sprites/ground_grass.png")
grass_atlas()

# ---------- Hiasan 16x16: rumput(2, abu-abu), bunga(3), kerikil(2), jamur, ranting, serpih kristal ----------
INK = (40, 34, 38, 255)
sheet = Image.new("RGBA", (16 * 10, 16))
def deco(i, fn):
    c = Image.new("RGBA", (16, 16)); fn(ImageDraw.Draw(c)); sheet.paste(c, (i * 16, 0))
def tuft(n):
    def f(g):
        for k in range(n):
            x = 8 - n + k * 2
            g.line([8, 14, x, 6 + k % 3 * 2], fill=(255, 255, 255, 255) if k % 2 else (185, 185, 185, 255))
    return f
def flower(col):
    def f(g):
        for x, y in ((5, 7), (11, 10), (8, 4)):
            g.line([x, y, x, y + 4], fill=(60, 120, 50, 255))
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)): g.point((x + dx, y + dy), fill=col)
            g.point((x, y), fill=(255, 210, 60, 255))
    return f
def pebble(pts):
    def f(g):
        for x, y, r in pts:
            g.ellipse([x - r, y - r + 1, x + r, y + r], fill=(128, 126, 134, 255), outline=INK)
            g.line([x - r + 1, y - r + 2, x, y - r + 2], fill=(208, 206, 210, 255))
    return f
def shroom(g):
    g.rectangle([7, 9, 9, 13], fill=(238, 228, 208, 255)); g.chord([3, 4, 13, 14], 180, 360, fill=(214, 70, 54, 255), outline=INK)
    g.point((6, 7), fill=(255, 255, 255, 255)); g.point((10, 6), fill=(255, 255, 255, 255))
def twig(g):
    g.line([2, 11, 13, 7], fill=(110, 76, 46, 255), width=2); g.line([7, 9, 9, 5], fill=(110, 76, 46, 255))
def shard(g):
    g.polygon([(5, 14), (7, 4), (10, 14)], fill=(150, 210, 250, 255), outline=INK)
    g.polygon([(9, 14), (13, 8), (13, 14)], fill=(110, 160, 220, 255), outline=INK)
for i, fn in enumerate([tuft(4), tuft(6), flower((245, 245, 250, 255)), flower((240, 190, 60, 255)), flower((226, 120, 200, 255)),
                        pebble([(8, 10, 4)]), pebble([(4, 11, 2), (10, 8, 3), (12, 13, 2)]), shroom, twig, shard]):
    deco(i, fn)
sheet.save("assets/sprites/ground_deco.png")
