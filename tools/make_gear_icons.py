#!/usr/bin/env python3
"""Ikon perlengkapan 32x32 -> assets/sprites/gear_icons.png (urutan = Icon.GEAR).
Sel diambil menurut nama, jadi GEAR di icon.gd harus seurutan.
Kepalan tidak ada di sini: HUD memakai kepalan dari hud.png.
Jalankan dari akar proyek: python3 tools/make_gear_icons.py"""
import sys
from PIL import Image
sys.dont_write_bytecode = True
from make_icons import (N, OUT, WOOD, STONE, METAL, IRON, GOLD, ROOF, SKY, CREAM, RED, LEAF,
                        PINK, rgb, tint, mask, put, new, part, poly, oval, rect, line, stroke, dots, facet, spark, finish, rivet)

def grip(im, a, b, pommel):
    part(im, line([a, b], 4), WOOD, 2)
    for t in (.15, .45, .75):
        x, y = round(a[0]+(b[0]-a[0])*t), round(a[1]+(b[1]-a[1])*t)
        stroke(im, [(x-1,y-1),(x+1,y+1)], ROOF[0])
    part(im, oval(a[0]-3, a[1]-3, a[0]+2, a[1]+2), pommel, 3)

def club(im):
    part(im, line([(5,28),(19,13)], 5), WOOD, 3)
    for x, y in ((6,26),(8,24),(10,22)): stroke(im, [(x-2,y-2),(x+2,y+2)], ROOF[0])
    part(im, poly((13,8),(18,3),(26,2),(30,9),(29,16),(22,20),(16,17)), STONE, 5)
    facet(im, [(15,8),(19,4),(24,4),(21,9)], STONE[3]); stroke(im, [(22,9),(22,13),(18,16)], STONE[0])
    for a, b in (((15,6),(27,18)), ((13,11),(21,19))):   # ikatan tali
        stroke(im, [a, b], CREAM[1], 2); stroke(im, [a, b], CREAM[3])
    dots(im, LEAF[2], (27,12),(28,11),(28,13))

def iron_club(im):
    grip(im, (5,27), (13,19), GOLD)
    for x, y in ((13,8),(19,3),(29,11),(24,19),(28,3)):
        part(im, oval(x-2,y-2,x+2,y+2), METAL, 2)
    part(im, line([(17,15),(25,6)], 11), IRON, 5)
    stroke(im, [(15,11),(21,5)], IRON[4], 2)
    part(im, line([(13,13),(20,20)], 3), GOLD, 2)
    rivet(im, 19, 11); rivet(im, 23, 7); rivet(im, 23, 13)

def sword(im):
    grip(im, (5,28), (11,22), GOLD)
    part(im, poly((9,19),(23,4),(30,2),(28,9),(13,23)), METAL, 3)
    stroke(im, [(11,19),(28,3)], METAL[4]); stroke(im, [(13,21),(26,8)], METAL[1])
    part(im, line([(5,17),(15,27)], 3), GOLD, 2); dots(im, RED[3], (10,22),(11,22),(10,23))

def spear(im):
    part(im, line([(3,29),(21,11)], 3), WOOD, 2)
    part(im, poly((17,9),(22,3),(30,1),(28,9),(22,14)), METAL, 3)
    stroke(im, [(20,11),(29,2)], METAL[4]); stroke(im, [(22,11),(27,6)], METAL[1])
    part(im, line([(16,11),(21,16)], 3), GOLD, 2)
    part(im, poly((16,14),(18,17),(15,24),(14,19),(10,22),(13,15)), RED, 2)

def bow(im):
    stroke(im, [(6,3),(27,27)], CREAM[3])
    part(im, line([(6,3),(16,4),(24,9),(28,17),(27,27)], 4), WOOD, 2)
    part(im, line([(20,7),(26,13)], 6), ROOF, 3)
    stroke(im, [(21,7),(25,11)], ROOF[4])
    for x, y in ((6,3),(27,27)): part(im, oval(x-2,y-2,x+2,y+2), GOLD, 2)

def crystal_blade(im):
    grip(im, (5,28), (11,22), SKY)
    part(im, poly((8,19),(16,12),(17,6),(30,1),(26,14),(20,15),(13,24)), SKY, 3)
    facet(im, [(10,18),(18,11),(19,7),(28,3)], SKY[3])
    stroke(im, [(12,20),(29,2)], SKY[4]); stroke(im, [(16,19),(19,15),(25,13)], SKY[1])
    part(im, line([(4,17),(15,28)], 3), GOLD, 2)
    spark(im, 6, 8); spark(im, 27, 22, SKY[4], False)

