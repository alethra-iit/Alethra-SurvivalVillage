#!/usr/bin/env python3
"""Contoh karakter gaya gambar acuan (belum dipakai game). Jalankan dari akar proyek.
Sel 96x96 (detail 2x), kaki di baris 88, baris = 8 arah (0=timur, searah jarum jam), kolom = 8 frame (0 = diam)."""
import math
from PIL import Image, ImageDraw

N, FOOT, INK = 96, 87, (34, 20, 18, 255)
L = (-.5, -.62, .6)

def ramp(s):
    c = tuple(int(s[i:i+2], 16) for i in (0, 2, 4))
    mix = lambda t, f: tuple(round(a + (b-a)*f) for a, b in zip(c, t)) + (255,)
    return [mix((30, 12, 26), .58), mix((45, 18, 34), .32), c+(255,), mix((255, 224, 170), .22), mix((255, 244, 214), .48)]

SKIN, STEEL, RED, GREEN = ramp('d09060'), ramp('96949a'), ramp('b02a20'), ramp('778232')
LEATHER, BOOT, BLACKHAIR, TEAL = ramp('7a4626'), ramp('5c321e'), ramp('38363a'), ramp('2a4652')
GOLD, PANTS = ramp('c89a3c'), ramp('6a4a34')

# serangan: (tangan kanan f,r,z), arah bilah (f,r,z), badan condong
ATK = (((3,9,15), (.5,0,.85), 0), ((-1,10,22), (-.3,.2,.93), -1), ((-3,9,29), (-.85,.1,.5), -1.5),
       ((8,6,22), (.95,-.1,.3), 2.5), ((8,0,13), (.75,-.55,-.35), 3), ((5,7,13), (.75,-.1,.6), 1))
PAD = 24   # ruang tambahan untuk pedang: sel serangan 144x144, kaki di baris 111

# NPC: nama -> dict(base, top, hair, rok, topi, extra); diisi oleh make_sample_npc.py
NPC = {}

def unit(v):
    n = math.hypot(*v); return tuple(c/n for c in v)

