#!/usr/bin/env python3
"""Stasiun kerja besar (Tahap 3F) -> assets/sprites/blacksmith.png, kitchen.png.
Jalankan dari akar proyek: python3 tools/make_stations.py
Sel dan titik sama dengan Rumah (96x96, titik (48,72), dasar dinding baris 85).
Pandai Besi: tungku batu bercerobong tinggi, puputan, landasan, tong celup, rak senjata.
Dapur: pondok genteng berjendela saji, oven kubah, kuali di atas api, meja bahan.
Digambar sendiri mengikuti gaya referensi/acuan_gaya.png."""
import math
from contextlib import contextmanager
from house_parts import *
from PIL import Image, ImageDraw

STEEL = ramp("2c3034 4a5258 737e82 a8b2b0 dfe6dc")
COAL = ramp("120e0c 221c19 342c27 4a403a 6a5e54")
SLATE = ramp("261e1c 3d312c 57473d 746050 988068")
TILE = ramp("5a2418 8a3a22 ad5030 c96a3a e08c50")
CLAY = ramp("6e4a2c 9a6e42 bd9460 d8b47c eed39e")
FIRE = ramp("8a2a12 d0521a f08c28 ffc948 fff2a8")
BREAD = ramp("6a3a16 9c5a22 c8842e e8ae4a f8d680")
COPPER = ramp("4a2414 7a3c1c aa5c2a d0843c f0b468")


@contextmanager
def layer(h):
    """Benda depan digambar di lapisan sendiri supaya punya outline terhadap dinding."""
    base = h.im
    h.im = Image.new("RGBA", (W, H)); h.g = ImageDraw.Draw(h.im)
    yield
    base.alpha_composite(outline(h.im, INK))
    h.im = base; h.g = ImageDraw.Draw(base)


