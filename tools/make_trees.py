#!/usr/bin/env python3
"""Pohon lain (Tahap 2B), resep sama dengan pohon rimbun (tools/make_tree.py).
Jalankan dari akar proyek: python3 tools/make_trees.py
assets/sprites/trees.png: sel 64x72, titik (32,64) = dasar batang.
assets/sprites/tree_purba.png: sel 80x88, titik (40,80) = dasar batang.
Kolom: batang+bayangan, tajuk semi, panas, gugur, dingin.
Baris trees.png = TREE_ROWS di scripts/art/sprites.gd; baris purba = tahap 0-3."""
import math, random
from PIL import Image, ImageDraw
from make_tree import rgb, outline, crown, LEAVES, SNOW, BARK

SEASONS = ["semi", "panas", "gugur", "dingin"]

def pal(*rows): return dict(zip(SEASONS, rows))

PINE = pal("0c1c20 132d30 1a3f37 23523b 30673f 467e45 6c9a52",
           "101d1d 182f2c 224132 2f5536 41693a 5a803f 849c4c",
           "17201c 243026 32422d 445533 586a37 718040 969350",
           "152a30 1e3a40 28494c 355c59 477168 618a7a 8aab9a")
WIDE = pal("1a2316 27351c 364920 4b5f26 67782d 878f38 bcb450",
           "231f12 38311a 504520 6d5d26 8d782d aa9436 d2bc4c",
           "2a1416 481c1a 6a251c 903420 b34a22 d26a2a ec9844",
           "252f36 37444c 4b5a60 617277 7c8d8e 9aa8a4 bfc8c0")
SLIM = pal("14281e 1f3d26 2e562c 427231 5d9037 80ae3e b4c95a",
           "1c2a1a 2b3f20 405825 5b732a 799031 9cac3b c9c656",
           "33200f 533410 784d12 9f6c16 c5901f e2b232 f5d65a",
           "21333a 314850 446064 5a7a7b 759593 96b2ab bfd4ca")
ANCIENT = pal("081419 0e2428 143636 1c4a44 286152 3a7a5c 5f9a68",
              "081419 0f2526 173833 214c3f 30634a 467c53 6e9b5e",
              "0c1418 172426 253630 374a38 4e6040 697848 929654",
              "101f26 172f36 204146 2c5556 3d6c69 578780 7fa79a")
BIRCH = [rgb(h) for h in ("2a2018", "6e6354", "a89d86", "d2c8ae", "eee6cf")]
HEART = [rgb(h) for h in ("150d08", "2c1a10", "4a2c1b", "6b4327", "8f613a")]

def shade_under(im, cover, tones):
    """Teduhkan batang tepat di bawah tajuk."""
    w, h = im.size
    a = cover.load()
    for x in range(w):
        low = max((y for y in range(h) if a[x, y]), default=None)
        if low is None: continue
        for y in range(low + 1, min(low + 5, h)):
            p = im.getpixel((x, y))
            if p in tones[1:] and (y < low + 3 or (x + y) % 2):
                im.putpixel((x, y), tones[max(1, tones.index(p) - 1)])

def ground(size, base, rx):
    """Bayangan tanah tiga lapis, sedikit ke kanan."""
    cx, by = base
    out = Image.new("RGBA", size)
    for k, alpha in [(1.0, 34), (0.8, 34), (0.55, 40)]:
        a, b = rx * k, max(2, rx * 0.3 * k)
        layer = Image.new("RGBA", size)
        ImageDraw.Draw(layer).ellipse((cx + 2 - a, by - 1 - b, cx + 2 + a, by - 1 + b), fill=(12, 22, 18, alpha))
        out.alpha_composite(layer)
    return out

