#!/usr/bin/env python3
"""Peti, tong, dan lapak pasar (Tahap 4C) -> assets/sprites/market_props.png, market_stall.png.
Jalankan dari akar proyek: python3 tools/make_market.py
1 px art = 2 px dunia. Cahaya dari kiri atas, outline 1 px, bayangan tiga lapis.
market_props.png: 5 sel 32x40, dasar benda di baris 36.
  0 tong, 1 peti kayu, 2 peti buah, 3 peti besi, 4 tumpukan peti dan tong.
market_stall.png: 2 sel 56x60, dasar di baris 56. 0 lapak sayur, 1 lapak roti dan tembikar.
Gaya mengikuti referensi/acuan_gaya.png (digambar sendiri, tanpa potongan aset)."""
import random
from PIL import Image, ImageDraw
from make_tree import outline, rgb

ramp = lambda s: [rgb(h) for h in s.split()]
INK = rgb("20140a")
WOOD = ramp("412e19 5d4123 824d26 a87139 c99a5a")
DARK = ramp("2a1c10 412e19 5d4123 7a5230 96703e")
IRON = ramp("2e2c28 4a4636 6e6a58 98947c c4c0a4")
GOLD = ramp("6b3a1c b8702a e8a838 ffd66a fff0b0")
RED = ramp("5a1a14 8a2a1e b33a2a d9483b f0786a")
BLUE = ramp("2f576a 3f7482 5a93a0 8dbcc0 bcdad4")
CREAM = ramp("8f7650 b89c6c d6bd88 ead6a2 f6e8bc")
LEAF = ramp("1b2f29 2c472c 416a32 5f8a36 8fae45")
ORANGE = ramp("6b3a1c a8561e d97a24 f29c34 ffc060")
CLAY = ramp("5a2418 8a3a22 ad5030 c96a3a e08c50")
BREAD = ramp("6b3a1c 9c5e28 c4873a e0a850 f4cc78")


class Art:
    def __init__(self, w, h, seed):
        self.w, self.h = w, h
        self.im = Image.new("RGBA", (w, h))
        self.g = ImageDraw.Draw(self.im)
        self.rng = random.Random(seed)

    def px(self, x, y, c):
        if 0 <= x < self.w and 0 <= y < self.h: self.im.putpixel((x, y), c)

    def rect(self, l, t, r, b, c): self.g.rectangle([l, t, r, b], fill=c)
    def line(self, pts, c): self.g.line(pts, fill=c)
    def poly(self, pts, c): self.g.polygon(pts, fill=c)
    def oval(self, l, t, r, b, c): self.g.ellipse([l, t, r, b], fill=c)

    def layer(self, paint):
        """Benda depan digambar terpisah supaya punya outline sendiri."""
        made = Art(self.w, self.h, self.rng.random())
        paint(made)
        self.im.alpha_composite(outline(made.im, INK))

    def finish(self, left, right, base):
        """Bayangan lembut tiga lapis, sedikit ke kanan."""
        out = Image.new("RGBA", (self.w, self.h))
        for grow, a in ((2, 28), (1, 34), (0, 36)):
            layer = Image.new("RGBA", (self.w, self.h))
            ImageDraw.Draw(layer).ellipse([left - grow, base - 4 - grow, right + 3 + grow, base + 2 + grow], fill=(28, 36, 20, a))
            out.alpha_composite(layer)
        out.alpha_composite(self.im)
        return out


