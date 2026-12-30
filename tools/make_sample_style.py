#!/usr/bin/env python3
"""Contoh gaya Tahap 0 (tidak dipakai game). Jalankan dari akar proyek:
python3 tools/make_sample_style.py  ->  contoh/contoh_tahap0_v8.png, karakter_jalan.png/.gif
referensi/ hanya dibaca."""
import math, random
from make_sample_chars import render
import make_sample_npc   # mendaftarkan NPC
from PIL import Image, ImageDraw, ImageChops, ImageFilter

random.seed(11)
def h(s): return tuple(int(s[i:i+2], 16) for i in (0, 2, 4)) + (255,)
def pal(s): return [h(c) for c in s.split()]
INK = h('20140a')
GRASS = pal('416a32 5a7c36 6f8d3b 82913f 95a14a a3ad52 bcc063')
PATH  = pal('8a8050 9a925a baaf6f bba563 cbb976 ddcb83 e8dc9c')
LEAF  = pal('15261f 1b2f29 2c472c 416a32 5f8a36 8fae45')
OLIVE = pal('1f2a18 33421f 4d5c26 6b7a2e 8b9238 bcb450')
DEEP  = pal('101f1e 17302c 23463a 2f5c40 477844 6d9a4c')
WOOD  = pal('412e19 5d4123 824d26 a87139 b79150 d4ae6a')
ROOF  = pal('5a2418 8a3a22 ad5030 c96a3a e08c50 efaa68')
STONE = pal('4a4636 70633a 8f8a6c b8b090 dcd4b0')
PLAS  = pal('a8905c c4ad72 ddcb83 eee0a8')
W, H = 480, 300
im = Image.new('RGBA', (W, H), GRASS[3])
d = ImageDraw.Draw(im)

