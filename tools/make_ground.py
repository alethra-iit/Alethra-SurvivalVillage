#!/usr/bin/env python3
"""Tanah gaya referensi/acuan_gaya.png (palet PANDUAN_ART.md). Jalankan dari folder proyek.

Hasil di assets/sprites/ (1 px art = 2 px dunia):
  ground_{grass,rock,dirt,cobble}.png  ubin 512x512, pengali warna (diwarnai game)
  ground_patch.png   bercak besar pemecah pengulangan        4 sel 64x48 (1x)
  ground_edge.png    rumpun tepi: 6 rumput, 4 kerikil        10 sel 16x14 (1x)
  ground_deco.png    hiasan kecil                            18 sel 16x16 (1x)
  water_<wilayah>.png       kolam/danau + tebing tanah, dari data/areas.json (1x)
  water_<wilayah>_rim.png   rumput menjorok di tepinya, diwarnai musim (1x)
Ubah "water" di areas.json -> jalankan ulang skrip ini.
"""
import json, math, random
import numpy as np
from PIL import Image

OUT = "assets/sprites/"
BASE = 226  # nilai dasar pengali; rumpun tepi memakai nilai yang sama agar menyatu

def noise(w, h, cell, seed, wrap=True):
    """Value noise 0..1; wrap=True tanpa sambungan."""
    rng = np.random.default_rng(seed)
    gw, gh = max(1, round(w / cell)), max(1, round(h / cell))
    g = rng.random((gh, gw))
    x = np.arange(w) * gw / w
    y = np.arange(h) * gh / h
    x0, y0 = x.astype(int), y.astype(int)
    fx, fy = x - x0, y - y0
    fx, fy = fx * fx * (3 - 2 * fx), (fy * fy * (3 - 2 * fy))[:, None]
    a = g[np.ix_(y0 % gh, x0 % gw)]; b = g[np.ix_(y0 % gh, (x0 + 1) % gw)]
    c = g[np.ix_((y0 + 1) % gh, x0 % gw)]; d = g[np.ix_((y0 + 1) % gh, (x0 + 1) % gw)]
    return (a * (1 - fx) + b * fx) * (1 - fy) + (c * (1 - fx) + d * fx) * fy

