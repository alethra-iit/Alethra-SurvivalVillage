#!/usr/bin/env python3
"""Semak dan pagar tanaman (Tahap 2C), resep daun sama dengan pohon (tools/make_tree.py).
Jalankan dari akar proyek: python3 tools/make_bush.py
assets/sprites/bush.png : sel 40x36, titik (20,30) = dasar. Kolom musim, baris 3 variasi.
assets/sprites/hedge.png: sel 28x34, titik (14,30). Kolom musim. BELUM dipakai game."""
import random
from PIL import Image, ImageDraw
from make_tree import rgb, outline, crown, LEAVES

SEASONS = ["semi", "panas", "gugur", "dingin"]
BUSH = {"semi": "17261c 274022 385a28 527a2e 71982f 98b83c c8d460",
        "panas": "22261a 393a1e 525222 706c28 908a30 b4aa3c ddd266",
        "gugur": "2c1a14 482a16 683e1a 8a561e ac7226 ca9032 e6b850",
        "dingin": LEAVES["dingin"]}
STONE = [rgb(h) for h in ("20140a", "70633a", "8f8a6c", "b8b090", "dcd4b0")]

# Gumpalan (x, y, rx, ry).
VARIANTS = [
    [(20, 22, 11, 7), (20, 17, 7, 6), (13, 23, 7, 6), (27, 23, 7, 6), (20, 25, 8, 5)],
    [(20, 23, 14, 6), (14, 20, 7, 6), (27, 21, 7, 5), (10, 25, 6, 5), (30, 25, 6, 5), (20, 25, 8, 5)],
    [(20, 21, 9, 8), (20, 14, 6, 6), (15, 23, 7, 6), (26, 24, 7, 5), (20, 26, 7, 4)],
]

def shadow(size, cx, y, rx):
    out = Image.new("RGBA", size)
    for k, alpha in [(1.0, 36), (0.75, 40)]:
        layer = Image.new("RGBA", size)
        ImageDraw.Draw(layer).ellipse((cx - rx * k, y - 4 * k, cx + rx * k, y + 3 * k), fill=(12, 22, 18, alpha))
        out.alpha_composite(layer)
    return out

def bush(n, season):
    out = shadow((40, 36), 22, 30, 17)
    out.alpha_composite(crown(season, VARIANTS[n], BUSH, (40, 36), (20, 22), 20 + n))
    return out

def hedge(season):
    """Pagar tanaman dalam bak batu; 24 px art = 48 px dunia, sama dengan kisi tembok."""
    out = shadow((28, 34), 15, 30, 14)
    out.alpha_composite(crown(season, [(14, 19, 12, 7), (8, 17, 7, 6), (20, 17, 7, 6), (14, 18, 7, 6)],
                              BUSH if season == "gugur" else LEAVES, (28, 34), (14, 18), 31))
    box = Image.new("RGBA", (28, 34))
    g = ImageDraw.Draw(box)
    g.rectangle((2, 23, 25, 30), fill=STONE[2])
    g.line((2, 23, 25, 23), fill=STONE[4])
    g.line((2, 24, 25, 24), fill=STONE[3])
    g.line((2, 30, 25, 30), fill=STONE[1])
    for x in (9, 17): g.line((x, 25, x, 29), fill=STONE[1])
    out.alpha_composite(outline(box, STONE[0]))
    return out

def save(path, rows):
    w, h = rows[0][0].size
    sheet = Image.new("RGBA", (w * 4, h * len(rows)))
    for j, row in enumerate(rows):
        for i, c in enumerate(row): sheet.paste(c, (i * w, j * h))
    sheet.save(path)
    print(path, sheet.size)

save("assets/sprites/bush.png", [[bush(n, s) for s in SEASONS] for n in range(3)])
save("assets/sprites/hedge.png", [[hedge(s) for s in SEASONS]])
