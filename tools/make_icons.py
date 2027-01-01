#!/usr/bin/env python3
"""Ikon item pixel art 32x32 -> assets/sprites/items.png (8 kolom), gaya PANDUAN_ART.md:
outline #20140a, ramp hangat 5 nada, cahaya kiri atas, bayangan lembut ke kanan.
Urutan sel = urutan kunci data/items.json. Jalankan dari akar proyek (perlu Pillow).
make_gear_icons.py memakai fungsi yang sama; sesudahnya jalankan make_drops.py."""
import json, math
from PIL import Image, ImageDraw

N, COLS = 32, 8

def rgb(h): return tuple(int(h[i:i+2], 16) for i in (0, 2, 4)) + (255,)
def ramp(s): return [rgb(h) for h in s.split()]
def mix(a, b, f): return tuple(round(a[i] + (b[i] - a[i]) * f) for i in range(3)) + (255,)

OUT = rgb("20140a")
SHADOW = (32, 20, 10, 85)
# Ramp gelap -> terang. Daun, kayu, genteng, batu diambil dari PANDUAN_ART.md.
WOOD  = ramp("412e19 5d4123 824d26 a87139 b79150")
LEAF  = ramp("2c472c 416a32 5f8a36 8fae45 bcc458")
ROOF  = ramp("5a2418 8a3a22 ad5030 c96a3a e08c50")
STONE = ramp("4a4636 70633a 8f8a6c b8b090 dcd4b0")
METAL = ramp("4a4540 746c60 9e968a c8c0ac f2ead2")
IRON  = ramp("2e2a2a 4a4444 6a625c 8c8274 b4a890")
GOLD  = ramp("6a3f14 a0681c cc952a e8c048 fbe488")
STRAW = ramp("6e4a18 9c7424 c8a034 e4c452 f8e48a")
CREAM = ramp("8a7448 b09a68 d4c08c ecdcae fbf2d0")
BONE  = ramp("7c6a48 a8946a d0c092 eadcb4 fdf4d6")
RED   = ramp("5c1a14 8c2a1c b83c28 d85a36 f08a58")
ORANGE= ramp("6e2c10 a0461a d0661e ee8a2c fcb858")
COAL  = ramp("17100e 2a2220 3e3634 5a5054 8c8290")
TEAL  = ramp("1e4a46 2f7068 489a8a 74c4ac bcecd2")
SKY   = ramp("24486a 356c90 4e9cbc 7ccce0 d2f4f2")
PINK  = ramp("641a48 98286a c8448c ec6cb0 fcaed6")

def tint(h):
    """Ramp 5 nada dari warna item: gelap digeser ke cokelat, terang ke krem."""
    c = rgb(h)
    dark, light = rgb("2a1208"), rgb("fff2c0")
    return [mix(c, dark, .62), mix(c, dark, .34), c, mix(c, light, .32), mix(c, light, .66)]

# ---------------------------------------------------------------- mesin gambar
def new(): return Image.new("RGBA", (N, N))

def mask(fn):
    m = Image.new("L", (N, N)); fn(ImageDraw.Draw(m)); px = m.load()
    return {(x, y) for y in range(N) for x in range(N) if px[x, y]}

def poly(*pts): return mask(lambda d: d.polygon(pts, fill=255))
def oval(*box): return mask(lambda d: d.ellipse(box, fill=255))
def rect(*box): return mask(lambda d: d.rectangle(box, fill=255))
def line(pts, w=1): return mask(lambda d: d.line(pts, fill=255, width=w, joint="curve"))

def around(p):
    x, y = p
    return ((x+1, y), (x-1, y), (x, y+1), (x, y-1))

def put(im, pts, c):
    for x, y in pts:
        if 0 <= x < N and 0 <= y < N: im.putpixel((x, y), c)

def dots(im, c, *pts): put(im, pts, c)

def stroke(im, pts, c, w=1): put(im, line(pts, w), c)