def arch(h, l, t, r, b, c):
    d = r - l
    h.g.pieslice([l, t, r, t + d], 180, 360, fill=c); h.rect(l, t + d // 2, r, b, c)


def flame(h, x, base, height, half):
    for k, c in ((1.0, FIRE[1]), (0.7, FIRE[2]), (0.45, FIRE[3]), (0.22, FIRE[4])):
        hh, w = height * k, max(1, half * k)
        h.g.polygon([(x - w, base), (x - w * .7, base - hh * .5), (x - w * .15, base - hh * .35),
                     (x, base - hh), (x + w * .45, base - hh * .45), (x + w, base - hh * .65),
                     (x + w, base)], fill=c)


def puffs(im, spots):
    """Asap lembut di belakang gambar (alpha rendah, tanpa outline)."""
    back = Image.new("RGBA", (W, H))
    for x, y, r, a in spots:
        one = Image.new("RGBA", (W, H)); g = ImageDraw.Draw(one)
        g.ellipse([x - r, y - r, x + r, y + r], fill=(214, 208, 190, a))
        g.ellipse([x - r + 1, y - r, x + r - 2, y + r - 3], fill=(240, 234, 214, a))
        back.alpha_composite(one)
    back.alpha_composite(im)
    return back


def finish(h, name, base, smoke):
    h.im = puffs(outline(h.im, INK), smoke)
    h.g = ImageDraw.Draw(h.im)
    h.save(name, base, outlined=True)


# ================================ Pandai Besi ================================
def blacksmith():
    h = House(83)
    rect, line, px = h.rect, h.line, h.px

    # ---- aula batu di kanan ----
    h.stones(40, 52, 84, 85, 4, (5, 7, 8))
    for x in (40, 81): h.beam(x, 54, x + 3, 84)
    h.door(48, 58, 64)
    h.window(70, 61, 8, 9, WOOD, flowers=False)
    rect(68, 72, 80, 73, STONE[4])
    # muka segitiga berpapan dengan lambang landasan
    for x, y in h.mask([(40, 56), (62, 33), (84, 56)]):
        n = (x - 40) % 5
        px(x, y, WOOD[0 if n == 4 else 2 if n == 0 else 1])
    h.beam(42, 53, 82, 56)
    h.tile_slope([(35, 57), (62, 29), (62, 12), (35, 40)], 1, 3, SLATE, 62)
    h.tile_slope([(91, 57), (62, 29), (62, 12), (91, 40)], -1, 2, SLATE, 62)
    for dx, c in ((0, WOOD[4]), (1, WOOD[3]), (2, WOOD[0])):
        line([(35, 57 + dx), (62, 29 + dx)], c); line([(62, 29 + dx), (91, 57 + dx)], WOOD[2 - dx])
    line([(35, 40), (62, 12)], SLATE[4]); line([(62, 12), (91, 40)], SLATE[1])
    for y in range(12, 30):
        n = (y - 12) % 5
        rect(60, y, 64, y, SLATE[4 if n == 0 else 3 if n < 4 else 0]); px(65, y, SLATE[0])
    with layer(h):  # papan lambang
        h.g.ellipse([54, 38, 70, 52], fill=WOOD[3]); h.g.ellipse([56, 40, 68, 50], fill=CLAY[4])
        rect(58, 43, 66, 44, STEEL[0]); px(57, 43, STEEL[0]); rect(60, 45, 63, 46, STEEL[1]); rect(59, 47, 65, 48, STEEL[0])
        line([(59, 43), (65, 43)], STEEL[2])

    # ---- tungku dan cerobong di kiri ----
    with layer(h):
        # cerobong bundar dari batu
        h.stones(17, 14, 35, 45, 4, (4, 5, 6))
        for x, y in h.mask([(17, 14), (21, 14), (21, 45), (17, 45)]): px(x, y, tuple(min(255, v + 22) for v in h.im.getpixel((x, y))[:3]) + (255,))
        for x, y in h.mask([(31, 14), (36, 14), (36, 45), (31, 45)]): px(x, y, tuple(int(v * .7) for v in h.im.getpixel((x, y))[:3]) + (255,))
        for y in (25, 37):
            rect(16, y, 36, y + 2, STEEL[1]); line([(16, y), (36, y)], STEEL[3])
        h.g.ellipse([14, 8, 38, 17], fill=STONE[2]); h.g.ellipse([14, 7, 38, 15], fill=STONE[3])
        line([(19, 8), (30, 7)], STONE[4])
        h.g.ellipse([19, 9, 33, 14], fill=COAL[0]); line([(23, 13), (29, 13)], FIRE[0]); px(26, 12, FIRE[1])
    with layer(h):
        # badan tungku: tudung mengerucut di atas dasar lebar
        h.g.polygon([(18, 43), (34, 43), (43, 59), (9, 59)], fill=STONE[2])
        for j, y in enumerate(range(45, 58, 4)):
            half = 8 + (y - 43) * 9 // 16
            line([(26 - half, y + 2), (26 + half, y + 2)], STONE[0])
            for x in range(26 - half + 2 + j % 2 * 3, 26 + half - 1, 6):
                line([(x, y - 1), (x, y + 1)], STONE[0]); line([(x + 1, y - 1), (x + 3, y - 1)], STONE[3])
        line([(18, 43), (9, 59)], STONE[4]); line([(34, 43), (43, 59)], STONE[1])
        h.stones(9, 59, 43, 85, 5, (6, 7, 8))
        rect(8, 57, 44, 60, STONE[3]); line([(8, 57), (44, 57)], STONE[4]); line([(8, 61), (44, 61)], STONE[0])
        # mulut tungku membara
        arch(h, 14, 62, 38, 79, STONE[4]); arch(h, 16, 64, 36, 79, COAL[0])
        for x in range(18, 35, 2):
            px(x, 76, FIRE[0]); px(x + 1, 77, FIRE[1])
        flame(h, 23, 78, 11, 5); flame(h, 30, 78, 8, 4)
        for x, y in ((18, 78), (21, 77), (27, 78), (33, 77), (34, 78)):
            rect(x, y, x + 1, y + 1, FIRE[2]); px(x, y, FIRE[4])
        rect(12, 79, 40, 81, STONE[3]); line([(12, 79), (40, 79)], FIRE[3]); line([(12, 81), (40, 81)], STONE[0])
    # pendar api di batu sekitar mulut
    for x, y in ((13, 70), (13, 73), (39, 68), (39, 74), (20, 83), (25, 82), (31, 83)):
        px(x, y, FIRE[0]); px(x, y + 1, FIRE[1])

    # ---- benda di depan ----
    with layer(h):  # puputan (bellows)
        h.g.polygon([(4, 66), (12, 70), (12, 75), (4, 80)], fill=COPPER[2])
        for y in (69, 73, 77): line([(5, y), (11, 72)], COPPER[0])
        line([(3, 65), (13, 70)], WOOD[3], 2); line([(3, 80), (13, 75)], WOOD[1], 2); rect(13, 72, 15, 73, STEEL[2])
    with layer(h):  # tumpukan arang
        h.g.polygon([(3, 90), (6, 84), (10, 81), (15, 83), (19, 90)], fill=COAL[1])
        for x, y in ((6, 86), (10, 83), (13, 86), (9, 88), (15, 88), (5, 88)):
            rect(x, y, x + 2, y + 1, COAL[3]); px(x, y, COAL[4])
    with layer(h):  # rak senjata
        for x in (69, 87): rect(x, 68, x + 1, 89, WOOD[2]); line([(x, 68), (x, 89)], WOOD[4])
        rect(68, 73, 89, 75, WOOD[3]); line([(68, 75), (89, 75)], WOOD[1])
        for x in (72, 77):   # pedang
            rect(x, 67, x + 1, 83, STEEL[3]); line([(x, 67), (x, 83)], STEEL[4]); px(x, 66, STEEL[4])
            rect(x - 2, 84, x + 3, 85, GLOW[2]); rect(x, 86, x + 1, 88, WOOD[1]); px(x, 89, GLOW[3])
        line([(82, 66), (82, 89)], WOOD[3], 2)                       # tombak
        h.g.polygon([(82, 60), (85, 66), (83, 68), (80, 66)], fill=STEEL[3]); line([(82, 61), (80, 66)], STEEL[4])
    with layer(h):  # perisai bersandar
        h.g.ellipse([80, 78, 91, 91], fill=STEEL[2]); h.g.ellipse([82, 80, 89, 89], fill=RED[2])
        h.g.arc([82, 80, 89, 89], 130, 310, fill=RED[4]); rect(84, 83, 86, 85, GLOW[3]); px(84, 83, GLOW[4])
    with layer(h):  # tong celup
        h.barrel(57, 75, water=True)
        line([(64, 68), (62, 75)], STEEL[3]); line([(66, 69), (63, 75)], STEEL[1])
    with layer(h):  # landasan di atas tunggul
        rect(36, 83, 48, 91, WOOD[2]); line([(36, 83), (36, 91)], WOOD[3]); line([(48, 83), (48, 91)], WOOD[0])
        for x in (39, 43, 46): line([(x, 85), (x, 90)], WOOD[1])
        h.g.ellipse([36, 81, 48, 85], fill=WOOD[4])
        h.g.polygon([(29, 74), (36, 73), (36, 77)], fill=STEEL[2])            # tanduk
        rect(35, 73, 51, 77, STEEL[2]); line([(30, 74), (51, 73)], STEEL[4]); line([(35, 77), (51, 77)], STEEL[0])
        rect(39, 78, 46, 80, STEEL[1]); rect(37, 81, 48, 82, STEEL[2]); line([(37, 81), (48, 81)], STEEL[3])
    with layer(h):  # besi membara
        rect(37, 71, 46, 72, FIRE[2]); line([(37, 71), (43, 71)], FIRE[4])
    with layer(h):  # palu bersandar di tunggul
        line([(50, 90), (53, 81)], WOOD[3], 2); rect(50, 78, 56, 81, STEEL[2]); line([(50, 78), (56, 78)], STEEL[4])
    for x, y, c in ((34, 68, FIRE[3]), (39, 66, FIRE[4]), (44, 68, FIRE[2]), (31, 71, FIRE[2]), (20, 4, FIRE[2]), (33, 2, FIRE[3])):
        px(x, y, c)
    h.grass((22, 27, 52, 66, 92))
    finish(h, "blacksmith", (8, 89), ((29, 6, 3, 120), (34, 4, 4, 90), (42, 3, 3, 55)))


# =================================== Dapur ===================================
def kitchen():
    h = House(97)
    rect, line, px = h.rect, h.line, h.px

    # ---- pondok di kiri ----
    h.plaster([(9, 50), (53, 50), (53, 80), (9, 80)], 47)
    h.stones(8, 78, 54, 85)
    rect(9, 55, 53, 57, PLASTER[1])
    for x in (9, 50): h.beam(x, 54, x + 3, 79)
    h.door(12, 58, 26)
    # jendela saji: bagian dalam dapur hangat, rak panci dan roti
    rect(29, 58, 49, 74, WOOD[0]); rect(30, 59, 48, 72, GLOW[0])
    rect(31, 66, 47, 72, GLOW[1]); line([(30, 65), (48, 65)], WOOD[2])
    for x, c in ((32, COPPER), (37, BLUE), (43, COPPER)):
        rect(x, 62, x + 3, 64, c[3]); line([(x, 62), (x + 3, 62)], c[4]); px(x + 3, 64, c[1])
    for x in (33, 39, 44):
        h.g.ellipse([x - 1, 69, x + 3, 73], fill=BREAD[2]); px(x, 70, BREAD[4])
    rect(27, 73, 51, 75, WOOD[3]); line([(27, 73), (51, 73)], WOOD[4]); line([(27, 76), (51, 76)], WOOD[0])
    # atap genteng pelana
    for x, y in h.mask([(8, 53), (31, 30), (54, 53)]):
        n = (x - 8) % 5
        px(x, y, WOOD[1 if n == 4 else 3 if n == 0 else 2])
    h.beam(9, 50, 53, 53)
    h.tile_slope([(3, 55), (31, 26), (31, 10), (3, 39)], 1, 3, TILE, 31)
    h.tile_slope([(59, 55), (31, 26), (31, 10), (59, 39)], -1, 2, TILE, 31)
    for dx, c in ((0, WOOD[4]), (1, WOOD[3]), (2, WOOD[0])):
        line([(3, 55 + dx), (31, 26 + dx)], c); line([(31, 26 + dx), (59, 55 + dx)], WOOD[2 - dx])
    line([(3, 39), (31, 10)], TILE[4]); line([(31, 10), (59, 39)], TILE[1])
    for y in range(10, 27):
        n = (y - 10) % 5
        rect(29, y, 33, y, TILE[4 if n == 0 else 3 if n < 4 else 1]); px(34, y, TILE[0])
    with layer(h):  # papan lambang panci
        h.g.ellipse([23, 35, 39, 49], fill=WOOD[3]); h.g.ellipse([25, 37, 37, 47], fill=CLAY[4])
        rect(28, 42, 34, 45, COAL[2]); line([(27, 41), (35, 41)], COAL[1]); line([(29, 45), (33, 45)], COAL[0])
        for x, y in ((29, 39), (30, 38), (33, 39), (32, 38)): px(x, y, STEEL[2])
    with layer(h):  # tenda bergaris di atas jendela saji
        for x, y in h.mask([(29, 53), (49, 53), (53, 60), (25, 60)]):
            a = ((x + (y - 53) * (x - 39) // 24) // 4) % 2
            px(x, y, (RED[3] if a else PLASTER[4]) if y < 58 else (RED[2] if a else PLASTER[2]))
        for x in range(25, 53, 4):
            c = RED[2] if (x // 4) % 2 else PLASTER[2]
            rect(x + 1, 61, x + 2, 62, c); line([(x, 61), (x + 3, 61)], c)
    # untaian bawang dan cabai
    for x, c in ((6, PLASTER), (52, RED)):
        line([(x, 58), (x, 72)], WOOD[1])
        for y in range(60, 73, 3):
            rect(x - 1, y, x + 1, y + 1, c[3]); px(x - 1, y, c[4]); px(x + 1, y + 1, c[1])

    # ---- oven kubah di kanan ----
    with layer(h):  # cerobong oven
        rect(68, 20, 77, 44, CLAY[2]); line([(68, 20), (68, 44)], CLAY[4]); line([(69, 20), (69, 44)], CLAY[3])
        rect(75, 20, 77, 44, CLAY[1])
        for y in (28, 36): line([(68, y), (77, y)], CLAY[0])
        rect(66, 17, 79, 21, STONE[3]); line([(66, 17), (79, 17)], STONE[4]); line([(66, 21), (79, 21)], STONE[1])
        rect(69, 17, 76, 18, COAL[0])
    with layer(h):  # kubah tanah liat, cahaya dari kiri atas
        cx, cy, rx, ry = 72, 69, 18, 29
        for y in range(cy - ry, cy + 1):
            for x in range(cx - rx, cx + rx + 1):
                u, v = (x - cx) / rx, (y - cy) / ry
                if u * u + v * v > 1: continue
                light = -0.55 * u - 0.6 * v + 0.45 * math.sqrt(1 - u * u - v * v)
                n = 4 if light > .82 else 3 if light > .58 else 2 if light > .22 else 1
                if (y - cy) % 7 == 0 or ((x + ((cy - y) // 7) * 4) % 9 == 0 and h.rng.random() < .8): n -= 1
                if h.rng.random() < .03: n -= 1
                px(x, y, CLAY[max(0, n)])
    with layer(h):  # alas batu dan mulut oven
        h.stones(53, 70, 90, 85, 5, (6, 7, 8))
        rect(52, 68, 91, 71, STONE[3]); line([(52, 68), (91, 68)], STONE[4]); line([(52, 71), (91, 71)], STONE[1])
        arch(h, 62, 52, 82, 67, STONE[3]); arch(h, 64, 54, 80, 67, COAL[0])
        flame(h, 68, 67, 9, 3); flame(h, 77, 67, 7, 3)
        h.g.ellipse([68, 61, 77, 67], fill=BREAD[2]); h.g.ellipse([69, 61, 74, 64], fill=BREAD[3])
        line([(71, 62), (73, 65)], BREAD[1]); px(70, 62, BREAD[4])
        line([(62, 68), (82, 68)], FIRE[3])

    # ---- benda di depan ----
    with layer(h):  # peti sayur
        h.crate(4, 80, 13, 9)
        for x in (5, 9, 13):
            h.g.ellipse([x, 76, x + 3, 80], fill=LEAF[3]); px(x + 1, 77, LEAF[4])
        for x in (7, 12): h.g.ellipse([x, 78, x + 3, 81], fill=RED[3]); px(x + 1, 79, RED[4])
    with layer(h):  # meja bahan: roti, ikan, wortel
        for x in (27, 45): rect(x, 83, x + 2, 91, WOOD[2]); line([(x, 83), (x, 91)], WOOD[4])
        rect(24, 80, 50, 83, WOOD[3]); line([(24, 80), (50, 80)], WOOD[4]); line([(24, 83), (50, 83)], WOOD[1])
        h.g.ellipse([25, 74, 34, 80], fill=BREAD[2]); h.g.ellipse([26, 74, 31, 77], fill=BREAD[3])
        for x in (28, 31): line([(x, 75), (x + 1, 78)], BREAD[1])
        rect(35, 78, 43, 79, PLASTER[4])
        h.g.ellipse([36, 75, 42, 79], fill=BLUE[3]); line([(37, 75), (40, 75)], BLUE[4]); line([(42, 77), (44, 75)], BLUE[2]); px(37, 76, INK)
        for x in (44, 47):
            line([(x, 79), (x + 3, 77)], rgb("e07a20"), 2); px(x + 3, 76, LEAF[4]); px(x + 4, 76, LEAF[3])
    with layer(h):  # kuali di atas api
        for x in range(55, 70, 4): h.g.ellipse([x, 88, x + 4, 92], fill=STONE[2]); px(x + 1, 89, STONE[4])
        line([(55, 90), (68, 85)], WOOD[1], 2); line([(55, 85), (68, 90)], WOOD[2], 2)
        flame(h, 58, 90, 9, 3); flame(h, 65, 90, 8, 3)
    with layer(h):
        h.g.ellipse([54, 74, 69, 87], fill=COAL[2]); h.g.ellipse([55, 75, 63, 83], fill=COAL[3]); px(57, 78, COAL[4])
        h.g.ellipse([53, 72, 70, 79], fill=STEEL[1]); h.g.ellipse([55, 73, 68, 77], fill=rgb("b8702a"))
        line([(56, 74), (62, 74)], GLOW[3]); px(59, 75, LEAF[4]); px(64, 76, RED[3]); px(65, 74, GLOW[4])
        line([(64, 74), (73, 67)], WOOD[3], 2)                       # sendok kayu
    with layer(h):  # kayu bakar
        for j, (x0, n) in enumerate(((73, 4), (76, 3), (79, 2))):
            for i in range(n):
                x, y = x0 + i * 5, 86 - j * 4
                h.g.ellipse([x, y, x + 4, y + 4], fill=WOOD[2]); h.g.ellipse([x + 1, y + 1, x + 3, y + 3], fill=WOOD[4])
                px(x + 2, y + 2, WOOD[1])
    h.grass((19, 22, 50, 70, 93))
    finish(h, "kitchen", (9, 89), ((74, 13, 3, 120), (79, 9, 4, 90), (87, 7, 3, 55), (61, 67, 2, 70), (59, 62, 3, 45)))


blacksmith(); kitchen()
