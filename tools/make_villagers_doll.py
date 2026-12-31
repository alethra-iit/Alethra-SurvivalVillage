#!/usr/bin/env python3
"""Penduduk, penjaga, dan boneka menu karakter dengan gaya karakter baru.
Jalankan dari akar proyek: python3 tools/make_villagers_doll.py
Penduduk dan penjaga: sel 60x60, 8 arah x 8 frame (sama dengan pemain dan NPC).
Boneka: sel 96x96 menghadap depan, kolom = 8 frame, baris = napas, tengok, lambai, regang, garuk.
Lapisan abu-abu dikalikan warna di game."""
import math
from PIL import Image
import make_chars_game as G
import make_sample_chars as C
import make_sample_npc as NPC

OUT = G.OUT
ACTIONS = ["napas", "tengok", "lambai", "regang", "garuk"]

def spear(ball, limb, b, hands):
    top = NPC.stick(limb, hands[1], 1, 36 + b, NPC.WOOD, 'spear')
    limb(top, (top[0], top[1], top[2] + 6), 1.8, .4, C.STEEL, 'tip')

C.NPC['guard'] = dict(base='penjaga', extra=spear)
C.NPC['villager0'] = dict(base='pria', top=C.RED)
C.NPC['villager1'] = dict(base='wanita', top=C.GREEN, lengan=True)

def villager_frame(d, fr, look, top):
    """Pisahkan baju (abu-abu) dari badan."""
    im, info = G.render(d, fr, look)
    keys = {p: ('shirt' if t == top else str(t[2]), t)
            for p, (_, _, _, t) in info.items() if im.getpixel(p) != C.INK}
    px = G.shrink(im, keys)
    base, shirt = Image.new("RGBA", (G.N, G.N)), Image.new("RGBA", (G.N, G.N))
    for p, (group, tones, t) in px.items():
        if group == 'shirt': shirt.putpixel(p, (G.GRAY[t],) * 3 + (255,))
        else: base.putpixel(p, tones[t])
    for p in G.ring(px, px): base.putpixel(p, C.INK)
    for p in G.eyes(d, fr, px):
        base.putpixel(p, C.INK); shirt.putpixel(p, (0, 0, 0, 0))
    return base, shirt

# --- Boneka menu ---
def mix(a, b, t): return tuple(x + (y - x) * t for x, y in zip(a, b))

def pose(act, fr):
    k = min(1.0, math.sin(fr / 7 * math.pi) * 1.5)   # 0 > 1 > 0
    def arm(side, el, hand):
        if act == "lambai" and side == 1:
            el = mix(el, (1, 13, 23), k); hand = mix(hand, (2, 14 + math.sin(fr * 2.2) * 2.5, 33), k)
        if act == "regang":
            el = mix(el, (0, side * 13, 27), k); hand = mix(hand, (1, side * 11, 38), k)
        if act == "garuk" and side == -1:
            el = mix(el, (2, -13.5, 25), k); hand = mix(hand, (1, -8.5, 35 + (fr % 2) * 1.2), k)
        return el, hand
    return dict(arm=arm, bob=math.sin(fr / 8 * math.tau) * .5 if act == "napas" else 0,
                yaw=[0, .3, .5, .5, 0, -.3, -.5, 0][fr] if act == "tengok" else 0,
                blink=act == "napas" and fr == 6)

def gray(col, tones):
    """Nada abu-abu yang setara, termasuk serat rambut di antara dua nada."""
    lum = lambda c: .3 * c[0] + .59 * c[1] + .11 * c[2]
    xs, v = [lum(t) for t in tones], lum(col)
    if v <= xs[0]: return G.GRAY[0]
    for i in range(4):
        if v <= xs[i + 1]:
            return round(G.GRAY[i] + (G.GRAY[i + 1] - G.GRAY[i]) * (v - xs[i]) / (xs[i + 1] - xs[i]))
    return G.GRAY[4]

def doll_frame(act, fr, style):
    """style None = tubuh tanpa rambut; selain itu hanya lapisan rambutnya."""
    info = {}
    look = 'hero_botak' if style is None else 'hero%d' % style
    im = C.render(2, 0, look, info=info, menu=pose(act, fr))
    layers = {k: Image.new("RGBA", (96, 96)) for k in ("base", "skin", "pants", "shirt", "hair")}
    for y in range(96):
        for x in range(96):
            col = im.getpixel((x, y))
            if not col[3]: continue
            v = info.get((x, y))
            group, tones = 'base', None
            if v:
                part, tones = v[2], v[3]
                if part.startswith('hair'): group = 'hair'
                elif col == C.INK: pass                      # mata
                elif tones == C.SKIN: group = 'skin'
                elif tones == C.PANTS: group = 'pants'
                elif tones == C.RED: group = 'shirt'
            if style is not None:
                if group == 'hair': layers['hair'].putpixel((x, y), (gray(col, tones),) * 3 + (255,))
                elif not v and any(info.get((x + u, y + w), (0, 0, ''))[2].startswith('hair') for u, w in G.AROUND):
                    layers['hair'].putpixel((x, y), (60, 60, 60, 255))
            elif group == 'base': layers['base'].putpixel((x, y), col)
            else: layers[group].putpixel((x, y), (gray(col, tones),) * 3 + (255,))
    return layers

def main():
    G.register()
    for i, top in enumerate((C.RED, C.GREEN)):
        base, shirt = G.sheet(), G.sheet()
        for d in range(8):
            for fr in range(G.FRAMES):
                at = (fr * G.N, d * G.N)
                a, b = villager_frame(d, fr, 'villager%d' % i, top)
                base.paste(a, at); shirt.paste(b, at)
        base.save("%s/villager%d_base.png" % (OUT, i)); shirt.save("%s/villager%d_shirt.png" % (OUT, i))
    guard = G.sheet()
    for d in range(8):
        for fr in range(G.FRAMES): guard.paste(G.npc_frame(d, fr, 'guard'), (fr * G.N, d * G.N))
    guard.save(OUT + "/guard.png")

    names = ["base", "skin", "pants", "shirt"] + ["hair%d" % i for i in range(len(G.STYLES))]
    sheets = {k: Image.new("RGBA", (96 * 8, 96 * len(ACTIONS))) for k in names}
    for row, act in enumerate(ACTIONS):
        for fr in range(8):
            body = doll_frame(act, fr, None)
            for k in names[:4]: sheets[k].paste(body[k], (fr * 96, row * 96))
            for i in range(len(G.STYLES)):
                sheets["hair%d" % i].paste(doll_frame(act, fr, i)["hair"], (fr * 96, row * 96))
    for k, im in sheets.items(): im.save("%s/doll_%s.png" % (OUT, k))
    print("selesai:", OUT)

if __name__ == "__main__":
    main()
