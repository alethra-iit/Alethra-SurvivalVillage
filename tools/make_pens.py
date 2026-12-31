#!/usr/bin/env python3
"""Kandang Ayam dan Kandang Sapi (Tahap 3D) -> assets/sprites/coop.png, cow_shed.png.
Jalankan dari akar proyek: python3 tools/make_pens.py
Sel dan titik sama dengan Rumah (96x96, titik (48,72), dasar dinding baris 85).
Hewan adalah hiasan diam yang menjadi bagian gambar bangunan.
Digambar sendiri mengikuti rumah contoh dan referensi/acuan_gaya.png."""
from house_parts import *

PINE = ramp("6a4522 9a6a30 c4914a dfb368 f2d492")
DARK = ramp("170e06 241709 33210f 442d15 563a1c")
TILE = ramp("5a2418 8a3a22 ad5030 c96a3a e08c50")
WHITE = ramp("8f8a78 bdb8a4 ded8c4 f2eedc fffcf0")
BROWN = ramp("3a1e10 5e3018 874a22 ad6a30 cc8c48")
PINK = ramp("8a4a48 c47a70 e8a89a")
STEEL = ramp("3c4248 5f6a70 8c989a bcc6c2 e8eee4")

def straw(h, l, t, r, b, n=40):
    """Jerami berserak di tanah."""
    for _ in range(n):
        x, y = h.rng.randint(l, r), h.rng.randint(t, b)
        c = THATCH[h.rng.choice((2, 3, 3, 4))]
        h.px(x, y, c); h.px(x + 1, y - (h.rng.random() < .5), c)

def post(h, x, t, b):
    h.rect(x, t, x + 2, b, WOOD[2]); h.line([(x, t), (x, b)], WOOD[4]); h.line([(x + 2, t), (x + 2, b)], WOOD[0])
    h.line([(x, t), (x + 2, t)], PINE[4])

def rail(h, l, r, y):
    h.rect(l, y, r, y + 1, WOOD[3]); h.line([(l, y), (r, y)], PINE[3]); h.line([(l, y + 1), (r, y + 1)], WOOD[1])

def hen(h, x, y, tones, face=1, peck=False):
    """Ayam 11x10 px; (x, y) = kiri atas; face 1 = menghadap kanan."""
    X = lambda dx: x + (dx if face > 0 else 10 - dx)
    def el(a, b, c, d, col):
        h.g.ellipse([min(X(a), X(c)), y + b, max(X(a), X(c)), y + d], fill=col)
    h.g.polygon([(X(0), y + 1), (X(3), y + 4), (X(1), y + 6)], fill=tones[1])          # ekor
    el(1, 3, 8, 8, tones[2]); el(2, 3, 7, 6, tones[3])
    el(2, 5, 5, 7, tones[1])                                                             # sayap
    hy = 4 if peck else 0
    el(6, hy + 1, 9, hy + 4, tones[3]); h.px(X(7), y + hy + 2, tones[4])
    h.px(X(7), y + hy, RED[3]); h.px(X(8), y + hy, RED[3]); h.px(X(9), y + hy + 4, RED[2])
    h.px(X(8), y + hy + 2, INK)
    h.px(X(10), y + hy + 3, GLOW[2])
    h.px(X(4), y + 9, GLOW[1]); h.px(X(6), y + 9, GLOW[1])

def chick(h, x, y):
    h.rect(x, y + 1, x + 3, y + 3, GLOW[3]); h.rect(x + 2, y, x + 3, y + 1, GLOW[4])
    h.px(x + 3, y + 1, INK); h.px(x + 4, y + 2, GLOW[1])

def egg(h, x, y):
    h.rect(x, y, x + 1, y + 2, WHITE[3]); h.px(x, y, WHITE[4]); h.px(x + 1, y + 2, WHITE[1])

