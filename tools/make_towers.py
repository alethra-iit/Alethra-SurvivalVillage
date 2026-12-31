#!/usr/bin/env python3
"""Menara dan Menara Pemanah (Tahap 3E) -> assets/sprites/tower.png, tower_archer.png.
Jalankan dari akar proyek: python3 tools/make_towers.py
Sel 96x128, titik (48,104) = posisi bangunan, dasar di baris 117 (13 px di bawah titik,
sama dengan Rumah). Pintu setinggi karakter pemain. Pemanah adalah hiasan diam.
Digambar sendiri mengikuti rumah contoh dan referensi/acuan_gaya.png."""
import house_parts as hp
from house_parts import *
from PIL import Image, ImageDraw

hp.H = 128   # sel menara lebih tinggi daripada sel rumah
TILE = ramp("5a2418 8a3a22 ad5030 c96a3a e08c50")
SIRAP = ramp("33200f 56361a 7a4c24 a06a32 c28c48")
PINE = ramp("6a4522 9a6a30 c4914a dfb368 f2d492")
DARK = ramp("170e06 241709 33210f 442d15 563a1c")
STEEL = ramp("3c4248 5f6a70 8c989a bcc6c2 e8eee4")

def save(h, name, left, right, holes=(), top=None, under=None):
    """holes = kotak (kiri, atas, kanan, bawah) yang tembus pandang: celahnya tidak
    diisi outline, supaya tanah di belakang menara terlihat."""
    solid = h.im.copy()
    marked = [(x, y) for y in range(128) for x in range(96) if h.im.getpixel((x, y)) == MARK]
    for p in marked: solid.putpixel(p, (0, 0, 0, 0))
    im = outline(solid, INK)
    for p in marked: im.putpixel(p, (0, 0, 0, 0))
    for l, t, r, b in holes:
        for y in range(t, b + 1):
            for x in range(l, r + 1):
                if not h.im.getpixel((x, y))[3]: im.putpixel((x, y), (0, 0, 0, 0))
    if under:   # tiang miring halus, di belakang semua bagian lain
        back = under.copy(); back.alpha_composite(im); im = back
    if top: im.alpha_composite(top)   # api: tanpa outline tinta
    shadow = Image.new("RGBA", (96, 128))
    for grow, a in ((3, 30), (1, 34), (0, 30)):
        layer = Image.new("RGBA", (96, 128))
        ImageDraw.Draw(layer).polygon([(left - grow, 112), (right - 6, 96 - grow), (right + 8 + grow, 104),
            (right + 7 + grow, 115), (right + grow, 120 + grow), (left + 4 - grow, 120 + grow)], fill=(28, 36, 20, a))
        shadow.alpha_composite(layer)
    shadow.alpha_composite(im)
    path = "assets/sprites/%s.png" % name
    shadow.save(path)
    print(path, "gambar", im.getbbox())

def pyramid(h, apex, eave, half, tones):
    """Atap limas: sisi kiri terang, sisi kanan teduh. Tepi bawahnya lurus dan tipis."""
    h.tile_slope([(48 - half, eave), (48, apex), (48, eave)], 1, 3, tones, 48)
    h.tile_slope([(48, apex), (48 + half, eave), (48, eave)], -1, 2, tones, 48)
    h.line([(48 - half, eave), (48, apex)], tones[4]); h.line([(48, apex), (48 + half, eave)], tones[1])
    h.line([(48, apex), (48, eave)], tones[4])
    h.line([(48 - half, eave + 1), (48, eave + 1)], WOOD[2]); h.line([(49, eave + 1), (48 + half, eave + 1)], WOOD[0])

MARK = (1, 2, 3, 255)   # tempat tiang miring; diisi lapisan halus dari slanted()

def slanted(legs, t, b, k=8):
    """Tiang miring digambar 8x lalu diperkecil, supaya tepinya tidak bertangga."""
    big = Image.new("RGBA", (96 * k, 128 * k)); g = ImageDraw.Draw(big)
    for x0, x1 in legs:
        for l, r, c in ((-1, 5, INK), (0, 4, WOOD[2]), (0, 1.2, WOOD[4]), (2.9, 4, WOOD[0])):
            g.polygon([((x0 + l) * k, t * k), ((x0 + r) * k - 1, t * k),
                       ((x1 + r) * k - 1, (b + 1) * k), ((x1 + l) * k, (b + 1) * k)], fill=c)
    return big.resize((96, 128), Image.BOX)

