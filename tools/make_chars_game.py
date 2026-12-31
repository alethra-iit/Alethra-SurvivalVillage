#!/usr/bin/env python3
"""Pemain dan NPC untuk game, dari gaya contoh (make_sample_chars.py / make_sample_npc.py).
Jalankan dari akar proyek: python3 tools/make_chars_game.py
Sel 96x96 diperkecil ke 60x60 (1 piksel = 1 px dunia), lalu dirapikan: tiap piksel
mengambil bahan yang paling luas, dibulatkan ke nada bahan itu, outline dan mata
digambar ulang. Baris = 8 arah (0=timur, searah jarum jam), kolom = 8 frame (0 = diam).
Posisi pemain/NPC = titik (30,45); telapak sekitar 12 px di bawahnya.
Keluaran: assets/sprites/chars/hero_{base,skin,pants,shirt,hair0..4}.png, npc_<look>.png."""
import math, os
from PIL import Image
import make_sample_chars as C
import make_sample_npc as NPC          # mendaftarkan 11 NPC ke C.NPC

N, K, FRAMES = 60, 60 / 96, 8
OUT = "assets/sprites/chars"
GRAY = [110, 170, 232, 248, 255]       # lapisan berwarna: dikalikan warna di game
AROUND = ((1, 0), (-1, 0), (0, 1), (0, -1))

# --- Gaya rambut pemain. Urutan = STYLES di scripts/character/hero.gd (tanpa "Botak"). ---
def cap(ball, limb, b):
    h = C.BLACKHAIR
    ball(-1.6, 0, 33.6 + b, 6.5, h, 'hair')
    for n, r in enumerate((-4.6, -2.3, 0, 2.3, 4.6)):
        limb((-.5, r*.5, 39 + b), (5.6, r, 36.6 + b - (n % 2)), 2, .7, h, 'hair%d' % n)
def pendek_lain(ball, limb, b):
    cap(ball, limb, b)
    for r in (-1, 1): limb((0, r*6, 35 + b), (1, r*6.4, 29 + b), 2.2, 1.2, C.BLACKHAIR, 'hairs%d' % r)
def jabrik(ball, limb, b):
    cap(ball, limb, b)
    for n, (f, r, z) in enumerate(((5, -6, 43), (2, -2, 47), (2, 3, 46), (-3, 6, 43), (-7, -4, 43), (-9, 1, 39))):
        limb((-1, r*.3, 37 + b), (f, r, z + b), 2.3, .5, C.BLACKHAIR, 'hairj%d' % n)
def panjang(ball, limb, b):
    pendek_lain(ball, limb, b)
    for n, deg in enumerate(range(95, 270, 20)):
        a = math.radians(deg); f, r = math.cos(a), math.sin(a)
        limb((-1 + f*5.5, r*6, 35 + b), (-1 + f*6.6, r*7, 20 + b), 2.4, 1.3, C.BLACKHAIR, 'hairp%d' % (n % 2))
def kuncir(ball, limb, b):
    pendek_lain(ball, limb, b)
    ball(-8, 0, 33 + b, 2.6, C.BLACKHAIR, 'hairk')
    limb((-9, 0, 32 + b), (-10, 0, 20 + b), 3, 1, C.BLACKHAIR, 'hairt')
def cepol(ball, limb, b):
    pendek_lain(ball, limb, b); ball(-3, 0, 41 + b, 4, C.BLACKHAIR, 'hairc')
STYLES = [None, jabrik, panjang, kuncir, cepol]   # None = rambut asli contoh

def strap(ball, limb, b):
    limb((-4.2, -5, 23 + b), (-4.6, 4, 16 + b), 1, 1, C.LEATHER, 'strap')
    ball(-4.5, 4.8, 14 + b, 3.1, C.LEATHER, 'bag')

def register():
    def hero(style):
        def extra(ball, limb, b, hands):
            strap(ball, limb, b)
            if style: style(ball, limb, b)
        return extra
    C.NPC['hero_botak'] = dict(base='pria', top=C.RED, botak=True, extra=hero(None))
    C.NPC['hero0'] = dict(base='pria', top=C.RED, extra=hero(None))
    for i, style in enumerate(STYLES):
        if style: C.NPC['hero%d' % i] = dict(base='pria', top=C.RED, botak=True, extra=hero(style))

def cover(i, j):
    """Piksel sumber yang tertutup piksel tujuan (i,j), dengan luasnya."""
    x0, x1, y0, y1 = i / K, (i + 1) / K, j / K, (j + 1) / K
    for y in range(int(y0), min(96, math.ceil(y1))):
        for x in range(int(x0), min(96, math.ceil(x1))):
            yield (x, y), (min(x1, x + 1) - max(x0, x)) * (min(y1, y + 1) - max(y0, y))
COVER = {(i, j): list(cover(i, j)) for j in range(N) for i in range(N)}