# ====================== Kandang Ayam: gubuk panggung dan halaman berpagar ======================
def coop():
    h = House(31)
    rect, line, px = h.rect, h.line, h.px
    # ---- halaman: tanah, pagar belakang ----
    h.g.polygon([(52, 70), (84, 70), (86, 87), (52, 87)], fill=rgb("9a7c48"))
    straw(h, 54, 72, 83, 86, 46)
    for x in (55, 67, 82): post(h, x, 58, 72)
    rail(h, 55, 84, 61); rail(h, 55, 84, 67)
    # ---- gubuk panggung ----
    rect(16, 74, 52, 84, DARK[1])                                   # kolong
    straw(h, 20, 80, 50, 84, 22)
    for x in (16, 33, 49): post(h, x, 74, 85)
    for x in range(15, 54):                                          # dinding papan tegak
        n = (x - 15) % 5
        line([(x, 46), (x, 73)], PINE[0 if n == 4 else 3 if n == 0 else 2 if x < 46 else 1])
    h.beam(14, 73, 54, 76)
    for x in (14, 51): h.beam(x, 50, x + 3, 73)
    # lubang pintu lengkung, seekor ayam mengintip
    h.g.pieslice([18, 54, 34, 70], 180, 360, fill=WOOD[1]); rect(18, 62, 34, 73, WOOD[1])
    h.g.pieslice([20, 56, 32, 68], 180, 360, fill=DARK[0]); rect(20, 62, 32, 72, DARK[0])
    line([(18, 62), (18, 73)], WOOD[3]); line([(34, 62), (34, 73)], WOOD[0])
    h.g.ellipse([22, 64, 30, 73], fill=BROWN[2]); h.g.ellipse([23, 61, 29, 67], fill=BROWN[3])
    px(25, 60, RED[3]); px(26, 60, RED[3]); px(27, 61, RED[3])
    px(24, 63, INK); px(28, 63, INK); px(26, 64, GLOW[3]); px(26, 65, GLOW[1]); px(26, 66, RED[2])
    # kotak telur menempel di dinding
    rect(37, 56, 51, 69, WOOD[1]); rect(38, 59, 43, 67, DARK[0]); rect(45, 59, 50, 67, DARK[0])
    h.g.polygon([(35, 56), (38, 51), (52, 51), (54, 56)], fill=WOOD[3])
    line([(38, 51), (52, 51)], PINE[3]); line([(35, 56), (54, 56)], WOOD[0])
    for x in range(40, 52, 4): line([(x, 52), (x - 1, 55)], WOOD[1])
    for l in (38, 45):
        rect(l, 64, l + 5, 67, THATCH[2])
        for dx in range(6): px(l + dx, 63 + dx % 2, THATCH[3 + dx % 2])
    egg(h, 39, 62); egg(h, 42, 63)
    h.g.ellipse([45, 61, 50, 66], fill=WHITE[3]); h.g.ellipse([46, 59, 49, 62], fill=WHITE[3])   # ayam mengeram
    px(47, 58, RED[3]); px(48, 58, RED[3]); px(48, 60, INK); px(49, 61, GLOW[2]); px(46, 64, WHITE[1])
    rail(h, 36, 52, 68)
    # muka segitiga dengan ventilasi bundar
    for x, y in h.mask([(12, 50), (34, 29), (56, 50)]):
        n = (x - 12) % 4
        px(x, y, PINE[0 if n == 3 else 2 if x < 36 else 1])
    h.beam(14, 47, 54, 50)
    h.round_window(34, 41, rim=PINE)
    # atap genteng pelana (sewarna rumah)
    h.tile_slope([(7, 52), (34, 26), (34, 13), (7, 39)], 1, 3, TILE, 34)
    h.tile_slope([(61, 52), (34, 26), (34, 13), (61, 39)], -1, 2, TILE, 34)
    for dx, c in ((0, PINE[3]), (1, PINE[1]), (2, WOOD[0])):
        line([(7, 52 + dx), (34, 26 + dx)], c); line([(34, 26 + dx), (61, 52 + dx)], (PINE[2], WOOD[2], WOOD[0])[dx])
    line([(7, 39), (34, 13)], TILE[4]); line([(34, 13), (61, 39)], TILE[1])
    line([(7, 39), (7, 51)], TILE[4]); line([(61, 39), (61, 51)], TILE[0])
    for y in range(13, 27):
        n = (y - 13) % 4
        rect(32, y, 36, y, TILE[4 if n == 0 else 3 if n < 3 else 1]); px(37, y, TILE[0])
    rect(31, 25, 37, 27, WOOD[2]); line([(31, 25), (37, 25)], PINE[3])
    # penunjuk angin berbentuk ayam jago
    line([(34, 9), (34, 13)], STEEL[1]); line([(30, 12), (38, 12)], STEEL[2])
    h.g.ellipse([31, 6, 37, 10], fill=GLOW[1]); h.g.ellipse([35, 4, 38, 7], fill=GLOW[2])
    h.g.polygon([(32, 7), (28, 3), (29, 8)], fill=GLOW[1])
    px(36, 3, RED[3]); px(37, 3, RED[3]); px(39, 6, GLOW[3]); px(32, 7, GLOW[3])
    # tangga ayam
    h.g.polygon([(21, 73), (31, 73), (26, 89), (15, 89)], fill=PINE[2])
    line([(21, 73), (15, 89)], PINE[4]); line([(31, 73), (26, 89)], PINE[0])
    for i in range(1, 5):
        y = 73 + i * 3; x = 21 - i * 6 // 5
        line([(x, y), (x + 10, y)], WOOD[1]); line([(x, y - 1), (x + 10, y - 1)], PINE[3])
    # ---- isi halaman ----
    hen(h, 58, 68, WHITE, 1, peck=True)
    hen(h, 72, 65, BROWN, -1)
    chick(h, 65, 80); chick(h, 72, 82)
    # tempat minum
    h.g.ellipse([75, 74, 84, 80], fill=STEEL[2]); h.g.ellipse([76, 74, 83, 77], fill=BLUE[3]); px(78, 75, BLUE[4])
    # pagar depan rendah, ada celah
    for x in (53, 66, 74, 83): post(h, x, 80, 90)
    rail(h, 53, 66, 83); rail(h, 74, 85, 83); rail(h, 53, 66, 87); rail(h, 74, 85, 87)
    # karung pakan dan butiran
    h.sack(9, 75); px(12, 80, GLOW[2]); px(14, 81, GLOW[2])
    for x, y in ((12, 89), (14, 90), (10, 90), (57, 78), (61, 79), (63, 77), (69, 77)): px(x, y, GLOW[3])
    h.grass((10, 34, 45, 85))
    h.save("coop", (10, 84))