def bayer(w, h):
    m = (np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) + 0.5) / 16 - 0.5
    return np.tile(m, (h // 4 + 1, w // 4 + 1))[:h, :w]

def tone(v, hue=0):
    """hue>0 kekuningan (kena cahaya), hue<0 kebiruan (bayangan)."""
    return tuple(int(max(0, min(255, c))) for c in (v + hue * 0.6, v + hue * 0.25, v - hue))

# ---------- Ubin ----------
N = 256

class Tile:
    def __init__(self, base=BASE):
        self.a = np.full((N, N, 3), tone(base), np.uint8)
    def put(self, x, y, c):
        self.a[y % N, x % N] = c
    def mottle(self, seed, levels):
        n = noise(N, N, 26, seed) * 0.6 + noise(N, N, 9, seed + 1) * 0.4 + bayer(N, N) * 0.06
        for lo, hi, col in levels:
            self.a[(n >= lo) & (n < hi)] = col
    def blob(self, x, y, rx, ry, c):
        for j in range(-ry, ry + 1):
            for i in range(-rx, rx + 1):
                if (i / (rx + .4)) ** 2 + (j / (ry + .4)) ** 2 <= 1: self.put(x + i, y + j, c)
    def save(self, name):
        Image.fromarray(self.a).resize((N * 2, N * 2), Image.NEAREST).save(f"{OUT}ground_{name}.png")

def spots(rng, cell, jitter=1.0):
    """Titik tersebar rata (grid bergoyang) supaya tidak menggumpal."""
    for gy in range(0, N, cell):
        for gx in range(0, N, cell):
            yield gx + int(rng.random() * cell * jitter), gy + int(rng.random() * cell * jitter)

def grass():
    t, rng = Tile(), random.Random(11)
    t.mottle(1, [(0, .36, tone(215, -5)), (.64, 2, tone(235, 8))])
    for x, y in spots(rng, 9):
        r = rng.random()
        if r < .42:  # helai gelap bentuk v dengan ujung terang
            d, l = tone(188, -12), tone(248, 14)
            for p, c in (((0, 0), d), ((-1, -1), d), ((1, -1), d), ((-1, -2), l), ((2, -2), l)):
                t.put(x + p[0], y + p[1], c)
        elif r < .58:  # tiga helai tegak
            for i, h in ((-2, 2), (0, 3), (2, 2)):
                for j in range(h): t.put(x + i, y - j, tone(250 if j == h - 1 else 200, 10 if j == h - 1 else -8))
        elif r < .68:
            t.put(x, y, tone(252, 22)); t.put(x + 1, y, tone(244, 16))
    t.save("grass")

def dirt():
    t, rng = Tile(228), random.Random(13)
    t.mottle(3, [(0, .34, tone(216, -4)), (.66, 2, tone(240, 6))])
    for x, y in spots(rng, 5):
        if rng.random() < .35: t.put(x, y, tone(rng.choice([194, 208, 252]), 0))
    for x, y in spots(rng, 34):  # batu pipih: bayangan bawah, sorot atas
        if rng.random() < .65:
            rx, ry = rng.randint(3, 6), rng.randint(2, 3)
            t.blob(x + 1, y + 1, rx, ry, tone(184, -6))
            t.blob(x, y, rx, ry, tone(248, 2))
            t.blob(x, y + 1, rx - 1, ry - 1, tone(232))
    for x, y in spots(rng, 19):  # kerikil
        if rng.random() < .5:
            t.blob(x + 1, y + 1, 1, 0, tone(176, -6)); t.blob(x, y, 1, 0, tone(255, 4))
    for x, y in spots(rng, 64):  # retakan
        for _ in range(rng.randint(5, 12)):
            t.put(x, y, tone(180, -6)); t.put(x, y + 1, tone(246, 4)); x += 1; y += rng.choice([-1, 0, 0, 1])
    t.save("dirt")

def stones(name, cell, seed, gap, levels, moss):
    """Lempeng batu Voronoi periodik: sorot kiri atas, bayangan kanan bawah, celah gelap."""
    rng = random.Random(seed)
    n = N // cell
    pts = [((i + .5 + rng.uniform(-.38, .38) + (j % 2) * .5) * cell, (j + .5 + rng.uniform(-.32, .32)) * cell)
           for j in range(n) for i in range(n)]
    yy, xx = np.mgrid[0:N, 0:N].astype(float)
    xx += (noise(N, N, 7, seed) - .5) * 4; yy += (noise(N, N, 7, seed + 1) - .5) * 4
    d1 = np.full((N, N), 1e9); d2 = d1.copy(); who = np.zeros((N, N), int)
    for k, (px, py) in enumerate(pts):
        dx = (xx - px + N / 2) % N - N / 2; dy = (yy - py + N / 2) % N - N / 2
        d = np.hypot(dx, dy * 1.25)
        near = d < d1
        d2 = np.where(near, d1, np.minimum(d2, d)); who = np.where(near, k, who); d1 = np.minimum(d1, d)
    crack = (d2 - d1) < gap
    shade = np.array([rng.choice(levels) for _ in pts])[who]
    a = np.stack([shade, shade, shade - 2], -1)
    up = np.roll(crack, (2, 2), (0, 1)) & ~crack
    low = np.roll(crack, (-2, -2), (0, 1)) & ~crack
    a[up] += 14; a[low] -= 14
    a[crack] = (moss[0], moss[1], moss[2])
    t = Tile(); t.a = np.clip(a, 0, 255).astype(np.uint8)
    for x, y in spots(rng, 11):
        if rng.random() < .4: t.put(x, y, tone(rng.choice([196, 244]), 0))
    t.save(name)

grass(); dirt()
stones("rock", 32, 21, 1.1, [220, 224, 228, 232], (200, 198, 188))
stones("cobble", 16, 23, 1.6, [214, 222, 230, 238], (170, 166, 152))

# ---------- Bercak, rumpun tepi ----------
def patches():
    sheet = Image.new("RGBA", (64 * 4, 48))
    yy, xx = np.mgrid[0:48, 0:64].astype(float)
    for k in range(4):
        d = np.hypot((xx - 31.5) / 30, (yy - 23.5) / 22) + (noise(64, 48, 11, 30 + k, False) - .5) * .9
        solid = d + bayer(64, 48) * .35 < .78
        a = np.zeros((48, 64, 4), np.uint8)
        a[solid] = (255, 255, 255, 255)
        a[[0, -1], :] = 0; a[:, [0, -1]] = 0
        sheet.paste(Image.fromarray(a), (k * 64, 0))
    sheet.save(OUT + "ground_patch.png")

def grass_clump(seed):
    rng = random.Random(seed)
    im = Image.new("RGBA", (16, 14))
    def put(x, y, c):
        if 0 <= x < 16 and 0 <= y < 14: im.putpixel((x, y), c + (255,))
    for _ in range(rng.randint(3, 4)):
        cx, cy, rx, ry = rng.randint(6, 9), rng.randint(6, 8), rng.randint(3, 5), rng.randint(2, 4)
        for j in range(-ry, ry + 1):
            for i in range(-rx, rx + 1):
                if (i / (rx + .4)) ** 2 + (j / (ry + .4)) ** 2 <= 1: put(cx + i, cy + j, tone(BASE))
    for _ in range(11):  # helai keluar ke segala arah
        a = rng.uniform(0, math.tau)
        for r in range(3, rng.randint(6, 8)):
            put(round(7.5 + math.cos(a) * r), round(7 + math.sin(a) * r * .8), tone(BASE - 4, -3))
    for _ in range(5):
        x, y = rng.randint(4, 11), rng.randint(4, 9)
        put(x, y, tone(196, -10)); put(x - 1, y - 1, tone(196, -10)); put(x + 1, y - 1, tone(246, 12))
    return im

def gravel_clump(seed):
    rng = random.Random(seed)
    im = Image.new("RGBA", (16, 14))
    for x, y in ((rng.randint(2, 4), rng.randint(6, 9)), (rng.randint(7, 9), rng.randint(4, 8)), (rng.randint(11, 13), rng.randint(6, 10))):
        rx, ry = rng.randint(2, 3), rng.randint(1, 3)
        for j in range(-ry, ry + 1):
            for i in range(-rx, rx + 1):
                if (i / (rx + .4)) ** 2 + (j / (ry + .4)) ** 2 <= 1 and 0 <= x + i < 16 and 0 <= y + j < 14:
                    v = 252 if j < 0 and i <= 0 else (180 if j > 0 or i >= rx else 222)
                    im.putpixel((x + i, y + j), tone(v) + (255,))
    return im

patches()
edge = Image.new("RGBA", (16 * 10, 14))
for i in range(10):
    edge.paste(grass_clump(40 + i) if i < 6 else gravel_clump(60 + i), (i * 16, 0))
edge.save(OUT + "ground_edge.png")

# ---------- Hiasan 16x16 ----------
def rgb(s): return tuple(int(s[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
SHADOW = (20, 24, 8, 70)

def cell(rows, pal):
    im = Image.new("RGBA", (16, 16))
    y0 = 15 - len(rows)
    for y, row in enumerate(rows):
        x0 = (16 - len(row)) // 2
        for x, ch in enumerate(row):
            if ch != ".": im.putpixel((x0 + x, y0 + y), SHADOW if ch == "_" else rgb(pal[ch]))
    return im

WHITE = {"o": "ffffff"}
def tuft(blades):
    """Rumput pengali warna: (x_bawah, x_atas, tinggi, nilai)."""
    im = Image.new("RGBA", (16, 16))
    for x0, x1, h, v in blades:
        for j in range(h):
            x = round(x0 + (x1 - x0) * (j / h) ** 1.6)
            im.putpixel((x, 14 - j), tone(min(255, v + j * 7), j - 3) + (255,))
    return im

def tall(blades):
    """Rumput tinggi: helai tebal 2 px, pangkal gelap, ujung terang, berbayang."""
    im = Image.new("RGBA", (16, 16))
    for x in range(2, 15): im.putpixel((x, 15), SHADOW)
    for x0, x1, h in blades:
        for j in range(h):
            x = round(x0 + (x1 - x0) * (j / h) ** 1.6)
            v = 138 + int(117 * j / (h - 1))
            for dx, k in ((0, 0), (1, -34)):
                if 0 <= x + dx < 16 and (dx == 0 or j < h - 3): im.putpixel((x + dx, 14 - j), tone(v + k, (j - 6) * 3) + (255,))
    return im

GREEN = {"g": "5f8a36", "d": "2c472c", "y": "ffd44a", "o": "c98a1e"}
def flowers(petal, light):
    pal = dict(GREEN, p=petal, l=light)
    return cell(["..l.........", ".pyp....l...", "..p....pyp..", "..g.....p...", "..g..l..g...", ".dg.pyp.g.d.",
                 "..gd.p.dgd..", "...dgdgd....", "..__________"], pal)

STONE = {"o": "4a4636", "m": "8f8a6c", "l": "b8b090", "h": "dcd4b0", "g": "69893c"}
decos = [
    tuft([(6, 4, 5, 168), (7, 7, 7, 190), (8, 10, 5, 178), (9, 12, 4, 168)]),                     # 0 rumput
    tuft([(5, 2, 6, 165), (6, 5, 8, 185), (8, 8, 9, 200), (9, 11, 7, 180), (10, 13, 5, 170)]),    # 1 rumput lebat
    flowers("e9e4cf", "ffffff"), flowers("e8b02c", "ffdc62"), flowers("c65f8e", "f09abb"),        # 2 3 4
    cell(["..ooo...", ".ohhlo..", "ohlllmo.", "olmmmmoo", ".oooooo_", "..______"], STONE),        # 5 batu
    cell([".oo.......", "ohmo..oo..", ".oo..ohlo.", ".....ommo.", "..oo..oo..", ".ohlo.....", "..oo__...."], STONE),  # 6 kerikil
    cell(["...ooo....", "..orrro...", ".orwrrro..", ".orrrrwro.", "..oooooo..", "....cc....", "....cc....", "..______.."],
         {"o": "5a2418", "r": "c04a30", "w": "fff0d8", "c": "e8d8b0"}),                           # 7 jamur
    cell(["..........a.", ".a.......aa.", "..aa...aab..", "...bbaabb...", ".....bbb....", "...______..."],
         {"a": "a87139", "b": "5d4123"}),                                                         # 8 ranting
    cell(["....o.....", "...olo....", "...olmo...", "..olmmo.o.", "..olmmoolo", ".olmmmolmo", ".oooooooo.", "..______.."],
         {"o": "2a3a6a", "l": "c4f0ff", "m": "6aa6dc"}),                                          # 9 kristal
    tall([(2, 0, 9), (3, 2, 12), (5, 4, 14), (7, 8, 12), (9, 10, 15), (11, 13, 12), (13, 15, 8), (8, 6, 9)]),  # 10 rumput tinggi
    tall([(3, 1, 10), (5, 5, 14), (8, 9, 11), (10, 13, 13), (12, 13, 8)]),                        # 11 rumput tinggi 2
    cell([".gg...gg....", "gllg.gllg...", ".ggdg.gg....", "..gllg..gg..", "...ggd.gllg.", "..d......gg."],
         {"g": "5f8a36", "l": "a3ad52", "d": "416a32"}),                                          # 12 semanggi
    flowers("b8452c", "e8704a"),                                                                  # 13 bunga merah
    cell([".l.....", "lyl..l.", ".l..lyl", ".g...l.", "gg...g."], {"l": "f4efd8", "y": "e8b02c", "g": "5f8a36"}),  # 14 bunga mungil
    cell(["....ooooo...", "..oohhhllo..", ".ohhllllmmo.", ".ohlllmmmmoo", "ogllmmmmmmmo", "oggmmmmmgggo", ".oooooooooo_", "..__________"], STONE),  # 15 batu besar
    cell([".aa....", "aaab.cc", ".bb.ccd", ".....d."], {"a": "c8a050", "b": "8a6a30", "c": "a3ad52", "d": "69893c"}),  # 16 daun jatuh
    cell(["..l..l..", "..a..a.l", "l.a..a.a", "a.a.a..a", "a.aaa.a.", ".aaaaaa.", "..______"], {"l": "ddcb83", "a": "9a925a"}),  # 17 rumput kering
]
sheet = Image.new("RGBA", (16 * len(decos), 16))
for i, im in enumerate(decos): sheet.paste(im, (i * 16, 0))
sheet.save(OUT + "ground_deco.png")

# ---------- Kolam dan danau ----------
SHAPE_SEED = {"lake": 5, "tirta": 12}   # ganti angkanya untuk bentuk air lain

def shape(seed, n=72):
    """Jari-jari 0.6..1.0 dari elips per sudut. Hanya menyusut, jadi save lama aman."""
    rng = random.Random(seed)
    t = np.arange(n) * math.tau / n
    v = sum(amp * np.sin(k * t + rng.uniform(0, math.tau)) for k, amp in ((2, 1.0), (3, .9), (4, .5), (5, .4), (7, .2)))
    v = (v - v.min()) / (v.max() - v.min())
    f = 0.62 + 0.38 * v
    # Ujung utara tetap penuh: tempat datang dari desa dan titik "Ke Tepi Air".
    north = np.clip(1 - np.abs(np.angle(np.exp(1j * (t + math.pi / 2)))) / .7, 0, 1)
    f += (1 - f) * north * north * (3 - 2 * north)
    return [round(float(x), 3) for x in f]

def pond(area, rx, ry, seed, radii):
    a, b = rx / 2, ry / 2
    pad = 18
    w, h = int(2 * a) + pad * 2, int(2 * b) + pad * 2
    yy, xx = np.mgrid[0:h, 0:w].astype(float)
    x, y = xx - w / 2 + .5, yy - h / 2 + .5
    loop = np.array(radii + radii[:1])
    def radius(t):
        return np.interp(np.mod(t, math.tau), np.arange(len(loop)) * math.tau / len(radii), loop)
    ts = np.arange(720) * math.tau / 720
    curve = np.stack([np.cos(ts) * radius(ts) * a, np.sin(ts) * radius(ts) * b], 1)
    dist = np.full((h, w), 1e9)
    for i in range(0, len(curve), 60):              # jarak ke garis tepi
        part = curve[i:i + 60]
        dist = np.minimum(dist, np.hypot(x[..., None] - part[:, 0], y[..., None] - part[:, 1]).min(-1))
    inside = np.hypot(x / a, y / b) < radius(np.arctan2(y / b, x / a))
    sd = np.where(inside, -dist, dist)
    gy_, gx_ = np.gradient(sd)
    for _ in range(3):                              # haluskan arah tebing
        gy_ = (gy_ + np.roll(gy_, 3, 0) + np.roll(gy_, -3, 0) + np.roll(gy_, 3, 1) + np.roll(gy_, -3, 1)) / 5
        gx_ = (gx_ + np.roll(gx_, 3, 0) + np.roll(gx_, -3, 0) + np.roll(gx_, 3, 1) + np.roll(gx_, -3, 1)) / 5
    ny = gy_ / np.maximum(np.hypot(gx_, gy_), 1e-6)   # normal keluar, -1 = tepi utara
    wob = noise(w, h, 34, seed, False) * 7 + noise(w, h, 11, seed + 1, False) * 3 - 5
    d = sd - wob                                     # jarak ke garis air (px art); <0 = air
    dz = bayer(w, h)
    out = np.zeros((h, w, 4), np.uint8)
    def paint(mask, col): out[mask] = rgb(col)
    grain = noise(w, h, 3, seed + 2, False)
    north = np.clip(-ny, 0, 1)
    face = 3 + north * 7                           # tebing utara tampak (sudut 3/4)
    bank = (d >= 0) & (d + dz * 3 < face + 3)
    paint(bank, "a8874e")
    paint(bank & (grain > .62), "bfa062")
    paint(bank & (grain < .34), "87683c")
    steep = bank & (north > .45)
    paint(steep & (d < face - 2), "6e4f2c")
    paint(steep & (d < face - 2) & (grain > .6), "8a683a")
    paint(steep & (d < 2), "4a351f")
    paint(bank & ~steep & (d < 1.6), "7a6440")
    wat = d < 0
    deep = -d + dz * 7
    paint(wat, "68a096")
    paint(wat & (deep > 6), "508a8c")
    paint(wat & (deep > 17), "3f7482")
    paint(wat & (deep > 38), "356274")
    paint(wat & (deep > 70) & (noise(w, h, 40, seed + 3, False) + dz * .1 < .5), "2f576a")
    paint(wat & (-d < 3 + north * 9) & (north > .35), "2f4f52")          # bayangan tebing
    foam = wat & (-d < 2.2) & (noise(w, h, 7, seed + 4, False) > .46) & (north <= .35)
    paint(foam, "cfe3cf")
    ring = wat & (np.abs(d + 7) < .7) & (noise(w, h, 13, seed + 5, False) > .6)
    paint(ring, "8dbcb0")
    rng = random.Random(seed)
    def put(px, py, col):
        if 0 <= px < w and 0 <= py < h: out[py, px] = rgb(col)
    # Riak
    for gy in range(8, h - 8, 17):
        for gx in range(8, w - 8, 25):
            px, py = gx + rng.randint(-12, 12), gy + rng.randint(-8, 8)
            if not (0 <= px < w - 12 and 0 <= py < h) or d[py, px] > -12 or d[py, px + 11] > -12 or rng.random() < .5: continue
            n = rng.randint(3, 13)
            col = "86b4b4" if d[py, px] > -38 else "5a8a98"
            for i in range(n): put(px + i, py - (1 if 1 < i < n - 2 else 0), col)
    def around(px, inset):
        step = px / ((a + b) / 2)                  # jarak antar hiasan dalam px art
        t = rng.uniform(0, 1)
        while t < math.tau:
            yield t
            t += step * rng.uniform(.4, 1.8)
    def shore(t, inset):
        """Titik di dalam garis air sejauh inset px pada sudut t."""
        r = float(radius(t))
        for s_ in range(160, 0, -1):
            f = r + .12 - (160 - s_) * .004
            px, py = int(w / 2 + math.cos(t) * a * f), int(h / 2 + math.sin(t) * b * f)
            if 0 <= px < w and 0 <= py < h and d[py, px] < -inset: return px, py
    # Batu di tepi
    groups = []                                   # batu bergerombol, bukan berderet
    for t in around(95, 1):
        if rng.random() < .3: continue
        p = shore(t, 6)
        if p: groups += [((p[0] + rng.randint(-7, 7) * (i > 0), p[1] + rng.randint(-3, 3) * (i > 0)), 5 - i - rng.randint(0, 1))
                         for i in range(rng.randint(1, 3))]
    for p, r in sorted(groups, key=lambda g: g[0][1]):
        if not (8 <= p[0] < w - 8 and 8 <= p[1] < h - 8): continue
        for j in range(-r + 1, r):
            for i in range(-r, r + 1):
                if (i / (r + .3)) ** 2 + (j / (r - .4)) ** 2 <= 1:
                    put(p[0] + i, p[1] + j, "4a4636" if (i / r) ** 2 + (j / max(1, r - 1)) ** 2 > .75 else
                        ("dcd4b0" if j < 0 and i < 0 else ("8f8a6c" if j >= 0 else "b8b090")))
        for i in range(-r, r + 1): put(p[0] + i, p[1] + r, "2f4f52")
    # Teratai
    for t in around(90, 16):
        p = shore(t, rng.randint(12, 30))
        if not p or rng.random() < .35: continue
        for n in range(rng.randint(1, 3)):
            cx, cy = p[0] + n * 9 - 4, p[1] + rng.randint(-4, 4)
            for j in range(-2, 4):
                for i in range(-4, 5):
                    q = (i / 4.3) ** 2 + (j / 2.4) ** 2
                    if j == 3 and abs(i) < 4: put(cx + i, cy + j, "2f4f52")
                    elif q <= 1 and not (i > 0 and j == 0): put(cx + i, cy + j, "2c472c" if q > .7 else ("8fae45" if j < 0 else "5f8a36"))
            if n == 0 and rng.random() < .5:
                for i, j, c in ((0, -2, "ffffff"), (-1, -1, "f09abb"), (0, -1, "ffdc62"), (1, -1, "f09abb"), (0, 0, "c65f8e")):
                    put(cx + i - 1, cy + j, c)
    # Alang-alang
    for t in around(48, 2):
        p = shore(t, 2)
        if not p or rng.random() < .3: continue
        for n in range(rng.randint(4, 7)):
            bx, by, hh = p[0] + rng.randint(-6, 6), p[1] + rng.randint(-2, 3), rng.randint(7, 15)
            lean = rng.uniform(-3, 3)
            for j in range(hh):
                put(bx + round(lean * (j / hh) ** 2), by - j, "2c472c" if j < 3 else ("69893c" if j < hh - 3 else "a3ad52"))
            if hh > 11 and rng.random() < .6:
                for j in range(4): put(bx + round(lean), by - hh - j, "824d26" if j < 3 else "b79150")
    Image.fromarray(out).save(f"{OUT}water_{area}.png")
    # Rumput menjorok di bibir luar tebing
    rim = Image.new("RGBA", (w, h))
    clumps = [grass_clump(40 + i) for i in range(6)]
    walk = 0.0
    for i in range(len(curve)):
        p0, p1 = curve[i - 1], curve[(i + 1) % len(curve)]
        walk += float(np.hypot(*(curve[i] - p0)))
        if walk < 5: continue
        walk = 0.0
        nn = np.array([p1[1] - p0[1], p0[0] - p1[0]]); nn /= np.linalg.norm(nn)
        px, py = w / 2 + curve[i][0], h / 2 + curve[i][1]
        off = wob[min(h - 1, max(0, int(py))), min(w - 1, max(0, int(px)))] + 3 + max(0, -nn[1]) * 7 + rng.uniform(-3, 3)
        if rng.random() < .1: continue
        rim.alpha_composite(clumps[rng.randrange(6)], (max(0, int(px + nn[0] * off) - 8), max(0, int(py + nn[1] * off) - 7)))
    rim.save(f"{OUT}water_{area}_rim.png")

shapes = {}
with open("data/areas.json", encoding="utf-8") as f:
    for i, (area, d) in enumerate(json.load(f).items()):
        if "water" in d:
            shapes[area] = shape(SHAPE_SEED.get(area, i))
            pond(area, d["water"][2], d["water"][3], 70 + i * 10, shapes[area])
with open("data/water_shape.json", "w", encoding="utf-8") as f:
    json.dump(shapes, f)
