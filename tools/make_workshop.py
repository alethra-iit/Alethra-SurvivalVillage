#!/usr/bin/env python3
"""Bengkel / Workbench (Tahap 3C) -> assets/sprites/workshop.png.
Jalankan dari akar proyek: python3 tools/make_workshop.py
Sel dan titik sama dengan Rumah (96x96, titik (48,72), dasar dinding baris 85).
Kiri: ruang kayu berpelana dengan papan nama palu-gergaji. Kanan: teras kerja terbuka
beratap papan dengan dinding perkakas dan meja kerja. Di depan: batu asah, tumpukan
papan, kuda-kuda gergaji. Digambar sendiri mengikuti gaya referensi/acuan_gaya.png."""
from house_parts import *
from PIL import ImageDraw

h = House(79)
STEEL = ramp("3c4248 5f6a70 8c989a bcc6c2 e8eee4")
PINE = ramp("6a4522 9a6a30 c4914a dfb368 f2d492")
DARK = ramp("241709 33210f 442d15 563a1c")
rect, line, px = h.rect, h.line, h.px

# ====================== Teras kerja (kanan) ======================
# dinding belakang dari papan gelap, supaya perkakas di depannya terbaca
for x in range(44, 87):
    n = (x - 44) % 5
    line([(x, 54), (x, 81)], DARK[0 if n == 4 else 3 if n == 0 else 2])
rect(44, 54, 86, 56, DARK[0]); line([(44, 57), (86, 57)], DARK[1])
line([(44, 59), (86, 59)], WOOD[1])    # rel gantung
# lantai tanah padat dengan alas batu
rect(43, 80, 88, 84, ramp("70633a 9a8a5a")[1])
for x in range(44, 88):
    if h.rng.random() < .3: px(x, h.rng.choice((81, 82, 83)), STONE[1])
h.stones(43, 83, 88, 85)

# gergaji tangan: bilah baja bergigi, gagang kayu
h.g.polygon([(52, 61), (64, 61), (64, 63), (52, 67)], fill=STEEL[3])
line([(52, 61), (64, 61)], STEEL[4])
for x in range(52, 65):
    y = 67 - (x - 52) * 4 // 12
    px(x, y, STEEL[0] if x % 2 else STEEL[2])
rect(48, 60, 51, 67, RED[2]); line([(48, 60), (51, 60)], RED[4]); rect(49, 62, 50, 65, DARK[0])
# palu
rect(68, 63, 69, 70, PINE[2]); line([(68, 63), (68, 70)], PINE[4])
rect(66, 60, 72, 62, STEEL[2]); line([(66, 60), (72, 60)], STEEL[4]); px(72, 62, STEEL[0])
# kapak
rect(76, 60, 77, 70, PINE[1]); line([(76, 60), (76, 70)], PINE[3])
h.g.polygon([(78, 60), (81, 59), (82, 66), (78, 64)], fill=STEEL[2]); line([(81, 59), (82, 66)], STEEL[4])

# meja kerja tebal
for x in (50, 73):
    rect(x, 76, x + 2, 86, WOOD[2]); line([(x, 76), (x, 86)], WOOD[4]); line([(x + 2, 76), (x + 2, 86)], WOOD[0])
rect(53, 82, 72, 83, WOOD[2]); line([(53, 82), (72, 82)], WOOD[3])
for x, w, n, y in ((55, 7, 1, 80), (59, 8, 3, 78), (67, 4, 2, 80)):   # sisa kayu di rak bawah
    rect(x, y, x + w, y + 1, PINE[n]); px(x, y, PINE[4])
rect(47, 72, 78, 74, PINE[3]); line([(47, 72), (78, 72)], PINE[4])
rect(47, 75, 78, 76, WOOD[2]); line([(47, 76), (78, 76)], WOOD[0])
for x in (49, 76): px(x, 75, STEEL[3])
# ketam (serutan kayu)
rect(52, 69, 60, 71, RED[2]); line([(52, 69), (60, 69)], RED[4]); line([(52, 71), (60, 71)], RED[0])
rect(53, 67, 54, 68, PINE[3]); rect(57, 66, 58, 68, WOOD[1]); px(57, 66, WOOD[3])
# papan yang sedang dikerjakan
rect(62, 70, 71, 71, PINE[2]); line([(62, 70), (71, 70)], PINE[4])
# ragum besi di ujung meja
rect(75, 68, 79, 74, STEEL[1]); rect(75, 68, 76, 71, STEEL[3]); rect(78, 68, 79, 71, STEEL[2])
line([(75, 68), (79, 68)], STEEL[4]); line([(76, 75), (82, 75)], STEEL[3]); px(82, 74, STEEL[4]); px(82, 76, STEEL[1])

