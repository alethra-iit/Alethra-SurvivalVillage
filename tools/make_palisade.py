# Pagar kayu runcing (Tahap 4A): tembok kayu dan gerbang kayu, gaya referensi/acuan_gaya.png
# (tiang rapat, ujung rautan terang, kulit kayu berbintik, celah gelap). Digambar dari nol.
#   wall_wood.png: 64 sel 24x48: mask (N=1 E=2 S=4 W=8) + 16 ujung utara + 32 ujung selatan.
#   gate.png:      4 sel 24x48: datar tutup, datar buka, tegak tutup, tegak buka.
#   fence_foot.png: kaki pagar (rumpun rumput abu-abu, diwarnai musim oleh game). 16 kolom;
#                   baris 0..2 = tiga variasi per mask tembok kayu, baris 3 = empat sel gerbang,
#                   baris 4..6 = tiga variasi per mask tembok batu (Tahap 4B).
# Alas (gy 0..23, lebar 10) sama dengan collision; baris layar = gy + TOP.
# Jalankan dari akar proyek: python3 tools/make_palisade.py   (perlu Pillow)
import random
from PIL import Image, ImageDraw

def rgb(h, a=255): return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (a,)
INK = rgb("20140a"); GAP = rgb("2e1d0f")
# Kulit kayu, gelap ke terang (palet Kayu di PANDUAN_ART.md plus dua nada antara).
BARK = [rgb(c) for c in ("412e19", "5d4123", "724c2a", "875b30", "9d6d39")]
CUT = [rgb(c) for c in ("8f5c2e", "b07a42", "c9965a", "e0b475")]   # ujung rautan
PLANK = [rgb(c) for c in ("5d4123", "7c5028", "976532", "b07d42", "c99a5c")]
W, H, TOP = 24, 48, 24
TALL = 23          # tinggi tiang di atas alas, px art
LOW = 5; HIGH = 17  # alas tembok dalam petak: 12-5 .. 12+5


