#!/usr/bin/env python3
"""Sprite pemain yang memegang pedang, tombak, dan busur: berjalan dan menyerang.
Jalankan dari akar proyek: python3 tools/make_weapons.py
Jalan: sel 60x60, titik (30,45), 8 frame. Serang: sel 90x90, titik (45,60), 6 frame
(urutan putar; kena pada frame awal karena damage terjadi saat tombol ditekan).
Baris = 8 arah. Lapisan sama dengan pemain; senjata ada di lapisan base, dan bagian
yang tertutup badan otomatis tersembunyi (dihitung dari kedalaman)."""
import math, sys
from PIL import Image
import make_chars_game as G
import make_sample_chars as C

C.NPC.clear(); G.register()
WEAPONS = ("sword", "spear", "bow", "club", "iron_club", "crystal_blade", "fist")
CRYSTAL = C.ramp('58cfe6')
STONE, IRON = C.ramp('8d8a93'), C.ramp('5d6673')
K, WOOD, STRING = G.K, C.ramp('8a6236'), C.ramp('e8e4da')
UP = (.1, 0, 1)

# --- Pose: tangan (f,r,z) dan arah bilah. Indeks = urutan putar. ---
SWORD = [((-3,9,29), (-.85,.1,.5), -1), ((8,6,22), (.95,-.1,.3), 2.5), ((8,0,13), (.75,-.55,-.35), 3),
         ((5,7,13), (.75,-.1,.6), 1), ((3,9,15), (.5,0,.85), 0), ((3,9.5,15), (.3,.5,.8), 0)]
SPEAR = [((8,10,18), (1,.1,0), 1.5), ((12,10,18), (1,.1,0), 3), ((11,10,18), (1,.1,0), 2.5),
         ((5,10,18), (1,.08,.12), 1), ((2,9,17), (.6,0,.8), 0), ((2,9.5,17), UP, 0)]
# busur: (tangan kanan, ada anak panah, badan condong)
BOW = [((-4,7,23), False, -1), ((-3,7,22), False, -.5), ((2,9,16), False, 0),
       ((7,-7,22), True, 0), ((3,-3,22), True, -.5), ((0,0,23), True, -1)]

def along(p, u, k): return tuple(a + b * k for a, b in zip(p, u))

def sword(ball, limb, hand, u):
    u = C.unit(u); at = lambda k: along(hand, u, k)
    limb(at(-2.6), at(1.8), .9, .9, C.LEATHER, 'w_grip')
    ball(*at(-3), 1.3, C.GOLD, 'w_pommel')
    q = C.unit((-u[2], .001, u[0]))
    limb(along(at(2.2), q, -3), along(at(2.2), q, 3), .9, .9, C.GOLD, 'w_guard')
    limb(at(3), at(14), 1.3, 1.1, C.STEEL, 'w_blade'); limb(at(14), at(17), 1.1, .5, C.STEEL, 'w_blade')

def crystal_blade(ball, limb, hand, u):
    u = C.unit(u); at = lambda k: along(hand, u, k)
    limb(at(-2.6), at(1.8), .9, .9, C.LEATHER, 'w_grip')
    ball(*at(-3), 1.4, CRYSTAL, 'w_pommel')
    q = C.unit((-u[2], .001, u[0]))
    limb(along(at(2.2), q, -3.6), along(at(2.2), q, 3.6), 1.0, 1.0, C.GOLD, 'w_guard')
    limb(at(3), at(13), 1.5, 2.0, CRYSTAL, 'w_blade'); limb(at(13), at(19), 2.0, .5, CRYSTAL, 'w_blade')

# pukulan: (tangan kanan, badan condong); tangan kiri menjaga dagu
PUNCH = [((-2,9,23), -1), ((12,5,24), 2.5), ((15,3,23), 3), ((11,5,23), 2), ((6,8,20), .5), ((3,9,16), 0)]

def spear(ball, limb, hand, u):
    u = C.unit(u); at = lambda k: along(hand, u, k)
    limb(at(-11), at(17), .95, .95, WOOD, 'w_shaft')
    ball(*at(17), 1.3, C.GOLD, 'w_ring')
    limb(at(18), at(20), 1.2, 2, C.STEEL, 'w_tip'); limb(at(20), at(25), 2, .5, C.STEEL, 'w_tip')