# tiang teras dan siku penyangga
for x in (43, 85):
    rect(x, 54, x + 3, 84, WOOD[2]); line([(x, 54), (x, 84)], WOOD[3]); line([(x + 3, 54), (x + 3, 84)], WOOD[0])
    rect(x - 1, 83, x + 4, 85, STONE[2]); line([(x - 1, 83), (x + 4, 83)], STONE[4])
line([(46, 61), (51, 56)], WOOD[2], 2); line([(85, 61), (80, 56)], WOOD[1], 2)

# atap papan miring ke depan
edges = {}
for x, y in h.mask([(36, 27), (86, 27), (93, 53), (36, 53)]):
    u = (x - (y - 27) * (x - 40) // 190) % 6
    n = {0: 4, 1: 3, 2: 3, 3: 2, 4: 2, 5: 0}[u]
    seam = 40 + (((x - 36) // 6) * 7) % 11                              # sambungan selang-seling
    if y == seam: n = 0
    elif y == seam + 1: n = min(4, n + 1)
    if y <= 29: n = max(0, n - 1)
    if x > 87: n = max(0, n - 1)
    px(x, y, WOOD[n])
    if y == seam + 2 and u == 2: px(x, y, STONE[1])                     # paku
# papan tambalan yang lebih muda
for x, y in h.mask([(66, 33), (71, 33), (72, 46), (67, 46)]):
    px(x, y, PINE[3 if x < 69 else 2])
line([(66, 33), (71, 33)], PINE[4]); px(68, 35, STEEL[0]); px(69, 43, STEEL[0])
h.beam(36, 25, 86, 28)
h.beam(36, 52, 93, 55)
for x in range(40, 92, 6): px(x, 53, WOOD[4]); rect(x, 56, x + 1, 56, WOOD[1])
for x, y in ((80, 49), (81, 48), (83, 50), (50, 30), (51, 30)): px(x, y, LEAF[3]); px(x + 1, y, LEAF[2])


# ====================== Ruang kayu berpelana (kiri) ======================
h.plaster([(11, 52), (42, 52), (42, 80), (11, 80)], 36)
h.stones(10, 77, 43, 85)
rect(11, 55, 42, 58, PLASTER[1])
for x in (11, 39): h.beam(x, 54, x + 3, 79)
line([(16, 60), (15, 76)], WOOD[2]); line([(37, 60), (38, 76)], WOOD[1])
h.door(17, 58, 35, double=True)
h.lantern(36, 63)
# muka segitiga papan tegak
for x, y in h.mask([(8, 55), (26, 36), (44, 55)]):
    n = (x - 8) % 4
    px(x, y, WOOD[1 if n == 3 else 3 if n == 0 else 2 if x < 30 else 1])
h.beam(10, 52, 42, 55)
# papan nama: gergaji dan palu
rect(16, 41, 36, 53, WOOD[0]); rect(17, 42, 35, 52, PINE[3]); line([(17, 42), (35, 42)], PINE[4]); line([(17, 52), (35, 52)], PINE[1])
h.g.polygon([(18, 45), (23, 45), (26, 50), (18, 48)], fill=STEEL[1]); line([(18, 45), (23, 45)], STEEL[0])
for x, y in ((18, 49), (20, 49), (22, 50), (24, 51)): px(x, y, STEEL[0])
rect(23, 44, 25, 47, RED[2]); px(24, 45, RED[0])
rect(27, 44, 33, 46, STEEL[0]); line([(28, 44), (32, 44)], STEEL[2])
rect(29, 47, 30, 51, WOOD[1]); line([(29, 47), (29, 51)], WOOD[2])
# atap sirap kayu
SIRAP = ramp("33200f 56361a 7a4c24 a06a32 c28c48")
h.tile_slope([(3, 57), (26, 33), (26, 13), (3, 37)], 1, 3, SIRAP, 26)
h.tile_slope([(49, 57), (26, 33), (26, 13), (49, 37)], -1, 2, SIRAP, 26)
for dx, c in ((0, PINE[3]), (1, PINE[2]), (2, WOOD[0])):
    line([(3, 57 + dx), (26, 33 + dx)], c)
    line([(26, 33 + dx), (49, 57 + dx)], (PINE[2], PINE[1], WOOD[0])[dx])
line([(3, 37), (26, 13)], SIRAP[4]); line([(26, 13), (49, 37)], SIRAP[1])
line([(3, 37), (3, 56)], SIRAP[4]); line([(49, 37), (49, 56)], SIRAP[0])
for y in range(13, 34):
    n = (y - 13) % 5
    rect(24, y, 28, y, PINE[3 if n == 0 else 2 if n < 4 else 0]); px(24, y, PINE[1]); px(28, y, PINE[0]); px(29, y, SIRAP[0])
rect(23, 32, 29, 34, WOOD[2]); line([(23, 32), (29, 32)], PINE[3])
# cerobong seng kecil
rect(38, 16, 42, 31, STEEL[1]); line([(38, 16), (38, 31)], STEEL[3]); line([(42, 16), (42, 31)], STEEL[0])
rect(36, 13, 44, 15, STEEL[2]); line([(36, 13), (44, 13)], STEEL[4])
line([(38, 23), (42, 23)], STEEL[0]); line([(38, 32), (43, 32)], SIRAP[0])

# ====================== Benda di depan ======================
# batu asah pada dudukan kayu
G = 2                                                                  # geser ke kanan
line([(5+G, 86), (9+G, 76)], WOOD[1], 2); line([(15+G, 86), (11+G, 76)], WOOD[2], 2)
rect(4+G, 82, 16+G, 84, BLUE[1]); line([(4+G, 82), (16+G, 82)], BLUE[3])     # palung air
h.g.ellipse([4+G, 69, 16+G, 81], fill=STONE[2]); h.g.ellipse([4+G, 69, 14+G, 79], fill=STONE[3])
h.g.arc([6+G, 71, 13+G, 78], 150, 290, fill=STONE[4])
h.g.ellipse([8+G, 73, 12+G, 77], fill=WOOD[0]); px(10+G, 75, STEEL[3])
line([(10+G, 75), (15+G, 72)], STEEL[2]); rect(15+G, 70, 17+G, 72, PINE[2])
# tumpukan papan (terlihat ujung-ujungnya)
for j, (l, r, y) in enumerate(((33, 47, 85), (34, 48, 82), (33, 46, 79))):
    rect(l, y, r, y + 2, PINE[2]); line([(l, y), (r, y)], PINE[4]); line([(l, y + 2), (r, y + 2)], PINE[0])
    rect(r - 2, y, r, y + 2, PINE[3]); px(r - 1, y + 1, PINE[1])
    for x in range(l + 3 + j, r - 4, 5): px(x, y + 1, PINE[1])
for x in (36, 43): line([(x, 79), (x, 87)], WOOD[1])
# kuda-kuda dengan balok yang sedang digergaji
for x in (74, 82):
    line([(x, 85), (x - 2, 90)], WOOD[1], 2); line([(x + 1, 85), (x + 3, 90)], WOOD[2], 2)
rect(72, 84, 85, 85, WOOD[2]); line([(72, 84), (85, 84)], WOOD[3])
rect(71, 80, 85, 83, PINE[2]); line([(71, 80), (85, 80)], PINE[4]); line([(71, 83), (85, 83)], PINE[0])
h.g.ellipse([83, 80, 86, 83], fill=PINE[3]); px(84, 81, PINE[1])
h.g.polygon([(76, 80), (81, 74), (83, 75), (79, 80)], fill=STEEL[3]); line([(76, 80), (81, 74)], STEEL[4])
for x in (76, 78): px(x, 80, STEEL[1])
rect(80, 71, 83, 75, RED[2]); line([(80, 71), (83, 71)], RED[4])
h.grass((3, 19, 28, 64, 88))

# serutan dan serbuk gergaji: digambar setelah outline supaya tetap halus
h.im = outline(h.im, INK)
h.g = ImageDraw.Draw(h.im)
for x, y in ((53, 87), (59, 89), (66, 87), (76, 89)):
    px(x, y, PINE[4]); px(x + 1, y, PINE[3]); px(x + 1, y - 1, PINE[4])
for x, y in ((56, 88), (63, 90), (70, 89), (73, 86), (50, 90), (81, 91)): px(x, y, PINE[3])

h.save("workshop", (9, 89), outlined=True)
