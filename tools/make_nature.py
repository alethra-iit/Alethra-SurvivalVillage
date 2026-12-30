#!/usr/bin/env python3
"""Sprite alam bergaya 3D -> assets/sprites/nature.png (sel 32x40, titik (16,24) = posisi).
Cahaya dari kiri atas. Urutan sel = NATURE di scripts/art/sprites.gd."""
import math, random
from PIL import Image, ImageDraw

W, H, COLS = 32, 40, 8
INK = (30, 24, 30, 255)

def rgb(h): return tuple(int(h[i:i+2], 16) for i in (0, 2, 4))
def ramp(h):
    """4 nada: gelap (ke biru), teduh, dasar, terang (ke kuning)."""
    c = rgb(h) if isinstance(h, str) else h
    mix = lambda t, f: tuple(round(a + (b - a) * f) for a, b in zip(c, t)) + (255,)
    return [mix((20, 16, 50), .55), mix((30, 25, 60), .28), c + (255,), mix((255, 250, 210), .42)]

LEAF, DARKLEAF = ramp("5aa844"), ramp("3d8a3c")
BARK, STONE = ramp("8a5a36"), ramp("9a98a4")
GREY = [(105, 105, 105, 255), (150, 150, 150, 255), (205, 205, 205, 255), (255, 255, 255, 255)]

class Cell:
    def __init__(s):
        s.im = Image.new("RGBA", (W, H)); s.g = ImageDraw.Draw(s.im)
        s.shadow = None
    def dot(s, x, y, c):
        if 0 <= x < W and 0 <= y < H: s.im.putpixel((x, y), c)
    def ball(s, cx, cy, rx, ry, tones, rough=0.0):
        """Elipsoid berpencahayaan; tepi bawah diberi garis tipis agar tumpukan terbaca."""
        for y in range(int(cy - ry) - 1, int(cy + ry) + 2):
            for x in range(int(cx - rx) - 1, int(cx + rx) + 2):
                nx, ny = (x - cx) / rx, (y - cy) / ry
                d = nx * nx + ny * ny
                if d > 1: continue
                light = -.5 * nx - .65 * ny + .57 * math.sqrt(1 - d) + random.uniform(-rough, rough)
                i = 3 if light > .78 else 2 if light > .36 else 1 if light > -.1 else 0
                s.dot(x, y, tones[i])
    def poly(s, pts, c): s.g.polygon(pts, fill=c)
    def line(s, pts, c, w=1): s.g.line(pts, fill=c, width=w)
    def done(s, ink=INK):
        a = s.im.getchannel("A").load()
        body = s.im.copy()
        for y in range(H):
            for x in range(W):
                if not a[x, y] and any(0 <= x+i < W and 0 <= y+j < H and a[x+i, y+j] for i, j in ((1,0),(-1,0),(0,1),(0,-1))):
                    body.putpixel((x, y), ink)
        base = Image.new("RGBA", (W, H))
        if s.shadow: ImageDraw.Draw(base).ellipse(s.shadow, fill=(10, 20, 15, 85))
        base.alpha_composite(body)
        return base

def trunk(c):
    c.shadow = (5, 32, 30, 39)
    c.poly([(13,16),(19,16),(19,31),(23,37),(19,36),(16,38),(13,36),(9,37),(13,31)], BARK[2])
    c.poly([(17,16),(19,16),(19,31),(23,37),(19,36),(17,37)], BARK[1])
    c.line([(14,22),(14,34)], BARK[3]); c.line([(16,26),(16,33)], BARK[0])

def leaf(c):
    # Abu-abu: diwarnai game sesuai musim.
    for x, y, r in [(16,9,9),(9,15,7),(23,15,7),(12,21,7),(21,21,7),(16,16,9)]:
        c.ball(x, y, r, r - 1, GREY, .08)
    for x, y in [(11,8),(14,5),(7,13),(19,12),(12,17),(24,13),(17,20)]:
        c.dot(x, y, GREY[3]); c.dot(x+1, y, GREY[3]); c.dot(x+1, y+1, GREY[1])