def part(im, m, col, r=5, sep=True, bias=0.0):
    """Benda bervolume: tepi membulat selebar r, disinari dari kiri atas.
    sep: garis gelap di sekeliling bagian ini bila menimpa bagian lain."""
    if not m: return m
    if sep:
        for p in {q for s in m for q in around(s)} - m:
            if 0 <= p[0] < N and 0 <= p[1] < N and im.getpixel(p)[3]:
                im.putpixel(p, mix(im.getpixel(p), OUT, .72))
    xs, ys = [p[0] for p in m], [p[1] for p in m]
    cx, cy = (min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2
    w, h = max(max(xs) - min(xs), 1), max(max(ys) - min(ys), 1)
    edge = [q for q in {q for s in m for q in around(s)} - m]
    height = {}
    for x, y in m:
        d = min(min(math.hypot(x - a, y - b) for a, b in edge), r)
        height[x, y] = math.sqrt(max(0, r*r - (r - d)**2))
    for x, y in m:
        gx = (height.get((x+1, y), 0) - height.get((x-1, y), 0)) / 2
        gy = (height.get((x, y+1), 0) - height.get((x, y-1), 0)) / 2
        v = (gx*.55 + gy*.70 + .55) / math.sqrt((gx*gx + gy*gy + 1) * (.55**2 + .70**2 + .55**2))
        v += bias - ((x - cx) / w + (y - cy) / h) * .26
        put(im, [(x, y)], col[sum(v > t for t in (.14, .38, .66, .91))])
    return m

def facet(im, pts, c): put(im, poly(*pts), c)

def spark(im, x, y, c=rgb("fff8dc"), big=True):
    dots(im, c, (x, y), *(around((x, y)) if big else ()))

def finish(im, shadow=True):
    """Outline 1 px lalu bayangan lonjong transparan di bawah, sedikit ke kanan."""
    solid = {(x, y) for y in range(N) for x in range(N) if im.getpixel((x, y))[3]}
    ring = {q for s in solid for q in around(s) if 0 <= q[0] < N and 0 <= q[1] < N} - solid
    put(im, ring, OUT)
    if not shadow: return im
    box = im.getbbox()
    w = (box[2] - box[0]) * .74
    cx = (box[0] + box[2]) / 2 + 2.5
    cy = min(box[3] - 1, N - 3)
    for x, y in oval(round(cx - w/2), cy - 2, round(cx + w/2), cy + 2):
        if not im.getpixel((x, y))[3]: im.putpixel((x, y), SHADOW)
    return im

# ---------------------------------------------------------------- bahan mentah
def bark_log(im, col):
    part(im, poly((3,19),(19,5),(27,13),(11,27),(6,26),(3,23)), col, 6)
    for a, b in (((5,20),(13,13)), ((8,24),(15,18)), ((11,25),(24,14)), ((12,17),(18,12)), ((17,16),(21,12))):
        stroke(im, [a, b], col[0])
        stroke(im, [(a[0], a[1]-1), (b[0], b[1]-1)], col[3])
    part(im, oval(18,3,29,15), col, 2)
    part(im, oval(20,5,27,13), CREAM, 3)
    put(im, mask(lambda d: d.ellipse((21,7,26,11), outline=255)), WOOD[3])
    dots(im, WOOD[1], (23,9), (24,9), (25,6))

def log(im, c):
    bark_log(im, WOOD)
    part(im, poly((8,14),(6,9),(10,10),(12,13)), LEAF, 2)

def heartwood(im, c):
    bark_log(im, tint("9c4428"))
    stroke(im, [(6,21),(11,19),(13,15),(18,14),(20,11)], GOLD[4])
    stroke(im, [(11,23),(16,21),(18,18),(23,16)], GOLD[3])
    dots(im, GOLD[4], (23,9), (24,8))
    part(im, poly((9,14),(3,11),(2,6),(8,7),(11,12)), LEAF, 2)
    spark(im, 7, 27, GOLD[4])

def rock(im):
    part(im, poly((3,22),(5,13),(12,6),(21,7),(28,14),(29,23),(22,28),(9,28)), STONE, 7)
    facet(im, [(7,13),(13,8),(20,9),(16,13),(9,15)], STONE[3])
    stroke(im, [(8,13),(13,8),(19,8)], STONE[4])
    stroke(im, [(16,14),(20,18),(18,22),(21,27)], STONE[0])
    stroke(im, [(17,14),(21,18),(19,22),(22,26)], STONE[3])
    stroke(im, [(4,20),(9,19),(11,22)], STONE[1])

def stone(im, c):
    rock(im)
    dots(im, LEAF[2], (5,23),(6,24),(7,24),(8,25),(9,26),(10,26),(11,26),(6,25))
    dots(im, LEAF[3], (5,22),(7,23),(9,25),(11,25))
    dots(im, STONE[1], (13,18),(24,17),(14,23))

def copper(im, c):   # bongkah bulat
    rock(im); col = tint("d8702c")
    for box in ((7,14,13,19),(17,9,23,14),(20,19,26,25),(9,22,14,26)):
        m = part(im, oval(*box), col, 3); spark(im, box[0]+2, box[1]+1, col[4], False)
    spark(im, 19, 11)

def iron(im, c):     # urat bersudut, berkarat di sekitarnya
    rock(im)
    for pts in (((6,18),(13,12),(15,15),(8,21)), ((18,10),(23,10),(21,17),(17,15)),
                ((19,23),(26,16),(27,20),(22,26)), ((9,25),(14,22),(16,26))):
        m = poly(*pts)
        part(im, m, METAL, 2, False, .16)
    dots(im, ROOF[2], (7,21),(8,22),(16,16),(17,16),(23,18),(24,18),(20,27),(13,27),(14,27))
    spark(im, 10, 16); spark(im, 23, 20, big=False)

def coal(im, c):
    part(im, poly((3,21),(6,12),(15,8),(22,12),(22,24),(15,28),(7,27)), COAL, 3)
    part(im, poly((15,8),(21,3),(28,9),(29,21),(23,25),(20,15)), COAL, 3)
    for pts in (((6,13),(14,9),(15,15),(8,18)), ((17,8),(21,5),(25,9),(20,12))):
        facet(im, pts, COAL[3]); stroke(im, [pts[0], pts[1]], COAL[4])
    facet(im, [(8,19),(15,16),(18,24),(13,25)], COAL[2])
    stroke(im, [(15,16),(21,21),(20,25)], COAL[0]); stroke(im, [(23,13),(27,19)], COAL[3])
    spark(im, 10, 13, METAL[4]); spark(im, 23, 8, METAL[4], False)

def mithril(im, c):
    col = tint("82d8c4")
    for x, y in ((2,20),(15,21),(8,11)):
        part(im, poly((x+3,y),(x+12,y),(x+15,y+7),(x,y+7)), col, 2)
        facet(im, [(x+3,y+1),(x+12,y+1),(x+13,y+3),(x+2,y+3)], col[3])
        stroke(im, [(x+4,y+1),(x+11,y+1)], col[4]); stroke(im, [(x+1,y+6),(x+14,y+6)], col[1])
    spark(im, 25, 7); dots(im, rgb("fff8dc"), (25,5), (25,9), (23,7), (27,7))
    spark(im, 6, 11, big=False)

def leather(im, c):
    col = tint("b47a48")
    part(im, poly((4,4),(11,7),(16,5),(21,7),(28,4),(27,11),(23,14),(25,20),(29,24),(23,28),
                  (19,25),(16,27),(13,25),(9,28),(3,24),(7,20),(9,14),(5,11)), col, 4)
    part(im, poly((12,10),(20,10),(21,21),(16,23),(11,21)), tint("cc9a62"), 5, False)
    for p in ((8,8),(24,8),(8,23),(24,23),(16,8)):   # jahitan/pasak
        dots(im, col[0], p, (p[0]+1, p[1]+1))
    dots(im, col[1], (13,13),(14,14),(18,17),(19,17),(14,19),(17,12))

def bone(im, c):
    part(im, line([(8,23),(23,8)], 6), BONE, 3, False)
    for b in ((2,19,11,28),(7,24,15,30),(18,3,27,12),(22,8,30,16)):
        part(im, oval(*b), BONE, 4, False)
    stroke(im, [(13,22),(22,13)], BONE[1]); stroke(im, [(10,20),(19,11)], BONE[4])
    dots(im, BONE[1], (7,26),(8,26),(26,10),(27,10),(17,16),(16,18))

def fiber(im, c):
    col = tint("9cae4c")
    for i, (x0, x1) in enumerate(((11,3),(21,29),(13,9),(19,24),(16,16),(14,13),(18,20))):
        part(im, line([(x0,29),((x0+x1)//2, 16),(x1, 3 + (i % 3)*2)], 3), STRAW if i % 3 == 1 else col, 2)
    part(im, rect(8,19,23,23), WOOD, 2)
    stroke(im, [(10,19),(12,23)], WOOD[1]); stroke(im, [(15,19),(17,23)], WOOD[1]); stroke(im, [(20,19),(22,23)], WOOD[1])

def leaf(im, pts):
    part(im, poly(*pts), LEAF, 2)
    stroke(im, [pts[0], pts[len(pts)//2]], LEAF[1])

def herb(im, c):
    part(im, line([(16,29),(16,11)], 2), LEAF, 1)
    leaf(im, [(15,25),(8,25),(2,18),(9,17),(14,21)])
    leaf(im, [(17,22),(23,23),(30,16),(22,15),(18,18)])
    col = tint("c478cc")
    for x, y in ((11,11),(21,10),(16,6),(16,14)):
        part(im, oval(x-4,y-4,x+4,y+4), col, 4)
        dots(im, col[4], (x-2,y-2),(x+1,y-1),(x-1,y+1)); dots(im, col[1], (x+1,y+2),(x+2,y))
    dots(im, GOLD[3], (16,6),(11,11),(21,10),(16,14))

# ---------------------------------------------------------------- alat
def haft(im, a=(5,28), b=(22,9)):
    part(im, line([a, b], 4), WOOD, 2)
    dx, dy = b[0]-a[0], b[1]-a[1]
    for t in (.1, .22, .34):   # lilitan kulit
        x, y = round(a[0]+dx*t), round(a[1]+dy*t)
        stroke(im, [(x-1,y-1),(x+1,y+1)], ROOF[0])

def rivet(im, x, y): dots(im, GOLD[4], (x,y)); dots(im, GOLD[1], (x+1,y), (x,y+1))

def axe(im, c):
    haft(im)
    part(im, poly((17,10),(11,7),(13,3),(20,2),(29,9),(28,18),(23,20),(23,14)), METAL, 3)
    stroke(im, [(22,3),(27,9),(27,16),(24,18)], METAL[4]); stroke(im, [(15,8),(22,13)], METAL[1])
    rivet(im, 19, 9)

def pickaxe(im, c):
    haft(im)
    part(im, poly((3,9),(11,3),(20,3),(27,8),(30,18),(29,28),(25,18),(20,12),(12,8)), METAL, 3)
    stroke(im, [(7,7),(12,4),(20,4),(26,9),(28,16)], METAL[4])
    part(im, poly((18,7),(22,6),(25,10),(21,13)), IRON, 2); rivet(im, 21, 9)

def hoe(im, c):
    haft(im)
    part(im, poly((19,6),(23,2),(30,9),(23,23),(16,18),(23,11)), METAL, 3)
    stroke(im, [(17,18),(22,22)], METAL[4])
    part(im, poly((18,8),(21,5),(26,10),(23,13)), IRON, 2); rivet(im, 22, 8)
    dots(im, WOOD[2], (21,20),(23,18),(20,19))

def arrow(im, c):
    part(im, line([(7,25),(23,9)], 2), WOOD, 1, True, .1)
    part(im, poly((30,2),(27,15),(22,10),(17,5)), METAL, 2)
    stroke(im, [(29,3),(22,10)], METAL[4])
    part(im, line([(20,10),(22,12)], 2), GOLD, 1)
    for o in (0, 4):
        part(im, poly((7+o,25-o),(2+o,24-o),(3+o,19-o),(9+o,22-o)), RED, 2)
        part(im, poly((7+o,25-o),(8+o,30-o),(13+o,29-o),(10+o,23-o)), RED, 2)

def rod(im, c):
    part(im, line([(4,29),(25,3)], 2), WOOD, 1, False, .15)
    part(im, line([(4,29),(11,21)], 4), WOOD, 2)
    for x, y in ((5,27),(7,25),(9,23)): stroke(im, [(x-1,y-1),(x+1,y+1)], ROOF[0])
    stroke(im, [(25,3),(28,8),(27,19)], CREAM[3])
    part(im, oval(10,21,17,28), METAL, 3); dots(im, OUT, (13,24),(14,25))
    part(im, oval(23,18,30,25), RED, 4)
    put(im, {p for p in oval(23,18,30,25) if p[1] >= 22}, CREAM[3])
    put(im, {p for p in oval(23,18,30,25) if p[1] >= 24 or (p[1] >= 22 and p[0] >= 28)}, CREAM[1])
    spark(im, 25, 20, CREAM[4], False)

# ---------------------------------------------------------------- makanan, hasil ladang
def apple(im, c):
    part(im, oval(4,9,20,28) | oval(12,9,28,28) | oval(9,12,23,29), RED, 9)
    stroke(im, [(16,13),(16,9),(18,4)], WOOD[1], 2)
    leaf(im, [(18,8),(22,3),(29,3),(25,9),(21,10)])
    stroke(im, [(13,10),(16,13),(19,10)], RED[1])
    dots(im, RED[4], (8,13),(9,13),(8,14),(8,15),(10,12)); dots(im, CREAM[4], (9,14))
    dots(im, GOLD[3], (12,23),(21,24),(18,26),(9,20))

def meat(im, c):
    part(im, line([(17,18),(26,26)], 5), BONE, 3, False)
    part(im, oval(23,25,29,30), BONE, 3, False); part(im, oval(26,22,31,27), BONE, 3, False)
    col = tint("b8532e")
    part(im, poly((3,11),(6,5),(13,2),(20,5),(23,12),(21,19),(14,23),(7,21),(3,17)), col, 7)
    for a, b in (((7,16),(15,6)), ((11,20),(20,10))):
        stroke(im, [a, b], col[0], 2); stroke(im, [(a[0]-1,a[1]-1),(b[0]-1,b[1]-1)], col[3])
    dots(im, CREAM[3], (7,8),(8,7),(9,6)); dots(im, col[4], (6,10),(10,5),(12,12))

def egg(im, c):
    pts = []
    for i in range(48):
        a = i * math.tau / 48
        pts.append((16 + 10 * math.cos(a) * (1 + .14 * math.sin(a)), 16 + 12.6 * math.sin(a)))
    part(im, poly(*pts), CREAM, 10, True, .06)
    dots(im, CREAM[4], (11,9),(12,8),(12,9),(11,10),(13,8))
    dots(im, WOOD[4], (19,14),(21,19),(14,21),(18,24),(10,18))

def carrot(im, c):
    for e, col in (((13,2),1), ((29,14),1), ((20,1),3), ((29,8),3), ((26,3),2)):
        part(im, line([(19,12), e], 3), LEAF, 2, True, (col-2)*.16)
    part(im, poly((15,9),(20,9),(24,13),(23,18),(3,30),(10,13)), ORANGE, 6)
    for a, b in (((13,14),(17,16)), ((9,20),(13,22)), ((19,13),(21,16)), ((15,22),(13,20)), ((7,25),(9,26))):
        stroke(im, [a, b], ORANGE[1]); stroke(im, [(a[0],a[1]-1),(b[0],b[1]-1)], ORANGE[4])

def potato(im, c):
    col = tint("c09450")
    part(im, oval(12,5,29,21), col, 7)
    part(im, oval(3,11,25,28), col, 8)
    for x, y in ((8,19),(14,15),(18,22),(23,10),(11,24),(20,16)):
        dots(im, col[0], (x,y),(x+1,y)); dots(im, col[4], (x,y+1),(x+1,y+1))
    dots(im, col[4], (7,16),(8,15),(9,15),(17,8),(18,8))

def ear(im, x, y, h=13):
    """Bulir gandum: lonjong ramping bersisik chevron dengan kumis."""
    for dx in (-3, 0, 3):
        stroke(im, [(x, y+3), (x+dx, y-3)], STRAW[3])
    part(im, poly((x,y),(x+3,y+4),(x+2,y+h-2),(x,y+h),(x-2,y+h-2),(x-3,y+4)), STRAW, 2)
    for yy in range(y+3, y+h-1, 3):
        stroke(im, [(x-2,yy-1),(x,yy+1),(x+2,yy-1)], STRAW[0])
        dots(im, STRAW[4], (x-2,yy), (x-1,yy+1))

def wheat(im, c):
    for bx, tx, top in ((13,6,8), (19,26,8)):
        part(im, line([(bx,30),(tx,top+10)], 2), STRAW, 1, True, -.2)
        ear(im, tx, top)
    part(im, line([(16,30),(16,16)], 2), STRAW, 1)
    ear(im, 16, 4)
    part(im, rect(11,23,21,26), RED, 2)
    part(im, poly((19,25),(24,29),(21,30),(18,27)), RED, 1)

def tomato(im, c):
    part(im, oval(3,8,29,29), RED, 11)
    stroke(im, [(9,13),(7,18),(9,24)], RED[3]); stroke(im, [(22,12),(25,18),(23,25)], RED[1])
    part(im, poly((16,12),(7,9),(13,8),(11,3),(16,7),(21,4),(19,8),(26,10),(19,11),(21,15),(16,12),(12,15),(13,11)), LEAF, 2)
    stroke(im, [(16,9),(17,3)], LEAF[3], 2)
    dots(im, RED[4], (8,14),(9,13),(10,13),(8,15)); dots(im, CREAM[4], (9,14))

def corn(im, c):
    part(im, oval(10,2,22,28), STRAW, 6)
    for row, y in enumerate(range(4, 25, 3)):
        for x in range(11 + row % 2, 21, 3):
            if y < 6 and not 13 <= x <= 18: continue
            dots(im, STRAW[4] if x < 17 else STRAW[3], (x, y), (x+1, y))
            dots(im, STRAW[1], (x, y+2), (x+1, y+2), (x+2, y+1))
    part(im, poly((16,30),(8,25),(3,11),(9,15),(12,21),(15,27)), LEAF, 3)
    part(im, poly((16,30),(24,25),(29,11),(23,15),(20,21),(17,27)), LEAF, 3, True, -.14)
    stroke(im, [(5,14),(10,23),(15,28)], LEAF[4]); stroke(im, [(27,14),(22,23),(17,28)], LEAF[2])

def milk(im, c):
    part(im, poly((12,9),(20,9),(24,15),(24,27),(22,29),(10,29),(8,27),(8,15)), CREAM, 5, True, .16)
    part(im, rect(12,5,20,9), CREAM, 2, True, .1)
    part(im, rect(11,2,21,5), RED, 2)
    part(im, rect(8,18,24,24), SKY, 2, False)
    stroke(im, [(10,22),(13,20),(16,22),(19,20),(22,22)], CREAM[4])
    stroke(im, [(11,13),(11,16)], CREAM[4]); dots(im, CREAM[4], (11,26),(11,27),(14,6))

def bread(im, c):
    col = tint("c8893c")
    part(im, oval(2,8,30,28), col, 8)
    for x in (9,16,23):
        stroke(im, [(x+1,10),(x-3,19)], col[1], 3)
        stroke(im, [(x+1,11),(x-2,18)], CREAM[3], 1)
    dots(im, col[4], (7,14),(8,13),(12,11),(13,22),(20,23),(25,20))
    dots(im, col[0], (10,24),(17,25),(23,22))

def steam(im, xs):
    for x in xs:
        stroke(im, [(x,10),(x-2,8),(x,5),(x-1,2)], CREAM[3])
        dots(im, CREAM[4], (x-1,7),(x,5))

def bowl(im, col, food):
    part(im, poly((3,17),(29,17),(26,26),(21,30),(11,30),(6,26)), col, 6)
    part(im, oval(3,11,29,22), col, 2)
    part(im, oval(5,12,27,20), food, 4, False)

def stew(im, c):
    steam(im, (10,17,23))
    bowl(im, WOOD, tint("c87030"))
    for box, col in (((8,13,13,17),ORANGE), ((14,15,18,18),LEAF), ((19,13,24,17),CREAM), ((15,12,18,14),RED)):
        part(im, rect(*box), col, 2)
    stroke(im, [(6,23),(10,24),(22,24),(26,23)], GOLD[2])

def fish_soup(im, c):
    steam(im, (9,24))
    bowl(im, tint("54809c"), STRAW)
    part(im, poly((14,16),(17,7),(19,12),(23,7),(22,16)), METAL, 2)
    part(im, oval(8,14,13,17), LEAF, 2); dots(im, RED[3], (24,15),(25,15),(11,18))
    stroke(im, [(6,23),(11,25),(16,23),(21,25),(26,23)], CREAM[3])

# ---------------------------------------------------------------- botol, karung
def bottle(im, c, body, neck, liquid, level):
    glass = tint("b8d4c8")
    m = oval(*body) | rect(*neck)
    part(im, m, glass, 5)
    x0, y0, x1, y1 = body
    part(im, {p for p in oval(x0+2,y0+2,x1-2,y1-2) if p[1] >= level}, liquid, 5, False)
    stroke(im, [(x0+4,level),(x1-4,level)], liquid[4])
    part(im, rect(neck[0]-1,neck[1]-1,neck[2]+1,neck[1]+2), WOOD, 2)
    stroke(im, [(x0+3,y0+6),(x0+2,y0+10),(x0+4,y1-4)], CREAM[4])
    dots(im, CREAM[4], (x0+6,y0+3), (neck[0]+1, neck[1]+5))

def tonic(im, c):
    bottle(im, c, (7,10,25,30), (13,3,19,14), tint("e0a828"), 16)
    bolt = poly((17,16),(12,23),(15,23),(13,28),(21,21),(17,21),(20,16))
    put(im, {q for s in bolt for q in around(s)} - bolt, WOOD[0]); put(im, bolt, CREAM[4])
    part(im, rect(12,8,20,10), RED, 1)

def potion(im, c):
    bottle(im, c, (5,11,27,30), (13,4,19,15), tint("48a844"), 18)
    plus = rect(15,20,17,27) | rect(12,23,20,24)
    put(im, {q for s in plus for q in around(s)} - plus, LEAF[0]); put(im, plus, CREAM[4])
    part(im, rect(12,8,20,10), GOLD, 1)

def elixir(im, c):
    glass = tint("b8d4c8")
    part(im, rect(13,5,19,14) | poly((13,12),(19,12),(29,26),(26,30),(6,30),(3,26)), glass, 4)
    col = tint("9c60d8")
    part(im, poly((11,18),(21,18),(27,26),(25,28),(7,28),(5,26)), col, 4, False)
    stroke(im, [(12,18),(20,18)], col[4])
    part(im, rect(11,2,21,6), GOLD, 2); part(im, rect(12,8,20,10), GOLD, 1)
    stroke(im, [(8,25),(13,16)], CREAM[4])
    spark(im, 18, 23); spark(im, 22, 25, col[4], False); spark(im, 26, 8, GOLD[4]); spark(im, 6, 11, GOLD[4])

def sack(im, col, pts):
    part(im, poly(*pts), col, 6)

def fertilizer(im, c):
    col = tint("b8925a")
    part(im, poly((9,10),(22,10),(28,18),(28,27),(24,30),(8,30),(4,27),(4,18)), col, 6)
    part(im, poly((9,10),(6,3),(12,6),(16,2),(20,6),(26,3),(22,10)), col, 2)
    part(im, rect(9,9,22,11), ROOF, 1)
    stroke(im, [(7,19),(7,26)], col[1]); stroke(im, [(25,20),(24,26)], col[1])
    part(im, oval(9,15,23,28), WOOD, 3)
    leaf(im, [(16,25),(11,23),(10,17),(15,18),(16,22)])
    leaf(im, [(16,24),(21,22),(23,16),(18,17),(16,20)])
    stroke(im, [(16,26),(16,20)], LEAF[4])

def seeds(mark, band):
    def f(im, c):
        part(im, poly((6,5),(8,3),(24,3),(26,5),(25,28),(23,30),(8,30),(6,28)), CREAM, 2, True, .05)
        part(im, rect(6,3,26,8), band, 2, False)
        for x in range(8, 25, 4): dots(im, CREAM[4], (x,4), (x+1,4))
        stroke(im, [(7,9),(25,9)], WOOD[3])
        mark(im)
        for x, y in ((9,26),(15,27),(20,25)):
            part(im, oval(x,y,x+3,y+2), WOOD, 1)
    return f

def m_carrot(im):
    for e in ((11,11),(16,10),(21,11)): part(im, line([(16,16), e], 2), LEAF, 1)
    part(im, poly((12,15),(20,15),(16,25)), ORANGE, 3); stroke(im, [(14,18),(16,19)], ORANGE[1])
def m_potato(im):
    part(im, oval(9,13,22,23), tint("b48440"), 5)
    dots(im, WOOD[0], (13,16),(18,19),(14,20)); dots(im, CREAM[4], (12,15))
def m_wheat(im):
    stroke(im, [(16,24),(16,13)], STRAW[0])
    ear(im, 16, 12, 12)
def m_tomato(im):
    part(im, oval(9,13,23,24), RED, 5)
    part(im, poly((16,15),(10,12),(15,13),(16,10),(17,13),(22,12)), LEAF, 1); dots(im, RED[4], (12,16),(13,15))
def m_corn(im):
    part(im, oval(13,10,19,23), STRAW, 3)
    for y in (13,16,19): dots(im, STRAW[1], (15,y), (17,y+1))
    part(im, poly((16,24),(9,21),(9,14),(13,19)), LEAF, 2)
    part(im, poly((16,24),(23,21),(23,14),(19,19)), LEAF, 2)

# ---------------------------------------------------------------- bahan langka
def crystal_base(im):
    part(im, poly((4,28),(8,24),(24,24),(28,28),(23,30),(9,30)), STONE, 3)

def crystal(im, c):
    crystal_base(im)
    for pts in ([(3,15),(8,11),(13,26),(8,27)], [(28,13),(23,9),(18,26),(24,27)], [(16,1),(22,9),(20,27),(12,27),(10,9)]):
        part(im, poly(*pts), SKY, 2)
    facet(im, [(15,3),(11,10),(13,25),(15,25)], SKY[3]); facet(im, [(18,6),(21,10),(19,25),(18,25)], SKY[1])
    stroke(im, [(16,2),(16,25)], SKY[4]); stroke(im, [(6,15),(9,24)], SKY[4])
    spark(im, 13, 9); spark(im, 26, 6, big=False)

def crystal_heart(im, c):
    m = part(im, poly((16,29),(3,15),(3,8),(8,3),(13,4),(16,8),(19,4),(24,3),(29,8),(29,15)), PINK, 3)
    facet(im, [(16,9),(22,13),(16,23),(10,13)], PINK[2])
    facet(im, [(16,9),(16,23),(10,13)], PINK[3])
    for a in ((3,9),(8,4),(29,9),(24,4),(3,15),(29,15)):
        b = (10,13) if a[0] < 16 else (22,13)
        stroke(im, [a, b], PINK[3] if a[0] < 16 else PINK[1])
    stroke(im, [(10,13),(16,27),(22,13),(16,9),(10,13)], PINK[4])
    stroke(im, [(6,8),(9,6),(11,6)], CREAM[4]); spark(im, 14, 15); spark(im, 27, 24, PINK[4])

def moonflower(im, c):
    part(im, line([(16,30),(16,17)], 2), LEAF, 1)
    leaf(im, [(15,28),(6,26),(8,21),(13,23),(15,25)])
    leaf(im, [(17,26),(26,23),(25,18),(20,20),(18,23)])
    col = tint("b4c4ee")
    for i in range(5):
        a = i * math.tau / 5 - math.pi / 2
        x, y = 16 + 7 * math.cos(a), 12 + 7 * math.sin(a)
        part(im, oval(round(x-5),round(y-5),round(x+5),round(y+5)), col, 4, True, .08)
        stroke(im, [(16,12),(round(x),round(y))], col[1])
    part(im, oval(12,8,20,16), GOLD, 4); dots(im, CREAM[4], (14,10),(15,10))
    dots(im, GOLD[0], (17,13),(15,14),(18,11))
    spark(im, 28, 5, CREAM[4]); spark(im, 4, 16, CREAM[4], False)

def pearl(im, c):
    shell = tint("b06a78")
    part(im, poly((16,27),(2,18),(3,10),(9,5),(16,7),(23,5),(29,10),(30,18)), shell, 4)
    for x, y in ((4,11),(9,7),(16,8),(23,7),(28,11)):
        stroke(im, [(16,25),(x,y)], shell[1]); stroke(im, [(16,25),(x+1,y+1)], shell[3])
    part(im, poly((2,21),(8,18),(24,18),(30,21),(25,28),(16,30),(7,28)), shell, 4)
    stroke(im, [(4,21),(9,20),(23,20),(28,21)], shell[4])
    part(im, oval(9,11,23,25), tint("e8e0e4"), 7, True, .08)
    dots(im, rgb("ffffff"), (12,14),(13,14),(12,15),(13,13)); dots(im, SKY[3], (19,22),(20,21))

# ---------------------------------------------------------------- ikan
def fishbody(im, col, tall=8, belly=CREAM, fin=None):
    fin = fin or col
    part(im, poly((20,16),(30,7),(28,16),(30,25)), fin, 2)
    for y in (11,16,21): stroke(im, [(23,16),(28,y)], fin[1])
    part(im, poly((9,17-tall),(16,11-tall),(21,18-tall)), fin, 2)
    part(im, poly((12,14+tall),(17,20+tall),(20,13+tall)), fin, 2)
    body = oval(2,16-tall,24,16+tall)
    part(im, body, col, tall)
    low = {p for p in body if p[1] > 16 + tall*.25 and (p[0], p[1]+1) in body and (p[0]+1, p[1]) in body}
    part(im, low, belly, 3, False, .05)
    stroke(im, [(11,17-tall//2-1),(13,16),(11,17+tall//2)], col[0])
    part(im, rect(6,13,9,16), CREAM, 1, False, .4); dots(im, OUT, (7,14),(8,14),(7,15),(8,15)); dots(im, rgb("ffffff"), (7,14))
    stroke(im, [(2,18),(5,19)], col[0])

def scales(im, col, pts):
    for x, y in pts:
        stroke(im, [(x,y-1),(x+1,y),(x,y+1)], col[1]); dots(im, col[4], (x+2,y))

def fish_wader(im, c):
    col = tint("98a898")
    fishbody(im, col, 5)
    stroke(im, [(12,16),(22,16)], WOOD[1]); stroke(im, [(12,15),(21,15)], col[4])
    dots(im, col[1], (14,13),(17,13),(20,14))

def fish_carp(im, c):
    col = tint("e08c2c")
    fishbody(im, col, 9, STRAW, ORANGE)
    scales(im, col, ((14,11),(17,13),(14,15),(20,11),(20,16),(17,18)))
    stroke(im, [(3,19),(2,22),(4,23)], col[3])

def fish_catfish(im, c):
    col = tint("82665a")
    fishbody(im, col, 7, BONE)
    for p in ([(4,18),(1,23),(4,28)], [(7,20),(9,26),(14,28)], [(5,13),(2,8),(3,4)]):
        stroke(im, p, col[3])
    dots(im, col[0], (15,12),(18,14),(20,13),(16,16))

def fish_moon(im, c):
    col = tint("8c9cec")
    fishbody(im, col, 10)
    put(im, oval(12,9,21,18) - oval(15,7,24,16), GOLD[4])
    scales(im, col, ((20,14),(18,19)))
    for x, y in ((5,3),(27,29),(8,29)): spark(im, x, y, CREAM[4])

def grilled_fish(im, c):
    part(im, line([(1,30),(31,1)], 2), WOOD, 1, False, .25)
    col = tint("b8642c")
    part(im, poly((19,13),(27,4),(27,12),(30,17),(22,16)), col, 2)
    part(im, poly((3,23),(6,15),(14,9),(22,10),(23,17),(17,24),(9,27)), col, 7)
    for x in (10,14,18):
        stroke(im, [(x,13),(x+4,21)], col[0], 2); stroke(im, [(x-1,14),(x+2,20)], col[3])
    part(im, oval(5,18,9,22), CREAM, 2, True, .3); dots(im, OUT, (7,20))
    spark(im, 13, 11, GOLD[4], False)

SHAPES = {"wood":log, "stone":stone, "leather":leather, "bone":bone, "fiber":fiber, "herb":herb,
 "coal":coal, "copper":copper, "iron":iron, "axe":axe, "pickaxe":pickaxe, "arrow":arrow, "food":apple,
 "meat":meat, "tonic":tonic, "potion":potion, "hoe":hoe, "fertilizer":fertilizer,
 "carrot_seed":seeds(m_carrot, ORANGE), "potato_seed":seeds(m_potato, WOOD), "wheat_seed":seeds(m_wheat, GOLD),
 "tomato_seed":seeds(m_tomato, RED), "corn_seed":seeds(m_corn, LEAF), "carrot":carrot, "potato":potato,
 "wheat":wheat, "tomato":tomato, "corn":corn, "egg":egg, "milk":milk, "stew":stew, "bread":bread,
 "crystal":crystal, "heartwood":heartwood, "moonflower":moonflower, "mithril":mithril, "pearl":pearl,
 "crystal_heart":crystal_heart, "rod":rod, "fish_wader":fish_wader, "fish_carp":fish_carp,
 "fish_catfish":fish_catfish, "fish_moon":fish_moon, "grilled_fish":grilled_fish,
 "fish_soup":fish_soup, "elixir":elixir}

def main():
    items = json.load(open("data/items.json", encoding="utf-8"))
    sheet = Image.new("RGBA", (COLS * N, -(-len(items) // COLS) * N))
    for i, (key, data) in enumerate(items.items()):
        im = new()
        SHAPES[key](im, rgb(data["col"]))
        sheet.paste(finish(im), (i % COLS * N, i // COLS * N))
    sheet.save("assets/sprites/items.png")
    print(len(items), sheet.size)

if __name__ == "__main__":
    main()