# ---------------- tanah ----------------
def noise(sc):
    n = Image.new('L', (W//sc+2, H//sc+2))
    n.putdata([random.randrange(256) for _ in range(n.width*n.height)])
    return n.resize((n.width*sc, n.height*sc), Image.BICUBIC).crop((0, 0, W, H))

def seg(x, y, a, b):
    (ax, ay), (bx, by) = a, b
    t = max(0, min(1, ((x-ax)*(bx-ax)+(y-ay)*(by-ay))/((bx-ax)**2+(by-ay)**2)))
    return math.hypot(x-ax-(bx-ax)*t, y-ay-(by-ay)*t)

ROADS = [((-20,155),(100,163),19), ((100,163),(230,154),19), ((230,154),(500,166),19),
         ((128,158),(124,116),11), ((200,152),(214,112),15)]
big, mid, e1, e2, dn = noise(30), noise(8), noise(9), noise(3), noise(13)
mask = [[min(seg(x,y,a,b)-r for a,b,r in ROADS) + (e1.getpixel((x,y))-128)/20 + (e2.getpixel((x,y))-128)/40
         for x in range(W)] for y in range(H)]
def m(x, y): return mask[max(0,min(H-1,y))][max(0,min(W-1,x))]
for y in range(H):
    for x in range(W):
        if m(x,y) < 0:
            v = dn.getpixel((x,y)) + random.randint(-7,7)
            c = PATH[3] if v < 100 else PATH[4] if v < 165 else PATH[5]
            if m(x,y-1) >= 0 or m(x,y-2) >= 0: c = PATH[1]          # bayangan bibir rumput
            elif m(x,y-3) >= 0 or m(x-2,y) >= 0: c = PATH[2]
            elif m(x,y+2) >= 0: c = PATH[6]                          # bibir bawah terkena cahaya
        else:
            v = big.getpixel((x,y))*.7 + mid.getpixel((x,y))*.3
            c = GRASS[2] if v < 95 else GRASS[3] if v < 160 else GRASS[4]
            if m(x,y) < 1.2: c = GRASS[1] if m(x,y+1) < 0 else GRASS[5]
        d.point((x,y), c)

def scatter(n, test, fn):
    done = tries = 0
    while done < n and tries < n*30:
        tries += 1
        x, y = random.randrange(W), random.randrange(H)
        if test(m(x,y)): fn(x, y); done += 1

def blades(x, y):
    dark = random.choice(GRASS[1:3])
    d.point([(x-2,y-2),(x-1,y-1),(x,y),(x,y-1),(x,y-3),(x+1,y-1),(x+2,y-2)], dark)
    d.point([(x-2,y-3),(x,y-4),(x+2,y-3)], GRASS[5])
def clover(x, y):
    for dx,dy in ((-2,0),(2,0),(0,-2)):
        d.rectangle((x+dx,y+dy,x+dx+1,y+dy+1), fill=GRASS[1]); d.point((x+dx,y+dy), GRASS[5])
def flower(x, y):
    c = random.choice(pal('f2eccd e8c14a d98aa0'))
    for i in range(random.randint(2,4)):
        fx, fy = x+random.randint(-4,4), y+random.randint(-3,3)
        d.point((fx,fy+1), GRASS[0]); d.point([(fx-1,fy),(fx+1,fy),(fx,fy-1)], c); d.point((fx,fy), h('b86a28'))
def fringe(x, y):   # rumput menjorok ke jalan
    for dx in range(-2,3):
        l = random.randint(1,4); d.line((x+dx,y,x+dx,y+l), GRASS[random.choice((2,3,4))]); d.point((x+dx,y+l+1), PATH[1])
def pebble(x, y):
    r = random.randint(1,2)
    d.ellipse((x-r-1,y-r+1,x+r+1,y+r), fill=STONE[2]); d.line((x-r,y-r+1,x+r-1,y-r+1), STONE[4]); d.line((x-r,y+r+1,x+r+1,y+r+1), PATH[1])
def slab(x, y):
    w, hh = random.randint(6,10), random.randint(4,5)
    pts = [(x+1,y),(x+w-2,y),(x+w,y+2),(x+w-1,y+hh),(x+2,y+hh),(x,y+2)]
    d.polygon(pts, fill=random.choice((PATH[4],PATH[5])), outline=PATH[2]); d.line((x+2,y+1,x+w-3,y+1), PATH[6])
def speck(x, y): d.point([(x,y),(x+1,y)], random.choice((PATH[2],PATH[6])))
def crack(x, y):
    for i in range(random.randint(3,7)):
        d.point((x,y), PATH[2]); x += 1; y += random.choice((-1,0,0,1))

scatter(430, lambda v: v > 3, blades)
scatter(38, lambda v: v > 6, clover)
scatter(20, lambda v: v > 8, flower)
scatter(260, lambda v: v < -4, speck)
scatter(20, lambda v: v < -8, crack)
scatter(34, lambda v: -16 < v < -7, slab)
scatter(120, lambda v: -5 < v < -2, pebble)
for y in range(1,H-6):
    for x in range(3,W-3,3):
        if m(x,y) >= 0 and m(x,y+1) < 0 and random.random() < .55: fringe(x,y)

# ---------------- alat objek ----------------
def layer():
    l = Image.new('RGBA', (W,H)); return l, ImageDraw.Draw(l)

def shadow(x, y, rx, ry, a=80):
    s, g = layer()
    g.ellipse((x-rx,y-ry,x+rx,y+ry), fill=(25,40,35,a))
    g.ellipse((x-rx*.65,y-ry*.65,x+rx*.65,y+ry*.65), fill=(25,40,35,a+30))
    im.alpha_composite(s)

def stamp(l, ink=INK):
    """Tempel objek dengan outline luar 1 px."""
    a = l.getchannel('A').point(lambda v: 255 if v else 0)
    ring = ImageChops.subtract(a.filter(ImageFilter.MaxFilter(3)), a)
    im.paste(Image.new('RGBA',(W,H),ink), (0,0), ring)
    im.alpha_composite(l)

# ---------------- pohon ----------------
CLUMP = ["..hh...", ".hhmm..", "hmmmmm.", "mmhmmmd", ".mmmmdd", "..dmdd.", "...d..."]
def clumps(g, blobs, p, step=4):
    x0 = int(min(c[0]-c[2] for c in blobs)); x1 = int(max(c[0]+c[2] for c in blobs))
    y0 = int(min(c[1]-c[3] for c in blobs)); y1 = int(max(c[1]+c[3] for c in blobs))
    inside = lambda x,y,s: any(((x-a)/(rx*s))**2+((y-b)/(ry*s))**2 <= 1 for a,b,rx,ry in blobs)
    for y in range(y0,y1+1):
        for x in range(x0,x1+1):
            if inside(x,y,.86): g.point((x,y), p[1])
    for row,y in enumerate(range(y0,y1+1,step)):
        for x in range(x0+(row%2)*2, x1+1, step+1):
            px, py = x+random.randint(-1,1), y+random.randint(-1,1)
            if not inside(px,py,.98): continue
            # terang dari gumpalan terdekat + posisi di seluruh tajuk
            a,b,rx,ry = min(blobs, key=lambda c: ((px-c[0])/c[2])**2+((py-c[1])/c[3])**2)
            lit = -(px-a)/rx*.6 - (py-b)/ry*.9 - (py-(y0+y1)/2)/(y1-y0)*.9 + random.uniform(-.25,.25)
            k = 4 if lit > .85 else 3 if lit > .05 else 2 if lit > -.7 else 1
            tone = {'h':p[min(k+1,5)], 'm':p[k], 'd':p[k-1]}
            for j,r in enumerate(CLUMP):
                for i,c in enumerate(r):
                    if c in tone: g.point((px-3+i,py-3+j), tone[c])

def trunk(g, x, y, th):
    g.polygon([(x-7,y),(x-3,y-4),(x-3,y-th),(x+3,y-th),(x+3,y-4),(x+8,y),(x+2,y-1),(x,y+1),(x-2,y-1)], fill=WOOD[1])
    g.line((x-2,y-th,x-2,y-3), WOOD[3]); g.line((x+2,y-th,x+2,y-3), WOOD[0])
    for yy in range(y-th+3, y-4, 4): g.line((x,yy,x,yy+1), WOOD[0])

def tree(x, y, kind):
    r = random.Random(x*977 + y)          # bentuk unik tapi tetap sama tiap dijalankan
    sc, sx = r.uniform(.82,1.14), r.choice((-1,1))
    shadow(x+5, y-1, int((22 if kind != 'cemara' else 13)*sc), 6)
    base = {'cemara':(DEEP,10,[(0,-20,11,12),(0,-33,9,13),(0,-46,7,11),(0,-56,3,7)]),
            'lonjong':(LEAF,16,[(0,-30,18,17),(-2,-44,16,15),(2,-55,11,10)]),
            'lebar':(OLIVE,18,[(-13,-28,14,12),(13,-30,15,13),(0,-41,19,15),(1,-24,14,10)]),
            'gelap':(DEEP,15,[(2,-28,19,15),(6,-44,13,12),(-9,-37,11,11)])}
    p, th, blobs = base[kind]
    j = 1 if kind == 'cemara' else 4
    new = [(x+sx*dx*sc+r.randint(-j,j), y+dy*sc+r.randint(-j,j), rx*sc*r.uniform(.85,1.15), ry*sc*r.uniform(.85,1.15)) for dx,dy,rx,ry in blobs]
    if kind != 'cemara':
        for _ in range(r.randint(1,3)):   # gerombol tambahan di pinggir tajuk
            new.append((x+r.choice((-1,1))*r.randint(10,17)*sc, y-r.randint(24,48)*sc, r.randint(6,9), r.randint(5,8)))
    warm = r.choice(((0,0,0),(9,7,-4),(-6,0,7),(5,-3,-3)))
    p = [p[0]] + [tuple(max(0,min(255,c+w)) for c,w in zip(col[:3],warm))+(255,) for col in p[1:]]
    l,g = layer()
    trunk(g,x,y,int(th*sc)+2)
    clumps(g, new, p, 3 if kind == 'cemara' else r.choice((4,4,3)))
    stamp(l)

def hedge(x, y, n=2):
    for i in range(n):
        ox = x+i*26
        shadow(ox+14, y+1, 15, 4)
        l,g = layer()
        g.rectangle((ox,y-6,ox+24,y), fill=STONE[2]); g.line((ox,y-6,ox+24,y-6), STONE[4]); g.line((ox,y,ox+24,y), STONE[1])
        for bx in (ox+8,ox+16): g.line((bx,y-5,bx,y-1), STONE[1])
        stamp(l)
        l,g = layer(); clumps(g, [(ox+6,y-10,6,5),(ox+13,y-11,7,6),(ox+19,y-10,6,5)], LEAF, 3); stamp(l)

# ---------------- bangunan ----------------
def tiles(pts, p, split):
    r,g = layer()
    ys = [q[1] for q in pts]; xs = [q[0] for q in pts]
    for j,yy in enumerate(range(min(ys), max(ys)+1, 5)):
        for xx in range(min(xs)-6+(j%2)*3, max(xs)+6, 6):
            k = (3 if xx < split else 2) + (random.random() < .12) - (random.random() < .1)
            g.rectangle((xx,yy,xx+5,yy+4), fill=p[k]); g.line((xx,yy,xx,yy+3), p[k-1]); g.line((xx+2,yy,xx+2,yy+2), p[k+1])
            g.line((xx+1,yy+4,xx+4,yy+4), p[0]); g.point([(xx,yy+3),(xx+5,yy+3)], p[1])
    msk = Image.new('L',(W,H)); ImageDraw.Draw(msk).polygon(pts, fill=255)
    out = Image.new('RGBA',(W,H)); out.paste(r,(0,0),msk); return out

def stones(g, x0, y0, x1, y1):
    g.rectangle((x0,y0,x1,y1), fill=STONE[1])
    for j,yy in enumerate(range(y0,y1,5)):
        x = x0 - (j%2)*4
        while x < x1:
            w = random.randint(6,10); a,b = max(x,x0), min(x+w-1,x1)
            if b-a > 1:
                c = random.choice((2,2,3))
                g.rectangle((a,yy,b,min(yy+3,y1)), fill=STONE[c]); g.line((a,yy,b-1,yy), STONE[c+1])
            x += w

def window(g, x, y):
    g.rectangle((x,y,x+10,y+11), fill=WOOD[0]); g.rectangle((x+2,y+2,x+8,y+9), fill=h('2e4a52'))
    g.line((x+3,y+7,x+7,y+3), h('7fa8a8')); g.line((x+5,y+2,x+5,y+9), WOOD[4]); g.line((x+2,y+5,x+8,y+5), WOOD[4])
    for sx in (x-4,x+11):
        g.rectangle((sx,y,sx+3,y+11), fill=WOOD[3]); g.line((sx+1,y+1,sx+1,y+10), WOOD[4])
        for yy in (y+3,y+8): g.line((sx,yy,sx+3,yy), WOOD[1])
    g.rectangle((x-1,y+13,x+11,y+16), fill=WOOD[2])
    for i in range(x, x+11, 2):
        g.point([(i,y+12),(i+1,y+11)], LEAF[4]); g.point((i,y+11), h(random.choice(('c0392b','e8c14a','f2eccd'))))

def house(x, y):   # x,y = tengah depan alas rumah utama
    shadow(x+22, y-1, 76, 9, 70)
    # sayap gudang beratap papan
    l,g = layer()
    g.rectangle((x+40,y-32,x+72,y-4), fill=WOOD[2])
    for bx in range(x+40,x+73,5): g.line((bx,y-32,bx,y-4), WOOD[1]); g.line((bx+1,y-32,bx+1,y-4), WOOD[3])
    g.rectangle((x+49,y-27,x+65,y-4), fill=WOOD[0]); g.rectangle((x+51,y-25,x+63,y-4), fill=INK)
    g.rectangle((x+39,y-4,x+73,y-1), fill=STONE[2])
    g.polygon([(x+36,y-56),(x+72,y-56),(x+78,y-31),(x+36,y-31)], fill=WOOD[3])
    for i,bx in enumerate(range(x+37,x+78,6)):
        g.line((bx,y-55,bx+3,y-32), WOOD[1]); g.line((bx+1,y-55,bx+4,y-32), WOOD[4])
    g.rectangle((x+36,y-58,x+73,y-55), fill=WOOD[4]); g.rectangle((x+36,y-31,x+79,y-29), fill=WOOD[0])
    stamp(l)
    # dinding utama
    l,g = layer()
    g.rectangle((x-42,y-42,x+40,y), fill=PLAS[2])
    g.rectangle((x+28,y-42,x+40,y), fill=PLAS[1])
    for _ in range(90):
        px,py = random.randint(x-40,x+38), random.randint(y-38,y-14); g.point([(px,py),(px+1,py)], random.choice((PLAS[1],PLAS[3])))
    g.rectangle((x-42,y-42,x+40,y-38), fill=PLAS[0])
    stones(g, x-42, y-11, x+40, y)
    for bx in (x-42,x+37):
        g.rectangle((bx,y-42,bx+3,y), fill=WOOD[1]); g.line((bx+1,y-41,bx+1,y-1), WOOD[3])
    # pintu lengkung berbingkai batu
    cx = x-4
    g.pieslice((cx-14,y-40,cx+14,y-12),180,360, fill=STONE[3]); g.rectangle((cx-14,y-26,cx+14,y), fill=STONE[3])
    for a in range(200,341,28):
        r = math.radians(a); g.line((cx+10*math.cos(r),y-26+10*math.sin(r),cx+14*math.cos(r),y-26+14*math.sin(r)), STONE[1])
    for yy in (y-21,y-14,y-7): g.line((cx-14,yy,cx-10,yy), STONE[1]); g.line((cx+10,yy,cx+14,yy), STONE[1])
    g.pieslice((cx-10,y-36,cx+10,y-16),180,360, fill=WOOD[0]); g.rectangle((cx-10,y-26,cx+10,y), fill=WOOD[0])
    g.pieslice((cx-8,y-34,cx+8,y-18),180,360, fill=INK); g.rectangle((cx-8,y-26,cx+8,y), fill=INK)
    g.polygon([(cx+1,y-32),(cx+8,y-28),(cx+8,y),(cx+1,y-2)], fill=WOOD[2]); g.line((cx+4,y-29,cx+4,y-3), WOOD[1]); g.point((cx+3,y-15), h('e8c14a'))
    g.rectangle((cx-16,y,cx+16,y+2), fill=STONE[3]); g.line((cx-16,y,cx+16,y), STONE[4])
    window(g, x-32, y-31); window(g, x+19, y-31)
    g.rectangle((x+10,y-25,x+13,y-19), fill=h('ffd96a')); g.rectangle((x+9,y-27,x+14,y-26), fill=WOOD[0]); g.line((x+10,y-18,x+13,y-18), WOOD[0])
    stamp(l)
    # atap utama
    pts = [(x-52,y-38),(x-38,y-84),(x+36,y-84),(x+50,y-38)]
    l = tiles(pts, ROOF, x+14); g = ImageDraw.Draw(l)
    g.line([pts[0],pts[1]], ROOF[5], 2); g.line([pts[2],pts[3]], ROOF[1], 3)
    g.rectangle((x-39,y-87,x+37,y-83), fill=ROOF[3])
    for bx in range(x-39,x+37,7): g.line((bx,y-87,bx,y-83), ROOF[1]); g.line((bx+1,y-86,bx+4,y-86), ROOF[5])
    g.rectangle((x-52,y-38,x+50,y-36), fill=WOOD[1]); g.line((x-52,y-38,x+50,y-38), WOOD[4])
    stamp(l)
    s,g = layer(); g.rectangle((x-41,y-35,x+39,y-33), fill=(30,20,10,90)); im.alpha_composite(s)
    # atap pelana depan dengan jendela bulat
    l,g = layer()
    g.polygon([(cx-18,y-48),(cx,y-66),(cx+18,y-48)], fill=PLAS[2])
    g.ellipse((cx-5,y-59,cx+5,y-49), fill=STONE[3]); g.ellipse((cx-3,y-57,cx+3,y-51), fill=INK)
    g.polygon([(cx-25,y-45),(cx,y-70),(cx,y-63),(cx-19,y-44)], fill=ROOF[3])
    g.polygon([(cx+25,y-45),(cx,y-70),(cx,y-63),(cx+19,y-44)], fill=ROOF[2])
    for t in range(3,22,5):
        g.line((cx-t-4,y-66+t,cx-t,y-63+t), ROOF[1]); g.line((cx+t+4,y-66+t,cx+t,y-63+t), ROOF[0])
    g.line((cx-25,y-45,cx,y-70), ROOF[5]); g.rectangle((cx-18,y-47,cx+18,y-45), fill=WOOD[1])
    stamp(l)
    # cerobong batu
    l,g = layer(); stones(g, x+17, y-102, x+28, y-76)
    g.rectangle((x+15,y-105,x+30,y-101), fill=STONE[3]); g.line((x+15,y-105,x+30,y-105), STONE[4]); g.rectangle((x+18,y-104,x+27,y-103), fill=INK)
    stamp(l)
    for i,(dx,dy,r) in enumerate(((25,-112,4),(30,-119,5),(37,-125,4))):
        s,g = layer(); g.ellipse((x+dx-r,y+dy-r,x+dx+r,y+dy+r), fill=(235,232,210,150-i*35)); im.alpha_composite(s)

def barrel(x, y):
    shadow(x+3, y, 9, 3)
    l,g = layer()
    g.polygon([(x-5,y-15),(x+5,y-15),(x+7,y-10),(x+7,y-5),(x+5,y),(x-5,y),(x-7,y-5),(x-7,y-10)], fill=WOOD[2])
    g.line((x-4,y-14,x-4,y-1), WOOD[4]); g.line((x,y-14,x,y-1), WOOD[1]); g.line((x+4,y-14,x+4,y-1), WOOD[1])
    for yy in (y-11,y-4): g.line((x-7,yy,x+7,yy), STONE[0]); g.line((x-5,yy-1,x-2,yy-1), STONE[3])
    g.ellipse((x-5,y-18,x+5,y-12), fill=WOOD[4]); g.line((x-3,y-15,x+3,y-15), WOOD[2])
    stamp(l)

def crate(x, y, s=13):
    shadow(x+s//2+3, y, s//2+4, 3)
    l,g = layer()
    g.rectangle((x,y-s,x+s,y), fill=WOOD[3]); g.rectangle((x,y-s-4,x+s,y-s), fill=WOOD[4])
    g.line((x,y-s,x+s,y-s), WOOD[1]); g.rectangle((x+1,y-s+1,x+s-1,y-1), outline=WOOD[1]); g.line((x+2,y-2,x+s-2,y-s+2), WOOD[1], 2)
    g.line((x+1,y-s-3,x+s-1,y-s-3), WOOD[5]); stamp(l)

def sack(x, y):
    shadow(x+2, y, 7, 2)
    l,g = layer()
    g.ellipse((x-6,y-11,x+6,y), fill=PATH[4]); g.polygon([(x-3,y-10),(x-4,y-15),(x,y-13),(x+4,y-15),(x+3,y-10)], fill=PATH[5])
    g.line((x-3,y-10,x+3,y-10), WOOD[0]); g.arc((x-4,y-10,x+5,y-1),0,110, fill=PATH[1]); g.line((x-3,y-8,x-4,y-5), PATH[6])
    stamp(l)

def stall(x, y):
    shadow(x+5, y, 30, 6)
    l,g = layer()
    for px in (x-24,x+22): g.rectangle((px,y-36,px+2,y), fill=WOOD[1]); g.line((px,y-35,px,y-1), WOOD[3])
    g.rectangle((x-22,y-34,x+22,y-16), fill=WOOD[0])
    for i in range(x-19,x+19,7):   # botol & guci di rak
        g.ellipse((i,y-27,i+4,y-21), fill=random.choice((h('a85a3a'),h('5a92a4'),STONE[3]))); g.line((i+2,y-29,i+2,y-27), STONE[4])
    g.rectangle((x-25,y-15,x+25,y-2), fill=WOOD[2])
    for px in range(x-19,x+25,6): g.line((px,y-12,px,y-3), WOOD[1])
    g.rectangle((x-27,y-20,x+27,y-14), fill=WOOD[4]); g.line((x-27,y-14,x+27,y-14), WOOD[1])
    for i,c in enumerate(('c0392b','e0a030','7fa83a','8a4a7a','d96a2a')):
        bx = x-25+i*10
        g.rectangle((bx,y-19,bx+9,y-16), fill=WOOD[1])
        for k,(dx,dy) in enumerate(((0,-20),(3,-21),(6,-20),(1,-23),(4,-24))):
            g.ellipse((bx+dx,y+dy,bx+dx+3,y+dy+3), fill=h(c), outline=WOOD[0]); g.point((bx+dx+1,y+dy+1), h('f4e8b0'))
    stamp(l)
    l,g = layer()
    for i in range(9):
        t = x-24+i*48//9; b = x-31+i*62//9
        cols = pal('5a92a4 7fb0bc') if i%2 == 0 else pal('ddd8b8 f4f0d8')
        g.polygon([(t,y-52),(x-24+(i+1)*48//9,y-52),(x-31+(i+1)*62//9,y-38),(b,y-38)], fill=cols[0])
        g.line((t+1,y-51,b+2,y-39), cols[1]); g.pieslice((b,y-42,x-31+(i+1)*62//9,y-34),0,180, fill=cols[0])
    g.line((x-31,y-38,x+31,y-38), h('35627a')); stamp(l)

def fence(x0, x1, y):
    s,g = layer(); g.rectangle((x0+3,y-2,x1+4,y+4), fill=(25,40,35,90)); im.alpha_composite(s)
    l,g = layer()
    for x in range(x0,x1,7):
        t = y-24-random.randint(0,3)
        g.polygon([(x,y),(x,t+4),(x+3,t),(x+5,t+4),(x+5,y)], fill=WOOD[2])
        g.line((x+1,t+4,x+1,y-1), WOOD[3]); g.line((x+4,t+4,x+4,y-1), WOOD[1]); g.point((x+3,t+2), WOOD[5]); g.line((x+3,y-14,x+3,y-11), WOOD[1])
    for yy in (y-18,y-7):
        g.rectangle((x0,yy,x1-2,yy+2), fill=WOOD[1]); g.line((x0,yy,x1-2,yy), WOOD[4])
        for x in range(x0+2,x1,7): g.point((x,yy+1), STONE[3])
    stamp(l)

HERO = (('b8743a','8a522a','5a341c'), ('5a92a4','3f7288','2c5064'))
TANI = (('5a4a40','3a302a','241c18'), ('c8644a','a84834','7a3026'))
PENJAGA = (('e8c878','c8a050','8a6a30'), ('8fae45','5f8a36','416a32'))
people = []
def person(x, y, look, way=2, fr=0, apron=False):
    shadow(x+1, y, 11, 4, 90)
    kind = look if isinstance(look, str) else 'penjaga' if look == PENJAGA else 'wanita' if look == TANI else 'pria'
    people.append((y, x, way, fr, kind, im.copy()))

# ---------------- rumah jerami, sumur, kincir air ----------------
def thatch(pts):
    r,g = layer()
    xs=[q[0] for q in pts]; ys=[q[1] for q in pts]
    g.rectangle((min(xs),min(ys),max(xs),max(ys)), fill=h('c99a35'))
    cols = pal('8a6420 b08428 d9ac40 ecc75a f6de80')
    for _ in range((max(xs)-min(xs))*(max(ys)-min(ys))//7):
        x=random.randint(min(xs),max(xs)); y=random.randint(min(ys),max(ys))
        g.line((x,y,x+random.randint(-1,1),y+random.randint(3,6)), random.choice(cols))
    for y in range(min(ys)+11, max(ys)-3, 11):   # lapisan jerami
        for x in range(min(xs),max(xs),2):
            j=random.randint(0,2); g.line((x,y+j,x+1,y+j), cols[0]); g.line((x,y+j+1,x+1,y+j+1), cols[4])
    m_=Image.new('L',(W,H)); md=ImageDraw.Draw(m_); md.polygon(pts, fill=255)
    bot=max(ys)
    for x in range(min(xs),max(xs),3): md.polygon([(x,bot-1),(x+1,bot+random.randint(2,5)),(x+2,bot-1)], fill=255)
    out=Image.new('RGBA',(W,H)); out.paste(r,(0,0),m_); return out

def planks(g, x0, y0, x1, y1):
    g.rectangle((x0,y0,x1,y1), fill=WOOD[2])
    for x in range(x0,x1,6): g.line((x,y0,x,y1), WOOD[1]); g.line((x+1,y0,x+1,y1), WOOD[3])

def hut(x, y, half=32):
    shadow(x+10, y-1, half+16, 7)
    l,g = layer()
    planks(g, x-half, y-30, x+half, y-5); stones(g, x-half, y-7, x+half, y)
    for bx in (x-half, x-2, x+half-3): g.rectangle((bx,y-30,bx+3,y), fill=WOOD[1]); g.line((bx+1,y-29,bx+1,y-1), WOOD[4])
    g.rectangle((x-half+9,y-22,x-half+22,y), fill=WOOD[0]); g.rectangle((x-half+11,y-20,x-half+20,y), fill=INK)
    g.rectangle((x+9,y-22,x+22,y-12), fill=WOOD[0]); g.rectangle((x+11,y-20,x+20,y-14), fill=h('2e4a52'))
    g.line((x+15,y-20,x+15,y-14), WOOD[4]); g.line((x+11,y-17,x+20,y-17), WOOD[4])
    stamp(l)
    l = thatch([(x-half-9,y-27),(x-half+5,y-60),(x+half-5,y-60),(x+half+9,y-27)]); g=ImageDraw.Draw(l)
    g.rectangle((x-half+4,y-63,x+half-4,y-59), fill=WOOD[2])
    for bx in range(x-half+7,x+half-6,9): g.line((bx,y-65,bx+4,y-57), WOOD[4]); g.line((bx+4,y-65,bx,y-57), WOOD[1])
    stamp(l)

def well(x, y):
    shadow(x+5, y, 20, 6)
    l,g = layer()
    for px in (x-13,x+11): g.rectangle((px,y-30,px+2,y-8), fill=WOOD[2])
    g.line((x-12,y-24,x+12,y-24), WOOD[1], 2); g.line((x,y-23,x,y-16), PATH[5])
    g.ellipse((x-15,y-15,x+15,y-3), fill=STONE[3]); g.ellipse((x-10,y-13,x+10,y-6), fill=h('1c3038'))
    stamp(l)
    l,g = layer()
    g.pieslice((x-15,y-12,x+15,y+2),0,180, fill=STONE[2]); stones(g, x-15, y-7, x+15, y-2)
    g.arc((x-15,y-15,x+15,y-3),0,180, fill=STONE[4], width=2)
    g.rectangle((x-4,y-18,x+3,y-12), fill=WOOD[3]); g.line((x-4,y-16,x+3,y-16), STONE[0])
    stamp(l)
    l = tiles([(x-20,y-28),(x-9,y-42),(x+9,y-42),(x+20,y-28)], ROOF, x+5); g=ImageDraw.Draw(l)
    g.rectangle((x-10,y-44,x+10,y-42), fill=ROOF[4]); g.line((x-20,y-28,x+20,y-28), WOOD[1], 2); stamp(l)

def pond(cx, cy, rx, ry):
    pts=[(cx+math.cos(a/20*math.tau)*rx*random.uniform(.9,1.1), cy+math.sin(a/20*math.tau)*ry*random.uniform(.9,1.1)) for a in range(20)]
    d.polygon(pts, fill=h('3f7288'), outline=h('2c5064'))
    d.line(pts[10:]+pts[:1], h('244050'), 3)
    for _ in range(45):
        x=cx+random.randint(-rx+9,rx-12); y=cy+random.randint(-ry+5,ry-5)
        d.line((x,y,x+random.randint(2,5),y), h(random.choice(('5a92a4','7fb0bc','35627a'))))
    for i in range(20):
        ax,ay=pts[i]; bx,by=pts[(i+1)%20]
        for t in (0,.5):
            x=int(ax+(bx-ax)*t); y=int(ay+(by-ay)*t)
            d.ellipse((x-4,y-3,x+4,y+2), fill=STONE[2], outline=STONE[0]); d.line((x-2,y-2,x+1,y-2), STONE[4])

def wheel(x, y, r=21):
    l,g = layer()
    for i in range(12):
        a=i/12*math.tau; ex,ey=x+math.cos(a)*r, y+math.sin(a)*r
        g.line((x,y,ex,ey), WOOD[2], 2); g.rectangle((ex-3,ey-3,ex+3,ey+3), fill=WOOD[3], outline=WOOD[0])
    g.ellipse((x-r,y-r,x+r,y+r), outline=WOOD[1], width=3); g.ellipse((x-r+1,y-r+1,x+r-1,y+r-1), outline=WOOD[4])
    g.ellipse((x-r//2,y-r//2,x+r//2,y+r//2), outline=WOOD[2], width=2); g.ellipse((x-4,y-4,x+4,y+4), fill=STONE[3], outline=INK)
    stamp(l)
    for _ in range(40):
        fx=x+random.randint(-r,r); fy=y+r+random.randint(-4,2); d.line((fx,fy,fx+1,fy), h(random.choice(('dce8e0','ffffff','7fb0bc'))))

# ---------------- susunan adegan (belakang ke depan) ----------------
tree(16,66,'lebar'); tree(46,46,'cemara'); tree(226,50,'gelap'); tree(262,40,'lonjong')
tree(356,58,'lebar'); tree(322,44,'gelap')
tree(30,124,'lonjong'); tree(470,70,'gelap'); tree(440,56,'lonjong'); tree(402,44,'lebar')
house(132,116)
barrel(76,120); barrel(91,125); sack(84,134)
crate(208,119); crate(224,121,11); crate(214,104,11)
stall(272,120)
sack(312,122); sack(322,126)
hut(392,122); barrel(437,125); tree(466,128,'lonjong')
hedge(8,143,2)
person(232,170, HERO)
for _n, (_x, _y) in {'elder':(104,140), 'blacksmith':(178,142), 'merchant':(272,143), 'farmer':(52,170),
        'captain':(150,170), 'tirta_lead':(322,152), 'tirta_trade':(316,190), 'karang_lead':(362,171),
        'karang_trade':(97,172), 'kota_lead':(190,194), 'kota_trade':(262,196)}.items():
    person(_x, _y, _n)
hedge(36,200,2); tree(106,226,'lebar'); tree(150,240,'cemara')
crate(182,208,12); barrel(203,210)
fence(226,372,224)
well(414,222); tree(462,212,'cemara')
pond(244,278,44,20)
hut(314,290,30); wheel(270,267)
sack(354,288); crate(362,292,11)
tree(16,244,'gelap'); tree(68,262,'lonjong'); tree(28,300,'lonjong'); tree(116,292,'lonjong'); tree(166,300,'gelap')
tree(404,290,'lebar'); tree(456,282,'gelap'); tree(478,306,'lebar')

# karakter berdetail 2x: latar diperbesar 2x, benda yang digambar sesudahnya tetap menutupi
hi = im.resize((W*2, H*2), Image.NEAREST)
for y, x, way, fr, kind, snap in sorted(people, key=lambda p: p[0]):
    box = (x-24, y-43, x+24, y+5)
    free = ImageChops.difference(snap.crop(box).convert('RGB'), im.crop(box).convert('RGB')).convert('L').point(lambda v: 255 if v == 0 else 0)
    sp = render(way, fr, kind)
    alpha = ImageChops.multiply(sp.getchannel('A'), free.resize((96, 96), Image.NEAREST))
    sp.putalpha(alpha)
    hi.alpha_composite(sp, ((x-24)*2, (y-43)*2))
big_im = hi.resize((W*6,H*6), Image.NEAREST).convert('RGB')
big_im.save('contoh/contoh_tahap0_v8.png')

