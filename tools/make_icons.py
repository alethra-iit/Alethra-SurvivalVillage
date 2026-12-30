#!/usr/bin/env python3
"""Ikon item pixel art 32x32 -> assets/sprites/items.png (8 kolom).
Urutan sel = urutan kunci data/items.json. Jalankan dari akar proyek."""
import json, math
from PIL import Image, ImageDraw

N, COLS = 32, 8
OUT = (38, 26, 30, 255)

def rgb(h): return tuple(int(h[i:i+2], 16) for i in (0, 2, 4)) + (255,)
def shade(c, f):
    t = 255 if f > 0 else 0
    return tuple(round(v + (t - v) * abs(f)) for v in c[:3]) + (255,)

WOOD, WOOD_D, METAL = rgb("a9713f"), rgb("70452a"), rgb("b8bcc6")
GREEN, GREEN_D, WHITE = rgb("5fae45"), rgb("2f7a3a"), rgb("ffffff")

def P(d, pts, c): d.polygon(pts, fill=c)
def E(d, box, c): d.ellipse(box, fill=c)
def L(d, pts, c, w=1): d.line(pts, fill=c, width=w, joint="curve")
def R(d, box, c): d.rectangle(box, fill=c)

def ball(d, box, c):
    """Bola dengan bayangan kanan-bawah dan kilau kiri-atas."""
    x0, y0, x1, y1 = box
    w, h = x1 - x0, y1 - y0
    E(d, box, shade(c, -.28))
    E(d, (x0, y0, x1 - w // 7, y1 - h // 7), c)
    E(d, (x0 + w // 5, y0 + h // 6, x0 + w * 2 // 5, y0 + h // 3), shade(c, .45))

def log(d, c):
    P(d, [(3,19),(19,5),(27,13),(11,27)], c)
    L(d, [(5,20),(20,7)], shade(c,.25), 2)
    L(d, [(11,24),(24,13)], shade(c,-.3), 2)
    L(d, [(10,19),(16,14)], shade(c,-.3))
    E(d, (18,3,29,15), shade(c,-.35)); E(d, (20,5,27,13), rgb("e3bd85")); E(d, (22,7,25,11), shade(c,.1))

def stone(d, c):
    P(d, [(3,22),(6,12),(13,6),(22,8),(28,16),(27,24),(19,28),(8,27)], c)
    P(d, [(6,12),(13,6),(22,8),(16,14)], shade(c,.3))
    P(d, [(16,14),(28,16),(27,24),(19,28)], shade(c,-.25))
    L(d, [(16,14),(19,21),(17,25)], shade(c,-.4))

def hide(d, c):
    P(d, [(5,4),(11,8),(16,6),(21,8),(27,4),(27,11),(23,14),(24,19),(29,24),(23,28),(19,25),(16,27),(13,25),(9,28),(3,24),(8,19),(9,14),(5,11)], c)
    P(d, [(12,11),(20,11),(21,21),(16,23),(11,21)], shade(c,.2))
    for p in [(13,14),(18,17),(14,20)]: R(d, (p[0],p[1],p[0]+1,p[1]+1), shade(c,-.3))

def bone(d, c):
    L(d, [(9,23),(23,9)], c, 6)
    for b in [(3,19,11,27),(7,23,15,29),(19,5,27,13),(23,9,29,17)]: E(d, b, c)
    L(d, [(12,23),(24,11)], shade(c,-.2), 2); L(d, [(9,20),(20,9)], WHITE)

def fiber(d, c):
    for x0, x1, f in [(10,3,-.25),(13,10,.1),(16,17,-.1),(19,25,.2),(21,29,-.25),(15,13,.35)]:
        L(d, [(x0,28),((x0+x1)//2,15),(x1,4)], shade(c,f), 3)
    R(d, (9,20,22,23), WOOD); L(d, [(9,23),(22,23)], WOOD_D)

def herb(d, c):
    L(d, [(16,29),(16,11)], GREEN_D, 2)
    for pts in [[(16,23),(8,22),(3,15),(11,16)],[(16,20),(24,19),(29,12),(21,13)]]:
        P(d, pts, GREEN); L(d, [pts[0], pts[2]], GREEN_D)
    for x, y in [(16,7),(11,11),(21,10),(16,13)]: ball(d, (x-4,y-4,x+4,y+4), c)

def ore(d, c):
    rock = rgb("77727c")
    stone(d, rock)
    for x, y in [(11,15),(20,12),(21,22),(11,23)]:
        P(d, [(x,y-4),(x+4,y),(x,y+4),(x-4,y)], c)
        P(d, [(x,y-4),(x,y),(x-4,y)], shade(c,.5))

def coal(d, c):
    P(d, [(3,21),(8,10),(18,5),(27,11),(29,22),(20,28),(9,27)], rgb("2b2b33"))
    P(d, [(8,10),(18,5),(17,15)], rgb("55566a")); P(d, [(17,15),(27,11),(29,22)], rgb("40414f"))
    P(d, [(8,10),(17,15),(9,21)], rgb("34343f")); L(d, [(10,10),(17,7)], rgb("a4a6c0"))

def haft(d): L(d, [(6,28),(22,9)], WOOD_D, 4); L(d, [(6,27),(21,9)], WOOD, 2)

def axe(d, c):
    haft(d)
    P(d, [(17,10),(11,7),(13,3),(20,2),(28,9),(27,17),(23,19),(23,14)], c)
    L(d, [(21,3),(27,9),(26,16)], shade(c,.55), 2); L(d, [(17,10),(23,14)], shade(c,-.35), 2)

def pickaxe(d, c):
    haft(d)
    P(d, [(5,8),(14,3),(22,5),(27,10),(29,19),(28,27),(24,18),(20,12),(13,9)], c)
    L(d, [(8,7),(15,5),(22,7),(26,11),(28,20)], shade(c,.5)); R(d, (19,7,23,11), shade(c,-.3))

def hoe(d, c):
    haft(d)
    P(d, [(19,6),(23,3),(30,10),(22,22),(16,17),(24,11)], METAL)
    L(d, [(17,17),(22,21)], shade(METAL,.6), 2); R(d, (20,6,24,10), shade(METAL,-.35))

def arrow(d, c):
    L(d, [(7,25),(23,9)], WOOD, 2)
    P(d, [(29,3),(26,15),(22,10),(17,6)], rgb("dfe3ea")); P(d, [(29,3),(26,15),(22,10)], rgb("9aa0ae"))
    for o in (0, 4):
        P(d, [(7+o,25-o),(2+o,24-o),(4+o,20-o),(9+o,22-o)], rgb("e8564a"))
        P(d, [(7+o,25-o),(8+o,30-o),(12+o,28-o),(10+o,23-o)], rgb("c23c36"))

def apple(d, c):
    ball(d, (4,9,20,28), c); ball(d, (12,9,28,28), c); E(d, (9,11,23,29), c)
    E(d, (8,13,12,18), shade(c,.45))
    L(d, [(16,12),(17,4)], WOOD_D, 2); P(d, [(18,7),(23,2),(28,4),(23,9)], GREEN); L(d, [(19,7),(26,4)], GREEN_D)

def meat(d, c):
    L(d, [(19,19),(26,26)], rgb("eee4d0"), 5); E(d, (23,25,29,30), rgb("eee4d0")); E(d, (26,22,31,28), rgb("eee4d0"))
    E(d, (3,3,23,23), shade(c,-.35)); E(d, (4,4,21,21), c)
    for p in [[(8,16),(17,7)],[(11,20),(20,11)]]: L(d, p, shade(c,-.45), 2)
    E(d, (7,7,11,10), shade(c,.45))

def flask(d, c, body=(5,11,27,30), neck=(12,4,19,14)):
    glass = rgb("cfe6ee")
    R(d, neck, glass); E(d, body, glass)
    x0, y0, x1, y1 = body
    E(d, (x0+2,y0+2,x1-2,y1-2), c)
    R(d, (x0+2,y0+2,x1-2,y0+7), glass); L(d, [(x0+3,y0+8),(x1-3,y0+8)], shade(c,.35), 2)
    R(d, (neck[0]-1,neck[1]-2,neck[2]+1,neck[1]+2), WOOD)
    L(d, [(x0+4,y0+8),(x0+4,y1-6)], WHITE, 2)

def tonic(d, c):
    flask(d, c, (8,10,24,30), (13,4,18,12))
    P(d, [(18,15),(12,23),(16,23),(14,28),(21,20),(17,20)], WHITE)

def potion(d, c):
    flask(d, c); R(d, (14,21,18,23), WHITE); R(d, (15,20,17,24), WHITE)

def milk(d, c):
    P(d, [(12,9),(19,9),(23,15),(23,29),(8,29),(8,15)], c)
    R(d, (12,4,19,10), c); R(d, (11,2,20,5), rgb("4a78c8"))
    R(d, (8,18,23,24), rgb("7fb2e8")); R(d, (20,15,22,28), shade(c,-.15)); R(d, (10,15,11,17), WHITE)

def elixir(d, c):
    R(d, (13,5,18,14), rgb("cfe6ee")); P(d, [(13,12),(18,12),(29,27),(26,30),(5,30),(2,27)], rgb("cfe6ee"))
    P(d, [(11,18),(20,18),(27,27),(25,28),(6,28),(4,27)], c)
    R(d, (11,2,20,6), rgb("e0b23c")); L(d, [(8,25),(12,19)], WHITE, 2)
    for x, y in [(17,23),(21,26),(25,8),(6,9)]:
        L(d, [(x-2,y),(x+2,y)], WHITE); L(d, [(x,y-2),(x,y+2)], WHITE)

def fertilizer(d, c):
    sack = rgb("c9ab74")
    P(d, [(9,9),(22,9),(27,18),(27,28),(24,30),(7,30),(4,28),(4,18)], sack)
    P(d, [(9,9),(7,3),(13,5),(16,2),(20,5),(25,3),(22,9)], sack)
    R(d, (9,9,22,11), WOOD_D); R(d, (23,19,26,28), shade(sack,-.22))
    E(d, (9,15,21,27), rgb("5a3b28")); P(d, [(15,24),(11,18),(16,18)], c); P(d, [(15,23),(15,17),(20,16),(19,21)], shade(c,.25))

def seeds(mark):
    def f(d, c):
        paper = rgb("e8d5a8")
        R(d, (6,3,25,29), paper); R(d, (6,3,25,7), c); R(d, (23,8,25,29), shade(paper,-.18))
        for x in range(7,26,4): R(d, (x,2,x+1,3), paper)
        mark(d, c)
        for x, y in [(10,25),(15,26),(20,24)]: E(d, (x,y,x+2,y+2), WOOD_D)
    return f

def m_carrot(d, c): P(d, [(12,13),(19,13),(15,23)], c); P(d, [(15,13),(10,9),(15,10),(16,8),(17,10),(21,9)], GREEN)
def m_potato(d, c): E(d, (9,11,22,22), c); R(d, (12,14,13,15), WOOD_D); R(d, (18,17,19,18), WOOD_D)
def m_wheat(d, c):
    L(d, [(15,23),(15,11)], shade(c,-.3))
    for y in (10,14,18): E(d, (11,y,14,y+4), c); E(d, (16,y,19,y+4), c)
    E(d, (14,8,16,12), c)
def m_tomato(d, c): ball(d, (9,11,22,23), c); P(d, [(15,14),(10,10),(15,11),(16,8),(17,11),(21,10)], GREEN_D)
def m_corn(d, c): E(d, (12,9,19,22), c); P(d, [(15,23),(8,14),(10,22)], GREEN); P(d, [(15,23),(23,14),(21,22)], GREEN)

def carrot(d, c):
    for e in [(14,2),(22,2),(29,6),(29,13)]: L(d, [(20,11),e], GREEN_D if e[0] % 2 == 0 else GREEN, 3)
    P(d, [(15,9),(20,9),(24,13),(22,18),(3,30),(11,13)], c)
    for p in [[(13,15),(17,17)],[(10,20),(13,22)],[(19,12),(21,15)]]: L(d, p, shade(c,-.3))
    L(d, [(14,11),(6,25)], shade(c,.4))

def potato(d, c):
    ball(d, (3,9,27,27), c); ball(d, (15,7,29,21), c); E(d, (10,11,25,24), c)
    for x, y in [(9,19),(16,13),(20,21),(24,12),(13,23)]:
        R(d, (x,y,x+1,y), shade(c,-.45)); R(d, (x,y+1,x+1,y+1), shade(c,.25))

def wheat(d, c):
    for bx, tx in [(14,6),(16,16),(18,26)]:
        L(d, [(bx,30),(tx,9)], shade(c,-.3), 2)
        for y in (6,10,14):
            x = tx + (bx-tx)*(y-6)//24
            E(d, (x-4,y,x,y+5), c); E(d, (x,y,x+4,y+5), shade(c,.2))
        L(d, [(tx,7),(tx,1)], c)
    R(d, (10,23,22,26), rgb("c0453a"))

def tomato(d, c):
    ball(d, (3,8,29,29), c)
    P(d, [(16,12),(7,9),(13,8),(12,3),(16,7),(20,3),(19,8),(26,9)], GREEN_D); L(d, [(16,8),(17,2)], GREEN, 2)

def corn(d, c):
    E(d, (10,2,22,27), shade(c,-.2))
    for y in range(4,26,4):
        for x in (11,15,19):
            if not (y < 7 and x != 15): E(d, (x,y,x+3,y+3), shade(c,.2 if (x+y) % 8 < 4 else 0))
    P(d, [(16,30),(4,11),(5,23),(10,29)], GREEN); P(d, [(16,30),(28,11),(27,23),(22,29)], GREEN_D)
    P(d, [(16,30),(10,21),(16,24),(22,21)], GREEN)

def egg(d, c):
    pts = []
    for i in range(48):
        a = i * math.tau / 48
        pts.append((16 + 10 * math.cos(a) * (1 + .13 * math.sin(a)), 16 + 13 * math.sin(a)))
    P(d, pts, shade(c,-.18)); E(d, (7,6,23,27), c); E(d, (10,8,14,14), WHITE)

def stew(d, c):
    for x in (10,16,22): L(d, [(x,11),(x-2,8),(x+1,5),(x-1,2)], rgb("e8e8ee"))
    bowl = rgb("8b5a34")
    P(d, [(3,17),(28,17),(25,26),(20,30),(11,30),(6,26)], bowl); E(d, (3,11,28,22), shade(bowl,.3)); E(d, (5,12,26,20), c)
    for box, col in [((8,13,12,17),"e8782c"),((14,15,18,18),"6fae45"),((19,13,23,17),"ead08a")]: R(d, box, rgb(col))
    L(d, [(9,25),(22,25)], shade(bowl,-.3), 2)

def bread(d, c):
    E(d, (2,9,30,28), shade(c,-.35)); E(d, (3,8,28,25), c); E(d, (6,10,22,17), shade(c,.25))
    for x in (9,15,21): L(d, [(x+3,10),(x-1,18)], rgb("f0d9a6"), 2)

def crystal(d, c):
    for pts in [[(4,16),(8,11),(13,27),(8,28)], [(27,13),(23,9),(18,27),(24,28)], [(16,2),(22,10),(20,27),(12,27),(10,10)]]:
        P(d, pts, c)
    P(d, [(16,2),(10,10),(12,27),(16,27)], shade(c,.4)); P(d, [(16,2),(22,10),(20,27),(18,27)], shade(c,-.2))
    R(d, (5,27,27,29), rgb("6a6472"))

def crystal_heart(d, c):
    P(d, [(16,29),(3,15),(3,8),(8,4),(13,5),(16,9),(19,5),(24,4),(29,8),(29,15)], c)
    P(d, [(16,9),(13,5),(8,4),(3,8),(3,15),(10,13)], shade(c,.4))
    P(d, [(16,29),(22,14),(29,15)], shade(c,-.3)); P(d, [(10,13),(22,14),(16,29)], shade(c,-.1))
    L(d, [(7,8),(10,7)], WHITE, 2)

def heartwood(d, c):
    log(d, c)
    L(d, [(7,20),(12,19),(14,15),(19,14),(21,11)], rgb("ffcf6a"), 2)
    P(d, [(7,13),(3,8),(9,7),(11,12)], GREEN)

def moonflower(d, c):
    L(d, [(16,30),(16,17)], GREEN_D, 2); P(d, [(16,27),(6,24),(10,20)], GREEN); P(d, [(16,25),(26,22),(22,18)], GREEN)
    for i in range(5):
        a = i * math.tau / 5 - math.pi / 2
        x, y = 16 + 7 * math.cos(a), 12 + 7 * math.sin(a)
        ball(d, (round(x-5),round(y-5),round(x+5),round(y+5)), c)
    E(d, (12,8,20,16), rgb("ffd34e")); E(d, (14,9,17,12), WHITE)

def mithril(d, c):
    for x, y in [(3,19),(15,21),(9,10)]:
        P(d, [(x+3,y),(x+13,y),(x+15,y+8),(x,y+8)], shade(c,-.15))
        P(d, [(x+3,y),(x+13,y),(x+11,y+3),(x+4,y+3)], shade(c,.45))
        L(d, [(x,y+8),(x+15,y+8)], shade(c,-.45))
    L(d, [(25,5),(25,11)], WHITE); L(d, [(22,8),(28,8)], WHITE)

def pearl(d, c):
    shell = rgb("8f9ccc")
    P(d, [(16,30),(2,19),(4,11),(10,7),(16,9),(22,7),(28,11),(30,19)], shell)
    for x, y in [(4,13),(10,9),(22,9),(28,13)]: L(d, [(16,29),(x,y)], shade(shell,-.25))
    E(d, (2,18,30,30), shade(shell,.35)); ball(d, (8,11,24,27), c); E(d, (11,14,15,17), WHITE)

def rod(d, c):
    L(d, [(4,29),(25,4)], c, 2); L(d, [(4,29),(10,22)], WOOD_D, 4)
    E(d, (9,21,15,27), METAL); R(d, (11,23,13,25), OUT)
    L(d, [(25,4),(27,21)], rgb("dfe3ea")); ball(d, (23,19,30,26), rgb("e8483c")); R(d, (24,23,29,26), WHITE)

def fishbody(d, c, tall=8, belly=.35):
    P(d, [(21,16),(30,7),(28,16),(30,25)], shade(c,-.2))
    P(d, [(10,16-tall+1),(17,16-tall-4),(20,16-tall+2)], shade(c,-.3))
    E(d, (2,16-tall,24,16+tall), c)
    d.chord((3,16-tall+1,23,16+tall-1), 20, 160, fill=shade(c,belly))
    E(d, (6,12,10,16), WHITE); R(d, (7,13,8,14), OUT)
    L(d, [(12,12),(13,16),(12,19)], shade(c,-.35)); L(d, [(2,17),(5,18)], shade(c,-.45))

def fish_wader(d, c): fishbody(d, c, 5); L(d, [(11,16),(22,16)], rgb("4a5a70"))
def fish_carp(d, c):
    fishbody(d, c, 9)
    for x, y in [(15,12),(19,13),(16,17),(20,18)]: L(d, [(x,y-1),(x+1,y),(x,y+1)], shade(c,.4))
def fish_catfish(d, c):
    fishbody(d, c, 7, .3)
    for p in [[(4,17),(1,23),(5,28)],[(6,19),(8,26),(13,28)],[(4,13),(1,8),(3,4)]]: L(d, p, shade(c,-.25))
def fish_moon(d, c):
    fishbody(d, c, 10, .5)
    E(d, (13,10,21,18), rgb("fff2a8")); E(d, (16,9,23,16), c)
    for x, y in [(5,3),(27,29),(8,29)]: L(d, [(x-2,y),(x+2,y)], WHITE); L(d, [(x,y-2),(x,y+2)], WHITE)

def grilled_fish(d, c):
    L(d, [(1,30),(31,2)], rgb("d8b078"), 2)
    P(d, [(20,12),(28,4),(27,12),(30,17)], shade(c,-.3))
    P(d, [(4,22),(7,15),(15,10),(22,11),(22,17),(16,23),(9,26)], c)
    for x in (10,14,18): L(d, [(x,13),(x+4,21)], rgb("4a2a1c"), 2)
    R(d, (7,19,8,20), WHITE)

def fish_soup(d, c):
    stew_bowl = rgb("4a78a8")
    for x in (9,23): L(d, [(x,11),(x-2,8),(x+1,5),(x-1,2)], rgb("e8e8ee"))
    P(d, [(3,17),(28,17),(25,26),(20,30),(11,30),(6,26)], stew_bowl); E(d, (3,11,28,22), shade(stew_bowl,.35)); E(d, (5,12,26,20), c)
    P(d, [(15,14),(17,8),(19,11),(22,7),(22,14)], rgb("b8c4d0")); E(d, (8,14,12,17), rgb("6fae45"))
    L(d, [(8,24),(23,24)], WHITE)

SHAPES = {"wood":log, "stone":stone, "leather":hide, "bone":bone, "fiber":fiber, "herb":herb,
 "coal":coal, "copper":ore, "iron":ore, "axe":axe, "pickaxe":pickaxe, "arrow":arrow, "food":apple,
 "meat":meat, "tonic":tonic, "potion":potion, "hoe":hoe, "fertilizer":fertilizer,
 "carrot_seed":seeds(m_carrot), "potato_seed":seeds(m_potato), "wheat_seed":seeds(m_wheat),
 "tomato_seed":seeds(m_tomato), "corn_seed":seeds(m_corn), "carrot":carrot, "potato":potato,
 "wheat":wheat, "tomato":tomato, "corn":corn, "egg":egg, "milk":milk, "stew":stew, "bread":bread,
 "crystal":crystal, "heartwood":heartwood, "moonflower":moonflower, "mithril":mithril, "pearl":pearl,
 "crystal_heart":crystal_heart, "rod":rod, "fish_wader":fish_wader, "fish_carp":fish_carp,
 "fish_catfish":fish_catfish, "fish_moon":fish_moon, "grilled_fish":grilled_fish,
 "fish_soup":fish_soup, "elixir":elixir}

def outline(im):
    a = im.getchannel("A").load()
    out = im.copy(); px = out.load()
    for y in range(N):
        for x in range(N):
            if not a[x, y] and any(0 <= x+i < N and 0 <= y+j < N and a[x+i, y+j] for i, j in ((1,0),(-1,0),(0,1),(0,-1))):
                px[x, y] = OUT
    return out

items = json.load(open("data/items.json", encoding="utf-8"))
sheet = Image.new("RGBA", (COLS * N, -(-len(items) // COLS) * N))
for i, (key, data) in enumerate(items.items()):
    im = Image.new("RGBA", (N, N))
    SHAPES[key](ImageDraw.Draw(im), rgb(data["col"]))
    sheet.paste(outline(im), (i % COLS * N, i // COLS * N))
sheet.save("assets/sprites/items.png")
print(len(items), sheet.size)