def club(ball, limb, hand, u):
    u = C.unit(u); at = lambda k: along(hand, u, k)
    limb(at(-3), at(10), 1.0, 1.2, WOOD, 'w_shaft')
    limb(at(-2.6), at(1.8), 1.2, 1.2, C.LEATHER, 'w_grip')
    ball(*at(13), 4.2, STONE, 'w_head')
    ball(*at(15), 3.0, STONE, 'w_head')

def iron_club(ball, limb, hand, u):
    u = C.unit(u); at = lambda k: along(hand, u, k)
    limb(at(-3), at(10), 1.0, 1.0, IRON, 'w_shaft')
    limb(at(-2.6), at(1.8), 1.2, 1.2, C.LEATHER, 'w_grip')
    ball(*at(-3.4), 1.3, C.GOLD, 'w_pommel')
    limb(at(9), at(17), 3.0, 3.4, IRON, 'w_head')
    ball(*at(9), 1.8, C.GOLD, 'w_ring')
    q = C.unit((-u[2], .001, u[0]))
    for k in (11.5, 15.5):   # gerigi
        for s in (-1, 1): ball(*along(at(k), q, 4.6 * s), 1.7, C.STEEL, 'w_tip')
    limb(at(17), at(20), 1.6, .5, C.STEEL, 'w_tip')

def bow(ball, limb, grip, pull, arrow):
    f, r, z = grip
    tips = [(f - 4, r, z + s * 11) for s in (1, -1)]
    for s, tip in zip((1, -1), tips):
        mid = (f + .5, r, z + s * 6)
        limb(grip, mid, 1.2, 1.1, WOOD, 'w_bow'); limb(mid, tip, 1.1, .8, WOOD, 'w_bow')
    nock = pull if arrow else (f - 4, r, z)
    for tip in tips: limb(tip, nock, .55, .55, STRING, 'w_string')
    if arrow:
        u = C.unit(tuple(a - b for a, b in zip(grip, pull)))
        head = along(grip, u, 4)
        limb(pull, head, .65, .65, C.LEATHER, 'w_arrow'); limb(head, along(head, u, 2.5), 1.3, .4, C.STEEL, 'w_arrow')

def setup(kind, fr, attack):
    """-> (pose untuk C.render, kuda-kuda ATK, penggambar senjata)."""
    bob = 0 if attack else abs(math.sin(fr / 8 * math.tau)) * 1.1
    lean, targets, arrow = 0, {}, False
    if kind == "bow":
        if attack:
            right, arrow, lean = BOW[fr]
            targets = {-1: (9, -10.5, 22), 1: right}
        else: targets = {-1: (3, -10, 15 + bob)}
    elif kind == "fist":
        right, lean = PUNCH[fr]
        targets = {1: right}
        if fr < 4: targets[-1] = (7, -6, 23)
    else:
        hand, u, lean = (SPEAR if kind == "spear" else SWORD)[fr if attack else 5]
        targets = {1: (hand[0], hand[1], hand[2] + bob)}
    def arm(side, el, hand):
        if side not in targets: return el, hand
        to, sh = targets[side], (0, side * 7.2, 23 + bob)
        mid = tuple((a + b) / 2 for a, b in zip(sh, to))
        return (mid[0] - 1, mid[1] + side * 1.8, mid[2] - 1.5), to
    def draw(ball, limb, hands):
        if kind == "fist": ball(*hands[1], 2.7, C.SKIN, 'fist')
        elif kind == "crystal_blade": crystal_blade(ball, limb, hands[1], u)
        elif kind == "sword": sword(ball, limb, hands[1], u)
        elif kind == "spear": spear(ball, limb, hands[1], u)
        elif kind == "club": club(ball, limb, hands[1], u)
        elif kind == "iron_club": iron_club(ball, limb, hands[1], u)
        else: bow(ball, limb, hands[-1], hands[1], arrow)
    return dict(arm=arm, bob=bob, yaw=0, blink=False, polos=True), (targets.get(1, (3,9,15)), UP, lean), draw

def cover(size, n):
    """Piksel sumber (size) yang tertutup tiap piksel tujuan (n)."""
    def cells(i, j):
        x0, x1, y0, y1 = i / K, (i + 1) / K, j / K, (j + 1) / K
        return [((x, y), (min(x1, x+1) - max(x0, x)) * (min(y1, y+1) - max(y0, y)))
                for y in range(int(y0), min(size, math.ceil(y1))) for x in range(int(x0), min(size, math.ceil(x1)))]
    return {(i, j): cells(i, j) for j in range(n) for i in range(n)}