# ---------------------------------------------------------------- pelindung & aksesori
LEATHER = tint("9a5c30")
COPPER = tint("d8702c")
MITHRIL = tint("72d4c4")
# Zirah dan perisai besi memakai METAL/IRON; batu memakai STONE; kayu memakai WOOD.

def stitch(im, a, b, c=CREAM[3], n=5):
    for i in range(n):
        t = i / (n - 1)
        dots(im, c, (round(a[0]+(b[0]-a[0])*t), round(a[1]+(b[1]-a[1])*t)))

def leather_cap(im):
    part(im, poly((5,21),(6,12),(11,6),(18,5),(24,8),(27,14),(27,21)), LEATHER, 8)
    stroke(im, [(16,6),(15,19)], LEATHER[1]); stitch(im, (17,8), (17,18), n=4)
    part(im, line([(5,21),(27,21)], 4), WOOD, 2)
    part(im, poly((6,21),(11,22),(10,28),(7,27),(5,24)), LEATHER, 3)
    part(im, poly((21,22),(27,21),(27,25),(24,28),(22,27)), LEATHER, 3)
    rivet(im, 15, 21)

def stone_helm(im):
    part(im, poly((5,27),(4,14),(9,6),(16,3),(23,6),(28,14),(27,27),(21,27),(20,19),(12,19),(11,27)), STONE, 7)
    facet(im, [(7,13),(11,7),(16,5),(13,11)], STONE[3])
    part(im, line([(5,15),(27,15)], 3), STONE, 2)
    stroke(im, [(20,6),(22,10),(20,13)], STONE[0]); stroke(im, [(6,21),(9,23)], STONE[0])
    put(im, rect(12,19,20,23), OUT)
    part(im, line([(16,17),(16,23)], 3), STONE, 2)
    dots(im, LEAF[2], (24,22),(25,23),(24,23),(25,24))

def copper_helm(im):
    part(im, poly((5,19),(7,10),(12,6),(20,6),(25,10),(27,19)), COPPER, 8)
    part(im, line([(16,3),(16,19)], 3), GOLD, 2)
    part(im, line([(4,19),(28,19)], 4), COPPER, 2)
    part(im, poly((5,21),(11,21),(12,28),(8,28),(5,25)), COPPER, 3)
    part(im, poly((21,21),(27,21),(27,25),(24,28),(20,28)), COPPER, 3)
    part(im, line([(16,20),(16,25)], 3), COPPER, 2)
    for x in (8, 12, 21, 25): dots(im, GOLD[4], (x,19))
    spark(im, 10, 10, COPPER[4], False)

# Siluet zirah: badan + dua pelindung bahu.
def torso(im, col):
    part(im, poly((9,6),(13,6),(16,9),(19,6),(23,6),(24,16),(22,28),(10,28),(8,16)), col, 6)

def pauldrons(im, col):
    part(im, poly((2,11),(5,6),(11,5),(11,12),(4,15)), col, 4)
    part(im, poly((30,11),(27,6),(21,5),(21,12),(28,15)), col, 4)

def leather_armor(im):
    part(im, poly((9,5),(13,5),(16,9),(19,5),(23,5),(30,11),(27,16),(23,14),(23,28),(9,28),(9,14),(5,16),(2,11)), LEATHER, 5)
    stroke(im, [(16,10),(16,26)], LEATHER[0])
    for y in (12, 15, 18): 
        stroke(im, [(14,y),(18,y+2)], CREAM[2])
    part(im, line([(9,22),(23,22)], 3), WOOD, 2)
    part(im, rect(14,20,18,24), GOLD, 2); dots(im, WOOD[0], (16,22))
    stitch(im, (10,26), (22,26), n=5)

def stone_armor(im):
    torso(im, STONE); pauldrons(im, STONE)
    stroke(im, [(10,17),(16,19),(22,17)], STONE[0]); stroke(im, [(11,23),(21,23)], STONE[0])
    stroke(im, [(16,19),(16,23)], STONE[0]); stroke(im, [(13,23),(13,27)], STONE[0])
    stroke(im, [(11,18),(15,20)], STONE[3])
    stroke(im, [(19,10),(21,13),(19,15)], STONE[1])
    dots(im, LEAF[2], (4,12),(5,12),(5,13),(6,13)); dots(im, LEAF[3], (4,11),(6,12))

