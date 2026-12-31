#!/usr/bin/env python3
"""Ikon perlengkapan 32x32 -> assets/sprites/gear_icons.png (urutan = Icon.GEAR).
Jalankan dari akar proyek: python3 tools/make_gear_icons.py"""
from PIL import Image, ImageDraw

src = open("tools/make_icons.py", encoding="utf-8").read()
exec(src.split("SHAPES = {")[0])
exec("def outline" + src.split("def outline")[1].split("items = json.load")[0])

def club(d):
    stone_c = rgb("8d8a93")
    L(d, [(5,28),(19,13)], WOOD_D, 5); L(d, [(5,27),(18,13)], WOOD, 2)
    L(d, [(5,28),(11,22)], rgb("5a3b28"), 5)
    P(d, [(14,8),(19,3),(26,3),(29,9),(28,16),(22,19),(16,16)], stone_c)
    P(d, [(14,8),(19,3),(26,3),(22,9)], shade(stone_c,.3))
    P(d, [(29,9),(28,16),(22,19),(22,12)], shade(stone_c,-.25))
    L(d, [(22,9),(22,13),(19,15)], shade(stone_c,-.4))

def iron_club(d):
    iron, steel, gold = rgb("6b7585"), rgb("dfe3ea"), rgb("e0b23c")
    L(d, [(5,27),(17,15)], shade(iron,-.3), 4); L(d, [(5,26),(16,15)], iron, 2)
    L(d, [(6,26),(11,21)], rgb("70452a"), 4); E(d, (2,26,7,31), gold)
    for x, y in [(14,8),(20,3),(29,10),(24,19),(27,3)]: E(d, (x-2,y-2,x+2,y+2), steel)
    L(d, [(18,14),(25,7)], shade(iron,-.2), 11); L(d, [(17,13),(23,7)], iron, 6)
    L(d, [(17,11),(22,6)], shade(iron,.45), 2); L(d, [(14,13),(19,18)], gold, 3)

def blade(d, c):
    L(d, [(4,29),(9,24)], rgb("70452a"), 4); E(d, (1,26,6,31), rgb("e0b23c"))
    P(d, [(9,19),(24,4),(30,2),(28,8),(13,23)], c)
    L(d, [(12,21),(28,4)], shade(c,.55), 2); L(d, [(13,22),(27,9)], shade(c,-.3))
    L(d, [(6,18),(14,26)], rgb("e0b23c"), 3)

def sword(d): blade(d, rgb("b8bcc6"))
def crystal_blade(d):
    c, gold = rgb("58cfe6"), rgb("e0b23c")
    L(d, [(4,29),(9,24)], rgb("70452a"), 4); E(d, (1,26,6,31), c)
    P(d, [(8,19),(17,12),(18,7),(30,1),(25,14),(20,15),(13,24)], c)
    P(d, [(8,19),(17,12),(18,7),(30,1)], shade(c,.45))
    L(d, [(12,21),(29,3)], shade(c,.8), 1); L(d, [(20,15),(25,13)], shade(c,-.35), 2)
    L(d, [(5,18),(14,27)], gold, 3); L(d, [(5,7),(5,11)], shade(c,.8)); L(d, [(3,9),(7,9)], shade(c,.8))

def fist(d):
    s = rgb("d09060")
    P(d, [(9,22),(20,22),(21,30),(10,30)], shade(s,-.2))
    P(d, [(6,9),(10,6),(25,7),(27,11),(27,19),(22,24),(9,23),(6,19)], s)
    for x in (11,16,21): L(d, [(x,8),(x,15)], shade(s,-.4))
    L(d, [(8,8),(24,8)], shade(s,.4), 2)
    P(d, [(5,15),(17,15),(19,19),(16,21),(7,20)], shade(s,.18))

def spear(d):
    L(d, [(3,29),(21,11)], WOOD_D, 4); L(d, [(3,28),(20,11)], WOOD, 2)
    P(d, [(18,10),(22,4),(30,1),(27,9),(21,13)], METAL)
    L(d, [(21,10),(29,2)], shade(METAL,.6), 2)
    L(d, [(17,11),(21,15)], rgb("e0b23c"), 3)

def bow(d):
    L(d, [(6,3),(27,26)], rgb("e8e4da"))
    L(d, [(6,3),(16,4),(24,9),(27,17),(27,26)], WOOD_D, 4)
    L(d, [(7,3),(16,5),(23,10),(26,17),(27,25)], WOOD, 2)
    L(d, [(21,7),(25,12)], rgb("70452a"), 5)

SHAPES_GEAR = (club, iron_club, sword, spear, bow, crystal_blade, fist)
sheet = Image.new("RGBA", (len(SHAPES_GEAR) * N, N))
for i, f in enumerate(SHAPES_GEAR):
    im = Image.new("RGBA", (N, N))
    f(ImageDraw.Draw(im))
    sheet.paste(outline(im), (i * N, 0))
sheet.save("assets/sprites/gear_icons.png")
