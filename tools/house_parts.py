#!/usr/bin/env python3
"""Potongan gambar bersama untuk tools/make_houses.py. Resepnya sama dengan
tools/make_house.py (rumah contoh): sel 96x96, titik (48,72), dasar dinding baris 85,
cahaya dari kiri atas, outline 1 px, bayangan tiga lapis."""
import random
from PIL import Image, ImageDraw
from make_tree import outline, rgb

W = H = 96
ramp = lambda s: [rgb(h) for h in s.split()]
INK = rgb("20140a")
WOOD = ramp("412e19 5d4123 824d26 a87139 c99a5a")
STONE = ramp("4a4636 70633a 8f8a6c b8b090 dcd4b0")
PLASTER = ramp("8f7650 b89c6c d6bd88 ead6a2 f6e8bc")
LEAF = ramp("1b2f29 2c472c 416a32 5f8a36 8fae45")
GLOW = ramp("6b3a1c b8702a e8a838 ffd66a fff0b0")
RED = ramp("5a1a14 8a2a1e b33a2a d9483b f0786a")
BLUE = ramp("1f3644 2f576a 3f7482 5a93a0 8dbcc0")
THATCH = ramp("5d4123 8f6a2a c29638 e0b84c f4d878")

class House:
    def __init__(self, seed):
        self.im = Image.new("RGBA", (W, H))
        self.g = ImageDraw.Draw(self.im)
        self.rng = random.Random(seed)

    def px(self, x, y, c):
        if 0 <= x < W and 0 <= y < H: self.im.putpixel((int(x), int(y)), c)
    def rect(self, l, t, r, b, c): self.g.rectangle([l, t, r, b], fill=c)
    def line(self, pts, c, w=1): self.g.line(pts, fill=c, width=w)
    def mask(self, pts):
        m = Image.new("1", (W, H)); ImageDraw.Draw(m).polygon(pts, fill=1)
        a = m.load()
        return [(x, y) for y in range(H) for x in range(W) if a[x, y]]

    def plaster(self, pts, shade_from=999, tones=PLASTER):
        for x, y in self.mask(pts):
            n = 2 if x >= shade_from else 3
            r = self.rng.random()
            self.px(x, y, tones[n - 1 if r < .05 else n + 1 if r > .97 else n])

    def stones(self, l, t, r, b, course=3, widths=(4, 5, 6)):
        self.rect(l, t, r, b, STONE[0])
        for j, y in enumerate(range(t, b + 1, course)):
            x = l - (j % 2) * 3
            while x <= r:
                w = self.rng.choice(widths)
                x0, x1, y1 = max(x, l), min(x + w - 2, r), min(y + course - 2, b)
                if x0 <= x1:
                    n = self.rng.choice((2, 2, 3)) - (x > r - 10)
                    self.rect(x0, y, x1, y1, STONE[n]); self.line([(x0, y), (x1, y)], STONE[n + 1])
                x += w

    def beam(self, l, t, r, b):
        self.rect(l, t, r, b, WOOD[2])
        if r - l >= b - t: self.line([(l, t), (r, t)], WOOD[3]); self.line([(l, b), (r, b)], WOOD[0])
        else: self.line([(l, t), (l, b)], WOOD[3]); self.line([(r, t), (r, b)], WOOD[0])

    def door(self, l, t, r, tones=WOOD, double=False):
        """Pintu lengkung berbingkai batu, kaki di baris 83, dua anak tangga."""
        d = r - l
        self.g.pieslice([l, t, r, t + d], 180, 360, fill=STONE[3]); self.rect(l, t + d // 2, r, 83, STONE[2])
        for y in range(t + d // 2 + 1, 84, 4): self.line([(l, y), (r, y)], STONE[0])
        self.line([(l, t + d // 2), (l, 83)], STONE[4]); self.line([(r, t + d // 2), (r, 83)], STONE[1])
        self.g.pieslice([l + 2, t + 2, r - 2, t + d - 2], 180, 360, fill=tones[0])
        self.rect(l + 2, t + d // 2, r - 2, 83, tones[0])
        self.g.pieslice([l + 3, t + 3, r - 3, t + d - 3], 180, 360, fill=tones[2])
        for x in range(l + 3, r - 2):
            n = (x - l - 3) % 4
            self.line([(x, t + d // 2), (x, 83)], tones[1 if n == 3 else 3 if n == 0 else 2])
        for y in (t + d // 2 + 3, 78):
            self.line([(l + 3, y), (r - 3, y)], INK); self.px(l + 4, y, STONE[3]); self.px(r - 4, y, STONE[3])
        if double:
            self.line([((l + r) // 2, t + 3), ((l + r) // 2, 83)], INK)
            for x in ((l + r) // 2 - 2, (l + r) // 2 + 2): self.px(x, 74, GLOW[3])
        else:
            self.px(r - 5, 74, GLOW[3]); self.px(r - 5, 75, GLOW[1])
        self.rect(l - 1, 84, r + 2, 86, STONE[3]); self.line([(l - 1, 84), (r + 2, 84)], STONE[4])
        self.rect(l - 3, 87, r + 4, 88, STONE[2]); self.line([(l - 3, 87), (r + 4, 87)], STONE[3])

    def window(self, x, y, w=10, h=10, shutter=LEAF, flowers=True):
        self.rect(x, y, x + w, y + h, WOOD[0]); self.rect(x + 1, y + 1, x + w - 1, y + h - 1, GLOW[2])
        self.rect(x + 2, y + 2, x + 4, y + 4, GLOW[4])
        self.line([(x + w // 2, y + 1), (x + w // 2, y + h - 1)], WOOD[1])
        self.line([(x + 1, y + h // 2), (x + w - 1, y + h // 2)], WOOD[1])
        for x0 in (x - 3, x + w + 1):
            self.rect(x0, y, x0 + 2, y + h, shutter[2]); self.line([(x0, y), (x0, y + h)], shutter[3])
            for yy in range(y + 2, y + h, 3): self.line([(x0, yy), (x0 + 2, yy)], shutter[1])
        if not flowers:
            self.line([(x - 1, y + h + 1), (x + w + 1, y + h + 1)], WOOD[4])
            return
        b = y + h + 2
        self.rect(x - 2, b, x + w + 2, b + 3, WOOD[2]); self.line([(x - 2, b), (x + w + 2, b)], WOOD[3])
        self.line([(x - 2, b + 3), (x + w + 2, b + 3)], WOOD[0])
        for xx in range(x - 1, x + w + 2): self.px(xx, b - 1, LEAF[3 if xx % 2 else 2])
        for i, xx in enumerate(range(x, x + w, 3)):
            c = (RED[3], GLOW[3], rgb("f08aa0"))[i % 3]
            self.px(xx, b - 2, c); self.px(xx + 1, b - 2, c); self.px(xx, b - 3, GLOW[4])

    def round_window(self, cx, cy, rim=STONE):
        g = self.g
        g.ellipse([cx - 7, cy - 6, cx + 7, cy + 6], fill=rim[2]); g.ellipse([cx - 7, cy - 6, cx + 6, cy + 5], fill=rim[3])
        g.ellipse([cx - 5, cy - 4, cx + 4, cy + 4], fill=WOOD[0]); g.ellipse([cx - 4, cy - 3, cx + 3, cy + 3], fill=GLOW[2])
        self.line([(cx - 1, cy - 3), (cx - 1, cy + 3)], WOOD[0]); self.line([(cx - 4, cy), (cx + 3, cy)], WOOD[0])
        self.px(cx - 3, cy - 2, GLOW[4])

    def tile_slope(self, pts, sign, base, tones, apex=48):
        for x, y in self.mask(pts):
            u = (apex - x) * sign
            v = y - u
            row = (u + 40) // 6
            k, c = (u + 40) % 6, (v + (row % 2) * 2 + 80) % 5
            n = base + (1 if c == 1 else 0) - (1 if c == 4 else 0)
            if k == 5: n = base - 2 if c not in (1, 2) else base - 1
            elif k == 0: n = base - 1
            elif k == 4 and c in (1, 2): n += 1
            if self.rng.random() < .025: n += self.rng.choice((-1, 1))
            self.px(x, y, tones[max(0, min(4, n))])

    def lantern(self, x, y):
        self.line([(x - 1, y), (x + 2, y)], INK); self.rect(x, y + 1, x + 3, y + 6, INK)
        self.rect(x + 1, y + 2, x + 2, y + 5, GLOW[3]); self.px(x + 1, y + 2, GLOW[4])

    def barrel(self, x, y, water=True):
        self.rect(x + 1, y, x + 9, y + 14, WOOD[2]); self.rect(x, y + 3, x + 10, y + 11, WOOD[2])
        self.line([(x + 2, y + 1), (x + 2, y + 13)], WOOD[3]); self.line([(x + 8, y + 2), (x + 8, y + 13)], WOOD[1])
        self.line([(x + 5, y + 1), (x + 5, y + 13)], WOOD[1])
        for yy in (y + 3, y + 11): self.line([(x, yy), (x + 10, yy)], STONE[1]); self.px(x + 2, yy, STONE[3])
        self.g.ellipse([x + 1, y - 2, x + 9, y + 2], fill=WOOD[0])
        self.g.ellipse([x + 2, y - 1, x + 8, y + 1], fill=BLUE[2] if water else WOOD[3])
        if water: self.px(x + 4, y, BLUE[4])

    def crate(self, x, y, w=11, h=10):
        self.rect(x, y, x + w, y + h, WOOD[2]); self.rect(x, y, x + w, y + 2, WOOD[3])
        self.line([(x, y), (x + w, y)], WOOD[4]); self.line([(x, y + h), (x + w, y + h)], WOOD[0])
        for xx in (x, x + w): self.line([(xx, y), (xx, y + h)], WOOD[0])
        self.line([(x + 2, y + 4), (x + w - 2, y + h - 2)], WOOD[1])

    def sack(self, x, y):
        self.g.ellipse([x, y + 2, x + 9, y + 12], fill=PLASTER[2]); self.g.ellipse([x + 1, y + 3, x + 6, y + 9], fill=PLASTER[3])
        self.rect(x + 3, y, x + 6, y + 3, PLASTER[2]); self.line([(x + 3, y + 3), (x + 6, y + 3)], WOOD[1])
        self.line([(x + 2, y + 12), (x + 7, y + 12)], PLASTER[0])

    def grass(self, xs):
        for x in xs:
            self.px(x, 86, LEAF[3]); self.px(x + 1, 85, LEAF[4]); self.px(x + 1, 86, LEAF[2]); self.px(x + 2, 86, LEAF[3])

    def save(self, name, base, outlined=False):
        """base = (kiri, kanan) alas bayangan."""
        im = self.im if outlined else outline(self.im, INK)
        l, r = base
        shadow = Image.new("RGBA", (W, H))
        for grow, a in ((3, 30), (1, 34), (0, 30)):
            layer = Image.new("RGBA", (W, H))
            ImageDraw.Draw(layer).polygon([(l - grow, 83), (r - 10, 60 - grow), (r + grow, 66), (r + 3 + grow, 82),
                (r - 4 + grow, 88 + grow), (l + 4 - grow, 88 + grow)], fill=(28, 36, 20, a))
            shadow.alpha_composite(layer)
        shadow.alpha_composite(im)
        path = "assets/sprites/%s.png" % name
        shadow.save(path)
        print(path, "gambar", im.getbbox(), "dengan bayangan", shadow.getbbox())