def iron_armor(im):
    torso(im, METAL); pauldrons(im, IRON)
    stroke(im, [(16,10),(16,21)], METAL[1]); stroke(im, [(15,11),(15,20)], METAL[4])
    part(im, line([(9,22),(23,22)], 3), IRON, 2)
    stroke(im, [(11,26),(21,26)], METAL[1])
    for x, y in ((6,9),(26,9),(11,22),(21,22)): rivet(im, x, y)
    part(im, rect(14,20,18,24), GOLD, 2)

def mithril_armor(im):
    torso(im, MITHRIL); pauldrons(im, MITHRIL)
    stroke(im, [(2,12),(5,14),(11,11)], GOLD[3]); stroke(im, [(30,12),(27,14),(21,11)], GOLD[3])
    stroke(im, [(12,7),(16,11),(20,7)], GOLD[3])
    part(im, poly((16,12),(20,16),(16,21),(12,16)), SKY, 3); dots(im, SKY[4], (15,15),(14,16))
    part(im, line([(10,23),(22,23)], 3), GOLD, 2)
    stroke(im, [(16,25),(16,27)], MITHRIL[1])
    spark(im, 27, 22); spark(im, 5, 23, MITHRIL[4], False)

def leather_boots(im):
    def boot(x, y):
        part(im, poly((x,y),(x+9,y),(x+9,y+12),(x+15,y+15),(x+15,y+20),(x,y+20)), LEATHER, 4)
        part(im, line([(x,y+1),(x+9,y+1)], 3), CREAM, 2)
        part(im, line([(x,y+19),(x+15,y+19)], 3), WOOD, 2)
        for d in (5, 8, 11): stroke(im, [(x+5,y+d),(x+8,y+d+1)], CREAM[2])
    boot(13, 3); boot(3, 8)

def wood_clogs(im):
    def clog(x, y):
        part(im, poly((x,y+4),(x+4,y),(x+10,y+1),(x+19,y+4),(x+21,y+2),(x+20,y+8),(x+16,y+11),(x+3,y+11),(x,y+9)), WOOD, 5)
        put(im, oval(x+2,y+1,x+9,y+5), WOOD[0])
        stroke(im, [(x+11,y+2),(x+10,y+9)], ROOF[2], 2)
        stroke(im, [(x+4,y+8),(x+8,y+8)], WOOD[1]); stroke(im, [(x+13,y+8),(x+17,y+7)], WOOD[4])
    clog(8, 5); clog(3, 16)

def wood_shield(im):
    part(im, oval(3,2,28,28), WOOD, 5)
    for x in (10, 16, 22): stroke(im, [(x,5),(x,26)], WOOD[0])
    for a, b in (((7,9),(7,19)), ((13,7),(13,13)), ((19,17),(19,24))): stroke(im, [a, b], WOOD[4])
    put(im, mask(lambda d: d.ellipse((4,3,27,27), outline=255, width=2)), WOOD[1])
    part(im, oval(11,10,20,19), IRON, 4); dots(im, METAL[4], (14,12),(13,13))
    for x, y in ((15,4),(15,25),(5,14),(25,14)): rivet(im, x, y)

def stone_shield(im):
    part(im, poly((5,3),(26,3),(28,6),(27,18),(22,25),(16,29),(9,25),(4,18),(3,6)), STONE, 6)
    part(im, poly((9,7),(22,7),(22,18),(16,24),(9,18)), STONE, 3)
    stroke(im, [(11,12),(20,12)], STONE[0]); stroke(im, [(15,12),(14,22)], STONE[0])
    stroke(im, [(11,11),(20,11)], STONE[4])
    stroke(im, [(24,5),(22,8),(24,11)], STONE[0])
    dots(im, LEAF[2], (5,16),(6,17),(6,18),(7,19),(8,20)); dots(im, LEAF[3], (5,15),(7,18))

def iron_shield(im):
    part(im, poly((4,3),(16,2),(27,3),(27,16),(22,24),(16,29),(9,24),(4,16)), IRON, 5)
    part(im, poly((7,6),(16,5),(24,6),(24,15),(20,22),(16,25),(11,21),(7,15)), METAL, 6)
    part(im, line([(16,7),(16,23)], 3), GOLD, 2)
    part(im, line([(9,12),(22,12)], 3), GOLD, 2)
    part(im, oval(13,9,19,15), RED, 3); dots(im, RED[4], (15,11))
    for x, y in ((6,5),(24,5),(6,14),(24,14)): rivet(im, x, y)