def shrink(src, keys, least=.5):
    """src: gambar 96; keys: {(x,y): (kelompok, ramp)}. -> {(i,j): (kelompok, ramp, nada)}"""
    load = src.load()
    out = {}
    for p, cells in COVER.items():
        area, sums, ramps = {}, {}, {}
        for q, w in cells:
            if q not in keys: continue
            g, tones = keys[q]
            area[g] = area.get(g, 0) + w; ramps[g] = tones
            s = sums.setdefault(g, [0, 0, 0])
            for c in range(3): s[c] += load[q][c] * w
        if sum(area.values()) < least / (K * K): continue
        g = max(area, key=area.get)
        col = [v / area[g] for v in sums[g]]
        tone = min(range(5), key=lambda t: sum((ramps[g][t][c] - col[c]) ** 2 for c in range(3)))
        out[p] = (g, ramps[g], tone)
    return out

def render(d, fr, look):
    info = {}
    im = C.render(d, fr, look, info=info)
    return im, info

def ring(px, taken):
    return [(i, j) for j in range(N) for i in range(N) if (i, j) not in taken
            and any((i + u, j + v) in px for u, v in AROUND)]

def eyes(d, fr, body):
    """Posisi mata (sama dengan wajah di make_sample_chars.render), 1x2 piksel."""
    a = d * math.pi / 4; ca, sa = math.cos(a), math.sin(a)
    bob = abs(math.sin(fr / FRAMES * math.tau)) * 1.1
    for r in (-2.5, 2.5):
        x, y = 6.6*ca - r*sa, 6.6*sa + r*ca
        if y < 1: continue
        i = int((47.5 + 2*x + 1) * K); j = int((C.FOOT + 2*y*.45 - 2*(30.8 + bob)*.9) * K)
        for q in ((i, j), (i, j + 1)):
            if q in body: yield q

def hero_frame(d, fr, style):
    """style None = tubuh tanpa rambut; selain itu hanya lapisan rambutnya."""
    im, info = render(d, fr, 'hero_botak' if style is None else 'hero%d' % style)
    keys = {}
    for p, (_, col, part, tones) in info.items():
        if im.getpixel(p) == C.INK: continue
        if part.startswith('hair'): group = 'hair'
        elif tones == C.SKIN: group = 'skin'
        elif tones == C.PANTS: group = 'pants'
        elif tones == C.RED: group = 'shirt'
        else: group = 'base:' + str(tones[2])
        keys[p] = (group, tones)
    if style is not None: keys = {p: v for p, v in keys.items() if v[0] == 'hair'}
    px = shrink(im, keys, .5 if style is None else .4)
    layers = {k: Image.new("RGBA", (N, N)) for k in ("base", "skin", "pants", "shirt", "hair")}
    for p, (group, tones, t) in px.items():
        if group.startswith('base'): layers['base'].putpixel(p, tones[t])
        else: layers[group].putpixel(p, (GRAY[t],) * 3 + (255,))
    if style is None:
        for p in ring(px, px): layers['base'].putpixel(p, C.INK)
        for p in eyes(d, fr, px): layers['base'].putpixel(p, C.INK); layers['skin'].putpixel(p, (0, 0, 0, 0))
    else:
        for p in ring(px, px): layers['hair'].putpixel(p, (60, 60, 60, 255))
    return layers

def npc_frame(d, fr, look):
    im, info = render(d, fr, look)
    keys = {p: (str(t[2]), t) for p, (_, _, part, t) in info.items() if im.getpixel(p) != C.INK}
    px = shrink(im, keys)
    out = Image.new("RGBA", (N, N))
    for p, (_, tones, t) in px.items(): out.putpixel(p, tones[t])
    for p in ring(px, px): out.putpixel(p, C.INK)
    for p in eyes(d, fr, px): out.putpixel(p, C.INK)
    return out

def sheet(): return Image.new("RGBA", (N * FRAMES, N * 8))

def main():
    register()
    os.makedirs(OUT, exist_ok=True)
    names = ["base", "skin", "pants", "shirt"] + ["hair%d" % i for i in range(len(STYLES))]
    sheets = {k: sheet() for k in names}
    for d in range(8):
        for fr in range(FRAMES):
            at = (fr * N, d * N)
            body = hero_frame(d, fr, None)
            for k in names[:4]: sheets[k].paste(body[k], at)
            for i in range(len(STYLES)):
                hair = hero_frame(d, fr, i)['hair']
                sheets["hair%d" % i].paste(hair, at)
    for k, im in sheets.items(): im.save("%s/hero_%s.png" % (OUT, k))
    for key, *_ in NPC.NPCS:
        s = sheet()
        for d in range(8):
            for fr in range(FRAMES): s.paste(npc_frame(d, fr, key), (fr * N, d * N))
        s.save("%s/npc_%s.png" % (OUT, key))
    print("selesai:", OUT)

if __name__ == "__main__":
    main()
