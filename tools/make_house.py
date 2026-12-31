#!/usr/bin/env python3
"""Rumah (Tahap 3A) -> assets/sprites/house.png.
Jalankan dari akar proyek: python3 tools/make_house.py
Sel 96x96 px art, 1 px art = 2 px dunia. Titik (48,72) = posisi bangunan.
Dasar dinding di baris 85 (26 px dunia di bawah posisi). Cahaya dari kiri atas.
Gaya mengikuti referensi/acuan_gaya.png (digambar sendiri, tanpa potongan aset)."""
import random
from PIL import Image, ImageDraw
from make_tree import outline, rgb

W = H = 96
ramp = lambda s: [rgb(h) for h in s.split()]
INK = rgb("20140a")
ROOF = ramp("5a2418 8a3a22 ad5030 c96a3a e08c50")
WOOD = ramp("412e19 5d4123 824d26 a87139 c99a5a")
STONE = ramp("4a4636 70633a 8f8a6c b8b090 dcd4b0")
PLASTER = ramp("8f7650 b89c6c d6bd88 ead6a2 f6e8bc")
LEAF = ramp("1b2f29 2c472c 416a32 5f8a36 8fae45")
GLOW = ramp("6b3a1c b8702a e8a838 ffd66a fff0b0")
rng = random.Random(31)

im = Image.new("RGBA", (W, H))
g = ImageDraw.Draw(im)

def px(x, y, c):
    if 0 <= x < W and 0 <= y < H: im.putpixel((int(x), int(y)), c)
def rect(l, t, r, b, c): g.rectangle([l, t, r, b], fill=c)
def line(pts, c, w=1): g.line(pts, fill=c, width=w)
def mask(pts):
    m = Image.new("1", (W, H)); ImageDraw.Draw(m).polygon(pts, fill=1)
    a = m.load()
    return [(x, y) for y in range(H) for x in range(W) if a[x, y]]

def plaster(pts, shade_from=999):
    for x, y in mask(pts):
        n = 2 if x >= shade_from else 3
        r = rng.random()
        px(x, y, PLASTER[n - 1 if r < .05 else n + 1 if r > .97 else n])

def stones(l, t, r, b):
    rect(l, t, r, b, STONE[0])
    for j, y in enumerate(range(t, b + 1, 3)):
        x = l - (j % 2) * 3
        while x <= r:
            w = rng.choice((4, 5, 6))
            x0, x1, y1 = max(x, l), min(x + w - 2, r), min(y + 1, b)
            if x0 <= x1:
                n = rng.choice((2, 2, 3)) - (x > r - 10)
                rect(x0, y, x1, y1, STONE[n]); line([(x0, y), (x1, y)], STONE[n + 1])
            x += w

def beam(l, t, r, b):
    rect(l, t, r, b, WOOD[2])
    if r - l >= b - t: line([(l, t), (r, t)], WOOD[3]); line([(l, b), (r, b)], WOOD[0])
    else: line([(l, t), (l, b)], WOOD[3]); line([(r, t), (r, b)], WOOD[0])

# ---------- Sayap samping: gudang kayu bakar, atap papan ----------
for x in range(60, 83):                                   # dinding papan
    n = (x - 60) % 4
    line([(x, 58), (x, 82)], WOOD[0 if n == 3 else 2 if n == 0 else 1])
