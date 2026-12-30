#!/usr/bin/env python3
"""Contoh 11 NPC game dengan gaya karakter baru (belum dipakai game). Jalankan dari akar proyek."""
import math
from PIL import Image, ImageDraw
import make_sample_chars as C
from make_sample_chars import ramp, STEEL, RED, GOLD, LEATHER, SKIN

WHITE, GREY, BLK = ramp('dcd8cc'), ramp('8e8a86'), ramp('38363a')
WOOD, STRAW, BROWN = ramp('7a5028'), ramp('d2aa48'), ramp('6a4228')
PURPLE, PLUM, BLUE = ramp('7a5aa8'), ramp('8a3d62'), ramp('2c6890')
RUST, TEALG, ORANGE = ramp('b5562f'), ramp('3f8a68'), ramp('c87c3c')
CREAM, PINK, WATER, MAROON = ramp('e8dcb8'), ramp('e884a8'), ramp('5fb6e0'), ramp('8a322c')

def ring(ball, z, rad, thick, t, part, n=40, f0=0):
    for i in range(n):
        a = i/n*math.tau
        ball(f0+math.cos(a)*rad, math.sin(a)*rad, z, thick, t, part)
def beard(limb, b, t, length):
    for r in (-2.6, 0, 2.6):
        limb((6, r, 28+b), (6.4, r*.5, 28-length*(1 if r == 0 else .7)+b), 1.7, .5, t, 'beard')
def mustache(limb, b, t):
    for r in (-1, 1): limb((7.2, 0, 28.3+b), (6.8, r*3.4, 27.2+b), .9, .45, t, 'mus')
def stick(limb, hand, low, high, t, part='staff', r=.8):
    f, rr, z = hand
    limb((f+.8, rr+.6, low), (f+.8, rr+.6, high), r, r, t, part)
    return (f+.8, rr+.6, high)
def cape(limb, b, t):
    for r in (-4, -1.4, 1.4, 4):
        limb((-4.6, r, 23+b), (-6.2, r*1.3, 6+b), 2.2, 2.6, t, 'cape')
def apron(limb, b, t):
    for r in (-2, 0, 2): limb((4.8, r, 15+b), (5.4, r*1.2, 7+b), 1.5, 1.7, t, 'apron')

def elder(ball, limb, b, h):
    beard(limb, b, WHITE, 9); mustache(limb, b, WHITE)
    top = stick(limb, h[1], 0, 30+b, WOOD); ball(*top, 2.2, GOLD, 'knob')
def blacksmith(ball, limb, b, h):
    ring(ball, 33+b, 6.9, 1.2, BLK, 'band', f0=.3); beard(limb, b, BLK, 4.5); mustache(limb, b, BLK)
    apron(limb, b, BROWN)
    f, r, z = h[1]
    limb((f+1, r+.5, z), (f+2, r+.8, z-8), .8, .8, WOOD, 'handle')
    limb((f-1.5, r+.8, z-9), (f+5, r+.8, z-9), 2.3, 2.3, STEEL, 'hammer')
def merchant(ball, limb, b, h):
    ball(-.6, 0, 37+b, 7, RED, 'turban'); ring(ball, 35+b, 6.8, 1.7, RED, 'fold')
    ball(6.3, 0, 36+b, 1.3, GOLD, 'jewel')
    f, r, z = h[-1]; ball(f, r-.8, z-4, 3.6, STRAW, 'sack'); ball(f, r-.8, z-.8, 1.3, BROWN, 'tie')
def farmer(ball, limb, b, h):
    for rad in (10.5, 8.5, 6.5): ring(ball, 36+b+(10.5-rad)*.25, rad, 1.3, STRAW, 'brim_', 60)
    ball(0, 0, 38+b, 5.4, STRAW, 'crown_'); ring(ball, 38+b, 5.2, .8, RUST, 'band')
    f, rr, z = top = stick(limb, h[1], 0, 25+b, WOOD)
    limb(top, (f+4.5, rr, z-1), 1.4, .9, STEEL, 'hoe')
def captain(ball, limb, b, h):
    cape(limb, b, RED)
    for f in (-4, -2, 0, 2): limb((f, 0, 40+b), (f-1.5, 0, 45+b), 1.4, .6, RED, 'plume')
    f, r, z = h[1]
    limb((f+1, r+.4, z), (f+6.5, r+.8, z+11), 1.1, .4, STEEL, 'blade')
    limb((f+.3, r-1.6, z+1.6), (f+2.4, r+2.4, z+.2), .8, .8, GOLD, 'guard_')
def tirta_lead(ball, limb, b, h):
    ring(ball, 36.5+b, 6.3, .8, GOLD, 'crown_', f0=-.8)
    for a in range(5):
        t = a/5*math.tau
        ball(2+math.cos(t)*1.7, 5.6+math.sin(t)*1.2, 37+b+math.sin(t)*1.2, 1.2, PINK, 'flower')
    ball(2.6, 5.8, 37+b, 1, GOLD, 'pistil')
    limb((4.8, -3, 15+b), (4.8, 3, 15+b), 1, 1, CREAM, 'sash')
