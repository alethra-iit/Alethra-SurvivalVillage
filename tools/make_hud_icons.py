#!/usr/bin/env python3
"""Ikon tombol aksi 24x24 -> assets/sprites/hud.png (satu baris), segaya items.png:
warna datar 2-3 nada, garis tepi 1 px, tanpa dithering. Ditampilkan 2x seperti
sprite dunia. Urutan sel = ICONS di scripts/hud.gd. Jalankan dari akar proyek."""
from PIL import Image, ImageDraw

N, OUT = 24, (38, 26, 30, 255)
def rgb(h): return tuple(int(h[i:i+2], 16) for i in (0, 2, 4)) + (255,)
def shade(c, f):  # sama dengan make_icons.py
    t = 255 if f > 0 else 0
    return tuple(round(v + (t - v) * abs(f)) for v in c[:3]) + (255,)
WOOD, METAL, SKIN = rgb("a9713f"), rgb("b8bcc6"), rgb("f0c090")
CREAM, GOLD, LEAF = rgb("eee6d2"), rgb("e6c04c"), rgb("5fae45")
RED, MEAT, BLUE = rgb("c65446"), rgb("b5623c"), rgb("6c9cc8")

def P(d, pts, c): d.polygon(pts, fill=c)
def E(d, box, c): d.ellipse(box, fill=c)
def L(d, pts, c, w=1): d.line(pts, fill=c, width=w)
def R(d, box, c): d.rectangle(box, fill=c)

def attack(d):  # pedang
    P(d, [(20,2),(21,3),(21,6),(10,17),(6,13),(17,2)], METAL)
    P(d, [(21,3),(21,6),(10,17),(8,15)], shade(METAL,-.22)); L(d, [(18,4),(9,13)], shade(METAL,.5))
    L(d, [(5,12),(11,18)], GOLD, 2)
    L(d, [(7,16),(4,19)], WOOD, 3); R(d, (2,19,4,21), GOLD)

def dodge(d):  # sepatu
    P(d, [(10,4),(16,4),(16,12),(21,15),(21,18),(10,18)], WOOD)
    R(d, (10,4,16,5), shade(WOOD,.3)); R(d, (10,19,21,20), shade(WOOD,-.4))
    L(d, [(11,7),(11,16)], shade(WOOD,.2)); P(d, [(16,12),(21,15),(21,18),(17,18)], shade(WOOD,-.18))
    for y, x in ((8,3),(12,1),(16,3)): L(d, [(x,y),(7,y)], CREAM)

def use(d):  # telapak meraih: tiga jari melengkung ke kiri, ibu jari di bawah
    hi, lo = shade(SKIN,.4), shade(SKIN,-.2)
    def limb(pts, c=SKIN):  # jari tebal 3 px berujung bulat
        L(d, pts, c, 3)
        for x, y in pts: R(d, (x-1,y,x+1,y), c); R(d, (x,y-1,x,y+1), c)
    limb([(13,8),(10,4),(6,4)]); limb([(12,10),(7,9),(3,11)])
    limb([(13,13),(8,14),(6,18)]); limb([(16,12),(18,16),(16,20)], lo)
    P(d, [(10,7),(16,6),(19,10),(17,14),(12,14)], SKIN)
    P(d, [(15,7),(19,3),(22,6),(19,10)], SKIN); L(d, [(22,7),(19,10)], lo)  # pergelangan
    for seg in ([(7,3),(10,3)], [(4,10),(7,8)], [(7,16),(8,13)], [(12,8),(14,10)]): L(d, seg, hi)
    L(d, [(13,13),(16,13)], lo)

def craft(d):  # palu dan landasan
    iron = rgb("787682")
    P(d, [(2,13),(20,13),(20,15),(16,17),(15,18),(18,21),(6,21),(9,18),(8,17),(5,16)], iron)
    R(d, (3,13,20,14), shade(iron,.35)); L(d, [(9,20),(16,20)], shade(iron,-.25))
    L(d, [(13,7),(20,2)], WOOD, 2)
    P(d, [(7,4),(10,2),(16,9),(13,11)], METAL); L(d, [(8,4),(13,10)], shade(METAL,.45))

def eat(d):  # daging, mengikuti ikon daging di tas
    L(d, [(14,14),(18,18)], CREAM, 3); E(d, (17,15,21,19), CREAM); E(d, (15,17,19,21), CREAM)
    E(d, (3,3,16,16), shade(MEAT,-.22)); E(d, (3,3,14,14), MEAT)
    E(d, (5,5,7,7), shade(MEAT,.4))
    L(d, [(7,12),(12,7)], shade(MEAT,-.3)); L(d, [(10,13),(13,10)], shade(MEAT,-.3))

def build(d):  # rumah dengan tanda tambah
    R(d, (5,10,17,20), WOOD); L(d, [(5,13),(17,13)], shade(WOOD,-.25)); L(d, [(5,17),(17,17)], shade(WOOD,-.25))
    P(d, [(2,11),(11,3),(20,11)], RED); P(d, [(11,3),(20,11),(16,11)], shade(RED,-.2))
    R(d, (8,14,11,20), shade(WOOD,-.45))
    E(d, (13,13,22,22), LEAF); R(d, (15,17,20,18), CREAM); R(d, (17,15,18,20), CREAM)