def stem(size, base, top, w, tones, cover, shadow, forks=(), roots=True, birch=False, side_roots=False):
    """Batang selebar w dari baris top sampai dasar, akar melebar, sisi kanan teduh."""
    cx, by = base
    im = Image.new("RGBA", size)
    g = ImageDraw.Draw(im)
    l = cx - w // 2; r = l + w - 1
    f = max(1, w // 2) if roots else 1
    for x0, y0, x1, y1, fw in forks:
        g.line([(cx + x0, y0), (cx + x1, y1)], fill=tones[2 if x1 < 0 else 1], width=fw)
    g.polygon([(l + (w > 4), top), (r - (w > 4), top), (r, by - 7), (r + f // 2, by - 3), (r + f, by),
               (cx + 1, by - 1), (cx, by), (cx - 1, by - 1), (l - f, by), (l - f // 2, by - 3), (l, by - 7)], fill=tones[2])
    g.polygon([(r - w // 3, top), (r - (w > 4), top), (r, by - 7), (r + f, by), (r - w // 3, by - 1)], fill=tones[1])
    if w >= 3: g.line([(l + 1, top + 2), (l + 1, by - 3), (l - f + 1, by - 1)], fill=tones[3])
    if birch:
        rng = random.Random(5)
        for y in range(top + 3, by - 2, 4):
            x = rng.randint(l, max(l, r - 2))
            g.line([(x, y), (x + min(2, w - 1), y)], fill=tones[0])
    elif w >= 5:
        g.line([(l + 2, top + 6), (l + 2, by - 9)], fill=tones[4])
        g.line([(cx + 1, top + 9), (cx + 1, by - 3)], fill=tones[1])
        g.line([(cx + 2, top + 4), (cx + 1, top + 12)], fill=tones[0])
    if side_roots:     # akar samping Pohon Purba dewasa
        for sx, ex in ((l - 1, l - f - 3), (r + 1, r + f + 3)):
            g.line([(sx, by - 3), (ex, by)], fill=tones[2], width=2)
    ink = outline(im, tones[0])
    shade_under(ink, cover, tones)
    out = ground(size, base, shadow)
    out.alpha_composite(ink)
    return out

def clumpy(palette, clumps, size, mid, seed):
    return [crown(s, clumps, palette, size, mid, seed) for s in SEASONS]

def pine(tiers, season):
    """Cemara: tingkat kerucut dengan tepi bawah bergerigi; tiers = (pucuk, bawah, setengah lebar)."""
    tones = [rgb(h) for h in PINE[season].split()]
    rng = random.Random(7)
    im = Image.new("RGBA", (64, 72))
    clip = lambda v: tones[max(1, min(6, int(round(v))))]
    for n, (top, bottom, half) in enumerate(tiers):   # bawah -> atas
        hem = {}
        for x in range(32 - half, 33 + half):
            u = (x - 32) / half
            hem[x] = bottom - int(abs(u) ** 2 * 3) + (0, 1, 2, 0, -1)[(x + n) % 5]
        for x in range(32 - half, 33 + half):       # bayangan pada tingkat di bawahnya
            for y in range(hem[x] + 1, min(hem[x] + 5, 72)):
                p = im.getpixel((x, y))
                if p in tones: im.putpixel((x, y), tones[max(1, tones.index(p) - (2 if y < hem[x] + 3 else 1))])
        edge = lambda y: half * min(1.0, ((y - top) / max(1, bottom - top))) ** 0.85 + 0.6
        inside = lambda x, y: x in hem and top <= y <= hem[x] and abs(x - 32) <= edge(y)
        for y in range(top, bottom + 3):
            for x in range(32 - half, 33 + half):
                if not inside(x, y): continue
                u = (x - 32) / max(2.0, edge(y))
                t = (y - top) / max(1, bottom - top)
                im.putpixel((x, y), clip(3.4 - 1.7 * u - 1.2 * t))
        # Berkas jarum: dua sisi miring ke bawah, sorot di pangkalnya.
        for gy in range(top + 3, bottom + 2, 3):
            for gx in range(32 - half + (gy % 2) * 2, 33 + half, 4):
                x, y = gx + rng.randint(-1, 1), gy + rng.randint(-1, 1)
                if not inside(x, y): continue
                u = (x - 32) / max(2.0, edge(y))
                v = 4.0 - 1.9 * u - 1.3 * (y - top) / max(1, bottom - top) + rng.uniform(-0.5, 0.5)
                for dx, dy, d in [(0, 0, 1), (-1, 1, 0), (1, 1, -1), (-2, 2, -1), (2, 2, -2)]:
                    if inside(x + dx, y + dy): im.putpixel((x + dx, y + dy), clip(v + d))
        for x in range(32 - half + 1, 32 + half):   # ujung dahan kiri menangkap cahaya
            if x < 34 and (x + n) % 5 in (1, 2) and inside(x, hem[x] - 1):
                im.putpixel((x, hem[x] - 1), clip(4 - (x - 32) / half))
        if season == "dingin":
            for x in range(32 - half + 1, 32 + half):
                ys = [y for y in range(top, bottom + 3) if inside(x, y)]
                if not ys: continue
                if x <= 33 and (x + n) % 5 != 4:     # salju di tepi bawah tingkat
                    im.putpixel((x, ys[-1] - 1), SNOW[2 if x < 30 else 1])
                    if (x + n) % 3: im.putpixel((x, ys[-1] - 2), SNOW[1 if x < 32 else 0])
                elif x > 33:    # sisi teduh: makin ke kanan salju makin jarang dan redup
                    u = (x - 33) / max(1, half - 1)
                    if (x * 5 + n * 3) % 8 < 8 * (1 - u):
                        im.putpixel((x, ys[-1] - 1), SNOW[1 if u < 0.35 else 0])
            for y in range(top, top + 4):
                for x in range(30, 34):
                    if inside(x, y) and n == len(tiers) - 1: im.putpixel((x, y), SNOW[2 if x < 32 else 1])
    return outline(im, tones[0])

# ---------- Bentuk per jenis: tahap 0 bibit, 1 kecil, 2 sedang, 3 dewasa ----------
# Gumpalan: (x, y, rx, ry), belakang -> depan.
RIMBUN = [
    [(29, 56, 4, 3), (35, 55, 4, 3), (32, 52, 5, 4)],
    [(32, 43, 10, 9), (32, 37, 7, 6), (26, 45, 6, 5), (38, 46, 6, 5), (31, 48, 7, 5)],
    [(32, 36, 15, 14), (33, 27, 11, 9), (22, 36, 8, 7), (42, 37, 8, 7), (30, 36, 9, 7), (25, 46, 8, 6), (40, 46, 8, 6), (32, 47, 8, 6)],
]
WIDE_C = [
    [(27, 57, 5, 3), (37, 57, 5, 3), (32, 54, 6, 3)],
    [(32, 45, 13, 8), (33, 40, 8, 5), (23, 47, 7, 5), (41, 47, 7, 5), (31, 49, 9, 5)],
    [(32, 37, 20, 12), (30, 28, 12, 8), (17, 38, 10, 8), (47, 39, 10, 8), (34, 37, 12, 8), (23, 46, 9, 6), (42, 46, 9, 6)],
    [(32, 28, 27, 16), (27, 17, 13, 10), (43, 20, 12, 9), (14, 29, 11, 10), (50, 31, 11, 10), (30, 27, 15, 10),
     (16, 40, 11, 8), (48, 41, 11, 8), (29, 39, 12, 8), (40, 37, 10, 8)],
]
SLIM_C = [
    [(32, 54, 4, 4), (32, 50, 3, 4)],
    [(32, 40, 6, 11), (32, 33, 4, 6), (29, 44, 4, 5), (35, 46, 4, 5)],
    [(32, 33, 9, 17), (32, 22, 6, 8), (27, 33, 6, 7), (37, 37, 6, 7), (30, 44, 7, 6), (36, 46, 5, 5)],
    [(32, 28, 12, 25), (32, 11, 8, 9), (27, 21, 8, 9), (38, 25, 8, 9), (30, 31, 9, 9), (24, 37, 7, 8),
     (39, 40, 8, 9), (30, 45, 9, 8)],
]
PINE_T = [
    [(48, 58, 6)],
    [(41, 54, 10), (33, 46, 7)],
    [(37, 53, 14), (28, 44, 11), (20, 34, 8)],
    [(35, 53, 19), (25, 43, 16), (15, 33, 13), (7, 23, 10), (1, 14, 7)],
]
# Batang: (baris atas, lebar, radius bayangan) per tahap.
STEM = {"rimbun": [(52, 2, 8), (46, 4, 13), (44, 6, 19)],
        "cemara": [(54, 2, 8), (48, 3, 12), (46, 5, 16), (42, 7, 22)],
        "lebar":  [(54, 2, 9), (47, 5, 15), (42, 7, 23), (34, 11, 30)],
        "ramping": [(52, 1, 6), (42, 3, 9), (36, 4, 12), (34, 6, 16)]}

def forks(kind, s):
    if kind != "lebar" or s < 2: return ()
    if s == 2: return ((0, 50, -10, 40, 3), (1, 50, 10, 41, 3))
    return ((-1, 50, -16, 32, 5), (2, 50, 16, 33, 5), (0, 42, -4, 28, 3))

def tree_cells(kind, s):
    if kind == "cemara": crowns = [pine(PINE_T[s], x) for x in SEASONS]
    elif kind == "rimbun": crowns = clumpy(LEAVES, RIMBUN[s], (64, 72), (32, RIMBUN[s][0][1] - 2), 2)
    elif kind == "lebar": crowns = clumpy(WIDE, WIDE_C[s], (64, 72), (32, WIDE_C[s][0][1]), 11)
    else: crowns = clumpy(SLIM, SLIM_C[s], (64, 72), (32, SLIM_C[s][0][1]), 4)
    top, w, shadow = STEM[kind][s]
    trunk = stem((64, 72), (32, 64), top, w, BIRCH if kind == "ramping" else BARK, crowns[0].getchannel("A"),
                 shadow, forks(kind, s), s > 0, kind == "ramping")
    return [trunk] + crowns

# ---------- Pohon Purba ----------
ANCIENT_C = [
    [(36, 70, 5, 4), (44, 69, 5, 4), (40, 65, 6, 5)],
    [(40, 55, 13, 11), (41, 46, 9, 7), (31, 57, 8, 6), (49, 58, 8, 6), (39, 60, 9, 6)],
    [(40, 44, 21, 17), (41, 31, 14, 10), (24, 45, 11, 9), (56, 46, 11, 9), (37, 43, 12, 9), (27, 55, 11, 7), (53, 55, 11, 7)],
    [(40, 37, 31, 25), (40, 17, 19, 14), (22, 26, 15, 12), (59, 28, 15, 12), (15, 42, 13, 11), (64, 44, 12, 11),
     (37, 33, 17, 12), (24, 53, 13, 9), (57, 54, 13, 9), (40, 49, 12, 9)],
]
ANCIENT_S = [(62, 3, 11), (54, 5, 18), (52, 8, 28), (46, 13, 38)]

def lights(crowns, s):
    """Buah cahaya keemasan: ciri Pohon Purba agar mudah dikenali."""
    rng = random.Random(9)
    spots = []
    a = crowns[0].load()
    want = (1, 2, 3, 5)[s]
    cx, cy, rx, ry = ANCIENT_C[s][0]
    while len(spots) < want:
        x, y = rng.randint(cx - rx, cx + rx), rng.randint(cy - ry, cy + ry - 2)
        if all(a[x + i, y + j][3] for i in (-2, 0, 2) for j in (-2, 0, 2)) and all(abs(x - u) + abs(y - v) > 9 for u, v in spots):
            spots.append((x, y))
        elif rng.random() < 0.01: want -= 1
    for im in crowns:
        for x, y in spots:
            for dx, dy, c in [(0, 0, "ffe58a"), (1, 0, "f0b440"), (0, 1, "f0b440"), (1, 1, "b86e24"), (-1, 0, "8a9a48"), (0, -1, "8a9a48")]:
                im.putpixel((x + dx, y + dy), rgb(c))

def ancient_cells(s):
    crowns = clumpy(ANCIENT, ANCIENT_C[s], (80, 88), (40, ANCIENT_C[s][0][1] - 2), 6)
    lights(crowns, s)
    top, w, shadow = ANCIENT_S[s]
    fk = ((-2, 64, -20, 46, 5), (3, 64, 21, 47, 5)) if s == 3 else ()
    trunk = stem((80, 88), (40, 80), top, w, HEART, crowns[0].getchannel("A"), shadow, fk, s > 0, side_roots=s == 3)
    return [trunk] + crowns

def save(path, rows):
    w, h = rows[0][0].size
    sheet = Image.new("RGBA", (w * 5, h * len(rows)))
    for j, cells in enumerate(rows):
        hidden = cells[1].getchannel("A").point(lambda a: 255 if a else 0)
        cells[0].paste((0, 0, 0, 0), (0, 0), hidden)    # sama seperti make_tree.py
        for i, c in enumerate(cells): sheet.paste(c, (i * w, j * h))
    sheet.save(path)
    print(path, sheet.size)

ORDER = [("rimbun", 0), ("rimbun", 1), ("rimbun", 2)] + [(k, s) for k in ("cemara", "lebar", "ramping") for s in range(4)]
save("assets/sprites/trees.png", [tree_cells(k, s) for k, s in ORDER])
save("assets/sprites/tree_purba.png", [ancient_cells(s) for s in range(4)])