def render(d, fr, look, atk=None, info=None, menu=None):
    # info: bila diisi dict, diberi {(x,y): (kedalaman, warna, bagian, ramp)} untuk tools/make_chars_game.py.
    pad = 0 if atk is None else PAD
    W = N + 2*pad
    kf = None if atk is None else ATK[atk]
    lean = kf[2] if kf else 0
    if kf: fr = 0
    a = d*math.pi/4; ca, sa = math.cos(a), math.sin(a)
    balls = []
    def ball(f, r, z, rad, t, part):
        if not part.startswith(('leg', 'boot')): f += lean*max(0, z-12)/12
        balls.append((2*f, 2*r, 2*z, 2*rad, t, part))
    def limb(p, q, r0, r1, t, part):
        n = int(math.dist(p, q)*4)+2
        for i in range(n):
            k = i/(n-1); ball(*(u+(v-u)*k for u, v in zip(p, q)), r0+(r1-r0)*k, t, part)
    ph = fr/8*math.tau; s = math.sin(ph); c = math.cos(ph)
    bob = abs(s)*1.1
    if menu: bob = menu['bob']   # pose diam untuk boneka menu (make_villagers_doll.py)
    spec = NPC.get(look, {})
    base = spec.get('base', look)
    guard, woman = base == 'penjaga', base == 'wanita'
    hands = {}
    wide = 1.0 if not woman else .85
    top = spec.get('top') or {'penjaga': STEEL, 'pria': RED, 'wanita': GREEN}[base]
    for side in (-1, 1):
        step = s*side*4.2; lift = max(0, c*side)*2.6 if fr else 0
        if kf: step, lift = -side*(1.5 + abs(lean)*.8), 0   # kuda-kuda, kaki kiri di depan
        hip, foot = (0, side*3*wide, 13+bob), (step, side*3.5*wide, 2+lift)
        knee = (step*.5+.6, side*3.3*wide, 7.5+lift*.6+bob*.5)
        leg = STEEL if guard else SKIN if woman else PANTS
        limb(hip, knee, 2.5, 2.2, leg, 'leg%d' % side)
        limb(knee, foot, 2.1, 1.8, leg, 'leg%d' % side)
        limb((step, side*3.5*wide, 4.5+lift), foot, 2.3, 2.3, STEEL if guard else BOOT, 'boot%d' % side)
        ball(step+1.6, side*3.5*wide, 1.6+lift, 2.1, STEEL if guard else BOOT, 'boot%d' % side)
        sh = (0, side*7.2*wide, 23+bob)
        el = (-step*.4, side*8.8*wide, 18+bob)
        hand = (-step*.85+1, side*8.8*wide, 13.5+bob)
        if kf and side == 1:
            hand = kf[0]
            el = ((sh[0]+hand[0])/2 - 1, (sh[1]+hand[1])/2 + 1.8, (sh[2]+hand[2])/2 - 1.5)
        if menu: el, hand = menu['arm'](side, el, hand)
        limb(sh, el, 2.7*wide, 2.2*wide, RED if guard else top if not woman or spec.get('lengan') else SKIN, 'arm%d' % side)
        limb(el, hand, 2.1*wide, 1.8*wide, SKIN, 'arm%d' % side)
        hf, hr_, hz = hands[side] = hand
        nm = 'hand%d' % side
        for dr_ in (-.8, .8):                                   # punggung tangan, kotak
            limb((hf-.3, hr_+dr_*wide, hz+.9), (hf-.2, hr_+dr_*wide, hz-1.5), 1.25*wide, 1.25*wide, SKIN, nm)
        for n_, dz_ in enumerate((.5, -.8, -2.1)):              # jari terlipat
            limb((hf+1.1, hr_-1.2*wide, hz+dz_), (hf+1.1, hr_+1.2*wide, hz+dz_), .75*wide, .75*wide, SKIN, nm+'jari%d' % n_)
        limb((hf+.6, hr_-side*1.3*wide, hz+1.1), (hf+2.2, hr_-side*.2*wide, hz-.3), .8*wide, .7*wide, SKIN, nm+'jempol')
        if kf and side == 1 and not (menu and menu.get('polos')):   # pedang
            u = unit(kf[1]); at = lambda k: tuple(h_ + c_*k for h_, c_ in zip(hand, u))
            limb(at(-2.6), at(1.8), .8, .8, LEATHER, 'grip')
            ball(*at(-3), 1.2, GOLD, 'pommel')
            q = unit((-u[2], .001, u[0]))
            limb(tuple(a_-2.6*b_ for a_, b_ in zip(at(2.2), q)), tuple(a_+2.6*b_ for a_, b_ in zip(at(2.2), q)), .8, .8, GOLD, 'guard_')
            limb(at(3), at(13), 1.15, 1, STEEL, 'blade'); limb(at(13), at(15.5), 1, .35, STEEL, 'blade')
        ball(0, side*6.4*wide, 23.6+bob, 3.5 if guard else 2.9*wide, top, 'pad%d' % side)
    for r in (-3, 0, 3):   # dada lebar, pinggang lebih ramping
        limb((0, r*.6*wide, 15+bob), (.3, r*wide, 22.5+bob), 3.2*wide, 3.8*wide, top, 'body')
        for f in (-2, 2):
            limb((f, r*.4*wide, 15+bob), (f*1.1, r*.6*wide, 22+bob), 3*wide, 3.5*wide, top, 'body')
    limb((0, -3.4*wide, 14.5+bob), (0, 3.4*wide, 14.5+bob), 3.2, 3.2, LEATHER, 'belt')
    for f in (-3, 3): limb((f, -2.8*wide, 14.5+bob), (f, 2.8*wide, 14.5+bob), 2.4, 2.4, LEATHER, 'belt')
    ball(5.6, 0, 14.8+bob, 1.2, GOLD, 'buckle')
    if guard:
        for r in (-1.6, 1.6): limb((4, r, 13+bob), (4.4, r, 9+bob), 1.8, 1.5, RED, 'flap')
    if guard or woman or base == 'pria':   # rok zirah / rok gaun / ujung tunik
        col = spec.get('rok') or (RED if guard else top)
        low = 9 if woman else 10
        for r in (-2.5, 0, 2.5):
            limb((0, r*wide, 13+bob), (0, r*1.35*wide, low+bob), 2.6, 3.3 if woman else 2.2, col, 'skirt')
            if woman:
                for f in (-2.2, 2.2): limb((f*.6, r*wide, 13+bob), (f*1.3, r*1.4, low+bob), 2.6, 3, col, 'skirt')
    if look == 'pria':   # tas selempang
        limb((-4.2, -5, 23+bob), (-4.6, 4, 16+bob), 1, 1, LEATHER, 'strap')
        ball(-4.5, 4.8, 14+bob, 3.1, LEATHER, 'bag')
    ball(.3, 0, 31+bob, 7, SKIN, 'head')
    before_hair = len(balls)
    if guard:
        ball(-.7, 0, 34.5+bob, 7.3, STEEL, 'helm')
        for r in (-1, 1): limb((0, r*6.2, 34+bob), (1, r*6, 29+bob), 2, 1.6, STEEL, 'helm')
        limb((5.2, -4, 34.5+bob), (5.2, 4, 34.5+bob), 1.2, 1.2, STEEL, 'brim')
    else:
        hair = spec.get('hair') or (TEAL if woman else BLACKHAIR)
        ball(-1.6, 0, 33.6+bob, 6.3, hair, 'hair')
        n = [0]
        def lock(pts, r0=2.1):
            n[0] += 1; name = 'hair%d' % n[0]
            limb(pts[0], pts[1], r0, r0*.9, hair, name)
            limb(pts[1], pts[2], r0*.9, .45, hair, name)
        crown = (-1.5, 0, 39.3+bob)
        # poni: banyak ujung tipis, panjang selang-seling
        for n_, r in enumerate((-5.2, -3.9, -2.6, -1.3, 0, 1.3, 2.6, 3.9, 5.2)):
            tz = (34.6, 36.2, 35, 36.6)[n_ % 4] - (1.4 if abs(r) > 4 else 0)
            lock((crown, (4.6, r*.85, 38+bob), (6.6, r + (-.7 if r < 0 else .7), tz+bob)), 1.25)
        # samping dan belakang
        # Versi game (info terisi): rambut samping lebih ke belakang agar wajah tampak dari samping.
        for n_, deg in enumerate(range(55, 310, 13) if info is None else range(86, 278, 13)):
            t = math.radians(deg); cf, sr = math.cos(t), math.sin(t); j = (0, 2, 1, 3)[n_ % 4]
            low = (20+j*1.6) if woman else (27.5+j*1.1)
            out = 7.5 + j*.35
            mid = (-1+cf*7.1, sr*7.3, 34.5+bob)
            tip = (-1+cf*(out if not woman else 6.8), sr*(out if not woman else 7.2), low+bob)
            lock((crown, mid, tip), 1.45)
        # helai mencuat di ubun-ubun
        lock((crown, (-2, -2.5, 40.6+bob), (-4.5, -6.5, 41+bob)), 1.1)
        lock((crown, (-3, 1.5, 40.4+bob), (-8.5, 3.5, 39+bob)), 1.1)

    if spec.get('topi'):   # rambut di atas garis topi disembunyikan
        balls[before_hair:] = [b for b in balls[before_hair:] if not (b[5].startswith('hair') and b[2] > 2*(34.5+bob))]
    if spec.get('botak'):
        balls[before_hair:] = []
    if 'extra' in spec: spec['extra'](ball, limb, bob, hands)

    def turn(f, r):   # kepala menengok
        y_ = menu['yaw'] if menu else 0
        return f*math.cos(y_) - r*math.sin(y_), f*math.sin(y_) + r*math.cos(y_)
    balls = [(*turn(b_[0], b_[1]), *b_[2:]) if b_[5] == 'head' or b_[5].startswith('hair') else b_ for b_ in balls]

    px = {}   # (i,j) -> (kedalaman, warna, bagian)
    for f, r, z, rad, tones, part in balls:
        x, y = f*ca - r*sa, f*sa + r*ca
        sx, sy, dz = 47.5+pad+x, FOOT + pad + y*.45 - z*.9, y*.85 + z*.5
        for j in range(int(sy-rad)-1, int(sy+rad)+2):
            for i in range(int(sx-rad)-1, int(sx+rad)+2):
                nx, ny = (i-sx)/rad, (j-sy)/rad
                q = 1 - nx*nx - ny*ny
                if q < 0 or not (0 <= i < W and 0 <= j < W): continue
                near = dz + math.sqrt(q)*rad
                if (i, j) in px and near <= px[i, j][0]: continue
                lit = nx*L[0] + ny*L[1] + math.sqrt(q)*L[2]
                k = 4 if lit > .92 else 3 if lit > .7 else 2 if lit > .3 else 1 if lit > -.05 else 0
                px[i, j] = (near, tones[k], part, tones)
    if info is not None: info.update(px)
    im = Image.new('RGBA', (W, W))
    near4 = ((1, 0), (-1, 0), (0, 1), (0, -1))
    for (i, j), (near, col, part, tones) in px.items():
        # garis pemisah di dalam badan: piksel tepat di belakang bagian lain digelapkan
        for u, v in near4:
            o = px.get((i+u, j+v))
            if o and o[2] != part and not (part.startswith('hair') and o[2].startswith('hair')) and o[0] > near + (1.2 if part.startswith('hair') else .3 if 'jari' in part else 3.2): col = tones[0]; break
        if 'jari' in part or 'jempol' in part:
            o = px.get((i, j-1))
            if o and o[2] != part and o[2].startswith(part[:4]) and ('jari' in o[2] or 'jempol' in o[2]): col = tones[1]
        if part.startswith('hair'):   # serat halus 1 px, mengalir dari ubun-ubun
            cx, cy = 47.5 + pad - 3*ca + 2*lean*2.2*ca, FOOT + pad - 3*sa*.45 - 2*(39.3+bob)*.9
            ang = math.atan2(i-cx, j-cy + 5)
            h = (math.sin(math.floor(ang*22)*91.7 + ((j + int(ang*14)) // 7)*37.3) * 43758.5) % 1
            t = -.55 if h < .3 else .5 if h > .76 else 0
            k = tones.index(col) if col in tones else 2
            other = tones[max(0, k-1)] if t < 0 else tones[min(4, k+1)]
            col = tuple(round(a + (b-a)*abs(t)) for a, b in zip(col, other))
        im.putpixel((i, j), col)
    for j in range(W):
        for i in range(W):
            if (i, j) not in px and any((i+u, j+v) in px for u, v in near4): im.putpixel((i, j), INK)
    # wajah: hanya digambar bila titiknya menghadap kamera dan tidak tertutup
    def face(f, r, z, cols):
        f += lean*max(0, z-12)/12
        f, r = turn(f, r)
        x, y = f*ca - r*sa, f*sa + r*ca
        if y < 1: return
        i, j = int(round(47.5+pad+2*x-.01)), int(round(FOOT + pad + 2*y*.45 - 2*z*.9))
        for u, v, col in cols:
            for a_ in (0, 1):
                for b_ in (0, 1):
                    q_ = (i+2*u+a_, j+2*v+b_)
                    if q_ in px and px[q_][2] == 'head': im.putpixel(q_, col)
    for r in () if menu and menu['blink'] else (-2.5, 2.5):
        face(6.6, r, 30.8+bob, ((0, -2, SKIN[0]), (-1 if r*sa > 0 else 1, -2, SKIN[0]), (0, -1, INK), (0, 0, INK), (-1 if r*sa > 0 else 1, -1, SKIN[4]), (-1 if r*sa > 0 else 1, 0, SKIN[4])))
    face(6.8, 0, 27+bob, ((0, 0, SKIN[0]), (1, 0, SKIN[0])))
    if atk in (3, 4) and not (menu and menu.get('polos')):   # jejak tebasan di belakang karakter
        (h0, u0, l0), (h1, u1, l1) = ATK[atk-1], ATK[atk]
        def pt(t, k):
            h_ = [a_+(b_-a_)*t for a_, b_ in zip(h0, h1)]
            u = unit([a_+(b_-a_)*t for a_, b_ in zip(u0, u1)])
            f, r, z = (a_+b_*k for a_, b_ in zip(h_, u))
            f += (l0+(l1-l0)*t)*max(0, z-12)/12
            x, y = f*ca - r*sa, f*sa + r*ca
            return (47.5+pad+2*x, FOOT+pad+2*y*.45-2*z*.9)
        fx = Image.new('RGBA', (W, W)); g = ImageDraw.Draw(fx)
        for n in range(10):
            a_, b_ = n/10, (n+1)/10
            g.polygon([pt(a_, 15.5-7*a_), pt(a_, 15.5), pt(b_, 15.5), pt(b_, 15.5-7*b_)], fill=(255, 244, 214, int((40+150*a_)*(1 if atk == 3 else .55))))
        fx.alpha_composite(im); im = fx
    return im

def attack_sheet(look):
    W = N + 2*PAD
    s = Image.new('RGBA', (W*len(ATK), W*8))
    for d in range(8):
        for f in range(len(ATK)): s.paste(render(d, 0, look, f), (f*W, d*W))
    return s

def attack_preview():
    W = N + 2*PAD
    POS = ((2,1),(2,2),(1,2),(0,2),(0,1),(0,0),(1,0),(2,0))
    frames = []
    for f in range(len(ATK)):
        g = Image.new('RGBA', (W*9+16, W*3), (176, 156, 100, 255))
        for n, k in enumerate(LOOKS):
            for d, (x, y) in enumerate(POS): g.alpha_composite(render(d, 0, k, f), (n*(W*3+8)+x*W, y*W))
        frames.append(g.convert('RGB'))
    frames[0].save('contoh/karakter_serang.gif', save_all=True, append_images=frames[1:], duration=[180, 120, 160, 60, 90, 140], loop=0)
    strip = Image.new('RGBA', (W*len(ATK), W*3), (176, 156, 100, 255))
    for row, k in enumerate(LOOKS):
        for f in range(len(ATK)): strip.alpha_composite(render(1, 0, k, f), (f*W, row*W))
    strip.resize((strip.width*2, strip.height*2), Image.NEAREST).save('contoh/karakter_serang_frame.png')

def sheet(look):
    s = Image.new('RGBA', (N*8, N*8))
    for d in range(8):
        for f in range(8): s.paste(render(d, f, look), (f*N, d*N))
    return s

LOOKS = ('penjaga', 'pria', 'wanita')
if __name__ == '__main__':
    for k in LOOKS:
        sheet(k).save('contoh/karakter_%s.png' % k)
        attack_sheet(k).save('contoh/karakter_%s_serang.png' % k)
    attack_preview()
    bg = (176, 156, 100, 255)
    cmp = Image.new('RGBA', (N*8, N*3), bg)
    for row, k in enumerate(LOOKS):
        for d in range(8): cmp.alpha_composite(render(d, 0, k), (d*N, row*N))
    cmp.resize((N*8*2, N*3*2), Image.NEAREST).save('contoh/karakter_8arah.png')
    POS = ((2,1),(2,2),(1,2),(0,2),(0,1),(0,0),(1,0),(2,0))
    gif = []
    for f in range(8):
        g = Image.new('RGBA', (N*9+16, N*3), bg)
        for n, k in enumerate(LOOKS):
            for d, (x, y) in enumerate(POS): g.alpha_composite(render(d, f, k), (n*(N*3+8)+x*N, y*N))
        gif.append(g.resize((g.width*2, g.height*2), Image.NEAREST).convert('RGB'))
    gif[0].save('contoh/karakter_jalan.gif', save_all=True, append_images=gif[1:], duration=100, loop=0)
