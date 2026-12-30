#!/usr/bin/env python3
"""Tanaman ladang (Tahap 2D) -> assets/sprites/crops.png. Jalankan dari akar proyek:
python3 tools/make_crops.py
Sel 32x40 px art, titik (16,24) = posisi petak, tanah petak x 6..25, y 14..33.
Kolom = tahap (0 tunas, 1 muda, 2 siap panen) + 3 * variasi. Baris = CROPS.
Cahaya dari kiri atas; gaya mengikuti referensi/acuan_gaya.png (digambar sendiri)."""
import random
from PIL import Image, ImageDraw
from make_tree import rgb, outline

W, H = 32, 40
CROPS = ["carrot", "potato", "wheat", "tomato", "corn"]  # sama dengan CROP_ROWS di sprites.gd

def tones(s): return [rgb(h) for h in s.split()]
INK = rgb("20140a")
LEAF = tones("1b2f29 2c472c 416a32 5f8a36 8fae45 c2d066")    # palet daun PANDUAN_ART
COOL = tones("12262a 19372f 2a5336 3f7040 629048 93b45a")    # daun kentang
GOLD = tones("5d4123 824d26 b0782c d6a23a eec558 fbe392")
ORANGE = tones("5a2418 9c4420 cf6a24 ee8f30 ffbd5c")
RED = tones("5a1a18 8a2a22 bd3a2a e25a38 ffa070")
TUBER = tones("5d4123 8a6234 b79150 d6b674 f0d99c")
WOOD = tones("412e19 5d4123 824d26 a87139")

def dot(im, x, y, c):
    if 0 <= x < W and 0 <= y < H: im.putpixel((round(x), round(y)), c)

def line(im, pts, c, w=1): ImageDraw.Draw(im).line(pts, fill=c, width=w)

def leaf(im, x, y, tx, ty, wide, t, i=3):
    """Daun runcing dari pangkal (x,y) ke ujung: separuh terang, separuh teduh."""
    g = ImageDraw.Draw(im)
    dx, dy = tx - x, ty - y
    n = max((dx * dx + dy * dy) ** .5, 1)
    ox, oy = -dy / n * wide, dx / n * wide
    mx, my = x + dx * .5, y + dy * .5
    a, b = (mx + ox, my + oy), (mx - ox, my - oy)
    if a[0] + a[1] > b[0] + b[1]: a, b = b, a          # a = sisi kiri atas
    g.polygon([(x, y), a, (tx, ty)], fill=t[i + 1])
    g.polygon([(x, y), b, (tx, ty)], fill=t[i - 1])
    g.line([(x, y), (tx, ty)], fill=t[i])

def blade(im, x, y, bx, by, tx, ty, t, i=3):
    """Helai melengkung (kurva Bezier)."""
    pts = [((1-k)**2*x + 2*(1-k)*k*bx + k*k*tx, (1-k)**2*y + 2*(1-k)*k*by + k*k*ty) for k in (0, .25, .5, .75, 1)]
    line(im, [(px, py + 1) for px, py in pts[:4]], t[i - 1])
    line(im, pts, t[i])
    dot(im, *pts[-1], t[i + 1])

def ball(im, cx, cy, rx, ry, t):
    """Bulatan mengilap: teduh kanan bawah, sorot kiri atas."""
    for y in range(int(cy - ry), int(cy + ry) + 2):
        for x in range(int(cx - rx), int(cx + rx) + 2):
            nx, ny = (x - cx) / (rx + .3), (y - cy) / (ry + .3)
            if nx * nx + ny * ny > 1: continue
            v = -.6 * nx - .8 * ny
            dot(im, x, y, t[3] if v > .35 else t[2] if v > -.3 else t[1])
    dot(im, cx - rx * .4, cy - ry * .5, t[4])