# ====================== Menara: menara batu berapi, tanpa atap ======================
def stone_tower():
    h = House(11)
    rect, line, px = h.rect, h.line, h.px
    # badan batu, sedikit mengecil ke atas; kanan teduh
    body = [(31, 52), (65, 52), (68, 116), (28, 116)]
    for x, y in h.mask(body): px(x, y, STONE[0])
    inside = set(h.mask(body))
    for j, y in enumerate(range(52, 116, 5)):
        x = 26 - (j % 2) * 4
        while x < 70:
            w = h.rng.choice((6, 7, 8, 9))
            n = 3 if x < 38 else 2 if x < 56 else 1
            if h.rng.random() < .18: n += h.rng.choice((-1, 1))
            n = max(1, min(3, n))
            for yy in range(y, y + 4):
                for xx in range(x, x + w - 1):
                    if (xx, yy) in inside: px(xx, yy, STONE[n + 1 if yy == y else n])
            x += w
    h.stones(26, 109, 70, 117, 4, (6, 7, 8))
    # lubang panah
    for x, y in ((47, 62), (36, 79), (59, 79)):
        rect(x - 2, y - 2, x + 3, y + 10, STONE[3]); rect(x, y, x + 1, y + 8, DARK[0])
        line([(x - 2, y - 2), (x + 3, y - 2)], STONE[4]); line([(x - 2, y + 11), (x + 3, y + 11)], STONE[0])
    # pintu lengkung setinggi karakter
    h.g.pieslice([39, 90, 57, 108], 180, 360, fill=STONE[4]); rect(39, 99, 57, 116, STONE[3])
    line([(57, 99), (57, 116)], STONE[1])
    for y in range(102, 116, 5): line([(39, y), (41, y)], STONE[1]); line([(55, y), (57, y)], STONE[1])
    h.g.pieslice([42, 93, 54, 105], 180, 360, fill=WOOD[1]); rect(42, 99, 54, 115, WOOD[1])
    for x in range(43, 54, 3): line([(x, 96), (x, 115)], WOOD[2]); line([(x + 1, 96), (x + 1, 115)], WOOD[3 if x < 48 else 2])
    for y in (100, 110): line([(42, y), (54, y)], INK); px(43, y, STEEL[3]); px(53, y, STEEL[3])
    px(51, 106, GLOW[3]); px(51, 107, GLOW[1])
    rect(38, 116, 58, 118, STONE[3]); line([(38, 116), (58, 116)], STONE[4])
    h.lantern(34, 96)
    # lantai jaga menjorok di atas balok penyangga
    for x in range(28, 68, 8):
        h.g.polygon([(x, 52), (x + 3, 52), (x + 3, 58)], fill=WOOD[1]); line([(x, 52), (x + 3, 58)], WOOD[2])
    rect(24, 42, 72, 51, STONE[2]); rect(24, 42, 47, 51, STONE[3]); rect(62, 42, 72, 51, STONE[1])
    line([(24, 42), (72, 42)], STONE[4]); line([(24, 51), (72, 51)], STONE[0])
    for x in range(30, 72, 9): line([(x, 43), (x, 50)], STONE[0])
    # puncak terbuka: gerigi belakang (teduh) dan lantai jaga
    for x in (27, 38, 54, 65):
        rect(x, 30, x + 4, 37, STONE[1]); line([(x, 30), (x + 4, 30)], STONE[3])
    rect(26, 37, 70, 41, STONE[1]); line([(26, 37), (70, 37)], STONE[2])
    # tungku besi besar
    h.g.polygon([(36, 32), (60, 32), (55, 41), (41, 41)], fill=STEEL[1])
    h.g.polygon([(37, 33), (44, 33), (45, 40), (42, 40)], fill=STEEL[2])
    rect(35, 30, 61, 32, STEEL[2]); line([(35, 30), (61, 30)], STEEL[4]); line([(35, 32), (61, 32)], STEEL[0])
    for x in (40, 48, 56): px(x, 35, STEEL[3])
    # gerigi depan
    for x in (24, 34, 58, 68):
        rect(x, 36, x + 4, 42, STONE[3 if x < 48 else 2]); line([(x, 36), (x + 4, 36)], STONE[4])
    # api menyala
    fire = Image.new("RGBA", (96, 128)); f = ImageDraw.Draw(fire)
    FIRE = ramp("9a2c12 d8561a f59a28 ffcc4c fff4b0")
    f.polygon([(37, 29), (35, 22), (39, 24), (38, 15), (44, 20), (47, 7), (52, 17), (56, 12), (57, 21), (61, 18), (59, 29)], fill=FIRE[0])
    f.polygon([(38, 29), (37, 24), (41, 25), (40, 18), (45, 22), (48, 10), (52, 20), (55, 15), (55, 23), (59, 22), (58, 29)], fill=FIRE[1])
    f.polygon([(40, 29), (41, 22), (45, 25), (48, 14), (51, 23), (54, 20), (56, 29)], fill=FIRE[2])
    f.polygon([(43, 29), (44, 24), (46, 26), (48, 19), (51, 26), (53, 24), (53, 29)], fill=FIRE[3])
    f.polygon([(45, 29), (48, 23), (51, 29)], fill=FIRE[4])
    for x, y, n in ((42, 10, 2), (56, 6, 3), (51, 3, 2), (35, 16, 1), (61, 13, 2)):
        f.point((x, y), fill=FIRE[n]); f.point((x, y + 1), fill=FIRE[1])
    # cahaya api pada bibir tungku dan gerigi
    line([(41, 31), (55, 31)], FIRE[3])
    for x, y in ((38, 38), (57, 38), (34, 36), (58, 36)): px(x, y, FIRE[2]); px(x + 1, y, FIRE[2])
    # panji dinding, lumut, tong, peti
    rect(55, 57, 63, 73, RED[2]); line([(55, 57), (55, 73)], RED[3]); line([(63, 57), (63, 73)], RED[1])
    px(59, 73, STONE[1]); px(59, 72, STONE[1]); rect(54, 55, 64, 56, WOOD[3]); rect(58, 61, 60, 66, GLOW[3]); px(59, 60, GLOW[4])
    for x, y in ((31, 90), (32, 89), (33, 91), (30, 95), (31, 96), (64, 66), (66, 101), (65, 102), (34, 60)):
        px(x, y, LEAF[3]); px(x + 1, y, LEAF[2]); px(x, y + 1, LEAF[2])
    for x in (23, 36, 59, 72): px(x, 119, LEAF[3]); px(x + 1, 118, LEAF[4]); px(x + 2, 119, LEAF[3])
    save(h, "tower", 27, 69, top=fire)

