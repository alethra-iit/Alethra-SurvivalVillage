#!/usr/bin/env python3
"""Pohon rimbun (Tahap 2A) -> assets/sprites/tree_rimbun.png.
Jalankan dari akar proyek: python3 tools/make_tree.py
Sel 64x72 px art, 1 px art = 2 px dunia. Titik (32,64) = dasar batang.
Urutan sel: batang+bayangan, lalu tajuk musim semi, panas, gugur, dingin.
Cahaya dari kiri atas; gaya mengikuti referensi/acuan_gaya.png (digambar sendiri)."""
import math, random
from PIL import Image, ImageDraw

W, H = 64, 72

def rgb(h, a=255): return tuple(int(h[i:i+2], 16) for i in (0, 2, 4)) + (a,)

# 7 nada daun, gelap ke terang: teduh kebiruan, sorot kekuningan.
LEAVES = {
    "semi":   "12262a 19372f 224b32 2f6132 437a31 5f9133 8aab3c",
    "panas":  "182a23 243d29 33542c 466b2d 60842f 819c34 aab944",
    "gugur":  "2e1a1c 4a241c 6b321d 8f4620 b05f23 cc7f2a e3a53c",
    "dingin": "1f3036 2c4248 3c575a 4f6e6c 688680 87a296 a9bfae",
}
SNOW = [rgb(h) for h in ("a8c0c4", "cddcda", "eef3ea")]
BARK = [rgb(h) for h in ("20140a", "3a2414", "5d3a1e", "825329", "a87139")]

# Gumpalan (pusat x, y, jari-jari x, y), digambar belakang -> depan.
CLUMPS = [
    (32, 30, 22, 21),   # isi belakang (paling teduh)
    (33, 16, 16, 13),   # puncak
    (16, 28, 11, 10),   # bahu kiri
    (48, 30, 11, 10),   # bahu kanan
    (29, 29, 13, 10),   # tengah depan
    (17, 43, 11, 9),    # bawah kiri
    (46, 43, 11, 9),    # bawah kanan
    (32, 44, 11, 9),    # bawah tengah, menutup pangkal dahan
]

# Satu lembar daun: titik relatif dan selisih nada (sorot di kiri atas).
LEAF_SHAPES = [
    [(0, 0, 1), (1, 0, 0), (0, 1, 0), (1, 1, 0), (2, 1, -1), (1, 2, -1)],
    [(1, 0, 1), (0, 1, 0), (1, 1, 1), (2, 1, 0), (1, 2, -1), (2, 2, -1)],
    [(0, 0, 0), (1, 0, 1), (2, 0, 0), (1, 1, 0), (2, 1, -1)],
]

def outline(im, ink):
    """Outline gelap 1 px di sekeliling piksel yang terisi."""
    w, h = im.size
    a = im.getchannel("A").load()
    out = im.copy()
    for y in range(h):
        for x in range(w):
            if not a[x, y] and any(0 <= x+i < w and 0 <= y+j < h and a[x+i, y+j] for i, j in ((1,0),(-1,0),(0,1),(0,-1))):
                out.putpixel((x, y), ink)
    return out

