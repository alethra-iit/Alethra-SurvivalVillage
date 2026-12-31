#!/usr/bin/env python3
"""Gudang besar -> assets/sprites/warehouse.png.
Jalankan dari akar proyek: python3 tools/make_warehouse.py
Sel dan titik sama dengan Rumah (96x96, titik (48,72), dasar dinding baris 85).
Lumbung lebar beratap genteng perisai (bubungan mendatar, beda dari rumah berpelana),
loteng muat berkatrol, pintu ganda berpalang besi, tong, peti, dan karung.
Digambar sendiri mengikuti gaya referensi/acuan_gaya.png."""
from contextlib import contextmanager
from house_parts import *
from PIL import Image, ImageDraw

TILE = ramp("5a2418 8a3a22 ad5030 c96a3a e08c50")
IRON = ramp("201c1c 37332f 57524a 8a8474 bdb6a0")


@contextmanager
def layer(h):
    """Benda depan digambar di lapisan sendiri supaya punya outline terhadap dinding."""
    base = h.im
    h.im = Image.new("RGBA", (W, H)); h.g = ImageDraw.Draw(h.im)
    yield
    base.alpha_composite(outline(h.im, INK))
    h.im = base; h.g = ImageDraw.Draw(base)


def tiles(h, pts, base):
    """Genteng berbaris mendatar: tiap baris 5 px, bibir bawah terang lalu garis bayang."""
    for x, y in h.mask(pts):
        row, k = y // 5, y % 5
        c = (x + (row % 2) * 3) % 6
        n = base + (1 if c == 1 else 0) - (1 if c == 5 else 0)
        if k == 4: n = base - 2 if c in (0, 5) else base - 1
        elif k == 3 and c in (1, 2, 3): n += 1
        elif k == 0: n -= 1
        if h.rng.random() < .03: n += h.rng.choice((-1, 1))
        h.px(x, y, TILE[max(0, min(4, n))])