stones(60, 81, 82, 85)
rect(60, 62, 82, 65, WOOD[0])                             # bayangan atap
# jendela kecil
rect(66, 67, 76, 75, WOOD[0]); rect(67, 68, 75, 74, GLOW[1]); rect(68, 69, 74, 71, GLOW[2])
line([(71, 68), (71, 74)], WOOD[0]); line([(67, 71), (75, 71)], WOOD[0])
line([(65, 76), (77, 76)], WOOD[4]); line([(65, 77), (77, 77)], WOOD[1])
# atap papan miring ke depan
for x, y in mask([(56, 37), (84, 37), (88, 62), (56, 62)]):
    u = (x + (y - 37) * (1 if x < 70 else -1) // 14) % 5
    n = {0: 4, 1: 3, 2: 3, 3: 2, 4: 1}[u]
    if y in (48, 49): n = 0 if y == 48 else min(n + 1, 4)  # sambungan papan
    if x > 80: n = max(n - 1, 0)
    px(x, y, WOOD[n])
beam(56, 61, 88, 64); beam(56, 36, 84, 38)
for x in range(59, 87, 5): px(x, 62, WOOD[4]); px(x, 40, WOOD[0])

# ---------- Badan utama: plester berangka kayu di atas batu ----------
plaster([(14, 54), (62, 54), (62, 80), (14, 80)], 52)
stones(13, 78, 63, 85)
rect(14, 55, 62, 58, PLASTER[1])                          # teduh bawah atap
beam(14, 54, 62, 56)
for x in (14, 40, 59): beam(x, 56, x + 3, 79)
beam(17, 77, 59, 78)

# pintu lengkung dengan bingkai batu
g.pieslice([20, 57, 37, 74], 180, 360, fill=STONE[3]); rect(20, 65, 37, 83, STONE[2])
for y in range(66, 84, 4): line([(20, y), (37, y)], STONE[0])
line([(20, 65), (20, 83)], STONE[4]); line([(37, 65), (37, 83)], STONE[1])
g.pieslice([22, 59, 35, 72], 180, 360, fill=WOOD[0]); rect(22, 65, 35, 83, WOOD[0])
g.pieslice([23, 60, 34, 71], 180, 360, fill=WOOD[2])
for x in range(23, 35):
    n = (x - 23) % 4
    line([(x, 65), (x, 83)], WOOD[1 if n == 3 else 3 if n == 0 else 2])
for y in (68, 78): line([(23, y), (34, y)], INK); px(24, y, STONE[3]); px(26, y, STONE[3])
px(32, 74, GLOW[3]); px(32, 75, GLOW[1])
rect(19, 84, 39, 86, STONE[3]); line([(19, 84), (39, 84)], STONE[4])
rect(17, 87, 41, 88, STONE[2]); line([(17, 87), (41, 87)], STONE[3])
# lentera di samping pintu
line([(40, 63), (43, 63)], INK); rect(41, 64, 44, 69, INK); rect(42, 65, 43, 68, GLOW[3]); px(42, 65, GLOW[4])

# jendela berdaun jendela hijau dan kotak bunga
rect(46, 61, 56, 71, WOOD[0]); rect(47, 62, 55, 70, GLOW[2]); rect(48, 63, 50, 65, GLOW[4])
line([(51, 62), (51, 70)], WOOD[1]); line([(47, 66), (55, 66)], WOOD[1])
for x0 in (43, 57):
    rect(x0, 61, x0 + 2, 71, LEAF[2]); line([(x0, 61), (x0, 71)], LEAF[3])
    for y in (63, 66, 69): line([(x0, y), (x0 + 2, y)], LEAF[1])
rect(44, 73, 58, 76, WOOD[2]); line([(44, 73), (58, 73)], WOOD[3]); line([(44, 76), (58, 76)], WOOD[0])
for x in range(45, 58):
    px(x, 72, LEAF[3 if x % 2 else 2]); 
    if x % 2: px(x, 71, LEAF[4])
for x, c in ((46, "d9483b"), (49, "ffd34e"), (52, "f08aa0"), (55, "d9483b")):
    px(x, 71, rgb(c)); px(x + 1, 71, rgb(c)); px(x, 70, rgb("fff0b0"))

# ---------- Atap genteng pelana (muka segitiga menghadap depan) ----------
# muka segitiga plester
plaster([(13, 56), (38, 31), (63, 56)], 46)
beam(14, 53, 62, 56)
beam(36, 33, 39, 40)
line([(22, 53), (35, 42)], WOOD[2], 2); line([(54, 53), (41, 42)], WOOD[1], 2)
# jendela bundar
g.ellipse([31, 40, 45, 52], fill=STONE[2]); g.ellipse([31, 40, 44, 51], fill=STONE[3])
g.ellipse([33, 42, 42, 50], fill=WOOD[0]); g.ellipse([34, 43, 41, 49], fill=GLOW[2])
line([(37, 43), (37, 49)], WOOD[0]); line([(34, 46), (41, 46)], WOOD[0]); px(35, 44, GLOW[4])

def slope(pts, sign, base):
    # u: turun dari bubungan ke tepi; v: sepanjang bubungan (genteng lengkung)
    for x, y in mask(pts):
        u = (38 - x) * sign
        v = y - u
        row = (u + 40) // 6
        k, c = (u + 40) % 6, (v + (row % 2) * 2 + 80) % 5
        n = base + (1 if c == 1 else 0) - (1 if c == 4 else 0)
        if k == 5: n = base - 2 if c not in (1, 2) else base - 1   # bibir genteng
        elif k == 0: n = base - 1
        elif k == 4 and c in (1, 2): n += 1
        if rng.random() < .025: n += rng.choice((-1, 1))
        px(x, y, ROOF[max(0, min(4, n))])

slope([(8, 58), (38, 28), (38, 5), (8, 35)], 1, 3)
slope([(68, 58), (38, 28), (38, 5), (68, 35)], -1, 2)
# tepi atap depan (lisplang) dan bubungan
for dx, c in ((0, WOOD[3]), (1, WOOD[2]), (2, WOOD[0])):
    line([(8, 58 + dx), (38, 28 + dx)], c)
    line([(38, 28 + dx), (68, 58 + dx)], c if dx == 2 else WOOD[2 - dx])
line([(8, 35), (38, 5)], ROOF[4]); line([(38, 5), (68, 35)], ROOF[1])
line([(8, 35), (8, 57)], ROOF[4]); line([(68, 35), (68, 57)], ROOF[0])
for y in range(5, 29):
    n = (y - 5) % 5
    rect(36, y, 40, y, ROOF[4 if n == 0 else 3 if n < 4 else 1]); px(36, y, ROOF[2]); px(40, y, ROOF[1])
    px(41, y, ROOF[0])
rect(35, 27, 41, 29, WOOD[2]); line([(35, 27), (41, 27)], WOOD[4])
# lumut kecil di atap
for x, y in ((13, 50), (15, 49), (14, 51), (62, 36), (63, 38)): px(x, y, LEAF[3]); px(x + 1, y, LEAF[2])

# ---------- Cerobong batu ----------
rect(50, 12, 60, 31, STONE[0]); stones(51, 13, 59, 30)
rect(48, 9, 62, 13, STONE[2]); line([(48, 9), (62, 9)], STONE[4]); line([(48, 13), (62, 13)], STONE[0])
rect(51, 10, 59, 11, INK)
line([(50, 31), (60, 31)], ROOF[0]); line([(52, 32), (62, 32)], ROOF[0])

# ---------- Kanopi kecil di atas pintu ----------
for x, y in mask([(20, 55), (37, 55), (41, 61), (16, 61)]):
    c = x % 4
    px(x, y, ROOF[3 if c == 1 else 1 if c == 3 else 2])
line([(20, 55), (37, 55)], ROOF[4]); line([(16, 61), (41, 61)], ROOF[0])
line([(18, 62), (18, 66)], WOOD[0]); line([(39, 62), (39, 63)], WOOD[0])

# ---------- Benda pendukung ----------
def barrel(x, y):
    rect(x + 1, y, x + 9, y + 14, WOOD[2]); rect(x, y + 3, x + 10, y + 11, WOOD[2])
    line([(x + 2, y + 1), (x + 2, y + 13)], WOOD[3]); line([(x + 8, y + 2), (x + 8, y + 13)], WOOD[1])
    line([(x + 5, y + 1), (x + 5, y + 13)], WOOD[1])
    for yy in (y + 3, y + 11): line([(x, yy), (x + 10, yy)], STONE[1]); px(x + 2, yy, STONE[3])
    g.ellipse([x + 1, y - 2, x + 9, y + 2], fill=WOOD[0]); g.ellipse([x + 2, y - 1, x + 8, y + 1], fill=rgb("3f7482"))
    px(x + 4, y, rgb("cfe3cf"))

def log(x, y):
    g.ellipse([x, y, x + 5, y + 5], fill=WOOD[0]); g.ellipse([x + 1, y + 1, x + 4, y + 4], fill=WOOD[4])
    rect(x + 2, y + 2, x + 3, y + 3, WOOD[3])

barrel(7, 73)
for x, y in ((65, 83), (71, 83), (77, 83), (68, 79), (74, 79), (71, 75)): log(x, y)
# pot tanaman
rect(55, 83, 61, 87, ROOF[2]); line([(55, 83), (61, 83)], ROOF[4]); line([(60, 84), (60, 87)], ROOF[1])
for x, y in ((55, 80), (58, 79), (60, 81), (57, 81)): g.ellipse([x - 1, y - 1, x + 2, y + 2], fill=LEAF[3]); px(x, y - 1, LEAF[4])
# rumput di kaki dinding
for x in (11, 15, 43, 47, 51, 63, 84):
    px(x, 86, LEAF[3]); px(x + 1, 85, LEAF[4]); px(x + 1, 86, LEAF[2]); px(x + 2, 86, LEAF[3])

im = outline(im, INK)

# Bayangan lembut tiga lapis, sedikit ke kanan, di bawah gambar.
shadow = Image.new("RGBA", (W, H))
for grow, a in ((3, 30), (1, 34), (0, 30)):
    layer = Image.new("RGBA", (W, H))
    ImageDraw.Draw(layer).polygon([(12 - grow, 83), (80, 56 - grow), (90 + grow, 64), (93 + grow, 82),
        (86 + grow, 88 + grow), (16 - grow, 88 + grow)], fill=(28, 36, 20, a))
    shadow.alpha_composite(layer)
shadow.alpha_composite(im)
shadow.save("assets/sprites/house.png")
print("assets/sprites/house.png", shadow.getbbox())