def bite(d):  # ikan dan tanda seru
    P(d, [(2,8),(7,13),(2,18)], shade(BLUE,-.2))
    E(d, (5,7,17,19), BLUE); E(d, (7,14,15,18), shade(BLUE,.45))
    R(d, (13,10,14,11), OUT)
    R(d, (20,3,21,11), GOLD); R(d, (20,14,21,15), GOLD)

def punch(d):  # kepalan mengepal ke kiri: tiga jari bertumpuk, jempol mengunci
    hi, lo = shade(SKIN,.4), shade(SKIN,-.22)
    R(d, (19,10,22,15), lo)  # pergelangan
    P(d, [(8,4),(13,3),(14,2),(18,2),(20,4),(20,14),(17,19),(10,21),(8,19),(7,14),(7,6)], SKIN)
    P(d, [(17,13),(20,11),(20,14),(17,19),(10,21),(9,19),(16,17)], lo)
    for x0, y0, x1, y1 in ((8,5,11,5), (8,11,10,11), (8,17,10,17), (15,3,17,3)): L(d, [(x0,y0),(x1,y1)], hi)
    L(d, [(14,3),(13,8),(13,12),(15,14),(17,13),(19,9),(20,6)], OUT)  # jempol
    L(d, [(7,9),(9,10),(13,10)], OUT); L(d, [(8,15),(11,16),(15,14)], OUT)  # sela jari
    for a, b in (((1,4),(4,7)), ((0,12),(4,12)), ((1,20),(4,17))): L(d, [a,b], CREAM)

def spear(d):
    L(d, [(3,20),(15,8)], WOOD, 2); L(d, [(13,8),(16,11)], RED, 2)
    P(d, [(21,2),(20,9),(16,9),(14,7),(14,3)], METAL); L(d, [(20,3),(15,8)], shade(METAL,.45))

def bow(d):
    L(d, [(6,3),(13,4),(18,8),(20,13),(21,18)], WOOD, 2); L(d, [(6,3),(21,18)], CREAM)
    L(d, [(4,19),(16,7)], shade(WOOD,.3)); P(d, [(19,4),(18,9),(14,5)], METAL)
    L(d, [(2,18),(5,18)], RED); L(d, [(5,21),(5,18)], RED)

def chat(d):  # balon bicara
    E(d, (2,3,21,17), CREAM); P(d, [(6,15),(5,21),(12,16)], CREAM)
    for x in (7,11,15): R(d, (x,9,x+1,10), OUT)

def water(d):  # tetes air
    P(d, [(12,2),(18,12),(6,12)], BLUE); E(d, (5,8,19,21), BLUE)
    E(d, (8,12,11,16), shade(BLUE,.5))

def bag(d):  # tas ransel
    d.arc((8,2,16,10), 180, 360, fill=shade(WOOD,-.3), width=2)
    d.rounded_rectangle((4,6,19,21), 4, fill=WOOD)
    d.rounded_rectangle((4,6,19,12), 3, fill=shade(WOOD,.22))
    R(d, (7,15,16,19), shade(WOOD,-.25)); R(d, (11,11,12,14), GOLD)

def close(d):  # X: batal membangun
    for a, b in (((6,6),(17,17)), ((17,6),(6,17))):
        L(d, [a,b], RED, 5)
    L(d, [(6,5),(10,9)], shade(RED,.35), 2); L(d, [(17,5),(13,9)], shade(RED,.35), 2)

def rotate(d):  # panah melingkar
    d.arc((3,3,20,20), 20, 300, fill=CREAM, width=4)
    P(d, [(13,1),(22,6),(14,11)], CREAM)

def hammer(d):  # palu saja: memasang bangunan
    L(d, [(4,20),(14,10)], WOOD, 4); L(d, [(4,19),(12,11)], shade(WOOD,.3))
    P(d, [(10,5),(14,1),(23,10),(19,14)], METAL); L(d, [(14,3),(21,10)], shade(METAL,.45), 2)
    P(d, [(10,5),(12,3),(21,12),(19,14)], shade(METAL,-.22))

ICONS = [attack, dodge, use, craft, eat, build, bite, punch, spear, bow, chat, water, bag, close, rotate, hammer]

def outline(im):
    a, out = im.getchannel("A").load(), im.copy()
    for y in range(N):
        for x in range(N):
            if not a[x, y] and any(0 <= x+i < N and 0 <= y+j < N and a[x+i, y+j] for i, j in ((1,0),(-1,0),(0,1),(0,-1))):
                out.putpixel((x, y), OUT)
    return out

sheet = Image.new("RGBA", (N * len(ICONS), N))
for i, fn in enumerate(ICONS):
    im = Image.new("RGBA", (N, N)); fn(ImageDraw.Draw(im)); sheet.paste(outline(im), (i * N, 0))
sheet.save("assets/sprites/hud.png")
print(len(ICONS), "ikon")