# ---------- Benda satuan ----------
def barrel(a, cx, base):
    """Tong: 13 px lebar, 17 px tinggi, perut membulat, dua gelang besi."""
    top = base - 16
    for y in range(top + 2, base + 1):
        half = 6 if top + 5 <= y <= base - 4 else 5
        for x in range(cx - half, cx + half + 1):
            u = x - cx
            n = 3 if -4 <= u <= -2 else 2 if u <= 1 else 1
            if (u + 6) % 3 == 0: n -= 1                      # sambungan papan
            a.px(x, y, WOOD[max(0, n)])
    for y in (top + 5, base - 3):
        half = 6 if y == top + 5 else 5
        a.line([(cx - half, y), (cx + half, y)], IRON[1])
        a.line([(cx - half + 1, y), (cx - 2, y)], IRON[3])
    a.oval(cx - 5, top, cx + 5, top + 4, WOOD[3])
    a.oval(cx - 4, top + 1, cx + 4, top + 3, WOOD[2])
    a.line([(cx - 3, top + 2), (cx + 3, top + 2)], WOOD[1])
    a.line([(cx - 3, top), (cx + 1, top)], WOOD[4])


def crate(a, l, base, w=14, h=11, lid=True):
    """Peti kayu: tutup miring di atas, muka depan berbingkai dan bersilang."""
    r, t = l + w - 1, base - h + 1
    a.rect(l, t, r, base, WOOD[2])
    for x in range(l + 2, r - 1, 3): a.line([(x, t + 2), (x, base - 2)], WOOD[1])
    a.line([(l + 2, base - 2), (r - 2, t + 2)], WOOD[3])
    a.line([(l + 3, base - 2), (r - 2, t + 3)], WOOD[0])
    for box in ((l, t, r, t + 1), (l, base - 1, r, base), (l, t, l + 1, base), (r - 1, t, r, base)):
        a.rect(*box, WOOD[3])
    a.line([(r, t), (r, base)], WOOD[1])
    a.line([(l, base), (r, base)], WOOD[0])
    for x, y in ((l + 1, t + 1), (r - 1, t + 1), (l + 1, base - 1), (r - 1, base - 1)): a.px(x, y, IRON[1])
    if lid:
        a.rect(l, t - 5, r, t - 1, WOOD[3])
        a.line([(l, t - 5), (r, t - 5)], WOOD[4])
        a.line([(l, t - 3), (r, t - 3)], WOOD[2])
        a.line([(l, t - 1), (r, t - 1)], WOOD[1])


def fruit_crate(a, l, base, tones, w=14):
    """Peti terbuka penuh buah."""
    r, t = l + w - 1, base - 7
    a.rect(l, t - 4, r, t, DARK[1])
    for j, y in enumerate((t - 4, t - 2, t)):
        for x in range(l + 1 + (j % 2) * 2, r - 1, 4):
            a.rect(x, y - 1, x + 2, y, tones[2]); a.px(x, y - 1, tones[4]); a.px(x + 2, y, tones[1])
    a.rect(l, t + 1, r, base, WOOD[2])
    a.line([(l, t + 1), (r, t + 1)], WOOD[4]); a.line([(l, t + 4), (r, t + 4)], WOOD[0])
    a.line([(l, base), (r, base)], WOOD[0])
    for x in (l, r - 1): a.rect(x, t - 1, x + 1, base, WOOD[3])


def chest(a, l, base, w=20):
    """Peti berlapis besi: tutup lengkung, dua sabuk, gembok emas."""
    r = l + w - 1
    top = base - 16
    for y in range(top, base + 1):
        inset = {0: 3, 1: 1}.get(y - top, 0)
        n = 4 if y - top < 2 else 3 if y - top < 5 else 2 if y - top < 9 else 1
        a.line([(l + inset, y), (r - inset, y)], DARK[n] if y < base - 7 else DARK[2])
    a.line([(l, top + 8), (r, top + 8)], IRON[1])
    a.line([(l, top + 9), (r, top + 9)], IRON[3])
    for y in (top + 4, base - 3): a.line([(l + 1, y), (r - 1, y)], DARK[0])
    for x in (l, l + 4, r - 5, r - 1):
        a.rect(x, top + (3 if x == l else 0 if l < x < r - 1 else 3), x + 1, base, IRON[2])
        a.line([(x, top + 3 if x in (l, r - 1) else top), (x, base)], IRON[3])
        for y in (top + 6, base - 2): a.px(x + 1, y, IRON[4])
    a.line([(l, base), (r, base)], IRON[1])
    m = l + w // 2
    a.rect(m - 2, top + 7, m + 1, top + 12, GOLD[2])
    a.line([(m - 2, top + 7), (m + 1, top + 7)], GOLD[4])
    a.line([(m - 1, top + 10), (m - 1, top + 11)], INK); a.line([(m, top + 10), (m, top + 11)], GOLD[1])


