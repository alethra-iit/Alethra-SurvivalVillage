#!/usr/bin/env python3
"""Puing tiap bangunan -> assets/sprites/ruins.png (urutan = CELLS = Ruins.CELLS).
Sel 96x64, titik (48,40) = posisi bangunan, 1 piksel = 2 px dunia. Puing digambar di
lapisan tanah (bisa diinjak), jadi bentuknya rendah. Warna mengikuti house_parts.py.
Jalankan dari akar proyek: python3 tools/make_ruins.py"""
import random, zlib
from PIL import Image, ImageDraw
from make_tree import outline, rgb
from house_parts import ramp, INK, WOOD, STONE, LEAF, GLOW, RED, BLUE, THATCH

W, H, AX, AY = 96, 64, 48, 40
IRON = ramp("2e2a2a 4a4444 6a625c 8c8274 b4a890")
SOIL = ramp("2e1c10 46301c 66442a 85603a a87c4c")
CHAR = ramp("17100c 261a12 372416 4c311c 664226")
TILE = ramp("5a2418 8a3a22 ad5030 c96a3a e08c50")
WHITE = ramp("8f8878 b8b0a0 d8d2c2 ece8da fffdf2")

class Ruin:
    def __init__(self, name):
        self.im = Image.new("RGBA", (W, H))
        self.rng = random.Random(zlib.crc32(name.encode()))

    def part(self, draw, edge=True):
        """Satu benda: digambar sendiri, diberi outline, lalu ditumpuk."""
        layer = Image.new("RGBA", (W, H))
        draw(ImageDraw.Draw(layer))
        self.im.alpha_composite(outline(layer, INK) if edge else layer)

    def ground(self, w, h, y=0, tone=SOIL):
        """Bekas lantai: tanah hangus tidak rata, tanpa outline."""
        def f(g):
            cy = AY + y
            g.ellipse([AX - w, cy - h, AX + w, cy + h], fill=tone[1][:3] + (150,))
            for _ in range(w * h // 5):
                x = AX + self.rng.randint(-w, w); yy = cy + self.rng.randint(-h, h)
                if ((x - AX) / (w + 2)) ** 2 + ((yy - cy) / (h + 1)) ** 2 <= 1:
                    g.rectangle([x, yy, x + self.rng.randint(0, 2), yy], fill=self.rng.choice((tone[0], tone[2], CHAR[1])))
        self.part(f, False)

    def block(self, x, y, w=6, h=4, tone=STONE):
        def f(g):
            g.polygon([(x+1, y), (x+w-1, y), (x+w, y+1), (x+w, y+h-1), (x+w-1, y+h), (x, y+h), (x, y+1)], fill=tone[2])
            g.line([(x+1, y), (x+w-1, y)], fill=tone[4]); g.line([(x+1, y+1), (x+w-2, y+1)], fill=tone[3])
            g.line([(x+1, y+h), (x+w-1, y+h)], fill=tone[1]); g.line([(x+w, y+2), (x+w, y+h-1)], fill=tone[1])
        self.part(f)

    def rubble(self, n, x0, y0, x1, y1, tone=STONE):
        pts = sorted(((self.rng.randint(y0, y1), self.rng.randint(x0, x1)) for _ in range(n)))
        for y, x in pts: self.block(x, y, self.rng.randint(2, 5), self.rng.randint(2, 3), tone)

    def beam(self, a, b, w=3, tone=WOOD, burnt=True):
        def f(g):
            g.line([a, b], fill=tone[2], width=w)
            g.line([(a[0], a[1] - w // 2), (b[0], b[1] - w // 2)], fill=tone[3])
            g.line([(a[0], a[1] + w // 2), (b[0], b[1] + w // 2)], fill=tone[1])
            for x, y in (a, b):   # ujung patah
                g.rectangle([x-1, y-1, x, y], fill=tone[4])
            if burnt:
                x, y = a
                g.line([(x, y), ((x * 2 + b[0]) // 3, (y * 2 + b[1]) // 3)], fill=CHAR[2], width=max(1, w - 1))
        self.part(f)

    def post(self, x, y, h, tone=WOOD, w=3):
        """Tiang patah berdiri; (x, y) = kaki kiri."""
        def f(g):
            g.polygon([(x, y), (x, y-h+2), (x+1, y-h), (x+w//2+1, y-h+3), (x+w, y-h+1), (x+w, y)], fill=tone[2])
            g.line([(x, y), (x, y-h+2)], fill=tone[3]); g.line([(x+w, y), (x+w, y-h+2)], fill=tone[1])
            g.point((x+1, y-h+1), fill=tone[4])
        self.part(f)

    def wall(self, x0, x1, y, heights, tone=STONE):
        """Sisa dinding batu bergerigi; heights = tinggi tiap lajur."""
        step = (x1 - x0) // len(heights)
        for i, h in enumerate(heights):
            for j in range(h):
                self.block(x0 + i * step + (j % 2) * 2, y - (j + 1) * 3, step - 1, 3, tone)

    def tiles(self, n, x0, y0, x1, y1, tone=TILE):
        for _ in range(n):
            x, y = self.rng.randint(x0, x1), self.rng.randint(y0, y1)
            def f(g, x=x, y=y):
                g.polygon([(x, y+1), (x+2, y), (x+4, y+1), (x+3, y+3), (x+1, y+3)], fill=tone[2])
                g.line([(x+1, y+1), (x+3, y+1)], fill=tone[3])
            self.part(f)

    def straw(self, x, y, w, h):
        def f(g):
            g.ellipse([x-w, y-h, x+w, y+h], fill=THATCH[2])
            for _ in range(w * h):
                px, py = x + self.rng.randint(-w, w), y + self.rng.randint(-h, h)
                g.line([(px-2, py+self.rng.randint(-1, 1)), (px+2, py)], fill=self.rng.choice(THATCH[1:]))
        self.part(f)

    def poly(self, pts, fill, light=None):
        def f(g):
            g.polygon(pts, fill=fill)
            if light: g.line(pts[:2], fill=light)
        self.part(f)

    def oval(self, box, fill, light=None, core=None):
        def f(g):
            g.ellipse(box, fill=fill)
            x0, y0, x1, y1 = box
            if light: g.arc(box, 180, 300, fill=light)
            if core: g.ellipse([x0+2, y0+1, x1-2, y1-2], fill=core)
        self.part(f)

    def dots(self, pts, c):
        d = ImageDraw.Draw(self.im)
        for p in pts: d.point(p, fill=c)

    def barrel(self, x, y, broken=False):
        def f(g):
            g.polygon([(x+1, y), (x+7, y), (x+8, y+3), (x+8, y+7), (x+7, y+10), (x+1, y+10), (x, y+7), (x, y+3)], fill=WOOD[2])
            g.line([(x+2, y+1), (x+2, y+9)], fill=WOOD[3])
            for yy in (y+2, y+8): g.line([(x, yy), (x+8, yy)], fill=IRON[2])
            if broken:
                g.polygon([(x, y), (x+3, y+4), (x+5, y+1), (x+8, y+5), (x+8, y)], fill=(0, 0, 0, 0))
            else: g.ellipse([x+1, y-1, x+7, y+2], fill=WOOD[4])
        self.part(f)

    def sack(self, x, y):
        self.poly([(x+3, y), (x+6, y), (x+9, y+6), (x+8, y+9), (x+1, y+9), (x, y+6)], rgb("b09a68"), rgb("ecdcae"))
        self.dots([(x+4, y+1), (x+5, y+1)], WOOD[1])

    def save_cell(self): return self.im

def house(r):
    r.ground(36, 15)
    r.wall(14, 38, 31, [3, 4, 2]); r.wall(60, 82, 31, [2, 1, 3])
    r.block(70, 10, 9, 5); r.block(71, 15, 8, 5); r.block(70, 20, 9, 6)     # cerobong
    r.dots([(73, 11), (74, 11), (75, 11)], INK)
    r.beam((22, 45), (52, 27), 4); r.beam((40, 30), (72, 46), 4); r.beam((30, 36), (58, 50), 3)
    r.tiles(14, 22, 26, 68, 48)
    r.poly([(54, 40), (64, 37), (68, 47), (58, 51)], WOOD[2], WOOD[4])       # pintu roboh
    r.dots([(64, 44)], GLOW[3])
    r.rubble(9, 13, 44, 78, 50)
    r.post(14, 47, 9)

def barracks(r):
    r.ground(40, 16)
    r.wall(8, 34, 31, [2, 3, 3]); r.wall(64, 88, 31, [3, 2, 1])
    r.beam((16, 44), (46, 30), 4); r.beam((50, 30), (84, 44), 4)
    for x, y in ((24, 40), (56, 44)):   # dipan patah
        r.poly([(x, y), (x+16, y-3), (x+18, y+2), (x+2, y+5)], WOOD[2], WOOD[4])
        r.poly([(x+1, y), (x+6, y-1), (x+7, y+3), (x+2, y+4)], WHITE[2], WHITE[4])
    r.tiles(8, 30, 26, 66, 38)
    r.post(46, 38, 20)
    r.poly([(49, 20), (62, 23), (57, 25), (61, 29), (49, 28)], RED[2], RED[4])   # panji robek
    r.oval([70, 44, 79, 51], IRON[2], IRON[4], IRON[3])      # perisai
    r.oval([14, 46, 21, 51], IRON[2], IRON[4])               # helm
    r.beam((40, 52), (56, 48), 1, IRON, False)
    r.rubble(8, 10, 48, 80, 52)

def workbench(r):
    r.ground(38, 15)
    r.post(14, 36, 14); r.post(38, 32, 10); r.post(78, 38, 18)
    r.beam((16, 30), (44, 40), 3); r.beam((52, 28), (82, 36), 3)
    for i in range(5): r.beam((18 + i * 3, 44 + i), (40 + i * 4, 38 + i * 2), 3, ramp("6a4522 9a6a30 c4914a dfb368 f2d492"), False)
    r.poly([(50, 36), (72, 33), (74, 39), (52, 42)], WOOD[3], WOOD[4])       # meja patah
    r.beam((53, 42), (52, 50), 3); r.beam((72, 39), (78, 47), 3)
    r.poly([(28, 28), (42, 26), (42, 29), (29, 34)], IRON[4], WHITE[3])      # gergaji
    r.poly([(24, 30), (29, 28), (30, 34), (25, 35)], RED[2], RED[4])
    r.beam((62, 50), (74, 47), 2, WOOD, False); r.block(73, 44, 6, 5, IRON)  # palu
    r.oval([12, 42, 24, 52], STONE[2], STONE[4], STONE[3]); r.dots([(18, 47), (19, 47)], INK)
    r.rubble(6, 30, 48, 66, 52, WOOD)

def blacksmith(r):
    r.ground(40, 16, tone=ramp("141010 241c1a 342a26 463a34 5c4e44"))
    r.wall(10, 38, 34, [4, 6, 3, 2])                                          # sisa tungku
    r.poly([(18, 33), (20, 27), (28, 27), (30, 33)], CHAR[0])
    r.oval([19, 30, 29, 35], GLOW[1], None, GLOW[2]); r.dots([(22, 31), (26, 32), (24, 30)], GLOW[4])
    r.beam((36, 28), (70, 40), 4, CHAR, False); r.beam((44, 46), (80, 30), 3)
    r.poly([(50, 38), (66, 38), (62, 42), (60, 42), (60, 46), (64, 49), (52, 49), (56, 46), (56, 42), (46, 40)], IRON[2], IRON[4])   # landasan
    r.barrel(72, 40, True)
    r.rubble(12, 18, 42, 42, 51, ramp("0e0a0a 17100e 2a2220 3e3634 8c8290"))  # batu bara
    r.beam((30, 52), (44, 48), 2, IRON, False); r.block(43, 45, 5, 5, IRON)
    r.tiles(6, 52, 24, 78, 30, ramp("2a2220 3e3634 5a5054 746c60 9e968a"))
    r.rubble(5, 60, 49, 82, 52)

def kitchen(r):
    r.ground(38, 15)
    r.wall(58, 82, 34, [3, 5, 2], ramp("5a2418 8a3a22 ad5030 c96a3a e08c50"))  # tungku bata
    r.poly([(64, 33), (66, 28), (73, 28), (75, 33)], CHAR[0]); r.dots([(68, 31), (70, 32)], GLOW[3])
    r.beam((14, 34), (46, 28), 3); r.beam((22, 48), (54, 34), 4)
    r.poly([(28, 38), (48, 40), (46, 45), (27, 43)], WOOD[3], WOOD[4]); r.beam((30, 44), (28, 51), 2); r.beam((46, 45), (49, 50), 2)
    r.oval([49, 42, 63, 53], IRON[1], IRON[4]); r.oval([51, 41, 61, 46], CHAR[0], None, rgb("d78d45"))   # kuali
    r.oval([16, 42, 23, 46], WHITE[2], WHITE[4]); r.poly([(34, 49), (38, 47), (40, 51)], WHITE[2], WHITE[4])
    r.oval([66, 45, 72, 50], rgb("b83c28"), rgb("f08a58")); r.oval([73, 47, 78, 51], rgb("d0661e"), rgb("fcb858"))
    r.tiles(8, 16, 26, 52, 32); r.rubble(6, 10, 47, 40, 52)

def warehouse(r):
    r.ground(40, 16)
    r.wall(8, 30, 30, [3, 2, 2]); r.post(82, 36, 16); r.post(64, 30, 8)
    r.beam((14, 30), (50, 40), 4); r.beam((48, 28), (86, 38), 4)
    r.barrel(16, 34); r.barrel(27, 40, True); r.barrel(72, 38, True)
    for x, y in ((40, 30), (56, 38)):
        r.poly([(x, y), (x+13, y), (x+13, y+11), (x, y+11)], WOOD[3], WOOD[4])
        r.beam((x+2, y+2), (x+11, y+9), 2, WOOD, False)
    r.poly([(55, 37), (62, 34), (70, 37), (62, 40)], CHAR[1])
    r.sack(38, 43); r.sack(47, 45); r.sack(68, 44)
    r.dots([(x, y) for x, y in ((56, 52), (58, 53), (60, 51), (62, 53), (64, 52), (59, 50), (65, 50))], THATCH[3])
    r.rubble(7, 10, 48, 36, 52)

def fence(r, y, xs, heights):
    for x, h in zip(xs, heights): r.post(x, y, h)

def chicken_coop(r):
    r.ground(38, 15)
    r.wall(30, 58, 30, [1, 2, 1, 1], WOOD)
    r.beam((24, 34), (52, 24), 3); r.beam((44, 28), (70, 40), 3)
    r.straw(30, 40, 12, 4); r.straw(62, 43, 10, 4)
    for x, y in ((28, 38), (32, 39)): r.oval([x, y, x+3, y+4], rgb("ecdcae"), rgb("fdf4d6"))
    r.poly([(60, 42), (62, 39), (63, 43), (66, 40), (67, 45), (61, 46)], rgb("fbf2d0"))  # cangkang pecah
    r.oval([63, 44, 66, 46], rgb("e8c048"))
    fence(r, 52, (12, 19, 26), (9, 6, 10)); fence(r, 52, (68, 76, 84), (8, 10, 5))
    r.beam((12, 47), (28, 49), 2, WOOD, False); r.beam((36, 52), (58, 47), 2, WOOD, False)
    r.beam((70, 45), (86, 50), 2, WOOD, False)
    for x, y in ((40, 36), (50, 44), (72, 34), (22, 46), (46, 51)):   # bulu
        r.poly([(x, y), (x+4, y-1), (x+2, y+1)], WHITE[3], WHITE[4])
    r.tiles(6, 40, 28, 66, 36, THATCH)

def cow_shed(r):
    r.ground(41, 17)
    r.post(10, 36, 17); r.post(46, 28, 9); r.post(82, 36, 13)
    r.beam((12, 22), (44, 36), 4); r.beam((40, 26), (84, 34), 4); r.beam((30, 44), (60, 32), 3)
    r.tiles(12, 22, 24, 74, 34, THATCH)
    r.straw(24, 40, 14, 5); r.straw(70, 40, 12, 5)
    for x, y in ((18, 30), (64, 32)):   # gulungan jerami
        r.oval([x, y, x+12, y+10], THATCH[2], THATCH[4], THATCH[3])
        r.beam((x+1, y+5), (x+11, y+5), 1, ramp("412e19 5d4123 824d26 a87139 c99a5a"), False)
    r.poly([(36, 44), (62, 42), (59, 50), (39, 51)], WOOD[2], WOOD[4])      # palung
    r.poly([(39, 45), (59, 44), (57, 47), (41, 48)], BLUE[3], BLUE[4])
    fence(r, 54, (10, 20, 72, 83), (9, 7, 10, 6))
    r.beam((10, 49), (30, 52), 2, WOOD, False); r.beam((66, 50), (86, 47), 2, WOOD, False)

def tower(r):
    r.ground(28, 13)
    r.wall(30, 66, 36, [4, 6, 2, 5, 2, 3])
    r.beam((26, 24), (52, 38), 3); r.beam((48, 22), (68, 34), 3)
    r.rubble(22, 22, 32, 68, 48); r.rubble(8, 18, 45, 74, 51)
    r.poly([(52, 40), (66, 37), (64, 43), (68, 47), (55, 46)], RED[2], RED[4])    # panji tungku
    r.oval([30, 42, 42, 50], IRON[1], IRON[3], CHAR[0]); r.dots([(35, 45), (37, 46)], GLOW[3])

def archer_tower(r):
    r.ground(28, 13)
    r.post(28, 34, 22); r.post(64, 32, 15); r.post(30, 50, 8); r.post(66, 50, 11)
    r.beam((30, 20), (66, 40), 3); r.beam((32, 44), (66, 24), 3)
    r.poly([(34, 34), (60, 30), (64, 40), (38, 45)], WOOD[2], WOOD[4])       # lantai dek
    for x in (42, 48, 54): r.beam((x, 33), (x+3, 42), 1, CHAR, False)
    r.oval([66, 40, 80, 52], WHITE[3], WHITE[4], RED[2]); r.oval([70, 43, 75, 48], WHITE[3])   # sasaran
    r.poly([(22, 26), (28, 25), (27, 33), (24, 30), (21, 33)], LEAF[3], LEAF[4])
    def bow(g):
        g.arc([16, 38, 32, 52], 90, 270, fill=WOOD[3], width=2); g.line([(24, 38), (24, 52)], fill=WHITE[3])
    r.part(bow)
    for a, b in (((38, 50), (50, 47)), ((46, 52), (56, 52))):
        r.beam(a, b, 1, WOOD, False); r.dots([b, (b[0]+1, b[1])], IRON[4]); r.dots([a, (a[0], a[1]-1)], RED[3])

def chest(r):
    r.ground(15, 7, 3)
    r.poly([(36, 38), (46, 40), (47, 49), (37, 47)], WOOD[2], WOOD[4])
    r.poly([(49, 41), (60, 37), (60, 45), (50, 49)], WOOD[1], WOOD[3])
    r.poly([(40, 30), (56, 28), (59, 34), (43, 37)], WOOD[3], WOOD[4])       # tutup lepas
    r.beam((44, 30), (46, 36), 1, IRON, False); r.beam((53, 29), (55, 35), 1, IRON, False)
    r.block(46, 43, 4, 4, ramp("6a3f14 a0681c cc952a e8c048 fbe488"))
    for x, y in ((34, 49), (41, 50), (55, 50), (60, 47)): r.oval([x, y, x+3, y+2], rgb("e8c048"), rgb("fbe488"))

def big_chest(r):
    r.ground(27, 10, 3)
    r.poly([(22, 36), (44, 39), (45, 50), (23, 47)], WOOD[2], WOOD[4])
    r.poly([(52, 41), (74, 36), (74, 46), (53, 51)], WOOD[1], WOOD[3])
    r.poly([(30, 26), (62, 23), (66, 32), (33, 36)], WOOD[3], WOOD[4])
    for x in (35, 48, 59): r.beam((x, 26), (x+2, 34), 2, IRON, False)
    r.beam((24, 38), (24, 46), 2, IRON, False); r.beam((72, 38), (72, 45), 2, IRON, False)
    r.sack(43, 40)
    r.block(55, 46, 4, 4, ramp("6a3f14 a0681c cc952a e8c048 fbe488"))
    for x, y in ((28, 50), (36, 52), (49, 52), (61, 50), (68, 49)): r.oval([x, y, x+3, y+2], rgb("e8c048"), rgb("fbe488"))
    r.beam((14, 50), (24, 53), 2, WOOD, False); r.beam((70, 52), (82, 48), 2, WOOD, False)

def farm(r):
    def bed(g):
        g.polygon([(37, 29), (59, 28), (61, 50), (35, 52)], fill=SOIL[2])
        for y in (33, 39, 45): g.line([(38, y), (58, y-1)], fill=SOIL[1], width=2); g.line([(38, y+2), (58, y+1)], fill=SOIL[3])
        for x, y, w in ((42, 34, 6), (50, 43, 7)): g.ellipse([x, y, x+w, y+4], fill=SOIL[0])
    r.part(bed)
    for x, y in ((40, 35), (52, 33), (44, 46), (55, 48)):   # tanaman layu
        r.poly([(x, y), (x+3, y-3), (x+4, y-1), (x+7, y), (x+3, y+1)], rgb("9c7424"), rgb("c8a034"))
    r.post(35, 31, 7); r.post(58, 30, 4); r.beam((36, 50), (47, 54), 2, WOOD, False); r.beam((52, 27), (62, 33), 2, WOOD, False)
    r.rubble(3, 38, 48, 56, 52)

def wall_wood(r, vertical=False):
    r.ground(8 if vertical else 14, 13 if vertical else 7, 0 if vertical else 3)
    if vertical:
        for y, h in ((33, 7), (39, 4), (45, 9), (51, 5)): r.post(46, y, h, w=4)
        r.beam((38, 30), (45, 44), 4); r.beam((52, 38), (59, 50), 4); r.beam((40, 50), (50, 53), 3)
    else:
        for x, h in ((36, 10), (41, 5), (46, 7), (56, 12)): r.post(x, 44, h, w=4)
        r.beam((38, 40), (52, 50), 4); r.beam((47, 47), (62, 42), 4); r.beam((34, 51), (44, 48), 3)
    r.rubble(3, 40, 47, 54, 52, WOOD)

def wall_stone(r, vertical=False):
    r.ground(8 if vertical else 14, 13 if vertical else 7, 0 if vertical else 3)
    if vertical:
        r.wall(44, 52, 34, [2]); r.wall(44, 52, 53, [3])
        for y, x in ((34, 38), (37, 48), (41, 42), (43, 53), (47, 37), (50, 50)): r.block(x, y, 6, 4)
    else:
        r.wall(35, 47, 46, [3, 2]); r.wall(54, 60, 46, [4])
        for x, y in ((42, 43), (49, 45), (38, 47), (46, 49), (55, 47)): r.block(x, y, 7, 4)
    r.rubble(8, 38, 30 if vertical else 44, 56, 51)
    r.dots([(40, 49), (41, 50), (42, 49)], LEAF[3])

def door(r, pts, bands):
    r.poly(pts, WOOD[2], WOOD[4])
    for a, b in bands:
        r.beam(a, b, 2, IRON, False)
        r.dots([a, b], IRON[4])

def gate(r, vertical=False):
    r.ground(10 if vertical else 24, 22 if vertical else 9, 0 if vertical else 2)
    if vertical:
        r.post(44, 24, 12, w=6)
        door(r, [(34, 27), (47, 24), (52, 40), (39, 43)], (((36, 31), (49, 28)), ((39, 39), (51, 36))))
        r.beam((50, 44), (58, 54), 3)
        r.post(44, 60, 10, w=6); r.block(52, 24, 6, 4); r.block(34, 50, 6, 4); r.block(52, 58, 5, 3)
    else:
        r.post(24, 45, 20, w=6); r.post(68, 45, 13, w=6)
        door(r, [(31, 38), (47, 35), (50, 48), (33, 50)], (((33, 41), (48, 38)), ((34, 47), (50, 45))))
        door(r, [(52, 40), (65, 43), (61, 52), (49, 49)], (((54, 43), (64, 45)),))
        r.beam((36, 32), (62, 36), 3)
        r.block(20, 44, 8, 5); r.block(69, 44, 8, 5); r.rubble(5, 28, 49, 66, 53)

# --- Hiasan: puing dari bahan dan warna benda aslinya ---
def oval(r, x, y, rx, ry, tone):
    def f(g):
        g.ellipse([x-rx, y-ry, x+rx, y+ry], fill=tone[2])
        g.ellipse([x-rx+1, y-ry+1, x+rx-2, y], fill=tone[3])
    r.part(f)

def hoop(r, x, y, rx, ry):
    r.part(lambda g: g.ellipse([x-rx, y-ry, x+rx, y+ry], outline=IRON[3]))

def cloth(r, pts, tone):
    def f(g):
        g.polygon(pts, fill=tone[2]); g.line([pts[0], pts[1]], fill=tone[3]); g.line([pts[-1], pts[-2]], fill=tone[1])
    r.part(f)

def planks(r, n, w, y0=36, y1=46):
    for _ in range(n):
        x, y = AX + r.rng.randint(-w, w-8), r.rng.randint(y0, y1)
        r.beam((x, y), (x + r.rng.randint(6, 11), y + r.rng.randint(-3, 3)), 2, burnt=False)

def fruits(r, n, w, tone):
    for _ in range(n):
        oval(r, AX + r.rng.randint(-w, w), r.rng.randint(40, 47), 2, 2, tone)

def barrel(r):
    r.ground(12, 6, 2)
    for x in (40, 45, 55): r.post(x, 41, r.rng.randint(5, 10))
    hoop(r, 48, 40, 9, 4); hoop(r, 57, 45, 5, 3); planks(r, 3, 12, 43, 47)

def crate(r):
    r.ground(12, 6, 2); r.post(39, 42, 9); r.post(54, 42, 6)
    r.beam((40, 36), (55, 40), 3); planks(r, 6, 13)

def fruit(r):
    crate(r); fruits(r, 7, 14, RED); fruits(r, 4, 14, THATCH)

def stack(r):
    r.ground(18, 8, 2)
    for x in (33, 47, 60): r.post(x, 41, r.rng.randint(6, 13))
    planks(r, 12, 20); r.beam((34, 46), (58, 34), 3)

def stall(r, goods):
    r.ground(26, 9, 2); r.post(20, 42, 15); r.post(72, 42, 10)
    planks(r, 7, 24)
    cloth(r, [(28, 33), (46, 30), (52, 40), (32, 43)], RED)
    cloth(r, [(46, 30), (60, 34), (66, 42), (52, 40)], WHITE)
    for tone in goods: fruits(r, 5, 22, tone)

def flag(r, tone):
    r.ground(10, 5, 1); r.block(44, 39, 8, 4); r.post(47, 40, 11, w=2)
    r.beam((50, 40), (68, 47), 2, burnt=False)
    cloth(r, [(54, 37), (68, 41), (64, 44), (69, 47), (55, 45)], tone)

def guardian(r):
    r.ground(20, 9, 1); r.block(36, 34, 24, 9); r.wall(40, 52, 35, [2, 3])
    oval(r, 66, 45, 6, 5, STONE)                       # kepala yang jatuh
    r.beam((24, 47), (37, 42), 3, STONE, False)        # lengan patah
    r.rubble(8, 26, 40, 64, 48)

def rooster(r):
    r.ground(12, 6, 2); r.block(41, 37, 14, 7)
    oval(r, 61, 44, 6, 4, STONE); oval(r, 67, 40, 3, 3, STONE)
    cloth(r, [(66, 37), (69, 35), (70, 38)], RED); r.rubble(5, 32, 42, 52, 47)

def mill(r):
    r.ground(40, 13, 1)
    r.part(lambda g: g.ellipse([10, 37, 42, 52], fill=BLUE[2]))   # sisa kolam
    r.wall(46, 82, 41, [4, 3, 2, 4, 1])
    r.part(lambda g: g.arc([12, 24, 44, 56], 180, 340, fill=WOOD[2], width=3))  # roda patah
    for end in ((16, 32), (28, 24), (41, 31)): r.beam((28, 42), end, 2, burnt=False)
    r.beam((44, 46), (72, 50), 3); r.tiles(9, 44, 42, 80, 52); r.rubble(6, 40, 44, 84, 51)

def torch(r):
    r.ground(8, 4, 1, CHAR); r.post(47, 41, 8, w=2); r.beam((50, 42), (60, 45), 2)
    r.block(59, 43, 5, 3, IRON); fruits(r, 2, 5, GLOW)

def gapura(r):
    r.ground(14, 7, 2); r.block(38, 40, 18, 7); r.wall(40, 54, 41, [3, 1, 2]); r.tiles(8, 32, 38, 60, 48)
    r.beam((30, 46), (46, 51), 3); r.rubble(6, 30, 42, 62, 50)
    cloth(r, [(52, 42), (60, 45), (58, 50), (51, 47)], RED)

DECO = {"barrel": barrel, "crate": crate, "fruit": fruit, "stack": stack,
        "stall_veg": lambda r: stall(r, (LEAF, RED)), "stall_bread": lambda r: stall(r, (THATCH,)),
        "flag_red": lambda r: flag(r, RED), "flag_blue": lambda r: flag(r, BLUE),
        "guardian": guardian, "rooster": rooster, "mill": mill, "torch": torch}

# Urutan sel = Ruins.CELLS di scripts/world/ruins.gd.
CELLS = [house, barracks, workbench, blacksmith, kitchen, warehouse, chicken_coop, cow_shed,
         tower, archer_tower, chest, big_chest, farm, wall_wood, wall_stone, gate,
         lambda r: wall_wood(r, True), lambda r: wall_stone(r, True), lambda r: gate(r, True)]
NAMES = ("house barracks workbench blacksmith kitchen warehouse chicken_coop cow_shed tower archer_tower "
         "chest big_chest farm wall stone_wall gate wall_v stone_wall_v gate_v").split()
COLS = 4
CELLS += list(DECO.values())
NAMES += ["deco_" + k for k in DECO]
CELLS.append(gapura)
NAMES.append("gapura")

if __name__ == "__main__":
    sheet = Image.new("RGBA", (COLS * W, -(-len(CELLS) // COLS) * H))
    for i, (name, fn) in enumerate(zip(NAMES, CELLS)):
        r = Ruin(name); fn(r)
        sheet.paste(r.im, ((i % COLS) * W, (i // COLS) * H))
    sheet.save("assets/sprites/ruins.png")
    print(len(CELLS), sheet.size)
