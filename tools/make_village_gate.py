# Gerbang desa hiasan (Tahap 4B): pilar batu beratap genteng berpanji dan daun pintu terbuka.
# Gaya referensi/acuan_gaya.png, digambar dari nol. Dipakai scripts/world/palisade.gd.
# village_gate.png: 5 sel 48x72, titik tanah (24,52):
#   0 pilar; 1 daun serong di sisi kanan pilar; 2 di sisi kiri (keduanya ke arah selatan);
#   3 daun tampak depan ke timur; 4 ke barat.
# Jalankan dari akar proyek: python3 tools/make_village_gate.py   (perlu Pillow)
import random
from PIL import Image, ImageDraw

def rgb(h, a=255): return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (a,)
INK = rgb("20140a")
STONE = [rgb(c) for c in ("4a4636", "70633a", "8f8a6c", "a39c7c", "b8b090", "dcd4b0")]
TILE = [rgb(c) for c in ("5a2418", "8a3a22", "ad5030", "c96a3a", "e08c50")]
WOOD = [rgb(c) for c in ("412e19", "5d4123", "824d26", "a87139", "b79150")]
IRON = [rgb(c) for c in ("221c18", "3b332c", "5a5046", "8a7c68")]
RED = [rgb(c) for c in ("5a1712", "8e241c", "b9362a")]
GOLD = [rgb("c9912f"), rgb("f2cc5a")]
MOSS = [rgb("416a32"), rgb("5f8a36"), rgb("8fae45")]
W, H, AX, AY = 48, 72, 24, 52

def shadow(cx, cy, rx, ry):
    im = Image.new("RGBA", (W, H))
    for x in range(W):
        for y in range(H):
            d = ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2
            if d < 1: im.putpixel((x, y), (22, 28, 10, 110 if d < 0.55 else 55))
    return im

def pillar():
    im = Image.new("RGBA", (W, H)); g = ImageDraw.Draw(im); rng = random.Random(41)
    base = AY + 5
    # Badan: batu bersusun, muka kanan lebih gelap.
    g.rectangle([16, 25, 31, base], fill=STONE[0], outline=INK)
    for row, y in enumerate(range(26, base - 1, 5)):
        x = 17
        widths = ((6, 8), (4, 6, 4), (8, 6))[row % 3]
        for w in widths:
            x1 = min(30, x + w - 1); n = rng.choice((2, 3, 3, 4))
            if x > 25: n -= 1
            y1 = min(base - 1, y + 3)
            g.rectangle([x, y, x1, y1], fill=STONE[n])
            g.line([(x, y), (x1, y)], fill=STONE[n + 1])
            g.line([(x, y1), (x1, y1)], fill=STONE[n - 1])
            x = x1 + 2
    # Umpak dan bibir atas lebih lebar.
    for y0, y1 in ((base - 4, base + 1), (22, 27)):
        g.rectangle([14, y0, 33, y1], fill=STONE[3], outline=INK)
        g.line([(15, y0 + 1), (32, y0 + 1)], fill=STONE[5]); g.line([(15, y1 - 1), (32, y1 - 1)], fill=STONE[1])
        for x in (21, 28): g.line([(x, y0 + 2), (x, y1 - 1)], fill=STONE[1])
    # Atap genteng perisai dengan puncak emas.
    g.polygon([(12, 22), (19, 10), (28, 10), (35, 22)], fill=TILE[2], outline=INK)
    g.polygon([(28, 11), (34, 21), (27, 21), (26, 11)], fill=TILE[1])
    for y in (13, 16, 19):
        inset = int((22 - y) * 7 / 12)
        g.line([(13 + inset, y), (34 - inset, y)], fill=TILE[0])
        for x in range(14 + inset + (y % 2) * 2, 33 - inset, 4):
            g.point((x, y - 1), fill=TILE[4] if x < 25 else TILE[3])
    g.line([(19, 11), (27, 11)], fill=TILE[4])
    g.line([(13, 23), (34, 23)], fill=TILE[0])
    g.rectangle([22, 5, 25, 9], fill=GOLD[0], outline=INK); g.point((23, 6), fill=GOLD[1])
    # Panji merah dengan lambang belah ketupat.
    g.line([(18, 29), (29, 29)], fill=WOOD[1])
    g.polygon([(19, 30), (28, 30), (28, 44), (24, 41), (23, 41), (19, 44)], fill=RED[1], outline=INK)
    g.line([(20, 31), (20, 42)], fill=RED[2]); g.line([(27, 31), (27, 42)], fill=RED[0])
    g.polygon([(24, 32), (26, 36), (24, 39), (21, 36)], fill=GOLD[0])
    g.line([(23, 34), (23, 37)], fill=GOLD[1])
    for x, y, n in ((15, base, 1), (16, base - 1, 2), (17, base, 0), (31, base, 0), (30, base - 1, 1), (17, base - 6, 1),
                    (18, base - 7, 2), (30, 27, 1), (31, 28, 0), (31, 29, 1)):
        im.putpixel((x, y), MOSS[n])
    out = shadow(29, base + 1, 15, 5); out.alpha_composite(im)
    return out