def props():
    cells = []
    a = Art(32, 40, 1)
    a.layer(lambda b: barrel(b, 15, 35))
    cells.append(a.finish(9, 21, 36))
    a = Art(32, 40, 2)
    a.layer(lambda b: crate(b, 8, 35, 16, 12))
    cells.append(a.finish(8, 23, 36))
    a = Art(32, 40, 3)
    a.layer(lambda b: fruit_crate(b, 8, 35, RED, 16))
    cells.append(a.finish(8, 23, 36))
    a = Art(32, 40, 4)
    a.layer(lambda b: chest(b, 5, 35, 22))
    cells.append(a.finish(5, 26, 36))
    a = Art(32, 40, 5)                                  # tumpukan: dua peti dan tong
    a.layer(lambda b: crate(b, 3, 33, 14, 11))
    a.layer(lambda b: crate(b, 5, 19, 11, 8))
    a.layer(lambda b: barrel(b, 22, 35))
    cells.append(a.finish(3, 27, 36))
    sheet = Image.new("RGBA", (32 * len(cells), 40))
    for i, c in enumerate(cells): sheet.paste(c, (i * 32, 0))
    return sheet


# ---------- Lapak ----------
def stall(seed, cloth, stripe, goods):
    a = Art(56, 60, seed)

    def posts(b):
        for x in (6, 47):
            b.rect(x, 16, x + 2, 55, WOOD[2])
            b.line([(x, 16), (x, 55)], WOOD[3]); b.line([(x + 2, 16), (x + 2, 55)], WOOD[0])
    a.layer(posts)

    def counter(b):                                      # rendah: pedagang di belakangnya terlihat
        b.rect(4, 44, 51, 47, WOOD[3])                  # daun meja
        b.line([(4, 44), (51, 44)], WOOD[4]); b.line([(4, 46), (51, 46)], WOOD[2])
        b.rect(5, 48, 50, 55, WOOD[1])
        for x in range(5, 51):
            n = (x - 5) % 6
            b.line([(x, 49), (x, 54)], WOOD[0 if n == 5 else 2 if n in (0, 1) else 1])
        b.line([(5, 48), (50, 48)], WOOD[0]); b.line([(5, 55), (50, 55)], WOOD[0])
        # Kain penutup muka meja, sewarna tenda.
        b.rect(16, 48, 39, 51, cloth[2])
        for x in range(16, 40):
            if (x - 16) // 4 % 2: b.line([(x, 48), (x, 51)], stripe[2])
        for x in range(16, 40, 4):
            c = stripe[2] if (x - 16) // 4 % 2 else cloth[2]
            b.rect(x + 1, 52, x + 2, 52, c)
        b.line([(16, 48), (39, 48)], cloth[0])
    a.layer(counter)
    goods(a)

    def awning(b):
        # Atap kain melandai ke depan: belakang lebih sempit, garis lebar berselang.
        for y in range(4, 19):
            f = (y - 4) / 14
            left, right = round(9 - 7 * f), round(46 + 7 * f)
            for x in range(left, right + 1):
                k = int((x - left) / (right - left + 1) * 9)
                tones = cloth if k % 2 == 0 else stripe
                n = 3 if y < 9 else 2 if y < 16 else 1
                if x > right - 5: n -= 1
                if y == 4: n = 4
                b.px(x, y, tones[max(0, n)])
        for k in range(9):                              # tepi berumbai
            l = 2 + round(k * 52 / 9); r = 2 + round((k + 1) * 52 / 9) - 1
            tones = cloth if k % 2 == 0 else stripe
            b.rect(l, 19, r, 20, tones[2])
            b.line([(l + 1, 21), (r - 1, 21)], tones[1]); b.line([(l + 2, 22), (r - 2, 22)], tones[1])
        b.line([(2, 19), (53, 19)], cloth[0])
    a.layer(awning)
    return a.finish(4, 51, 56)


