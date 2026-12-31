#!/usr/bin/env python3
"""Panji desa dan patung (Tahap 4D) -> assets/sprites/banner.png, statue.png.
Jalankan dari akar proyek: python3 tools/make_monuments.py
1 px art = 2 px dunia. Cahaya dari kiri atas, outline 1 px, bayangan tiga lapis.
banner.png: sel 32x64, dasar di baris 60. Kolom = 4 frame kibaran; baris 0 merah, 1 biru.
statue.png: sel 48x72, dasar di baris 68. 0 Penjaga Desa, 1 ayam jago batu.
Gaya mengikuti referensi/acuan_gaya.png (rancangan sendiri, tanpa potongan aset)."""
import math
from PIL import Image
from make_market import Art, ramp, WOOD, IRON, GOLD, RED, BLUE, LEAF, CREAM

MARBLE = ramp("70633a 9a9478 c2bc9e dcd6b8 f4efd4")
STONE = ramp("4a4636 6e6a52 8f8a6c b8b090 dcd4b0")


def banner(tones, frame):
    a = Art(32, 64, 20 + frame)

    def pole(b):
        b.rect(15, 8, 16, 57, WOOD[2]); b.line([(15, 8), (15, 57)], WOOD[3])
        b.rect(7, 13, 24, 14, WOOD[3]); b.line([(7, 14), (24, 14)], WOOD[1])   # palang
        for x in (6, 24): b.rect(x, 12, x + 1, 15, GOLD[2])
        b.poly([(16, 3), (18, 7), (16, 10), (13, 7)], GOLD[2])                 # mata tombak
        b.line([(15, 5), (14, 7)], GOLD[4])
    a.layer(pole)

    def foot(b):                                                              # umpak batu
        b.rect(11, 55, 20, 59, STONE[2]); b.line([(11, 55), (20, 55)], STONE[4])
        b.line([(19, 56), (19, 59)], STONE[1]); b.line([(11, 59), (20, 59)], STONE[1])
    a.layer(foot)

    def cloth(b):
        for x in range(8, 24):
            wave = math.sin((x - 8) / 2.6 - frame * math.pi / 2)
            end = 37 + round(wave * 1.4) - (5 - abs(x - 15.5) if 11 <= x <= 20 else 0)  # ekor bercabang
            shade = 3 if wave > 0.45 else 1 if wave < -0.45 else 2
            if x >= 22: shade -= 1
            for y in range(15, int(end) + 1): b.px(x, y, tones[max(0, shade)])
            b.px(x, 16, GOLD[2]); b.px(x, int(end) - 1, GOLD[2 if shade > 1 else 1])
        # Lambang desa: atap rumah di atas bulir padi.
        b.line([(11, 23), (16, 19), (20, 23)], GOLD[3])
        b.line([(12, 23), (16, 20), (19, 23)], GOLD[2])
        b.line([(16, 24), (16, 30)], GOLD[2])
        for y in (24, 26, 28):
            b.line([(13, y), (15, y + 1)], GOLD[3]); b.line([(19, y), (17, y + 1)], GOLD[2])
    a.layer(cloth)
    return a.finish(11, 20, 60)


def plinth(a, l, r, top, base):
    def paint(b):
        b.rect(l - 3, base - 4, r + 3, base, STONE[2])                          # undak bawah
        b.line([(l - 3, base - 4), (r + 3, base - 4)], STONE[4])
        b.line([(l - 3, base), (r + 3, base)], STONE[1])
        b.rect(l, top, r, base - 5, STONE[3])
        b.rect(r - 3, top, r, base - 5, STONE[2])
        b.rect(l - 1, top - 2, r + 1, top + 1, STONE[4]); b.line([(l - 1, top + 1), (r + 1, top + 1)], STONE[2])
        if base - top < 16: return                                              # alas pendek: tanpa plakat
        b.rect(l + 4, top + 4, r - 5, base - 8, STONE[2])                       # plakat
        b.line([(l + 4, base - 8), (r - 5, base - 8)], STONE[4])
        for y in range(top + 6, base - 9, 2): b.line([(l + 6, y), (r - 7, y)], GOLD[1])
    a.layer(paint)