# ====================== Menara Pemanah: menara kayu berkaki ======================
def archer_tower():
    h = House(23)
    rect, line, px = h.rect, h.line, h.px
    def post(x, t, b, lit=True):
        rect(x, t, x + 3, b, WOOD[2 if lit else 1])
        line([(x, t), (x, b)], WOOD[3 if lit else 2]); line([(x + 3, t), (x + 3, b)], WOOD[0])
    def foot(x, y):
        rect(x - 2, y, x + 5, y + 4, STONE[2]); line([(x - 2, y), (x + 5, y)], STONE[4]); line([(x - 2, y + 4), (x + 5, y + 4)], STONE[0])
    # kaki belakang dan silang
    for x in (36, 57): post(x, 57, 106, False); foot(x, 105)   # ujung atas tertutup dek
    # kaki depan, sedikit melebar ke bawah
    for x0, x1 in ((31, 27), (62, 66)):
        h.g.polygon([(x0, 60), (x0 + 3, 60), (x1 + 3, 113), (x1, 113)], fill=MARK)
        foot(x1, 112)
    for y in (68, 92):
        line([(30, y), (66, y + 20)], WOOD[2], 2); line([(66, y), (30, y + 20)], WOOD[2], 2)
    rect(29, 88, 66, 90, WOOD[3]); line([(29, 88), (66, 88)], PINE[3]); line([(29, 90), (66, 90)], WOOD[0])
    # tangga
    for x in (42, 53):
        rect(x, 60, x + 1, 117, PINE[2]); line([(x, 60), (x, 117)], PINE[3 if x < 48 else 1])
    for y in range(64, 116, 6): line([(44, y), (52, y)], PINE[3]); line([(44, y + 1), (52, y + 1)], WOOD[0])
    # tiang atap; di antaranya tembus pandang
    for x in (25, 68): post(x, 27, 56)
    line([(29, 36), (35, 30)], WOOD[2], 2); line([(68, 36), (62, 30)], WOOD[1], 2)
    # pemanah bertudung hijau: kepala 7 px, sama besar dengan karakter pemain
    h.g.ellipse([44, 38, 50, 44], fill=LEAF[2]); h.g.pieslice([44, 38, 50, 44], 180, 300, fill=LEAF[3])
    rect(45, 41, 49, 44, rgb("e8b888")); px(46, 42, INK); px(48, 42, INK); line([(45, 40), (49, 40)], LEAF[1])
    h.g.polygon([(43, 45), (51, 45), (52, 54), (42, 54)], fill=LEAF[2])
    rect(43, 46, 45, 53, LEAF[3]); line([(43, 46), (50, 53)], WOOD[1])
    line([(42, 41), (43, 45)], WOOD[3]); px(42, 40, WHITE_F)                            # anak panah di punggung
    h.g.arc([50, 37, 57, 53], 285, 75, fill=PINE[3], width=1); line([(55, 38), (55, 52)], PLASTER[4])
    line([(49, 46), (57, 45)], PINE[1]); px(58, 45, STEEL[4]); rect(52, 46, 53, 47, rgb("e8b888"))
    # dek dan pagar
    rect(22, 55, 74, 60, WOOD[2]); line([(22, 55), (74, 55)], PINE[3]); line([(22, 60), (74, 60)], WOOD[0])
    for x in range(27, 74, 7): line([(x, 56), (x, 59)], WOOD[0]); px(x + 2, 57, STEEL[2])
    for x in (23, 33, 61, 71):
        rect(x, 45, x + 2, 55, WOOD[3]); line([(x + 2, 45), (x + 2, 55)], WOOD[1])
    for y in (46, 51):
        for l, r in ((23, 38), (57, 73)):
            rect(l, y, r, y + 1, WOOD[3]); line([(l, y), (r, y)], PINE[3]); line([(l, y + 1), (r, y + 1)], WOOD[1])
    rect(59, 47, 66, 55, RED[2]); line([(59, 47), (66, 47)], RED[4]); px(62, 50, GLOW[3]); px(63, 50, GLOW[3]); px(62, 51, GLOW[2])
    # atap sirap limas dan panji
    pyramid(h, 8, 27, 28, SIRAP)
    line([(48, 2), (48, 9)], WOOD[2]); px(48, 1, GLOW[3])
    h.g.polygon([(49, 2), (62, 5), (49, 8)], fill=LEAF[3]); line([(49, 2), (62, 5)], LEAF[4])
    # di kaki menara: tong anak panah dan papan sasaran
    for x, t in ((24, 93), (27, 91), (30, 94)):
        line([(x, t + 2), (x, 105)], PINE[3]); line([(x - 1, t), (x - 1, t + 3)], WHITE_F); line([(x + 1, t), (x + 1, t + 3)], RED[3])
    h.barrel(22, 103, water=False)
    line([(63, 116), (67, 104)], WOOD[1], 2); line([(75, 116), (70, 104)], WOOD[2], 2)
    h.g.ellipse([62, 96, 75, 110], fill=THATCH[2]); h.g.ellipse([64, 98, 73, 108], fill=WHITE_F)
    h.g.ellipse([66, 100, 71, 106], fill=RED[2]); rect(68, 102, 69, 104, GLOW[3])
    line([(69, 103), (74, 99)], PINE[1]); px(74, 98, WHITE_F); px(75, 99, RED[3])
    for x in (20, 36, 57, 76): px(x, 119, LEAF[3]); px(x + 1, 118, LEAF[4]); px(x + 2, 119, LEAF[3])
    save(h, "tower_archer", 27, 69, [(29, 30, 67, 44), (29, 61, 66, 111)],
         under=slanted(((31, 27), (62, 66)), 58, 113))

WHITE_F = rgb("f2eedc")
stone_tower(); archer_tower()
