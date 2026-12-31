#!/usr/bin/env python3
"""Kincir air dan obor (Tahap 4E) -> assets/sprites/mill.png, torch.png.
Jalankan dari akar proyek: python3 tools/make_mill.py
1 px art = 2 px dunia. Cahaya dari kiri atas, outline 1 px, bayangan tiga lapis.
mill.png: 4 frame 96x88, dasar di baris 84 (roda berputar, air beriak).
torch.png: 4 frame 16x40, dasar di baris 36 (api bergoyang; efek cahaya menyusul di Tahap 7A).
Gaya mengikuti referensi/acuan_gaya.png (rancangan sendiri, tanpa potongan aset)."""
import math, random
from PIL import Image
from make_market import Art, ramp, barrel, WOOD, DARK, IRON, GOLD, RED, BLUE, LEAF, CREAM

STONE = ramp("4a4636 70633a 8f8a6c b8b090 dcd4b0")
THATCH = ramp("5d4123 8f6a2a c29638 e0b84c f4d878")


def stones(a, l, t, r, b):
    a.rect(l, t, r, b, STONE[0])
    for j, y in enumerate(range(t, b + 1, 3)):
        x = l - (j % 2) * 3
        while x <= r:
            w = a.rng.choice((4, 5, 6))
            x0, x1 = max(x, l), min(x + w - 2, r)
            if x0 <= x1:
                n = a.rng.choice((2, 2, 3))
                a.rect(x0, y, x1, min(y + 1, b), STONE[n]); a.line([(x0, y), (x1, y)], STONE[n + 1])
            x += w