def tirta_trade(ball, limb, b, h):
    mustache(limb, b, BLK)
    for rad in (9, 7): ring(ball, 36+b+(9-rad)*.6, rad, 1.3, WOOD, 'brim_', 56)
    ball(-.3, 0, 38.5+b, 5, WOOD, 'crown_')
    f, r, z = h[1]
    limb((f, r+.6, 6), (f+3, r+2, 38+b), .7, .45, STRAW, 'rod')
    limb((f+3, r+2, 38+b), (f+3.6, r+2.4, 24+b), .35, .35, WHITE, 'line')
    ball(f+3.6, r+2.4, 23+b, 1.7, WATER, 'fish')
def karang_lead(ball, limb, b, h):
    ring(ball, 35+b, 6.8, 1, BROWN, 'band', f0=-.2); beard(limb, b, GREY, 7); mustache(limb, b, GREY)
    ring(ball, 23.5+b, 6, 2.1, BROWN, 'collar', 32)
    top = stick(limb, h[1], 0, 29+b, WOOD); ball(*top, 2.5, CREAM, 'skull')
def karang_trade(ball, limb, b, h):
    ring(ball, 35+b, 7, 1.3, RED, 'band', f0=-.5); ball(-6.5, 0, 34+b, 2.4, RED, 'knot')
    apron(limb, b, ORANGE)
    f, r, z = h[-1]; ball(f, r-.6, z-4, 3, RUST, 'ore'); ball(f+1, r-1.4, z-2.4, 1.7, ORANGE, 'ore2')
def kota_lead(ball, limb, b, h):
    cape(limb, b, RED); mustache(limb, b, BLK)
    ball(-.5, 0, 37.5+b, 5.2, RED, 'velvet'); ring(ball, 37+b, 6.2, 1.3, GOLD, 'crown_')
    for i in range(6):
        a = i/6*math.tau
        limb((math.cos(a)*6.2, math.sin(a)*6.2, 38+b), (math.cos(a)*6.6, math.sin(a)*6.6, 42+b), 1, .4, GOLD, 'spike%d' % i)
    for s in (-1, 1): ball(1, s*7, 24+b, 2.4, GOLD, 'epaulet')
def kota_trade(ball, limb, b, h):
    mustache(limb, b, BLK)
    ball(-.7, 0, 36+b, 7, BLK, 'capx'); ball(-.7, 0, 43+b, 1.6, RED, 'button')
    for z in (17, 20, 23): ball(5.2, 0, z+b, 1, GOLD, 'btn')
    f, r, z = h[1]; ball(f+.5, r+.6, z-3.5, 3, GOLD, 'purse')

def P(base, top, extra, hair=None, **kw): return dict(base=base, top=top, extra=extra, hair=hair, **kw)
NPCS = [
 ('elder', 'Mbah Surya', 'Tetua Desa', P('pria', PURPLE, elder, WHITE)),
 ('blacksmith', 'Pak Wiro', 'Pandai Besi', P('pria', RUST, blacksmith, botak=True)),
 ('merchant', 'Bu Ratna', 'Pedagang', P('wanita', PLUM, merchant, BLK, topi=True)),
 ('farmer', 'Pak Darmo', 'Petani', P('pria', ramp('5d8a42'), farmer, topi=True)),
 ('captain', 'Kapten Jaya', 'Kapten Penjaga', P('penjaga', ramp('5678a8'), captain)),
 ('tirta_lead', 'Nyai Sekar', 'Kepala Desa Tirta', P('wanita', BLUE, tirta_lead, BLK)),
 ('tirta_trade', 'Mang Jala', 'Juragan Ikan', P('pria', TEALG, tirta_trade, topi=True)),
 ('karang_lead', 'Ki Bara', 'Kepala Desa Karang', P('pria', ramp('9a6a44'), karang_lead, GREY)),
 ('karang_trade', 'Mbok Tembaga', 'Pedagang Bijih', P('wanita', BROWN, karang_trade, BLK)),
 ('kota_lead', 'Adipati Wiranata', 'Utusan Raja', P('pria', PURPLE, kota_lead, topi=True)),
 ('kota_trade', 'Saudagar Lim', 'Saudagar Kota', P('pria', MAROON, kota_trade, topi=True)),
]
for key, _, _, spec in NPCS: C.NPC[key] = spec

if __name__ == '__main__':
    bg = (176, 156, 100, 255); N = C.N
    for key, *_ in NPCS: C.sheet(key).save('contoh/npc_%s.png' % key)
    # daftar nama, tampak depan
    big = Image.new('RGBA', (6*220, 2*260), bg); d = ImageDraw.Draw(big)
    for n, (key, name, role, _) in enumerate(NPCS):
        x, y = n % 6*220, n//6*260
        im = C.render(2, 0, key).resize((N*2, N*2), Image.NEAREST); big.alpha_composite(im, (x+14, y+10))
        d.text((x+110, y+214), name, font_size=20, fill=(32, 20, 14), anchor='mm')
        d.text((x+110, y+238), role, font_size=15, fill=(60, 40, 24), anchor='mm')
    big.save('contoh/npc_daftar.png')
    gif = []
    for f in range(8):
        g = Image.new('RGBA', (N*6, N*2), bg)
        for n, (key, *_) in enumerate(NPCS): g.alpha_composite(C.render(2, f, key), (n % 6*N, n//6*N))
        gif.append(g.resize((N*12, N*4), Image.NEAREST).convert('RGB'))
    gif[0].save('contoh/npc_jalan.gif', save_all=True, append_images=gif[1:], duration=100, loop=0)
