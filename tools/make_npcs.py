# Lapisan ciri khas NPC di atas badan player (human_base + human_shirt). Jalankan dari akar proyek.
import math
from PIL import Image, ImageDraw
INK=(30,22,26,255)
def c(h): return tuple(int(h[i:i+2],16) for i in (0,2,4))+(255,)
WHITE,GREY,BLACK,HAIR=c("e8e4da"),c("9a9690"),c("2c2a28"),c("5c381e")
RED,GOLD,BROWN,STEEL,WOOD,STRAW=c("c4453a"),c("ffd34e"),c("7a4a2a"),c("aab4c0"),c("8a6236"),c("d9c06a")

class Pen:
    # Koordinat ditulis menghadap depan/kanan; hadap kiri otomatis dicerminkan.
    def __init__(s,g,dx,dy): s.g,s.dx,s.dy,s.front,s.back=g,dx,dy,dy>=0,dy<0
    def r(s,x0,y0,x1,y1,col):
        if s.dx<0: x0,x1=15-x1,15-x0
        s.g.rectangle([x0,y0,x1,y1],fill=col)

def beard(p,col,long):
    if p.back: return
    x0,x1=(5,10) if not p.dx else (7,11)
    p.r(x0,7,x1,8,col); p.r(x0+1,9,x1-1,9+long,col)
def moustache(p,col):
    if p.front: p.r(*((5,7,10,7) if not p.dx else (7,7,11,7)),col)
def longhair(p,col):
    p.r(4,1,11,2,col)
    if p.back: p.r(3,3,12,11,col)
    elif p.dx: p.r(3,3,5,11,col)
    else: p.r(3,3,4,11,col); p.r(11,3,12,11,col)
def skirt(p,col,low): p.r(4,13,11,low,col); p.r(3,low,12,low,col)
def apron(p,col):
    if p.back: p.r(4,12,11,12,col)
    else: p.r(5+p.dx,10,10+p.dx,16,col)
def band(p,col): p.r(3,2,12,3,col); p.r(2,3,2,5,col) if p.dx or p.back else p.r(13,3,13,5,col)
def scarf(p,col):
    p.r(5,0,10,0,col); p.r(4,1,11,3,col)
    if p.back: p.r(3,3,12,8,col)
    else: p.r(3,3,3,7,col); p.r(12,3,12,7,col) if not p.dx else None
def staff(p): p.r(14,6,14,18,WOOD); p.r(13,4,14,5,GOLD)

def elder(p):
    p.r(4,1,11,3,WHITE); p.r(6,0,9,0,WHITE)
    if p.back: p.r(4,4,11,8,WHITE)
    beard(p,WHITE,3); staff(p)
def blacksmith(p):
    band(p,BLACK); beard(p,BLACK,1); apron(p,BROWN)
    p.r(2,9,3,11,c("b5562f")); p.r(12,9,13,11,c("b5562f"))  # bahu lebar
    p.r(13,12,13,16,WOOD); p.r(12,11,14,12,STEEL)           # palu
def merchant(p):
    scarf(p,RED); skirt(p,c("8a3d52"),16)
    p.r(1,12,3,14,STRAW); p.r(2,11,2,11,WOOD)               # keranjang
def farmer(p):
    p.r(7,0,8,0,STRAW); p.r(5,1,10,1,STRAW); p.r(3,2,12,2,STRAW); p.r(1,3,14,3,c("a8924a"))  # caping
    p.r(14,7,14,18,WOOD); p.r(12,7,13,8,STEEL)              # cangkul
def captain(p):
    p.r(4,0,11,3,STEEL); p.r(3,3,3,6,STEEL); p.r(12,3,12,6,STEEL); p.r(7,0,8,1,RED)
    if p.back: p.r(4,4,11,7,STEEL); p.r(4,9,11,16,RED)
    p.r(2,9,4,10,STEEL); p.r(11,9,13,10,STEEL)
    p.r(14,6,14,16,STEEL); p.r(13,13,15,13,GOLD)            # pedang
def tirta_lead(p):
    longhair(p,BLACK); skirt(p,c("2c5f86"),17)
    p.r(5,0,10,0,GOLD); p.r(11,1,12,2,c("f08cb0"))          # mahkota kecil dan bunga
    if p.front: p.r(5+p.dx,10,10+p.dx,10,c("f2e8c9"))
def tirta_trade(p):
    p.r(5,0,10,2,WOOD); p.r(2,3,13,3,WOOD); moustache(p,HAIR)
    p.r(14,2,14,18,STRAW); p.r(15,3,15,8,WHITE); p.r(14,9,15,10,c("5fb6e0"))  # joran dan ikan
def karang_lead(p):
    p.r(4,1,11,2,GREY); band(p,BROWN); beard(p,GREY,2)
    p.r(3,9,12,10,c("4a3424")); staff(p)                    # selendang bulu
def karang_trade(p):
    p.r(6,0,9,1,HAIR); band(p,RED); skirt(p,BROWN,16); apron(p,c("d98a4a"))
    p.r(1,13,3,15,c("b5763f")); p.r(2,12,2,12,c("e8a866"))  # bongkah tembaga
def kota_lead(p):
    for x in (4,7,11): p.r(x,0,x,0,GOLD)
    p.r(4,1,11,2,GOLD); p.r(7,2,8,2,RED); moustache(p,BLACK)
    if p.back: p.r(3,9,12,17,RED); p.r(3,9,12,9,GOLD)
    else: p.r(3,9,3,17,RED); p.r(12,9,12,17,RED); p.r(5,9,10,9,GOLD)
def kota_trade(p):
    p.r(5,0,10,2,BLACK); p.r(7,0,8,0,RED); moustache(p,BLACK)
    skirt(p,c("8a322c"),17)
    if p.front:
        for y in (10,12,14): p.r(7+p.dx,y,8+p.dx,y,GOLD)
    p.r(12,12,14,14,GOLD)                                   # kantong uang

LOOKS=[elder,blacksmith,merchant,farmer,captain,tirta_lead,tirta_trade,karang_lead,karang_trade,kota_lead,kota_trade]
for fn in LOOKS:
    im=Image.new("RGBA",(64,160))
    for d in range(8):
        a=d*math.pi/4
        for f in range(4):
            cell=Image.new("RGBA",(16,20))
            fn(Pen(ImageDraw.Draw(cell),round(math.cos(a)),round(math.sin(a))))
            im.paste(cell,(f*16,d*20))
    im.save(f"assets/sprites/npc_{fn.__name__}.png")