def hut(a):
    def wall(b):
        stones(b, 46, 70, 89, 82)
        b.rect(48, 44, 87, 69, CREAM[3]); b.rect(78, 44, 87, 69, CREAM[2])
        for x in (48, 66, 86): b.rect(x, 44, x + 1, 69, WOOD[2]); b.line([(x, 44), (x, 69)], WOOD[3])
        b.rect(48, 56, 87, 57, WOOD[2]); b.line([(48, 57), (87, 57)], WOOD[0])
        b.oval(69, 59, 83, 73, DARK[0]); b.rect(69, 66, 83, 82, DARK[0])     # pintu
        b.rect(71, 66, 81, 82, DARK[2])
        for x in (73, 76, 79): b.line([(x, 66), (x, 82)], DARK[1])
        b.px(79, 74, GOLD[3])
        b.rect(53, 60, 61, 66, DARK[0]); b.rect(54, 61, 60, 65, BLUE[1]); b.line([(57, 61), (57, 65)], WOOD[2])
    a.layer(wall)

    def roof(b):
        b.poly([(52, 18), (82, 18), (94, 46), (40, 46)], THATCH[2])
        for _ in range(260):
            y = b.rng.randint(19, 45)
            half = 15 + (y - 18) * 27 / 28
            x = int(b.rng.uniform(67 - half + 1, 67 + half - 1))
            n = b.rng.choice((3, 3, 4)) if x < 66 else b.rng.choice((1, 1, 3))
            b.line([(x, y), (x + (-1 if x < 67 else 1), min(45, y + 3))], THATCH[n])
        for y in (29, 37): b.line([(52 - (y - 18) // 2, y), (82 + (y - 18) // 2, y)], THATCH[1])
        for x in range(41, 94, 3): b.line([(x, 46), (x, 47 + x % 2)], THATCH[1])
        b.rect(50, 15, 84, 18, WOOD[2]); b.line([(50, 15), (84, 15)], WOOD[4])
    a.layer(roof)


def pool(a, frame):
    def paint(b):
        b.oval(2, 68, 54, 85, STONE[2])
        b.oval(5, 70, 51, 82, BLUE[1]); b.oval(7, 72, 49, 82, BLUE[2])
        for i, (x, y) in enumerate(((10, 75), (41, 74), (16, 80), (36, 80), (45, 77))):
            dx = (frame + i) % 4
            b.line([(x + dx - 1, y), (x + dx + 2, y)], BLUE[3 if (frame + i) % 2 else 4])
        for x in range(5, 50, 6):                                           # batu bibir depan
            y = 82 + round(2.5 * math.sin((x - 5) / 45 * math.pi))
            b.oval(x, y - 2, x + 5, y + 1, STONE[3]); b.line([(x + 1, y - 2), (x + 3, y - 2)], STONE[4])
    a.layer(paint)


def wheel(a, frame):
    cx, cy, turn = 28, 52, frame * math.pi / 16                              # 4 frame = satu jarak jari
    at = lambda ang, r: (round(cx + r * math.cos(ang)), round(cy + r * math.sin(ang)))

    def paint(b):
        for i in range(8):
            ang = turn + i * math.pi / 4
            b.g.line([(cx, cy), at(ang, 19)], fill=WOOD[1], width=3)
            b.line([(cx, cy), at(ang, 19)], WOOD[3])
        for r, c, w in ((22, WOOD[2], 4), (22, WOOD[4], 1), (13, WOOD[1], 2)):
            b.g.ellipse([cx - r, cy - r, cx + r, cy + r], outline=c, width=w)
        for i in range(16):                                                  # sudu
            ang = turn * 1 + i * math.pi / 8
            b.g.line([at(ang, 20), at(ang, 25)], fill=DARK[3], width=3)
            b.px(*at(ang, 25), WOOD[4])
        b.oval(cx - 4, cy - 4, cx + 4, cy + 4, IRON[2]); b.oval(cx - 2, cy - 2, cx, cy, IRON[4])
    a.layer(paint)

    def splash(b):
        for i in range(10):
            x = 17 + i * 2 + (frame + i) % 3
            y = 74 - ((frame * 2 + i * 3) % 5)
            b.px(x, y, BLUE[4]); b.px(x, y + 1, BLUE[3])
        b.line([(14, 76), (42, 76)], BLUE[3])
    a.layer(splash)


def mill(frame):
    a = Art(96, 88, 31)
    hut(a)
    pool(a, frame)
    a.layer(lambda b: (b.rect(28, 50, 50, 54, WOOD[1]), b.line([(28, 50), (50, 50)], WOOD[3])))   # as roda
    wheel(a, frame)
    a.layer(lambda b: barrel(b, 62, 83))
    return a.finish(3, 90, 83)


def torch(frame):
    a = Art(16, 40, 41)

    def post(b):
        b.rect(7, 16, 8, 35, WOOD[2]); b.line([(7, 16), (7, 35)], WOOD[3])
        b.rect(5, 33, 10, 35, STONE[2]); b.line([(5, 33), (10, 33)], STONE[4])
        b.poly([(4, 13), (11, 13), (9, 18), (6, 18)], IRON[2]); b.line([(4, 13), (11, 13)], IRON[4])
    a.layer(post)

    def flame(b):
        sway, tall = (0, 1, 0, -1)[frame], (0, 1, 2, 1)[frame]
        b.poly([(4, 12), (5, 8), (7 + sway, 3 + tall), (8, 7), (10 + sway, 5 + tall), (11, 9), (11, 12)], RED[3])
        b.poly([(5, 12), (6, 8), (7 + sway, 6 + tall), (10, 10), (10, 12)], GOLD[2])
        b.rect(7, 9, 8, 12, GOLD[3]); b.px(7, 11, GOLD[4])
        b.px(12 - frame % 2 * 8, 6 - frame, GOLD[3])                          # percik
    a.layer(flame)
    return a.finish(5, 9, 35)


def main():
    for name, w, h, make in (("mill", 96, 88, mill), ("torch", 16, 40, torch)):
        sheet = Image.new("RGBA", (w * 4, h))
        for f in range(4): sheet.paste(make(f), (f * w, 0))
        sheet.save(f"assets/sprites/{name}.png")
    print("assets/sprites/mill.png, torch.png")


if __name__ == "__main__":
    main()