def log(im, x, w, base, tall, seed):
    """Satu gelondong runcing: kolom x..x+w-1, baris base-tall+1..base."""
    rng = random.Random(seed)
    top = base - tall + 1
    inner = w - 2
    # Lebar ujung per baris (dari puncak): runcing, melebar tiap dua baris.
    def span(row):
        cut = max(0, 3 - row) if inner > 4 else (1 if row < 2 else 0)
        return x + 1 + cut, x + w - 2 - cut
    tones = [3, 3, 2, 1] if inner == 4 else [2, 3, 4, 3, 3, 2, 2, 1]
    base -= rng.randrange(2)     # tinggi pangkal tidak seragam
    for y in range(top, base + 1):
        row = y - top
        a, b = span(row)
        for px in range(a, b + 1):
            i = px - x - 1
            n = tones[i]
            r = rng.random()
            if r < 0.17: n -= 1          # retak kulit kayu
            elif r > 0.90: n += 1
            if y >= base - 3: n -= 1     # pangkal lebih gelap (dekat tanah)
            if y == base: n = 0
            im.putpixel((px, y), BARK[max(0, min(4, n))])
        # Rautan: terang di kiri, gelap di kanan, batas bawahnya bergerigi.
        for px in range(a, b + 1):
            i = px - x - 1
            edge = 4 + (1 if 0 < i < inner - 1 else 0) + (1 if i == inner // 2 else 0)
            if row < edge:
                half = inner / 2
                col = CUT[3] if i < half and row < 3 else CUT[2] if i < half else CUT[1]
                if i == inner - 1 or row == edge - 1: col = CUT[0]
                im.putpixel((px, y), col)
        if y < base:             # sudut bawah membulat, tanpa garis alas
            im.putpixel((a - 1, y), INK)
            im.putpixel((b + 1, y), INK if row < 3 else GAP)
    a, b = span(0)
    for px in range(a, b + 1): im.putpixel((px, top - 1), INK)
    for px in (a, b): im.putpixel((px, base), (0, 0, 0, 0))


def shade(im, shadow):
    """Bayangan tanah selalu di bawah gambar."""
    shadow.alpha_composite(im)
    return shadow


SOIL = (78, 56, 26); SHADE = (22, 28, 10)

def dot(im, x, y, rgb_, a):
    if 0 <= x < W and 0 <= y < H and im.getpixel((x, y))[3] < a: im.putpixel((x, y), rgb_ + (a,))


def ground_row(im, x0, x1, base):
    """Tanah tipis lalu bayangan lembut bertepi tidak rata di bawah deretan mendatar."""
    for x in range(x0, x1 + 1):
        r = random.Random(x * 97 + 5)   # per kolom, jadi antar petak menyambung
        soil = r.choice((2, 2, 3, 3, 4))
        for k in range(-1, soil): dot(im, x, base + k, SOIL, 165 if k < 2 else 100)
        for k in range(soil, soil + r.choice((1, 2, 2))): dot(im, x, base + k, SHADE, 42)


def pebbles(im, x0, x1, base):
    for x in range(x0, x1):
        if random.Random(x * 31 + 2).random() < 0.09:
            y = base + 2
            for px, py, c in ((x, y, (168, 150, 104)), (x + 1, y, (132, 114, 78)), (x, y + 1, (88, 70, 42)), (x + 1, y + 1, (70, 54, 32))):
                if 0 <= px < W and py < H: im.putpixel((px, py), c + (255,))


def ground_side(im, y0, y1):
    """Bayangan deretan tegak jatuh ke kanan; tepinya bergerigi mengikuti ujung runcing."""
    for y in range(y0, min(y1, H - 1) + 1):
        for k in range(2): dot(im, 8 - k, y, SOIL, 120 - 40 * k)
        reach = 5 + (3 - abs(y % 6 - 3))
        for k in range(min(reach, W - 15)): dot(im, 15 + k, y, SHADE, 112 if k < reach - 2 else 62)


# ---------- Rumpun rumput di kaki pagar: abu-abu, dikalikan warna tanah ----------
def gray(v): return (v, v, v, 255)

def tuft(im, x, base, rng, tall=5):
    for dx, lean in ((-2, -1), (-1, 0), (0, 0), (1, 1), (2, 1)):
        h = max(1, tall - abs(dx) - rng.randrange(2))
        for j in range(h):
            px = x + dx + (lean if j >= h - 1 else 0); py = base - j
            if 0 <= px < W and 0 <= py < H:
                im.putpixel((px, py), gray(165 if j == 0 else 255 if j >= h - 2 else 210))


def foot_row(im, x0, x1, base, rng):
    """Bibir rumput putus-putus dan beberapa rumpun di depan pangkal."""
    for x in range(x0, x1 + 1):
        if rng.random() < 0.55:
            for k in range(rng.choice((1, 1, 2))): dot(im, x, base + 1 - k, (222, 222, 222), 255)
    x = x0 + rng.randrange(1, 4)
    while x <= x1 - 1:
        tuft(im, x, base + rng.choice((1, 2)), rng, rng.choice((4, 5, 6, 7)))
        x += rng.randrange(5, 9)


def wall_foot(mask, variant):
    im = Image.new("RGBA", (W, H)); rng = random.Random(1000 * variant + mask)
    if mask & 5:
        # Rumpun utuh berselang kiri-kanan, menempel di sisi deretan.
        for gy, x, arm, side in ((4, 8, 8, 1), (16, 16, 2, 4)):
            # Di sudut tidak ada rumpun di sisi lengan mendatar, atau di ujung tanpa tiang.
            if mask & arm or not mask & side: continue
            tuft(im, x, gy + TOP + 3 + rng.randrange(4), rng, rng.choice((5, 6)))
        if not mask & 4: foot_row(im, 9, 14, HIGH + TOP, rng)
    if mask & 8: foot_row(im, 0, 7 if mask & 5 else 11, HIGH - 1 + TOP, rng)
    if mask & 2: foot_row(im, 16 if mask & 5 else 12, 23, HIGH - 1 + TOP, rng)
    return im


def gate_foot(i):
    im = Image.new("RGBA", (W, H)); rng = random.Random(77 + i)
    if i < 2:   # datar: hanya di kaki kedua tiang, jalan lewat tetap bersih
        foot_row(im, 0, 5, 39, rng); foot_row(im, 18, 23, 39, rng)
    else:
        foot_row(im, 9, 14, 46, rng)
        tuft(im, 8, 27, rng, 3); tuft(im, 16, 28, rng, 3)
    return im


def wall_cell(mask, capN, capS):
    im = Image.new("RGBA", (W, H)); sh = Image.new("RGBA", (W, H))
    items = []  # (gy, x, lebar, benih)
    # Lengan tegak: deretan ujung runcing, jarak 6 baris (menyambung antar petak).
    for gy in (5, 11, 17, 23):
        if (gy < LOW + 2 and mask & 1) or (gy > HIGH and mask & 4) or (LOW + 2 <= gy <= HIGH and mask & 5):
            items.append((gy, 9, 6, 40 + gy))
            ground_side(sh, gy + TOP - 5, gy + TOP)
    for x in ([0, 6] if mask & 8 else []) + ([12, 18] if mask & 2 else []):
        items.append((HIGH - 1, x, 6, 7 + x))
        ground_row(sh, x, x + 5, HIGH - 1 + TOP); pebbles(sh, x, x + 5, HIGH - 1 + TOP)
    for gy, x, w, seed in sorted(items):
        log(im, x, w, gy + TOP, TALL, seed)
    return shade(im, sh)


IRON = [rgb(c) for c in ("221c18", "3b332c", "5a5046", "8a7c68")]
STONE = [rgb(c) for c in ("4a4636", "70633a", "8f8a6c", "b8b090", "dcd4b0")]


def post(im, x, base, tall, seed):
    """Tiang gerbang (Tahap 4B): gelondong runcing bergelang besi di atas umpak batu."""
    log(im, x, 6, base - 2, tall - 2, seed)
    g = ImageDraw.Draw(im)
    for y in (base - tall + 9, base - 9):
        g.line([(x + 1, y), (x + 4, y)], fill=IRON[2]); g.line([(x + 1, y + 1), (x + 4, y + 1)], fill=IRON[0])
        g.point((x + 1, y), fill=IRON[3])
    g.rectangle([x, base - 4, x + 5, base], fill=STONE[2], outline=INK)
    g.line([(x + 1, base - 3), (x + 4, base - 3)], fill=STONE[4])
    g.point((x + 4, base - 2), fill=STONE[1]); g.line([(x + 3, base - 2), (x + 3, base - 1)], fill=STONE[0])


def panel(g, x0, x1, y0, y1):
    """Daun gerbang: bilah berujung runcing, dua pelat besi berpaku."""
    for x in range(x0, x1 + 1):
        k = (x - x0) % 3
        top = y0 + (0 if k == 1 else 2)
        c = INK if x in (x0, x1) else (PLANK[3], PLANK[2], PLANK[0])[k]
        g.line([(x, top + 1), (x, y1 - 1)], fill=c)
        g.point((x, top), fill=INK)
        if k == 1 and x not in (x0, x1): g.point((x, top + 1), fill=PLANK[4])
    g.line([(x0, y1), (x1, y1)], fill=INK)
    for y in (y0 + 5, y1 - 5):
        g.line([(x0 + 1, y), (x1 - 1, y)], fill=IRON[2])
        g.line([(x0 + 1, y + 1), (x1 - 1, y + 1)], fill=IRON[0])
        for x in range(x0 + 2, x1, 3): g.point((x, y), fill=IRON[3])


def gate_cell(vertical, opened):
    im = Image.new("RGBA", (W, H)); sh = Image.new("RGBA", (W, H))
    g = ImageDraw.Draw(im); s = ImageDraw.Draw(sh)
    if not vertical:
        base = 39
        ground_row(sh, 0, 5, base); ground_row(sh, 18, 23, base)
        s.rectangle([6, base, 17, base + 1], fill=(22, 28, 10, 50))
        if opened:   # daun terbuka ke dalam: tampak menyamping di dekat tiang
            panel(g, 5, 8, base - 22, base - 4)
            panel(g, 15, 18, base - 22, base - 4)
        else:
            panel(g, 5, 11, base - 20, base - 1)
            panel(g, 12, 18, base - 20, base - 1)
            g.rectangle([10, base - 10, 13, base - 8], fill=IRON[1], outline=IRON[0])   # gembok palang
        post(im, 0, base, 30, 91); post(im, 18, base, 30, 92)
    else:
        # Tiang utara (baris 1..27) digambar terpisah dari yang selatan (29..46).
        ground_side(sh, 22, 45)
        post(im, 9, 27, 27, 93)
        if opened:   # daun terbuka ke timur
            panel(g, 14, 22, 11, 27)
            panel(g, 14, 22, 29, 45)
        else:        # dari atas: dua daun bertemu di tengah, pelat besi melintang
            g.rectangle([7, 22, 16, 40], fill=PLANK[2], outline=INK)
            for y in range(23, 40):
                g.line([(8, y), (11, y)], fill=PLANK[4] if y % 3 == 0 else PLANK[3])
                g.line([(12, y), (15, y)], fill=PLANK[0] if y % 3 == 0 else PLANK[1])
            g.line([(12, 23), (12, 39)], fill=INK)
            for y in (25, 34):
                g.line([(7, y), (16, y)], fill=IRON[2]); g.line([(7, y + 1), (16, y + 1)], fill=IRON[0])
                g.point((9, y), fill=IRON[3]); g.point((14, y), fill=IRON[3])
        post(im, 9, 46, 27, 94)
    return shade(im, sh)


def stone_foot(mask, variant):
    """Rumput di kaki tembok batu: hanya di luar badan batu (tebal 12 px art)."""
    im = Image.new("RGBA", (W, H)); rng = random.Random(3000 * variant + mask)
    if mask & 5:
        for gy, x, arm, side in ((5, 5, 8, 1), (17, 19, 2, 4)):
            if mask & arm or not mask & side: continue
            tuft(im, x, gy + TOP + rng.randrange(4), rng, rng.choice((4, 5)))
        if not mask & 4: foot_row(im, 6, 17, HIGH + TOP + 1, rng)
    if mask & 8: foot_row(im, 0, 5 if mask & 5 else 11, HIGH + TOP, rng)
    if mask & 2: foot_row(im, 18 if mask & 5 else 12, 23, HIGH + TOP, rng)
    return im


sheet = Image.new("RGBA", (W * 64, H))
for i in range(64): sheet.paste(wall_cell(i % 16, bool(i & 16), bool(i & 32)), (i * W, 0))
sheet.save("assets/sprites/wall_wood.png")
sheet = Image.new("RGBA", (W * 4, H))
for i, (v, o) in enumerate(((False, False), (False, True), (True, False), (True, True))):
    sheet.paste(gate_cell(v, o), (i * W, 0))
sheet.save("assets/sprites/gate.png")
sheet = Image.new("RGBA", (W * 16, H * 7))
for m in range(16):
    for v in range(3): sheet.paste(wall_foot(m, v), (m * W, v * H))
for i in range(4): sheet.paste(gate_foot(i), (i * W, 3 * H))
for m in range(16):
    for v in range(3): sheet.paste(stone_foot(m, v), (m * W, (4 + v) * H))
sheet.save("assets/sprites/fence_foot.png")
