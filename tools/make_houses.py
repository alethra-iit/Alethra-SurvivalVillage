#!/usr/bin/env python3
"""Rumah lain (Tahap 3B): Barak Pekerja, rumah Desa Tirta, rumah Desa Karang.
Jalankan dari akar proyek: python3 tools/make_houses.py
Digambar sendiri mengikuti rumah contoh dan referensi/acuan_gaya.png."""
from house_parts import *
from PIL import Image

# ====================== Barak Pekerja: rumah panjang beratap jerami ======================
def barracks():
    h = House(41)
    # panji merah di sisi kanan (dulu digambar lewat kode)
    h.rect(86, 20, 87, 84, WOOD[1]); h.line([(86, 20), (86, 84)], WOOD[3]); h.rect(85, 17, 88, 20, GLOW[2])
    # dinding
    h.plaster([(11, 50), (84, 50), (84, 80), (11, 80)], 70)
    h.stones(10, 78, 85, 85)
    h.rect(11, 55, 84, 58, PLASTER[1])
    for x in (11, 31, 61, 81): h.beam(x, 55, x + 3, 79)
    h.beam(14, 75, 30, 77); h.beam(65, 75, 81, 77)
    h.window(18, 62, 8, 8, flowers=False); h.window(69, 62, 8, 8, flowers=False)
    # atap jerami: bubungan mendatar, tiga lapis bergerigi
    for x, y in h.mask([(4, 57), (17, 19), (79, 19), (91, 57)]):
        row = min(2, max(0, (y - 19) // 13))
        k = (y - 19) - row * 13
        s = (x * 7 + (x // 3) * 5 + row * 11) % 9
        n = 3 if s < 3 else 2 if s < 7 else 4
        if k >= 10 + (x * 5 % 3): n = 1
        elif k <= 1 and row: n = 1 if s % 2 else 2
        if x > 74: n -= 1
        if h.rng.random() < .04: n += h.rng.choice((-1, 1))
        h.px(x, y, THATCH[max(0, min(4, n))])
    for x in range(5, 91):  # ujung jerami menjuntai
        d = x * 13 % 4
        if d: h.line([(x, 57), (x, 56 + d)], THATCH[2 if x % 2 else 1])
    h.beam(15, 16, 81, 20)
    for x in range(19, 80, 9): h.line([(x, 13), (x + 4, 21)], WOOD[1], 2); h.line([(x + 4, 13), (x, 21)], WOOD[3])
    # serambi pelana di atas pintu
    h.plaster([(30, 54), (48, 35), (66, 54)], 56)
    h.beam(31, 52, 65, 55)
    for dx, c in ((0, WOOD[4]), (1, WOOD[3]), (2, WOOD[2]), (3, WOOD[0])):
        h.line([(27, 54 + dx), (48, 33 + dx)], c); h.line([(48, 33 + dx), (69, 54 + dx)], WOOD[max(0, 2 - dx)])
    # lambang palu di muka serambi
    h.rect(43, 42, 53, 50, RED[2]); h.line([(43, 42), (53, 42)], RED[4]); h.line([(43, 50), (53, 50)], RED[0])
    h.rect(45, 44, 51, 45, STONE[4]); h.line([(48, 46), (48, 49)], GLOW[3])
    h.door(36, 57, 60, double=True)
    h.lantern(31, 61); h.lantern(62, 61)
    # kain panji
    for x in range(74, 86):
        t = 23 + (85 - x) // 6
        h.line([(x, t), (x, t + 17 - (3 if 78 <= x <= 81 else 0))], RED[3 if x < 77 else 2 if x < 83 else 1])
    h.line([(74, 24), (85, 23)], RED[4]); h.rect(78, 29, 81, 32, GLOW[3]); h.px(78, 29, GLOW[4])
    # peti, karung, rak alat
    h.crate(9, 74, 12, 11); h.crate(11, 64, 9, 9); h.sack(21, 74)
    h.line([(64, 72), (64, 85)], WOOD[0]); h.line([(80, 72), (80, 85)], WOOD[0]); h.beam(63, 74, 81, 75)
    for x in (67, 72, 77): h.line([(x, 70), (x, 85)], WOOD[3]); h.px(x + 1, 80, WOOD[1])
    h.line([(64, 71), (67, 69), (70, 71)], STONE[3], 2)          # beliung
    h.rect(72, 68, 75, 72, STONE[2]); h.line([(72, 68), (75, 68)], STONE[4])  # kapak
    h.rect(75, 69, 79, 70, STONE[3])                             # cangkul
    h.sack(79, 74)
    h.grass((24, 30, 63, 81, 91))
    h.save("house_barracks", (8, 88))

# ====================== Desa Tirta: rumah nelayan beratap genteng biru ======================
def tirta():
    h = House(53)
    # jemuran ikan di kiri
    for x in (4, 22): h.rect(x, 52, x + 1, 85, WOOD[1]); h.line([(x, 52), (x, 85)], WOOD[3])
    for y in (55, 67):
        h.line([(3, y), (24, y)], WOOD[2], 2)
        for x in (8, 13, 18):
            h.line([(x, y + 1), (x, y + 2)], PLASTER[0])
            h.g.ellipse([x - 2, y + 3, x + 1, y + 8], fill=STONE[3]); h.line([(x - 1, y + 4), (x - 1, y + 7)], STONE[4])
            h.line([(x - 2, y + 10), (x, y + 8), (x + 1, y + 10)], STONE[2])
    # dinding kapur pucat, papan biru di bawah
    h.plaster([(27, 54), (80, 54), (80, 80), (27, 80)], 70, ramp("a89a78 c8bc98 e4dcbc f4eed4 fffbe8"))
    h.rect(28, 72, 80, 79, BLUE[2])
    for x in range(30, 80, 5): h.line([(x, 72), (x, 79)], BLUE[1]); h.line([(x + 1, 72), (x + 1, 79)], BLUE[3])
    h.line([(28, 72), (80, 72)], BLUE[4])
    h.stones(26, 79, 81, 85)
    h.rect(28, 55, 79, 58, PLASTER[2])
    for x in (27, 77): h.beam(x, 56, x + 3, 79)
    h.door(33, 58, 49, BLUE)
    h.window(61, 61, 10, 9, BLUE)
    # atap genteng biru pelana
    h.plaster([(27, 56), (54, 29), (81, 56)], 62, ramp("a89a78 c8bc98 e4dcbc f4eed4 fffbe8"))
    h.beam(28, 53, 80, 55)
    h.round_window(55, 44)
    h.tile_slope([(19, 59), (54, 24), (54, 7), (19, 42)], 1, 3, BLUE, 54)
    h.tile_slope([(89, 59), (54, 24), (54, 7), (89, 42)], -1, 2, BLUE, 54)
    for dx, c in ((0, WOOD[4]), (1, WOOD[3]), (2, WOOD[0])):
        h.line([(19, 59 + dx), (54, 24 + dx)], c); h.line([(54, 24 + dx), (89, 59 + dx)], WOOD[2 - dx])
    h.line([(19, 42), (54, 7)], BLUE[4]); h.line([(54, 7), (89, 42)], BLUE[1])
    for y in range(7, 25):
        n = (y - 7) % 5
        h.rect(52, y, 56, y, BLUE[4 if n == 0 else 3 if n < 4 else 1]); h.px(57, y, BLUE[0])
    h.rect(51, 23, 57, 26, WOOD[2]); h.line([(51, 23), (57, 23)], WOOD[4])
    # tudung kain bergaris di atas pintu
    for x, y in h.mask([(33, 55), (49, 55), (53, 62), (29, 62)]):
        a = (x // 4) % 2
        h.px(x, y, (BLUE[3] if a else PLASTER[4]) if y < 60 else (BLUE[2] if a else PLASTER[2]))
    for x in range(30, 53, 4): h.px(x, 63, BLUE[2]); h.px(x + 1, 63, BLUE[2])
    h.lantern(53, 62)
    # jaring dan pelampung di dinding
    for i in range(0, 13, 3):
        h.line([(62 + i, 74), (58 + i, 83)], PLASTER[2]); h.line([(58 + i, 74), (62 + i, 83)], PLASTER[1])
    for x in (59, 66, 72): h.g.ellipse([x, 73, x + 3, 76], fill=RED[3]); h.px(x + 1, 74, RED[4])
    h.barrel(81, 71)
    # keranjang ikan
    h.rect(73, 81, 83, 87, WOOD[3])
    for x in range(74, 83, 2): h.line([(x, 82), (x, 86)], WOOD[1])
    h.line([(72, 81), (84, 81)], WOOD[4])
    for x in (74, 78): h.g.ellipse([x, 78, x + 5, 81], fill=STONE[3]); h.line([(x + 1, 78), (x + 4, 78)], STONE[4]); h.px(x + 1, 79, INK)
    h.grass((3, 19, 25, 53, 87))
    h.save("house_tirta", (6, 89))

# ====================== Desa Karang: rumah batu penambang beratap papan ======================
def karang():
    # Gambar final pilihan pemilik proyek (sudah beroutline); di sini hanya diberi bayangan.
    h = House(67)
    h.im = Image.open("referensi/house_karang_art.png").convert("RGBA")
    h.save("house_karang", (18, 90), outlined=True)

barracks(); tirta(); karang()