def boulder(c, x0, y0, pts, tones):
    """Batu bersegi: muka atas terang, kiri sedang, kanan gelap."""
    p = [(x0+x, y0+y) for x, y in pts]   # kiri-bawah, kiri, puncak kiri, puncak kanan, kanan, kanan-bawah
    mid = (x0 + (pts[2][0] + pts[4][0]) // 2 - 1, y0 + (pts[1][1] + pts[3][1]) // 2 + 1)
    c.poly(p, tones[2])
    c.poly([p[1], p[2], p[3], mid], tones[3])
    c.poly([mid, p[3], p[4], p[5]], tones[1])
    c.line([mid, p[5]], tones[0])

def rock(c):
    c.shadow = (2, 27, 31, 36)
    boulder(c, 3, 13, [(2,19),(0,10),(6,2),(14,0),(21,8),(20,19)], STONE)
    boulder(c, 17, 21, [(1,11),(0,6),(3,1),(8,0),(12,5),(10,12)], STONE)
    c.line([(9,21),(11,25),(10,28)], STONE[0])
    c.ball(7, 31, 3, 2.5, STONE)

def nugget(c, x, y, t, r=2):
    c.poly([(x,y-r-1),(x+r,y),(x,y+r),(x-r,y)], t[2])
    c.poly([(x,y-r-1),(x,y),(x-r,y)], t[3]); c.poly([(x,y),(x+r,y),(x,y+r)], t[1])

def coal(c):
    c.shadow = (2, 27, 31, 36)
    t = [(14,14,20,255),(30,30,40,255),(52,52,66,255),(96,98,120,255)]
    boulder(c, 2, 18, [(2,14),(0,6),(4,0),(11,1),(14,8),(12,15)], t)
    boulder(c, 14, 13, [(2,19),(0,8),(4,0),(11,2),(15,10),(13,19)], t)
    boulder(c, 9, 25, [(1,8),(0,3),(3,0),(9,0),(11,4),(9,8)], t)
    for x, y in [(8,20),(20,16),(14,27)]: c.dot(x, y, (210,214,240,255))

def copper(c):
    c.shadow = (2, 27, 31, 36)
    c.ball(15, 24, 12, 9, ramp("85706c")); c.ball(24, 29, 6, 5, ramp("85706c"))
    o = ramp("e8883c")
    for x, y, r in [(10,20,3),(18,18,2),(17,27,3),(24,28,2),(8,28,2)]: nugget(c, x, y, o, r)
    c.dot(9, 18, (255,240,210,255))

def iron(c):
    c.shadow = (2, 28, 31, 37)
    t = ramp("7d7a82")
    boulder(c, 3, 11, [(1,22),(0,7),(5,1),(17,0),(22,7),(21,22)], t)
    boulder(c, 20, 23, [(1,10),(0,4),(2,0),(7,0),(10,4),(9,10)], t)
    m = ramp("cdd4e2")
    for pts in [[(5,22),(13,19),(24,21)],[(6,28),(15,26),(23,29)]]:
        c.line(pts, m[2], 2); c.line([(x, y-1) for x, y in pts[:2]], m[3])
    for x, y in [(10,15),(19,15),(26,27)]: nugget(c, x, y, m)

def spike(c, x, base, w, top, tip, t):
    c.poly([(x-w,base),(x-w,top),(x+tip,top-w-2),(x+w,top),(x+w,base)], t[2])
    c.poly([(x-w,base),(x-w,top),(x+tip,top-w-2),(x-1,top+1),(x-1,base)], t[3])
    c.poly([(x+1,base),(x+1,top+1),(x+w,top),(x+w,base)], t[1])

def mithril(c):
    c.shadow = (2, 28, 31, 37)
    r = ramp("566270")
    spike(c, 9, 32, 4, 19, -2, r); spike(c, 23, 32, 4, 21, 2, r); spike(c, 16, 33, 5, 13, 0, r)
    m = ramp("66f0d2")
    c.line([(15,12),(17,18),(14,23),(17,31)], m[2], 2); c.line([(15,12),(17,18)], m[3])
    c.line([(8,19),(10,25),(8,29)], m[2]); c.line([(23,21),(22,26),(25,30)], m[2])
    for x, y in [(6,11),(27,14)]:
        c.line([(x-2,y),(x+2,y)], m[3]); c.line([(x,y-2),(x,y+2)], m[3])

def crystal(c):
    c.shadow = (3, 28, 30, 36)
    t = ramp("6fd0f4")
    c.ball(16, 31, 12, 4, ramp("6a6478"))
    spike(c, 8, 31, 3, 20, -3, t); spike(c, 25, 31, 3, 22, 3, t)
    spike(c, 16, 32, 5, 13, 0, t); spike(c, 21, 33, 2, 27, 1, t); spike(c, 11, 33, 2, 28, -1, t)
    for x, y in [(13,16),(13,17),(13,18),(6,23)]: c.dot(x, y, (255,255,255,255))

def blade(c, x0, y0, x1, y1, t, i=2):
    mx, my = (x0 + x1) // 2 + (x0 - x1) // 6, (y0 + y1) // 2 - 3
    c.poly([(x0-1,y0),(mx-1,my),(x1,y1),(mx+1,my+1),(x0+1,y0)], t[i])

def pad(c, x, y, dx, dy, t):
    """Daun lebar: separuh terang, separuh teduh, tulang daun."""
    tip, mx, my = (x+dx, y+dy), x + dx/2, y + dy/2
    n = math.hypot(dx, dy) or 1
    ox, oy = -dy / n * n * .28, dx / n * n * .28
    a, b = (mx+ox, my+oy), (mx-ox, my-oy)
    if a[1] > b[1]: a, b = b, a
    c.poly([(x,y), a, tip], t[3]); c.poly([(x,y), b, tip], t[1]); c.line([(x,y), tip], t[2])

def bush(c):
    c.shadow = (4, 29, 28, 36)
    t = ramp("b9d45c")
    for x1, y1, i in [(3,19,1),(29,20,1),(7,12,2),(25,12,1),(12,7,3),(21,8,2),(16,10,3),(5,26,2),(27,27,1),(11,16,2),(22,17,3)]:
        blade(c, 16 + (x1-16)//5, 33, x1, y1, t, i)
    c.ball(16, 31, 7, 3, t, .2)

def herb(c):
    c.shadow = (5, 29, 27, 36)
    for dx, dy in [(-11,-5),(11,-4),(-9,3),(10,3),(-4,-10),(6,-9)]: pad(c, 16, 29, dx, dy, LEAF)
    fl = ramp("d98ae0")
    for x, y, top in [(10,17,23),(22,18,24),(16,12,20)]:
        c.line([(x,y),(16,29)], DARKLEAF[1])
        c.ball(x, y, 3.6, 3.2, fl); c.dot(x, y, (255,220,90,255))

def moonflower(c):
    c.shadow = (7, 30, 26, 36)
    pad(c, 16, 33, -11, -4, DARKLEAF); pad(c, 16, 33, 11, -5, DARKLEAF)
    c.line([(16,33),(14,26),(16,19)], DARKLEAF[2], 2)
    t = ramp("cfe0ff")
    for i in range(5):
        a = i * math.tau / 5 - math.pi / 2
        c.ball(16 + 7*math.cos(a), 16 + 5.5*math.sin(a), 5, 4, t)
    c.ball(16, 16, 3.5, 3, ramp("ffd34e"))

def ancient(c):
    c.shadow = (1, 32, 31, 39)
    bark = ramp("7a4a30")
    c.poly([(10,17),(22,17),(21,30),(29,37),(22,36),(19,39),(16,36),(12,39),(9,36),(3,38),(11,30)], bark[2])
    c.poly([(19,17),(22,17),(21,30),(29,37),(22,36),(19,38)], bark[1])
    c.line([(13,23),(13,33)], bark[3]); c.line([(16,25),(17,35)], bark[0]); c.line([(19,22),(18,30)], bark[0])
    t = ramp("2f7a46")
    for x, y, r in [(16,8,9),(7,13,6.5),(25,13,6.5),(10,19,6),(23,19,6),(16,15,9)]:
        c.ball(x, y, r, r - 1, t, .1)
    for x, y in [(12,6),(7,11),(21,9),(25,16),(11,17),(18,18)]: c.dot(x, y, (255,208,106,255))
    c.ball(16, 29, 2, 2.5, ramp("ffb84a"))

# ---------- Tanaman ladang: 4 rumpun; tahap 0 tunas, 1 muda, 2 siap panen ----------
SPOTS = [(10,21),(22,21),(10,32),(22,32)]

def sprout(c, x, y):
    pad(c, x, y, -4, -3, LEAF); pad(c, x, y, 4, -4, LEAF); c.dot(x, y, DARKLEAF[1])

def carrot(c, x, y, s):
    h = 7 if s == 1 else 9
    for dx, dy, i in [(-5,-h+2,1),(5,-h+2,1),(-2,-h-1,3),(3,-h,2),(0,-h,2)]:
        c.line([(x, y-2), (x+dx, y+dy)], DARKLEAF[2])
        c.ball(x+dx, y+dy, 1.8, 1.6, LEAF)
    if s == 2: c.ball(x, y-1, 3.2, 3, ramp("ee8a30")); c.line([(x-1,y),(x+1,y)], ramp("ee8a30")[1])

def potato(c, x, y, s):
    r = 3 if s == 1 else 4
    for dx, dy in [(-2,-2),(3,-2),(0,-5)]: c.ball(x+dx, y+dy, r, r-.5, DARKLEAF, .2)
    if s == 2:
        for dx, dy in [(-4,0),(4,1)]: c.ball(x+dx, y+dy, 2.6, 2.2, ramp("d2ae6a"))
        c.dot(x, y-7, (255,255,255,255)); c.dot(x+2, y-5, (240,220,255,255))

def wheat(c, x, y, s):
    t = ramp("8fbf48" if s == 1 else "e6c04c")
    h = 6 if s == 1 else 9
    for dx, up in ((-3, 0), (3, 0), (0, 2)):
        top = y - h - up
        c.line([(x, y), (x+dx, top+2)], t[1])
        if s == 2: c.ball(x+dx, top, 1.7, 3, t)
        else: c.dot(x+dx, top+1, t[3]); c.dot(x+dx, top+2, t[2])
    c.line([(x-2, y), (x+2, y)], t[0])

def tomato(c, x, y, s):
    if s == 2: c.line([(x, y), (x, y-12)], BARK[2])
    for dx, dy, r in [(-2,-3,3.5),(2,-5,3.5),(0,-8,3 if s == 2 else 2.5)]: c.ball(x+dx, y+dy, r, r-.5, LEAF, .2)
    if s == 2:
        for dx, dy in [(-3,-2),(3,-4),(-1,-7)]: c.ball(x+dx, y+dy, 2.2, 2.2, ramp("e0473a"))

def corn(c, x, y, s):
    h = 8 if s == 1 else 13
    c.line([(x, y), (x, y-h)], LEAF[1], 2)
    pad(c, x, y-2, -6, -4, LEAF); pad(c, x, y-4, 6, -5, LEAF)
    pad(c, x, y-h+2, -3, -5, LEAF)
    if s == 2:
        c.ball(x+2, y-7, 2, 3.5, ramp("f2cc3c")); c.line([(x,y-3),(x+3,y-6)], DARKLEAF[2])
        c.line([(x, y-h), (x-2, y-h-3)], ramp("e6c04c")[2]); c.line([(x, y-h), (x+2, y-h-3)], ramp("e6c04c")[3])

CROPS = {"carrot":carrot, "potato":potato, "wheat":wheat, "tomato":tomato, "corn":corn}

def crop(fn, stage):
    def draw(c):
        for x, y in SPOTS:
            if stage == 0: sprout(c, x, y)
            else: fn(c, x, y, stage)
    return draw

def pine_trunk(c):
    c.shadow = (6, 32, 28, 39)
    c.poly([(14,26),(18,26),(18,34),(21,37),(16,36),(11,37),(14,34)], BARK[2])
    c.poly([(17,26),(18,26),(18,34),(21,37),(17,36)], BARK[1])

def pine_leaf(c):
    for top, bottom, half in [(14,31,13),(8,23,11),(1,15,8)]:
        c.poly([(16,top),(16+half,bottom),(16+half//2,bottom-2),(16,bottom+1),(16-half//2,bottom-2),(16-half,bottom)], GREY[1])
        c.poly([(16,top),(16,bottom+1),(16-half//2,bottom-2),(16-half,bottom)], GREY[2])
        c.line([(15,top+2),(16-half+3,bottom-2)], GREY[3])
        for x in range(16-half+4, 16+half-2, 4): c.line([(x,bottom-4),(x+1,bottom-2)], GREY[0])

def wide_trunk(c):
    c.shadow = (2, 31, 31, 39)
    c.poly([(12,22),(20,22),(20,32),(25,37),(19,36),(16,38),(13,36),(7,37),(12,32)], BARK[2])
    c.poly([(18,22),(20,22),(20,32),(25,37),(19,36)], BARK[1])
    c.line([(13,27),(9,19)], BARK[2], 3); c.line([(19,27),(24,19)], BARK[1], 3)
    c.line([(14,24),(14,34)], BARK[3])

def wide_leaf(c):
    for x, y, r in [(16,10,8),(8,15,7),(24,15,7),(6,21,5),(26,21,5),(12,20,7),(21,20,7),(16,16,8)]:
        c.ball(x, y, r, r - 1.5, GREY, .1)

def slim_trunk(c):
    c.shadow = (8, 32, 26, 39)
    pale = ramp("cfc6b4")
    c.poly([(14,14),(17,14),(18,35),(20,37),(12,37),(14,35)], pale[2])
    c.poly([(17,16),(17,14),(18,35),(20,37),(17,37)], pale[1])
    for x, y in [(14,28),(16,32),(15,24),(14,34)]: c.line([(x,y),(x+2,y)], (60,50,48,255))

def slim_leaf(c):
    for x, y, rx, ry in [(16,7,6,6),(12,13,6,5),(20,14,6,5),(16,18,8,6),(13,23,5,4),(20,22,5,4)]:
        c.ball(x, y, rx, ry, GREY, .14)

# ---------- Tahap tumbuh pohon: 0 bibit, 1 kecil, 2 sedang (dewasa = sel lama) ----------
def stem(c, top, w, tones, flare=1):
    """Batang dari tinggi top sampai tanah (y=37), sisi kanan teduh."""
    l, r = 16 - w // 2, 16 - w // 2 + w - 1
    c.poly([(l,top),(r,top),(r,35),(r+flare,37),(l-flare,37),(l,35)], tones[2])
    if w > 1: c.line([(r,top),(r,36)], tones[1])

def young_trunk(kind, s):
    def draw(c):
        half = (4, 7, 10)[s]
        c.shadow = (16-half, 34, 16+half, 39)
        if kind == "pine": stem(c, (33,31,29)[s], (1,2,3)[s], BARK, (1,1,2)[s])
        elif kind == "wide":
            stem(c, (31,28,25)[s], (2,3,5)[s], BARK, (1,2,3)[s])
            if s: c.line([(15,31),(12,25-s)], BARK[2], s); c.line([(17,31),(21,25-s)], BARK[1], s)
        elif kind == "slim":
            pale = ramp("cfc6b4")
            stem(c, (29,24,19)[s], (1,2,3)[s], pale, (0,1,1)[s])
            for y in [(), (31,), (27,32)][s]: c.line([(15,y),(16,y)], (60,50,48,255))
        else: stem(c, (31,27,22)[s], (1,3,4)[s], BARK, (1,1,3)[s])
    return draw

# (x, y, rx, ry) tajuk tiap jenis dan tahap.
CROWNS = {
    "round": [[(13,30,3,2),(19,29,3,2),(16,27,3,3)],
              [(16,19,6,5),(12,24,5,4),(20,24,5,4),(16,24,6,4)],
              [(16,13,8,7),(11,19,6,5),(21,19,6,5),(12,24,5,4),(20,24,5,4),(16,19,8,6)]],
    "wide":  [[(12,31,4,2),(20,31,4,2),(16,29,4,2.5)],
              [(16,21,7,4),(10,25,5,4),(22,25,5,4),(16,25,7,4)],
              [(16,15,8,6),(9,20,7,5),(23,20,7,5),(8,25,4,3),(24,25,4,3),(16,21,9,6)]],
    "slim":  [[(16,27,2.5,3),(14,30,2.5,2),(18,31,2.5,2)],
              [(16,17,4,5),(14,23,4,3.5),(19,25,4,3.5)],
              [(16,12,5,6),(13,19,5,4),(19,20,5,4),(16,23,6,5),(14,28,4,3)]],
}

def young_leaf(kind, s):
    def draw(c):
        if kind == "pine":
            tiers = [[(25,35,5)], [(22,31,7),(16,26,5)], [(22,32,10),(15,26,8),(8,20,6)]][s]
            for top, bottom, half in tiers:
                c.poly([(16,top),(16+half,bottom),(16,bottom-1),(16-half,bottom)], GREY[1])
                c.poly([(16,top),(16,bottom-1),(16-half,bottom)], GREY[2])
                c.line([(15,top+2),(16-half+2,bottom-1)], GREY[3])
            return
        for x, y, rx, ry in CROWNS[kind][s]:
            c.ball(x, y, rx, ry, GREY, .1)
    return draw

def young_ancient(s):
    def draw(c):
        bark, t, gold = ramp("7a4a30"), ramp("2f7a46"), (255,208,106,255)
        half = (6, 9, 13)[s]
        c.shadow = (16-half, 33, 16+half, 39)
        stem(c, (30,26,22)[s], (2,4,8)[s], bark, (2,3,6)[s])
        crown = [[(13,29,3.5,2.5),(19,29,3.5,2.5),(16,26,3.5,3)],
                 [(16,18,6,5),(11,23,5,4),(21,23,5,4),(16,23,6,4.5)],
                 [(16,12,8,7),(9,18,6,5),(23,18,6,5),(11,23,5,4),(21,23,5,4),(16,19,8,7)]][s]
        for x, y, rx, ry in crown: c.ball(x, y, rx, ry, t, .1)
        for x, y in [[(16,25)], [(14,17),(20,23)], [(13,9),(8,17),(22,14),(18,23)]][s]: c.dot(x, y, gold)
        if s == 2: c.ball(16, 31, 1.5, 2, ramp("ffb84a"))
    return draw

cells = [trunk, leaf, rock, bush, herb, coal, copper, iron, mithril, crystal, moonflower, ancient]
for fn in CROPS.values(): cells += [crop(fn, s) for s in range(3)]
cells += [pine_trunk, pine_leaf, wide_trunk, wide_leaf, slim_trunk, slim_leaf]
for kind in ("round", "pine", "wide", "slim"):
    for st in range(3): cells += [young_trunk(kind, st), young_leaf(kind, st)]
cells += [young_ancient(st) for st in range(3)]

sheet = Image.new("RGBA", (COLS * W, -(-len(cells) // COLS) * H))
for i, fn in enumerate(cells):
    random.seed(i); c = Cell(); fn(c)
    sheet.paste(c.done(), (i % COLS * W, i // COLS * H))
sheet.save("assets/sprites/nature.png")
print(len(cells))