def band(im, col, box=(5,10,25,29), w=4):
    x0, y0, x1, y1 = box
    m = oval(*box) - oval(x0+w, y0+w, x1-w, y1-w)
    part(im, m, col, 2.5)

def wood_charm(im):
    stroke(im, [(6,2),(15,9)], ROOF[2], 2); stroke(im, [(26,2),(17,9)], ROOF[2], 2)
    part(im, oval(13,6,19,11), ROOF, 2)
    part(im, poly((10,11),(22,11),(25,15),(23,26),(16,30),(9,26),(7,15)), WOOD, 5)
    part(im, poly((16,14),(21,18),(19,24),(16,26),(13,24),(11,18)), LEAF, 3)
    stroke(im, [(16,15),(16,27)], LEAF[0])
    stroke(im, [(13,18),(16,21),(19,18)], LEAF[0])

def stone_ring(im):
    band(im, STONE, (4,8,27,29), 5)
    part(im, poly((10,5),(15,2),(21,4),(23,10),(18,14),(11,12)), IRON, 4)
    stroke(im, [(13,5),(18,4)], IRON[4])
    stroke(im, [(7,22),(10,25)], STONE[0]); stroke(im, [(22,25),(24,21)], STONE[0])

def copper_ring(im):
    band(im, COPPER)
    part(im, poly((9,10),(12,5),(19,5),(22,10),(19,14),(12,14)), COPPER, 4)
    part(im, oval(13,7,18,12), GOLD, 2)
    stroke(im, [(7,17),(9,14)], COPPER[4])
    spark(im, 25, 7)

def pearl_ring(im):
    band(im, GOLD)
    part(im, poly((8,11),(11,14),(20,14),(23,11),(19,16),(12,16)), GOLD, 2)
    pearl = tint("e4dcf4")
    part(im, oval(9,1,22,14), pearl, 6)
    dots(im, rgb("ffffff"), (13,4),(14,4),(13,5))
    dots(im, PINK[4], (18,10),(19,9)); dots(im, SKY[3], (16,11),(17,11))
    spark(im, 27, 6); spark(im, 4, 12, SKY[4], False)

def leather_belt(im):
    part(im, poly((2,9),(9,12),(22,12),(30,9),(30,16),(22,21),(9,21),(2,16)), LEATHER, 4)
    put(im, poly((8,11),(23,11),(20,14),(11,14)), OUT)
    part(im, poly((20,19),(25,18),(27,28),(22,29)), LEATHER, 3)
    stitch(im, (3,11), (9,14), n=3); stitch(im, (28,11), (22,14), n=3)
    part(im, rect(10,14,21,24), GOLD, 3)
    put(im, rect(13,17,18,21), LEATHER[1])
    stroke(im, [(15,19),(21,19)], METAL[4])
    for p in ((5,14),(26,14),(24,23)): dots(im, LEATHER[0], p)

def bead(im):
    pts = [(16,3),(23,5),(27,11),(26,18),(6,18),(5,11),(9,5)]
    stroke(im, pts + [(16,3)], CREAM[1])
    stroke(im, [(6,18),(16,22),(26,18)], CREAM[1])
    blue = tint("4a78d8")
    for x, y in ((16,4),(23,6),(27,12),(25,18),(7,18),(5,12),(9,6)):
        part(im, oval(x-3,y-3,x+2,y+2), WOOD, 3)
    part(im, oval(11,15,21,25), blue, 5)
    dots(im, SKY[4], (14,17),(13,18),(14,18))
    part(im, line([(16,26),(16,29)], 3), GOLD, 2)
    stroke(im, [(14,30),(14,28)], RED[2]); stroke(im, [(18,30),(18,28)], RED[2])

SHAPES_GEAR = (club, iron_club, sword, spear, bow, crystal_blade,
               copper_helm, copper_ring, iron_shield, iron_armor, wood_shield,
               stone_shield, leather_cap, stone_helm, leather_armor, stone_armor,
               leather_boots, wood_clogs, wood_charm, stone_ring, leather_belt,
               bead, mithril_armor, pearl_ring)
sheet = Image.new("RGBA", (len(SHAPES_GEAR) * N, N))
for i, f in enumerate(SHAPES_GEAR):
    im = new()
    f(im)
    sheet.paste(finish(im), (i * N, 0))
sheet.save("assets/sprites/gear_icons.png")
print(len(SHAPES_GEAR), sheet.size)