def planks(h, l, t, r, b, shade_from=999):
    for x in range(l, r + 1):
        n = (x - l) % 5
        tone = 1 if n == 4 else 3 if n == 0 else 2
        if x >= shade_from: tone -= 1
        h.line([(x, t), (x, b)], WOOD[max(0, tone)])
    for _ in range((r - l) // 3):
        h.px(h.rng.randint(l, r), h.rng.randint(t, b), WOOD[1])


def warehouse():
    h = House(131)
    rect, line, px = h.rect, h.line, h.px

    # ---- dinding papan di atas fondasi batu ----
    planks(h, 10, 52, 86, 78, 74)
    h.stones(9, 76, 87, 85, 5, (6, 7, 8))
    for x in (9, 26, 67, 83): h.beam(x, 54, x + 3, 77)
    line([(13, 63), (25, 75)], WOOD[3], 2); line([(71, 75), (82, 63)], WOOD[1], 2)
    for x in (15, 72):  # lubang angin berjeruji
        rect(x, 58, x + 8, 65, STONE[3]); rect(x + 1, 59, x + 7, 64, INK)
        for xx in range(x + 2, x + 8, 2): line([(xx, 59), (xx, 64)], IRON[3])
        line([(x, 66), (x + 8, 66)], STONE[4])
    rect(10, 54, 86, 57, WOOD[0])  # bayangan di bawah tepi atap

    # ---- pintu ganda ----
    rect(31, 56, 65, 85, STONE[2]); rect(31, 56, 65, 59, STONE[3]); line([(31, 56), (65, 56)], STONE[4])
    line([(31, 57), (31, 85)], STONE[4]); line([(65, 57), (65, 85)], STONE[1])
    for y in range(64, 84, 6): line([(31, y), (33, y)], STONE[0]); line([(63, y), (65, y)], STONE[0])
    rect(34, 60, 62, 84, INK)
    for l, r, lit in ((35, 47, 1), (49, 61, 0)):
        planks(h, l, 61, r, 83, 999 if lit else l)
        line([(l + 1, 82), (r - 1, 63)], WOOD[0], 2); line([(l + 1, 81), (r - 1, 62)], WOOD[4])
        for y in (63, 80):
            rect(l, y, r, y + 1, IRON[1]); line([(l, y), (r, y)], IRON[3])
    for x in (45, 51):
        rect(x, 71, x + 1, 74, GLOW[2]); px(x, 71, GLOW[4])
    # titian papan
    h.g.polygon([(34, 85), (62, 85), (66, 91), (30, 91)], fill=WOOD[3])
    for y in (87, 89): line([(32, y), (64, y)], WOOD[1])
    line([(34, 85), (62, 85)], WOOD[4])

    # ---- atap perisai ----
    tiles(h, [(3, 55), (19, 26), (30, 26), (30, 55)], 3)
    tiles(h, [(19, 26), (77, 26), (93, 55), (3, 55)], 2)
    tiles(h, [(3, 55), (19, 26), (25, 55)], 3)
    tiles(h, [(71, 55), (77, 26), (93, 55)], 1)
    line([(19, 26), (3, 55)], TILE[4], 2); line([(77, 26), (93, 55)], TILE[0], 2)
    line([(19, 27), (25, 54)], TILE[4]); line([(77, 27), (71, 54)], TILE[0])
    rect(18, 23, 78, 27, TILE[2]); line([(18, 23), (78, 23)], TILE[4]); line([(18, 27), (78, 27)], TILE[0])
    for x in range(22, 77, 6): line([(x, 24), (x, 26)], TILE[1]); px(x + 1, 24, TILE[4])
    for x in (16, 77):
        rect(x, 20, x + 3, 27, WOOD[2]); line([(x, 20), (x, 27)], WOOD[4]); rect(x, 18, x + 3, 19, GLOW[2])
    rect(3, 55, 93, 57, WOOD[2]); line([(3, 55), (93, 55)], WOOD[4]); line([(3, 57), (93, 57)], WOOD[0])
    for x in range(8, 92, 8): px(x, 56, WOOD[0])

    # ---- loteng muat ----
    with layer(h):
        planks(h, 36, 31, 60, 54, 55)
        h.g.polygon([(36, 32), (48, 19), (60, 32)], fill=WOOD[2])
        for x in (36, 57): h.beam(x, 31, x + 3, 54)
        h.beam(36, 52, 60, 55)
        # pintu loteng terbuka, karung di dalam
        rect(41, 35, 55, 51, WOOD[0]); rect(42, 36, 54, 50, rgb("2a1a10"))
        for x, y in ((42, 43), (47, 45)):
            h.g.ellipse([x, y, x + 7, y + 7], fill=PLASTER[1]); h.g.ellipse([x + 1, y + 1, x + 4, y + 4], fill=PLASTER[2])
        line([(41, 34), (55, 34)], WOOD[4])
    with layer(h):  # atap kecil loteng
        h.tile_slope([(31, 34), (48, 17), (48, 9), (31, 26)], 1, 3, TILE, 48)
        h.tile_slope([(65, 34), (48, 17), (48, 9), (65, 26)], -1, 2, TILE, 48)
        line([(31, 33), (48, 16)], WOOD[4], 2); line([(48, 16), (65, 33)], WOOD[1], 2)
        line([(31, 26), (48, 9)], TILE[4]); line([(48, 9), (65, 26)], TILE[1])
    with layer(h):  # papan lambang peti
        h.g.ellipse([42, 19, 54, 30], fill=WOOD[3]); h.g.ellipse([43, 20, 53, 29], fill=PLASTER[4])
        rect(45, 22, 51, 27, WOOD[2]); line([(45, 22), (51, 22)], WOOD[4]); line([(45, 23), (51, 27)], WOOD[0])
    with layer(h):  # balok katrol, tali, dan peti tergantung
        rect(53, 33, 66, 35, WOOD[3]); line([(53, 33), (66, 33)], WOOD[4]); line([(53, 35), (66, 35)], WOOD[0])
        h.g.ellipse([61, 35, 66, 40], fill=IRON[2]); px(63, 37, IRON[4])
        line([(63, 40), (63, 45)], PLASTER[3]); line([(63, 44), (59, 48)], PLASTER[2]); line([(63, 44), (68, 48)], PLASTER[2])
        h.crate(58, 48, 11, 9)

    # ---- benda di depan ----
    with layer(h):
        h.barrel(8, 68, water=False)
    with layer(h):
        h.barrel(3, 77, water=False)
    with layer(h):
        h.barrel(17, 76, water=False)
    with layer(h):
        h.crate(73, 68, 12, 10)
    with layer(h):
        h.crate(67, 79, 13, 11)
    with layer(h):
        h.sack(82, 77)
    with layer(h):
        h.sack(78, 80)
    h.grass((29, 65))
    h.save("warehouse", (7, 89))


warehouse()