# ---------- Satu rumpun; (x, y) = titik tumbuh, s = tahap ----------
def carrot(im, x, y, s, r):
    if s == 0:
        for dx, h in ((-3, 3), (0, 5), (3, 3)):
            blade(im, x, y, x, y - h, x + dx, y - h + r.randint(-1, 0), LEAF)
        return
    h = 6 if s == 1 else 9
    for dx, up, i in ((-5, -3, 2), (5, -3, 2), (-2, 0, 3), (3, -1, 3), (0, 1, 4)):
        tx, ty = x + dx, y - h - up + r.randint(-1, 0)
        blade(im, x, y - 1, x + dx * .3, ty, tx, ty, LEAF, min(i, 4))
        for k in (.55, .8):                                # anak daun bergerigi
            px, py = x + dx * k, y - 1 + (ty - y + 1) * min(1, k + .15)
            dot(im, px - 1, py, LEAF[i]); dot(im, px + 1, py - 1, LEAF[min(i + 1, 5)])
    if s == 2:
        ball(im, x, y, 3, 2.6, ORANGE)                   # bahu umbi menyembul
        line(im, [(x - 2, y + 1), (x + 1, y + 1)], ORANGE[1]); line(im, [(x - 1, y + 3), (x + 1, y + 3)], ORANGE[2])

def potato(im, x, y, s, r):
    if s == 0:
        for tx, ty in ((-4, -2), (4, -2), (-1, -5), (2, -4)):
            leaf(im, x, y, x + tx, y + ty, 2, COOL)
        return
    spots = [(-4, -2), (4, -2), (0, -6), (-3, -5), (3, -5), (0, -2)]
    for n, (dx, dy) in enumerate(spots if s == 2 else spots[:2] + [(0, -4), (0, -1)]):
        ball(im, x + dx + r.randint(0, 1) - (n % 2), y + dy, 2.6, 2.2, [COOL[0], COOL[2], COOL[3], COOL[4], COOL[5]])
        dot(im, x + dx, y + dy + 1, COOL[1])
    if s == 2:
        for dx, dy in ((-3, -7), (3, -5), (1, -9)):
            for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                dot(im, x + dx + i, y + dy + j, rgb("eee6f4" if i + j < 0 else "b9a0cc"))
            dot(im, x + dx, y + dy, rgb("eec558"))
        ball(im, x - 3, y + 1, 2.3, 1.7, TUBER); ball(im, x + 3, y + 2, 1.8, 1.4, TUBER)