SIZES = {False: (96, 60, 0, cover(96, 60)), True: (144, 90, C.PAD, cover(144, 90))}

def frame(kind, d, fr, attack, style):
    """style None = tubuh + senjata; selain itu hanya lapisan rambutnya."""
    size, n, pad, table = SIZES[attack]
    pose, stance, draw = setup(kind, fr, attack)
    look = 'hero_botak' if style is None else 'hero%d' % style
    base_extra = C.NPC[look]['extra']
    def extra(ball, limb, b, hands):
        base_extra(ball, limb, b, hands); draw(ball, limb, hands)
    C.NPC[look]['extra'] = extra
    if attack: C.ATK = (stance,) * 6
    info = {}
    try: im = C.render(d, fr if not attack else 0, look, 0 if attack else None, info=info, menu=pose)
    finally: C.NPC[look]['extra'] = base_extra
    keys, thin = {}, {}
    for p, (_, _, part, tones) in info.items():
        if im.getpixel(p) == C.INK: continue
        if part.startswith('hair'): group = 'hair'
        elif part.startswith('w_'): group = 'base:' + str(tones[2])
        elif tones == C.SKIN: group = 'skin'
        elif tones == C.PANTS: group = 'pants'
        elif tones == C.RED: group = 'shirt'
        else: group = 'base:' + str(tones[2])
        if style is not None and group != 'hair': continue
        keys[p] = (group, tones)
        if part.startswith('w_'): thin[p] = (group, tones)
    G.COVER, G.N = table, n
    px = G.shrink(im, keys, .5 if style is None else .4)
    for p, v in G.shrink(im, thin, .25).items(): px.setdefault(p, v)   # senar dan gagang tipis
    layers = {k: Image.new("RGBA", (n, n)) for k in ("base", "skin", "pants", "shirt", "hair")}
    for p, (group, tones, t) in px.items():
        if group.startswith('base'): layers['base'].putpixel(p, tones[t])
        else: layers[group].putpixel(p, (G.GRAY[t],) * 3 + (255,))
    if style is None:
        for p in G.ring(px, px): layers['base'].putpixel(p, C.INK)
        a = d * math.pi / 4; ca, sa = math.cos(a), math.sin(a)
        z = 30.8 + pose['bob']
        for r in (-2.5, 2.5):   # mata
            f = 6.6 + (stance[2] if attack else 0) * (z - 12) / 12
            x, y = f*ca - r*sa, f*sa + r*ca
            if y < 1: continue
            i, j = int((47.5 + pad + 2*x + 1) * K), int((C.FOOT + pad + 2*y*.45 - 2*z*.9) * K)
            for q in ((i, j), (i, j + 1)):
                if q in px and px[q][0] == 'skin':
                    layers['base'].putpixel(q, C.INK); layers['skin'].putpixel(q, (0, 0, 0, 0))
    else:
        for p in G.ring(px, px): layers['hair'].putpixel(p, (60, 60, 60, 255))
    return layers

def main(kinds=WEAPONS):
    names = ["base", "skin", "pants", "shirt"] + ["hair%d" % i for i in range(len(G.STYLES))]
    for kind in kinds:
        for attack, cols in ((False, 8), (True, 6)):
            if kind == "fist" and not attack: continue  # jalan tanpa senjata = hero_*.png
            n = SIZES[attack][1]
            sheets = {k: Image.new("RGBA", (n * cols, n * 8)) for k in names}
            for d in range(8):
                for fr in range(cols):
                    body = frame(kind, d, fr, attack, None)
                    for k in names[:4]: sheets[k].paste(body[k], (fr * n, d * n))
                    for i in range(len(G.STYLES)):
                        sheets["hair%d" % i].paste(frame(kind, d, fr, attack, i)["hair"], (fr * n, d * n))
            for k, im in sheets.items():
                im.save("%s/%s_%s_%s.png" % (G.OUT, kind, "serang" if attack else "jalan", k))
    print("selesai")

if __name__ == "__main__":
    main(sys.argv[1:] or WEAPONS)