def vegetables(a):
    def paint(b):
        for l, tones in ((7, RED), (21, ORANGE), (35, LEAF)):
            b.rect(l, 41, l + 12, 47, WOOD[2])
            b.rect(l + 1, 40, l + 11, 45, DARK[1])
            for j, y in enumerate((41, 43, 45)):
                for x in range(l + 1 + (j % 2), l + 10, 3):
                    b.rect(x, y - 1, x + 1, y, tones[2]); b.px(x, y - 1, tones[4])
                    if tones is ORANGE: b.px(x + 1, y - 2, LEAF[3])
            b.line([(l, 46), (l + 12, 46)], WOOD[4]); b.line([(l, 47), (l + 12, 47)], WOOD[1])
    a.layer(paint)

    def strings(b):                                     # untaian cabai dan bawang di tiang
        for y in (25, 28, 31):
            b.rect(10, y, 11, y + 1, RED[3]); b.px(10, y, RED[4])
            b.rect(44, y, 46, y + 1, CREAM[3]); b.px(44, y, CREAM[4])
        b.line([(10, 23), (10, 25)], LEAF[2]); b.line([(45, 23), (45, 25)], WOOD[2])
    a.layer(strings)


def bakery(a):
    def paint(b):
        b.rect(7, 43, 27, 47, WOOD[2])                  # nampan roti
        b.line([(7, 43), (27, 43)], WOOD[4])
    def pots(b):
        for cx, t, half, tones in ((34, 36, 4, CLAY), (43, 39, 4, BLUE), (49, 41, 2, CLAY)):
            b.oval(cx - half, t + 2, cx + half, 46, tones[2])
            b.rect(cx - half + 2, t, cx + half - 2, t + 3, tones[2])
            b.line([(cx - half + 1, t), (cx + half - 1, t)], tones[3])
            b.line([(cx - half + 1, t + 4), (cx - half + 1, t + 6)], tones[4])
            b.line([(cx + half - 1, t + 5), (cx + half - 1, 44)], tones[1])
    a.layer(paint)
    for x, y in ((11, 35), (19, 35), (7, 39), (15, 39), (22, 39)):      # roti, satu-satu
        def loaf(b, x=x, y=y):
            b.oval(x, y, x + 6, y + 4, BREAD[3])
            b.line([(x + 2, y), (x + 4, y)], BREAD[4]); b.line([(x + 1, y + 4), (x + 5, y + 4)], BREAD[1])
            b.line([(x + 2, y + 2), (x + 3, y + 1)], BREAD[1]); b.line([(x + 4, y + 3), (x + 5, y + 2)], BREAD[2])
        a.layer(loaf)
    a.layer(pots)

    def sausages(b):
        for x in (10, 44):
            b.line([(x + 1, 23), (x + 1, 25)], WOOD[2])
            b.rect(x, 26, x + 2, 32, CLAY[1]); b.line([(x, 26), (x, 31)], CLAY[3])
    a.layer(sausages)


def main():
    props().save("assets/sprites/market_props.png")
    sheet = Image.new("RGBA", (112, 60))
    sheet.paste(stall(11, BLUE, CREAM, vegetables), (0, 0))
    sheet.paste(stall(12, RED, CREAM, bakery), (56, 0))
    sheet.save("assets/sprites/market_stall.png")
    print("assets/sprites/market_props.png, market_stall.png")


if __name__ == "__main__":
    main()