def wheat(im, x, y, s, r):
    if s == 0:
        for dx, h in ((-2, 3), (0, 5), (2, 4)):             # tiga jarum terpisah
            line(im, [(x, y), (x + dx, y - h - r.randint(0, 1))], LEAF[3]); dot(im, x + dx, y - h - 1, LEAF[5])
        return
    for n, dx in enumerate((-3, 0, 3, -2, 2)):              # belakang lalu depan
        front = n >= 3
        top = y - (6 if s == 1 else 10) + (3 if front else 0) - r.randint(0, 1)
        tx = x + dx + r.randint(-1, 1)
        if s == 1:
            blade(im, x + dx // 2, y, x + dx // 2, top, tx + (dx > 0) - (dx < 0), top, LEAF, 4 if front else 3)
            continue
        line(im, [(x + dx // 2, y), (tx, top + 3)], GOLD[2])
        for k in range(5):                                  # bulir selang-seling
            dot(im, tx, top + k, GOLD[4])
            dot(im, tx - 1, top + k, GOLD[5] if k % 2 == 0 else GOLD[3])
            dot(im, tx + 1, top + k, GOLD[3] if k % 2 else GOLD[1])
        dot(im, tx, top - 1, GOLD[5]); dot(im, tx, top - 2, GOLD[4])
    blade(im, x, y, x - 4, y - 6, x - 5, y - 2, LEAF if s == 1 else GOLD, 3)

def tomato(im, x, y, s, r):
    if s == 0:
        for tx, ty in ((-5, -3), (5, -3), (0, -6)):
            leaf(im, x, y - 1, x + tx, y + ty, 1.6, LEAF)
        line(im, [(x, y), (x, y - 2)], LEAF[2])
        return
    top = 8 if s == 1 else 12
    line(im, [(x, y), (x, y - top - 2)], WOOD[2], 2)         # ajir
    dot(im, x, y - top - 3, WOOD[3])
    for dx, dy in ((-5, -3), (5, -4), (-4, -7), (4, -8), (-1, -top), (2, -2), (-2, -1)):
        if -dy > top: continue
        leaf(im, x, y + dy + 2, x + dx, y + dy + r.randint(-1, 0), 2.6, LEAF)
    if s == 1:
        dot(im, x - 2, y - 6, rgb("fbe392")); dot(im, x + 3, y - 4, rgb("fbe392"))
    else:
        for dx, dy in ((-3, -2), (3, -4), (-1, -8)):
            ball(im, x + dx, y + dy, 2, 2, RED)
            dot(im, x + dx, y + dy - 2, LEAF[3])

def corn(im, x, y, s, r):
    if s == 0:
        leaf(im, x, y, x - 4, y - 4, 1.4, LEAF); leaf(im, x, y, x + 4, y - 3, 1.4, LEAF)
        leaf(im, x, y, x + r.randint(0, 1), y - 6, 1.2, LEAF, 4)
        return
    h = 9 if s == 1 else 15
    line(im, [(x, y), (x, y - h)], LEAF[3], 2)
    line(im, [(x + 1, y), (x + 1, y - h)], LEAF[2])
    blade(im, x, y - 3, x - 4, y - 8, x - 6, y - 3, LEAF, 3)
    blade(im, x, y - 5, x + 4, y - 11, x + 6, y - 6, LEAF, 3)
    blade(im, x, y - h + 4, x - 3, y - h - 2, x - 5, y - h + 2, LEAF, 4)
    blade(im, x, y - h + 2, x + 2, y - h - 4, x + 4, y - h - 1, LEAF, 4)
    if s == 2:
        ball(im, x + 2, y - 7, 2.4, 4, GOLD[1:])           # tongkol
        for k in (-9, -7, -5): dot(im, x + 2, y + k, GOLD[2]); dot(im, x + 3, y + k + 1, GOLD[2])
        leaf(im, x, y - 2, x + 5, y - 7, 1.4, LEAF, 4)
        for tx, ty in ((-2, -3), (0, -4), (2, -3)):
            line(im, [(x, y - h), (x + tx, y - h + ty)], GOLD[4])
            dot(im, x + tx, y - h + ty, GOLD[5])

# Titik tumbuh, belakang ke depan.
FOUR = [(10, 22), (22, 22), (10, 31), (22, 31)]
SIX = [(8, 21), (16, 21), (24, 21), (9, 31), (16, 31), (23, 31)]

def cell(name, s, variant):
    r = random.Random(CROPS.index(name) * 100 + s * 10 + variant)
    out = Image.new("RGBA", (W, H))
    spots = SIX if name == "wheat" and s else FOUR
    rx = (3, 4, 5)[s]
    for x, y in spots:                                       # bayangan lembut dulu
        layer = Image.new("RGBA", (W, H))
        ImageDraw.Draw(layer).ellipse((x - rx + 1, y - 1, x + rx + 2, y + 2), fill=(24, 14, 8, 90))
        out.alpha_composite(layer)
    for x, y in spots:
        layer = Image.new("RGBA", (W, H))
        globals()[name](layer, x + r.randint(-1, 1) * (variant > 0), y, s, r)
        out.alpha_composite(outline(layer, INK))
    return out

if __name__ == "__main__":
    sheet = Image.new("RGBA", (W * 6, H * len(CROPS)))
    for row, name in enumerate(CROPS):
        for v in range(2):
            for s in range(3):
                sheet.paste(cell(name, s, v), ((v * 3 + s) * W, row * H))
    sheet.save("assets/sprites/crops.png")
    print("assets/sprites/crops.png", sheet.size)