def leaf_side(right):
    """Daun terbuka serong: berengsel di muka pilar, ujungnya ke arah bukaan dan ke selatan."""
    im = Image.new("RGBA", (W, H))
    n = 9
    for i in range(n):
        x = 30 + i if right else 17 - i
        base = AY + 4 + i * 6 // (n - 1)
        top = base - 20 - (2 if i % 3 == 1 else 0)
        for y in range(top, base + 1):
            c = (WOOD[2], WOOD[3], WOOD[1])[i % 3] if right else (WOOD[3], WOOD[4], WOOD[2])[i % 3]
            if y in (base - 5, base - 15): c = IRON[2]
            if y in (base - 4, base - 14): c = IRON[0]
            if y in (top, base) or i == n - 1: c = INK
            im.putpixel((x, y), c)
        im.putpixel((x, top - 1), INK) if i % 3 == 1 else None
    out = shadow(36 if right else 12, AY + 9, 7, 3); out.alpha_composite(im)
    return out

def leaf_front(east):
    """Daun terbuka tampak depan, menjorok ke luar desa."""
    im = Image.new("RGBA", (W, H)); g = ImageDraw.Draw(im)
    x0, x1 = (32, 43) if east else (4, 15)
    top, base = AY - 19, AY + 3
    for x in range(x0, x1 + 1):
        k = (x - x0) % 4
        y = top + (0 if k in (1, 2) else 2)
        g.line([(x, y), (x, base)], fill=(WOOD[1], WOOD[4], WOOD[3], WOOD[2])[k])
        g.point((x, y - 1), fill=INK)
    g.line([(x0, top + 1), (x0, base)], fill=INK); g.line([(x1, top + 1), (x1, base)], fill=INK)
    g.line([(x0, base + 1), (x1, base + 1)], fill=INK)
    for y in (top + 5, base - 5):
        g.rectangle([x0, y, x1, y + 2], fill=IRON[1])
        g.line([(x0, y), (x1, y)], fill=IRON[2])
        for x in range(x0 + 2, x1, 4): g.point((x, y + 1), fill=IRON[3])
    out = shadow((x0 + x1) / 2 + 2, base + 2, 8, 3); out.alpha_composite(im)
    return out

def picket(im, x, base, colour, top):
    """Satu bilah daun pintu: warna dan pita besi sama dengan daun yang terbuka."""
    for y in range(top, base + 1):
        c = colour
        if y in (base - 5, base - 15): c = IRON[2]
        if y in (base - 4, base - 14): c = IRON[0]
        if y in (top, base): c = INK
        im.putpixel((x, y), c)
    im.putpixel((x, top - 1), INK)

def closed_front():
    """Dua daun tertutup (posisi mendatar), selebar bukaan."""
    im = Image.new("RGBA", (W, H))
    base = AY + 4
    for x in range(W):
        i = x if x < W // 2 else W - 1 - x
        tones = (WOOD[3], WOOD[4], WOOD[2]) if x < W // 2 else (WOOD[2], WOOD[3], WOOD[1])
        tall = i % 3 == 1
        picket(im, x, base, INK if x in (W // 2 - 1, W // 2) else tones[i % 3], base - 20 - (2 if tall else 0))
    out = shadow(26, base + 2, 22, 3); out.alpha_composite(im)
    return out

def closed_side():
    """Daun tertutup posisi tegak: warna dan pita besi sama dengan daun tampak depan."""
    im = Image.new("RGBA", (W, H)); g = ImageDraw.Draw(im)
    x0, x1, top, base = 19, 28, 14, 70
    for x in range(x0, x1 + 1):
        g.line([(x, top), (x, base)], fill=(WOOD[1], WOOD[4], WOOD[3], WOOD[2])[(x - x0) % 4])
    for y in range(top + 7, base, 7):   # sambungan antarbilah
        g.line([(x0, y), (x1, y)], fill=WOOD[1]); g.line([(x0, y + 1), (x1, y + 1)], fill=WOOD[4])
    for y in (top + 16, base - 18):     # dua pita besi, seperti daun yang terbuka
        g.rectangle([x0, y, x1, y + 2], fill=IRON[1]); g.line([(x0, y), (x1, y)], fill=IRON[2])
        for x in range(x0 + 2, x1, 4): g.point((x, y + 1), fill=IRON[3])
    g.rectangle([x0, top, x1, base], outline=INK)
    return im

sheet = Image.new("RGBA", (W * 7, H))
for i, c in enumerate((pillar(), leaf_side(True), leaf_side(False), leaf_front(True), leaf_front(False),
                       closed_front(), closed_side())):
    sheet.paste(c, (i * W, 0))
sheet.save("assets/sprites/village_gate.png")
