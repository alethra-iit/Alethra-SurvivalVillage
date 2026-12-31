# Sprite tembok (auto-sambung), gerbang, menara pemanah, puing, ladang, dan rumah desa lain.
# Karya sendiri, CC0. Jalankan dari akar proyek: python3 tools/make_buildings.py
# Dipisah dari make_assets.py agar aset lama tidak ikut dibuat ulang.
import random
from PIL import Image, ImageDraw
random.seed(23)
INK=(30,22,26,255); CLEAR=(0,0,0,0); W=(255,255,255,255)
WOOD=(150,105,64,255); WOOD_L=(186,139,88,255); WOOD_D=(106,72,44,255); DARK=(80,54,34,255)
STONE=(138,136,142,255); STONE_L=(178,176,180,255); STONE_D=(96,94,104,255); MORTAR=(72,68,78,255)

# ---------- Tembok: 16 sambungan (bit N=1 E=2 S=4 W=8), sel 24x32, pusat tanah (12,20) ----------
def wall_cell(mask, half, stone):
    pad=6; H=8
    def ground(x,y):  # koordinat tanah dalam petak 24x24
        c=lambda v: 12-half<=v<12+half
        if c(x) and c(y): return True
        if mask&1 and c(x) and y<12: return True
        if mask&4 and c(x) and y>=12: return True
        if mask&2 and c(y) and x>=12: return True
        if mask&8 and c(y) and x<12: return True
        return False
    big={}
    for gy in range(-pad-H,24+pad+H):
        for gx in range(-pad,24+pad):
            if not ground(gx,gy): continue
            if not ground(gx,gy+1):  # muka depan
                for z in range(H):
                    cy=gy+8-z
                    if (gx,cy) in big and big[(gx,cy)][1]=="top": continue
                    if stone:
                        row=z//3; col=STONE_D
                        if z%3==0 or (gx+row*4)%8==0: col=MORTAR
                        elif z%3==2: col=STONE
                    else:
                        k=gx%4
                        col={0:INK,1:WOOD_L,2:WOOD,3:WOOD_D}[k]
                        if z in (2,6): col=DARK
                    big[(gx,cy)]=(col,"front")
            cy=gy+8-H  # muka atas
            if stone:
                col=STONE_L if (gx%8, gy%6) not in [(0,i) for i in range(6)] and gy%6 else STONE
            else:
                col=WOOD_L if (gx%4 and gy%4) else WOOD
            big[(gx,cy)]=(col,"top")
    im=Image.new("RGBA",(24,32))
    for (x,y),(col,_) in big.items():
        if not (0<=x<24 and 0<=y<32): continue
        edge=any((x+dx,y+dy) not in big for dx,dy in ((1,0),(-1,0),(0,1),(0,-1)))
        im.putpixel((x,y), INK if edge else col)
    return im

for name,half,stone in (("wall_wood",5,False),("wall_stone",6,True)):
    sheet=Image.new("RGBA",(24*16,32))
    for m in range(16): sheet.paste(wall_cell(m,half,stone),(m*24,0))
    pass  # lembar tembok kini dibuat tools/make_walls3d.py

# ---------- Gerbang: sel 24x40, pusat tanah (12,26). 0 datar tutup, 1 datar buka, 2 tegak tutup, 3 tegak buka ----------
def R(g,b,c): g.rectangle(b,fill=c,outline=INK)
def post(g,x,y,h=17):  # (x,y) = kiri bawah, h = tinggi
    R(g,[x,y-h,x+5,y],STONE_D)
    for k in range(4,h-2,4): g.line([x+1,y-k,x+4,y-k],fill=MORTAR)
    R(g,[x,y-h-3,x+5,y-h+1],STONE_L)
def gate_cell(vertical, opened):
    im=Image.new("RGBA",(24,40)); g=ImageDraw.Draw(im)
    if not vertical:
        if opened:
            for x in (5,16): R(g,[x,17,x+2,31],WOOD_D)
        else:
            R(g,[4,17,19,30],WOOD)
            for x in (8,12,16): g.line([x,18,x,29],fill=WOOD_D)
            for y in (20,27): g.line([5,y,18,y],fill=STONE_D)
        post(g,0,31); post(g,18,31)
    else:
        post(g,9,19,8)
        if opened:  # daun pintu terbuka ke timur
            R(g,[14,14,21,19],WOOD_L); R(g,[14,31,21,36],WOOD_L)
        else:       # tampak dari atas: pintu lebar, lebih menonjol dari tiang
            R(g,[8,17,15,30],WOOD_L)
            for y in (20,23,26): g.line([9,y,14,y],fill=WOOD_D)
            g.line([11,18,11,29],fill=STONE_D)
        post(g,9,38,6)
    return im
sheet=Image.new("RGBA",(24*4,40))
for i,(v,o) in enumerate(((False,False),(False,True),(True,False),(True,True))):
    sheet.paste(gate_cell(v,o),(i*24,0))