def crown(season, clumps=CLUMPS, palette=LEAVES, size=(W, H), mid=(32, 28), seed=2):
    """Tajuk dari gumpalan daun; dipakai juga oleh tools/make_trees.py."""
    W, H = size
    tones = [rgb(h) for h in palette[season].split()]
    rng = random.Random(seed)        # benih sama: bentuk tajuk sama di tiap musim
    im = Image.new("RGBA", (W, H))
    clip = lambda v: max(0, min(len(tones) - 1, v))

    def dot(x, y, c):
        if 0 <= x < W and 0 <= y < H: im.putpixel((x, y), c)

    for n, (cx, cy, rx, ry) in enumerate(clumps):
        # Bayangan lembut gumpalan ini pada gumpalan di belakangnya: inti 2 nada, tepi 1 nada.
        if n:
            for y in range(H):
                for x in range(W):
                    p = im.getpixel((x, y))
                    if not p[3] or p not in tones: continue
                    d = ((x - cx - 1) / (rx + 2)) ** 2 + ((y - cy - 3) / (ry + 2)) ** 2
                    if d <= 1: im.putpixel((x, y), tones[clip(tones.index(p) - (2 if d < 0.8 else 1))])
        # Tiap gumpalan punya sorot sendiri; yang atas-kiri sedikit lebih cerah.
        sky = 1.6 if n == 0 else 3.1 - (cy - mid[1]) / 30.0 - (cx - mid[0]) / 45.0
        for y in range(cy - ry, cy + ry + 1):
            for x in range(cx - rx, cx + rx + 1):
                if ((x - cx) / (rx - 1)) ** 2 + ((y - cy) / (ry - 1)) ** 2 <= 1:
                    v = -0.5 * (x - cx) / rx - 0.85 * (y - cy) / ry
                    dot(x, y, tones[clip(int(round(sky - 0.6 + v * 2.0)))])
        # Daun satu per satu pada kisi yang digeser acak.
        leaves = []
        for gy in range(cy - ry, cy + ry + 1, 3):
            for gx in range(cx - rx - (gy // 3) % 2 * 2, cx + rx + 1, 4):
                x, y = gx + rng.randint(-1, 1), gy + rng.randint(-1, 1)
                if ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 0.9: leaves.append((x, y))
        # Gerigi tepi: daun berjajar di keliling gumpalan agar siluet membulat.
        steps = int((rx + ry) * 0.75)
        for i in range(steps):
            a = math.tau * i / steps + rng.uniform(-0.1, 0.1)
            leaves.append((round(cx + math.cos(a) * (rx - 0.6)), round(cy + math.sin(a) * (ry - 0.6))))
        for x, y in leaves:
            v = -0.5 * (x - cx) / rx - 0.85 * (y - cy) / ry
            base = clip(int(round(sky + v * 2.6 + rng.uniform(-0.4, 0.4))))
            for dx, dy, t in rng.choice(LEAF_SHAPES):
                dot(x + dx - 1, y + dy - 1, tones[clip(base + t)])

    if season == "dingin":           # salju menumpuk di sisi atas gumpalan
        for cx, cy, rx, ry in clumps[1:]:
            for x in range(cx - rx + 3, cx + rx - 3):
                top = cy - ry * math.sqrt(max(0, 1 - ((x - cx) / rx) ** 2))
                deep = 1 + int(2.6 * max(0, 1 - ((x - cx + rx * 0.25) / (rx * 0.8)) ** 2)) + rng.randint(0, 1)
                for k in range(deep):
                    y = int(top) + 1 + k
                    if 0 <= y < H and im.getpixel((x, y))[3]:
                        dot(x, y, SNOW[2 if k == 0 and x < cx else 1 if k < deep - 1 else 0])

    return outline(im, tones[0])   # mengikuti gerigi daun

def trunk(cover):
    """cover = alpha tajuk; batang tepat di bawahnya diteduhkan."""
    body = Image.new("RGBA", (W, H))
    g = ImageDraw.Draw(body)
    # Batang dengan akar melebar; dasar di baris 64 = batas bawah collision.
    g.polygon([(28, 36), (37, 36), (36, 56), (38, 60), (42, 64), (37, 63), (35, 65),
               (32, 63), (28, 65), (27, 63), (22, 64), (26, 60), (28, 56)], fill=BARK[2])
    g.polygon([(34, 36), (37, 36), (36, 56), (38, 60), (42, 64), (37, 63), (35, 64), (34, 58)], fill=BARK[1])
    g.line([(30, 44), (29, 57), (26, 61), (23, 63)], fill=BARK[3], width=1)
    g.line([(29, 47), (29, 54)], fill=BARK[4])
    g.line([(32, 50), (32, 61)], fill=BARK[1])
    g.line([(34, 46), (33, 55)], fill=BARK[0])
    ink = outline(body, BARK[0])
    # Bayangan tajuk pada batang mengikuti tepi bawah daun, lalu memudar berselang-seling.
    for x in range(W):
        low = max((y for y in range(H) if cover.getpixel((x, y))), default=None)
        if low is None: continue
        for y in range(low + 1, min(low + 6, H)):
            p = ink.getpixel((x, y))
            if p in BARK[1:] and (y < low + 4 or (x + y) % 2): ink.putpixel((x, y), BARK[max(1, BARK.index(p) - 1)])
    # Bayangan tanah lembut: tiga lapis lonjong, sedikit ke kanan.
    base = Image.new("RGBA", (W, H))
    for rx, ry, alpha in [(27, 8, 34), (22, 6, 34), (15, 4, 40)]:
        layer = Image.new("RGBA", (W, H))
        ImageDraw.Draw(layer).ellipse((35 - rx, 63 - ry, 35 + rx, 63 + ry), fill=(12, 22, 18, alpha))
        base.alpha_composite(layer)
    base.alpha_composite(ink)
    return base

if __name__ == "__main__":
    crowns = [crown(s) for s in ("semi", "panas", "gugur", "dingin")]
    cells = [trunk(crowns[0].getchannel("A"))] + crowns
    # Buang piksel batang yang tertutup tajuk: saat pohon tembus pandang di game,
    # lapisan ganda akan tampak sebagai kotak gelap.
    hidden = cells[1].getchannel("A").point(lambda a: 255 if a else 0)
    cells[0].paste((0, 0, 0, 0), (0, 0), hidden)
    sheet = Image.new("RGBA", (W * len(cells), H))
    for i, c in enumerate(cells): sheet.paste(c, (i * W, 0))
    sheet.save("assets/sprites/tree_rimbun.png")
    print(len(cells))