# ====================== Kandang Sapi: lumbung jerami, bilik sapi, sayap pakan ======================
def thatch_slope(h, pts, sign, base, apex):
    """Lereng jerami: berkas jerami turun dari bubungan, berlapis tiga."""
    for x, y in h.mask(pts):
        u = (apex - x) * sign
        v = y - u * 3 // 4
        k = (v + 60) % 11
        s = (x * 7 + (x // 3) * 5 + (v + 60) // 11 * 3) % 9
        n = base + (1 if s < 2 else -1 if s > 6 else 0)
        if k >= 8 + (x * 5 % 3): n = base - 2
        elif k == 0: n = base + 1
        if h.rng.random() < .05: n += h.rng.choice((-1, 1))
        h.px(x, y, THATCH[max(0, min(4, n))])

def churn(h, x, y):
    """Bejana susu logam 8x14."""
    h.rect(x, y + 4, x + 7, y + 13, STEEL[2]); h.rect(x + 1, y + 2, x + 6, y + 4, STEEL[2])
    h.rect(x + 2, y, x + 5, y + 2, STEEL[3]); h.line([(x + 1, y), (x + 6, y)], STEEL[4])
    h.line([(x + 1, y + 4), (x + 1, y + 12)], STEEL[4]); h.line([(x + 7, y + 4), (x + 7, y + 13)], STEEL[0])
    for yy in (y + 6, y + 11): h.line([(x, yy), (x + 7, yy)], STEEL[1])

def cow():
    h = House(37)
    rect, line, px = h.rect, h.line, h.px
    # ---- sayap pakan (kanan) ----
    for x in range(56, 87):
        n = (x - 56) % 5
        line([(x, 55), (x, 80)], DARK[1 if n == 4 else 3 if n == 0 else 2])
    rect(55, 80, 87, 85, rgb("9a7c48"))
    # tumpukan jerami
    h.g.ellipse([61, 61, 84, 87], fill=THATCH[1]); h.g.ellipse([61, 61, 83, 82], fill=THATCH[2])
    h.g.ellipse([64, 62, 76, 72], fill=THATCH[3])
    for _ in range(55):
        x, y = h.rng.randint(63, 82), h.rng.randint(63, 82)
        c = THATCH[h.rng.choice((1, 3, 4))]
        line([(x, y), (x + 2, y - 1)], c)
    line([(62, 75), (85, 75)], RED[1])
    post(h, 85, 52, 86)
    # garpu jerami bersandar
    line([(58, 86), (63, 62)], PINE[2])
    line([(60, 62), (66, 63)], STEEL[3])
    for x, y in ((60, 58), (63, 58), (66, 59)): line([(x, y), (x, y + 4)], STEEL[4])
    # atap papan sayap
    for x, y in h.mask([(50, 34), (86, 38), (91, 57), (50, 57)]):
        u = (x - 50) % 6
        n = {0: 4, 1: 3, 2: 3, 3: 2, 4: 2, 5: 0}[u]
        if y == 44 + ((x - 50) // 6 * 7) % 9: n = 0
        if x > 83: n = max(0, n - 1)
        px(x, y, WOOD[n])
    line([(50, 34), (86, 38)], PINE[3]); h.beam(50, 56, 91, 59)
    # ---- lumbung utama ----
    for x in range(10, 56):
        n = (x - 10) % 5
        line([(x, 46), (x, 79)], WOOD[1 if n == 4 else 3 if n == 0 else 2])
    h.stones(9, 78, 56, 85)
    for x in (10, 52): h.beam(x, 48, x + 4, 79)
    # bilik terbuka
    rect(17, 54, 47, 84, PINE[1]); line([(17, 54), (47, 54)], PINE[3])
    rect(20, 57, 44, 84, DARK[0]); rect(20, 57, 44, 60, DARK[1])
    straw(h, 21, 72, 42, 82, 24)
    # sapi: seukuran wajar terhadap pemain (punggung setinggi dada, kepala 9 px)
    for x, c in ((34, 1), (41, 1), (31, 2), (38, 2)):                  # kaki
        rect(x, 80, x + 1, 84, WHITE[c])
    h.g.ellipse([28, 71, 43, 82], fill=WHITE[2]); h.g.ellipse([29, 71, 41, 78], fill=WHITE[3])
    h.g.ellipse([36, 72, 42, 78], fill=BROWN[2]); px(38, 73, BROWN[3])
    line([(43, 74), (43, 80)], BROWN[1])                               # ekor
    for x, s in ((24, -1), (30, 1)):                                   # tanduk
        px(x, 67, PLASTER[4]); px(x + s, 66, PLASTER[3])
    rect(22, 69, 23, 70, BROWN[2]); rect(31, 69, 32, 70, BROWN[1])     # telinga
    h.g.ellipse([23, 67, 31, 77], fill=WHITE[3]); line([(25, 68), (28, 68)], WHITE[4])
    h.g.polygon([(28, 68), (30, 69), (31, 73), (29, 73)], fill=BROWN[2])
    px(25, 71, INK); px(29, 71, INK)
    h.g.ellipse([24, 73, 30, 77], fill=PINK[1]); line([(25, 74), (28, 74)], PINK[2])
    px(25, 75, PINK[0]); px(29, 75, PINK[0])
    line([(25, 78), (30, 78)], RED[2]); px(27, 79, GLOW[3]); px(28, 79, GLOW[1])
    # pintu setengah bersilang
    rect(20, 80, 44, 86, WOOD[2]); line([(20, 80), (44, 80)], PINE[4]); line([(20, 86), (44, 86)], WOOD[0])
    line([(20, 81), (32, 85)], PINE[2]); line([(32, 85), (44, 81)], PINE[2])
    for x in (20, 32, 43): rect(x, 80, x + 1, 86, WOOD[3])
    for x in (22, 41): px(x, 81, STEEL[4])
    # daun pintu atas terbuka ke kiri
    rect(12, 58, 18, 77, WOOD[3]); line([(12, 58), (12, 77)], PINE[3]); line([(18, 58), (18, 77)], WOOD[0])
    line([(15, 59), (15, 76)], WOOD[1])
    for y in (61, 73): line([(13, y), (18, y)], STEEL[0])
    h.lantern(49, 62)
    # muka segitiga dengan loteng jerami
    for x, y in h.mask([(8, 51), (32, 27), (56, 51)]):
        n = (x - 8) % 4
        px(x, y, WOOD[1 if n == 3 else 3 if x < 34 else 2])
    h.beam(11, 49, 53, 52)
    rect(24, 37, 40, 49, PINE[1]); line([(24, 37), (40, 37)], PINE[3]); rect(26, 39, 38, 48, DARK[0])
    h.g.ellipse([26, 43, 38, 52], fill=THATCH[2]); h.g.ellipse([28, 43, 34, 48], fill=THATCH[3])
    for x in range(26, 39, 2): line([(x, 45), (x - 1 + x % 3, 42 + x % 4)], THATCH[4])
    for x in (27, 31, 36): line([(x, 49), (x, 52 + x % 3)], THATCH[3])
    # atap jerami tebal
    thatch_slope(h, [(2, 53), (32, 25), (32, 9), (2, 36)], 1, 3, 32)
    thatch_slope(h, [(62, 53), (32, 25), (32, 9), (62, 36)], -1, 2, 32)
    for dx, c in ((0, THATCH[4]), (1, THATCH[2]), (2, THATCH[1]), (3, WOOD[0])):
        line([(2, 53 + dx), (32, 25 + dx)], c)
        line([(32, 25 + dx), (62, 53 + dx)], (THATCH[3], THATCH[1], THATCH[0], WOOD[0])[dx])
    for x in range(3, 62, 3):                                         # ujung jerami menjuntai
        y = 53 - (x - 2) * 28 // 30 if x <= 32 else 25 + (x - 32) * 28 // 30
        line([(x, y + 3), (x, y + 4 + x % 2)], THATCH[1])
    line([(2, 36), (32, 9)], THATCH[4]); line([(32, 9), (62, 36)], THATCH[1])
    # bubungan kayu berikat
    rect(29, 9, 35, 24, THATCH[1])
    for y in range(9, 25, 4): line([(28, y + 2), (36, y)], WOOD[2], 2); line([(28, y), (36, y + 2)], WOOD[3])
    h.beam(29, 7, 35, 10)
    # balok kerek dengan tali di atas loteng
    rect(30, 31, 34, 34, WOOD[1]); line([(30, 31), (34, 31)], PINE[3]); line([(32, 35), (32, 40)], PLASTER[2]); px(33, 40, STEEL[3])
    # ---- benda di depan ----
    churn(h, 47, 76); churn(h, 54, 78)
    # palung pakan
    rect(3, 82, 17, 88, WOOD[2]); line([(3, 82), (17, 82)], PINE[3]); line([(3, 88), (17, 88)], WOOD[0])
    for x in (4, 15): rect(x, 88, x + 1, 90, WOOD[1])
    for x in range(4, 17): line([(x, 82), (x, 79 + (x * 5) % 3)], THATCH[2 + x % 3])
    # pagar rendah di depan sayap
    for x in (66, 76, 86): post(h, x, 80, 90)
    rail(h, 66, 88, 82); rail(h, 66, 88, 86)
    straw(h, 20, 87, 46, 90, 14); straw(h, 64, 88, 86, 91, 10)
    h.grass((5, 24, 42, 88))
    h.save("cow_shed", (7, 87))

coop(); cow()