pass  # gerbang kini dibuat tools/make_palisade.py

# ---------- Lain-lain: sel 32x40, titik (16,24) = posisi ----------
# urutan: archer_tower, ruin, soil, soil_wet, sprout, growing, ripe
def archer(g):
    for x in (6,23): R(g,[x,14,x+3,35],WOOD)
    g.line([9,31,23,19],fill=WOOD_D,width=2); g.line([9,19,23,31],fill=WOOD_D,width=2)
    R(g,[3,13,29,19],WOOD_L)
    for x in range(7,29,5): g.line([x,14,x,18],fill=WOOD_D)
    R(g,[13,5,19,12],(47,122,58,255)); g.ellipse([13,0,19,6],fill=(233,189,140,255),outline=INK)
    g.line([13,1,19,1],fill=(47,122,58,255))
    for x in (3,27): R(g,[x,7,x+2,13],WOOD_D)
    g.arc([19,3,27,13],-80,80,fill=(216,195,154,255))
def ruin(g):
    g.ellipse([4,24,28,33],fill=(78,66,54,255))
    g.line([7,31,24,19],fill=DARK,width=3); g.line([10,22,22,30],fill=WOOD_D,width=2)
    for x,y,w,h in ((5,27,6,4),(12,29,7,4),(20,26,6,5),(14,24,5,3),(24,31,3,2)):
        R(g,[x,y,x+w,y+h],STONE_D); g.line([x+1,y+1,x+w-1,y+1],fill=STONE_L)
def soil(wet):
    base=(92,58,38,255) if wet else (133,92,56,255); dk=(66,40,28,255) if wet else (102,68,42,255)
    def fn(g):
        R(g,[6,14,25,33],base)
        for y in (18,23,28): g.line([7,y,24,y],fill=dk,width=2)
        for _ in range(14): g.point((random.randint(7,24),random.randint(15,32)),fill=WOOD_L)
    return fn
def crop(stage):
    def fn(g):
        for y in (19,25,31):
            for x in (10,16,22):
                if stage==0: g.point((x,y),fill=(143,209,79,255)); g.point((x-1,y-1),fill=(143,209,79,255)); g.point((x+1,y-1),fill=(143,209,79,255))
                else:
                    h=4 if stage==1 else 7; col=(96,170,60,255) if stage==1 else (232,197,71,255)
                    g.line([x,y,x,y-h],fill=col); g.line([x,y-2,x-2,y-4],fill=col); g.line([x,y-2,x+2,y-4],fill=col)
                    if stage==2: g.rectangle([x-1,y-h-1,x+1,y-h+1],fill=(255,226,110,255))
    return fn
cells=[archer,ruin,soil(False),soil(True),crop(0),crop(1),crop(2)]
sheet=Image.new("RGBA",(32*len(cells),40))
for i,fn in enumerate(cells):
    c=Image.new("RGBA",(32,40)); fn(ImageDraw.Draw(c)); sheet.paste(c,(i*32,0))
sheet.save("assets/sprites/structures.png")

# ---------- Desa lain: sel 44x48, titik (22,32). 0 dinding, 1 atap (putih, diwarnai game), 2 lapak, 3 kain lapak ----------
def house(g):
    R(g,[6,24,38,47],(185,138,90,255))
    for x in (6,16,28,38): g.line([x,25,x,46],fill=WOOD_D)
    g.line([7,35,37,35],fill=WOOD_D)
    R(g,[18,36,26,47],DARK); g.point((24,42),fill=(255,211,78,255))
    for x in (9,30): R(g,[x,28,x+5,33],(150,210,230,255))
def roof(g):
    g.polygon([(1,26),(11,8),(33,8),(43,26)],fill=(235,235,235,255),outline=INK)
    for y in (12,16,20,24):
        half=(y-8)*10//18
        g.line([11-half+1,y,33+half-1,y],fill=(170,170,170,255))
        for x in range(11-half+3+(y//4)%2*2,33+half-1,5): g.line([x,y-3,x,y-1],fill=(195,195,195,255))
    g.line([11,8,33,8],fill=W)
def stall(g):
    for x in (6,36): R(g,[x,16,x+1,42],DARK)
    R(g,[6,36,37,46],(138,98,54,255))
    for x,c in ((10,(232,72,60,255)),(16,(255,211,78,255)),(22,(110,190,90,255)),(28,(217,138,224,255))):
        g.ellipse([x,32,x+5,37],fill=c,outline=INK)
def awning(g):
    for i in range(6): R(g,[4+i*6,12,10+i*6,20],W if i%2==0 else (120,120,120,255))
sheet=Image.new("RGBA",(44*4,48))
for i,fn in enumerate((house,roof,stall,awning)):
    c=Image.new("RGBA",(44,48)); fn(ImageDraw.Draw(c)); sheet.paste(c,(i*44,0))
sheet.save("assets/sprites/town.png")