def garden(a, l, r, base, count):
    """Sulur di alas dan petak bunga di kaki patung."""
    def paint(b):
        for _ in range(count):
            x, y = a.rng.randint(l, r), base - a.rng.randint(0, 3)
            b.oval(x - 2, y - 2, x + 2, y + 1, LEAF[a.rng.randint(1, 3)]); b.px(x - 1, y - 2, LEAF[4])
        for _ in range(count // 2):
            x, y = a.rng.randint(l, r), base - a.rng.randint(1, 4)
            b.px(x, y, a.rng.choice((RED[3], CREAM[4], GOLD[3])))
    a.layer(paint)


def vine(a, x, top, bottom):
    for y in range(top, bottom):
        x += a.rng.choice((-1, 0, 0, 1))
        a.px(x, y, LEAF[2])
        if y % 3 == 0: a.rect(x - 2 + 3 * (y % 2), y, x - 1 + 3 * (y % 2), y + 1, LEAF[3])


def guardian():
    a = Art(48, 72, 7)
    plinth(a, 13, 34, 48, 68)

    def cape(b):
        b.poly([(19, 22), (30, 22), (34, 45), (15, 45)], MARBLE[1])
        b.line([(18, 26), (16, 44)], MARBLE[2])
    a.layer(cape)

    def body(b):
        for x in (20, 26):                                                    # kaki
            b.rect(x, 36, x + 3, 45, MARBLE[2]); b.line([(x, 36), (x, 45)], MARBLE[3])
        b.poly([(19, 22), (30, 22), (29, 33), (31, 38), (18, 38), (20, 33)], MARBLE[3])  # baju zirah
        b.rect(27, 23, 29, 37, MARBLE[2]); b.line([(20, 23), (20, 31)], MARBLE[4])
        b.line([(20, 32), (29, 32)], MARBLE[1])
        b.oval(20, 11, 29, 21, MARBLE[3]); b.rect(20, 11, 29, 14, MARBLE[2])  # kepala berhelm
        b.line([(21, 11), (27, 11)], MARBLE[4]); b.line([(20, 15), (29, 15)], MARBLE[1])
        b.px(23, 17, MARBLE[0]); b.px(26, 17, MARBLE[0]); b.line([(22, 20), (27, 20)], MARBLE[1])
        b.rect(24, 7, 25, 10, MARBLE[3])
    a.layer(body)

    def spear(b):
        b.line([(34, 9), (34, 45)], MARBLE[2]); b.line([(33, 9), (33, 45)], MARBLE[3])
        b.poly([(33, 2), (36, 8), (33, 11), (31, 8)], MARBLE[4])
        b.rect(30, 25, 35, 28, MARBLE[3])                                       # tangan
    a.layer(spear)

    def shield(b):
        b.poly([(12, 24), (22, 24), (22, 34), (17, 40), (12, 34)], MARBLE[3])
        b.line([(12, 24), (21, 24)], MARBLE[4]); b.line([(13, 24), (13, 33)], MARBLE[4])
        b.poly([(17, 27), (20, 31), (17, 36), (14, 31)], MARBLE[2])
    a.layer(shield)
    vine(a, 15, 47, 63); vine(a, 31, 50, 65)
    garden(a, 8, 39, 68, 22)
    return a.finish(9, 38, 68)


def rooster():
    a = Art(48, 72, 9)
    plinth(a, 17, 30, 57, 68)

    def bird(b):
        for i, (x, y) in enumerate(((13, 38), (12, 43), (14, 48))):           # ekor
            b.g.line([(21, 50), (x + 3, y), (x, y + 4)], fill=MARBLE[3 - i], width=2)
        b.oval(18, 43, 31, 53, MARBLE[3]); b.oval(20, 46, 27, 51, MARBLE[2])
        b.poly([(26, 45), (28, 37), (32, 37), (31, 48)], MARBLE[3])
        b.oval(27, 34, 33, 40, MARBLE[3]); b.line([(28, 35), (31, 34)], MARBLE[4])
        for p in ((28, 32), (30, 31), (31, 33), (32, 41)): b.rect(p[0], p[1], p[0] + 1, p[1] + 1, MARBLE[2])
        b.rect(34, 37, 35, 38, STONE[1]); b.px(30, 36, MARBLE[0])
        for x in (23, 27): b.line([(x, 53), (x, 55)], STONE[1])
    a.layer(bird)
    garden(a, 13, 34, 68, 10)
    return a.finish(14, 33, 68)


def main():
    flags = Image.new("RGBA", (128, 128))
    for row, tones in enumerate((RED, BLUE)):
        for f in range(4): flags.paste(banner(tones, f), (f * 32, row * 64))
    flags.save("assets/sprites/banner.png")
    stat = Image.new("RGBA", (96, 72))
    stat.paste(guardian(), (0, 0)); stat.paste(rooster(), (48, 0))
    stat.save("assets/sprites/statue.png")
    print("assets/sprites/banner.png, statue.png")


if __name__ == "__main__":
    main()
