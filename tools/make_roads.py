#!/usr/bin/env python3
"""Potongan jalan tanah dan batu -> assets/sprites/road_pieces.png.
Abu-abu + alfa: 255 = warna penuh, lebih kecil = lebih gelap. Warna diberikan game.
Bukan ubin: scripts/world/road.gd menyebar potongan ini satu per satu mengikuti jalan.
Posisi tiap baris harus sama dengan konstanta di road.gd."""
import random
from PIL import Image

rng = random.Random(1101)
sheet = Image.new("RGBA", (192, 108))

def put(x, y, v): sheet.putpixel((x, y), (v, v, v, 255))

def blob(w, h, lobes, ragged):
    """Bentuk tak beraturan dalam kotak w x h: gabungan beberapa lonjong bertepi gerigi."""
    parts = []
    for i in range(lobes):
        rx, ry = rng.uniform(w * .22, w * .36), rng.uniform(h * .22, h * .36)
        cx = w / 2 + (0 if i == 0 else rng.uniform(-1, 1) * (w / 2 - rx - 1))
        cy = h / 2 + (0 if i == 0 else rng.uniform(-1, 1) * (h / 2 - ry - 1))
        parts.append((cx, cy, rx, ry))
    mask = set()
    for y in range(h):
        for x in range(w):
            d = min(((x + .5 - cx) / rx) ** 2 + ((y + .5 - cy) / ry) ** 2 for cx, cy, rx, ry in parts)
            if d < .85 or (d < 1.35 and rng.random() < ragged): mask.add((x, y))
    return mask

def stone(ox, oy, w, h, body=226, top=255, low=168, speck=0):
    """Batu pipih: sudut terpotong acak, sorot kiri atas, bayangan kanan bawah."""
    cut = [rng.randint(1, 3) for _ in range(4)]  # kiri atas, kanan atas, kiri bawah, kanan bawah
    mask = set()
    for y in range(h):
        for x in range(w):
            corners = [x + y, (w - 1 - x) + y, x + (h - 1 - y), (w - 1 - x) + (h - 1 - y)]
            if all(c >= k for c, k in zip(corners, cut)): mask.add((x, y))
    for x, y in mask:
        v = body
        if (x, y - 1) not in mask or (x - 1, y) not in mask: v = top
        if (x, y + 1) not in mask or (x + 1, y) not in mask: v = low
        elif v == body and rng.random() < speck: v = body - 24
        put(ox + x, oy + y, v)

# y=0: 8 rumpun tepi 16x14; y=14: helai gelapnya; y=28: helai terangnya.
for i in range(8):
    mask = blob(16, 14, 4, .45)
    for x, y in mask: put(i * 16 + x, y, 255)
    inner = sorted(p for p in mask if 1 < p[0] < 14 and 2 < p[1] < 12)
    for x, y in rng.sample(inner, 4):  # helai bentuk V
        for dx, dy in ((0, 0), (-1, -1), (1, -1)): put(i * 16 + x + dx, 14 + y + dy, 255)
    # helai terang mencuat di bibir atas rumpun
    tops = sorted((x, min(y for a, y in mask if a == x)) for x in {p[0] for p in mask})
    for x, y in rng.sample(tops, 5):
        for k in range(rng.randint(1, 2)):
            if y - k >= 0: put(i * 16 + x, 28 + y - k, 255)

# y=42: 8 bercak tanah 24x16.
for i in range(8):
    for x, y in blob(24, 16, 5, .3): put(i * 24 + x, 42 + y, 255)

# y=58: 12 batu jalan 12x10.
for i in range(12):
    stone(i * 12, 58, rng.randint(10, 11), rng.randint(8, 9), speck=.06)

# y=68: 8 kerikil 8x8 (bayangan 1 px di bawah).
for i in range(8):
    w, h = rng.randint(3, 6), rng.randint(3, 4)
    mask = {(x, y) for y in range(h) for x in range(w) if not (x in (0, w - 1) and y in (0, h - 1))}
    for x, y in mask: put(i * 8 + 1 + x, 68 + 2 + y, 140)  # bayangan
    for x, y in mask: put(i * 8 + x, 68 + 1 + y, 255 if y == 0 else 220 if y < h - 1 else 184)

# y=76: 4 batu pipih besar 16x12.
for i in range(4):
    stone(i * 16, 76, rng.randint(11, 15), rng.randint(8, 11), body=240, top=255, low=190, speck=.08)

# y=88: 6 kumpulan butiran 16x12; y=100: 4 retakan 16x8.
for i in range(6):
    for _ in range(rng.randint(5, 9)):
        x, y = rng.randint(1, 13), rng.randint(1, 10)
        put(i * 16 + x, 88 + y, 255)
        if rng.random() < .6: put(i * 16 + x + 1, 88 + y, 255)
for i in range(4):
    x, y = 1, rng.randint(2, 5)
    while x < rng.randint(9, 15):
        put(i * 16 + x, 100 + y, 255)
        x += 1
        y = max(0, min(7, y + rng.choice((-1, 0, 0, 1))))

sheet.save("assets/sprites/road_pieces.png")
