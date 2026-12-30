# Batu & mineral 3D seperti tebing gua: alas bersudut (tidak rata), muka depan
# tiga sisi, muka atas terang, pas dengan Solid.FOOT, tanpa bayangan.
# Jalankan dari akar proyek SETELAH make_nature.py: python3 tools/make_minerals3d.py
from PIL import Image, ImageDraw
INK=(30,24,30,255)
def ramp(r,g,b):
    mix=lambda t,f:tuple(round(a+(c-a)*f) for a,c in zip((r,g,b),t))+(255,)
    return [mix((20,16,50),.5),mix((30,25,60),.25),(r,g,b,255),mix((255,250,225),.3),mix((255,250,225),.6)]
STONE=ramp(142,138,152); COAL=ramp(58,56,72); COPPER=ramp(136,112,108); IRON=ramp(124,122,134); MITH=ramp(86,100,116)

# Alas searah jarum jam dari kiri; tiga sisi terakhir adalah muka depan.
BASE=[(7,25),(10,22),(22,22),(25,25),(25,28),(21,31),(11,31),(7,28)]
def block(g,t,top,BASE=BASE):
    a,b,c,d,e,f,h_,i=top
    A,B,C,D,E,F,G,H=BASE
    for pts,n in (([a,i,H,A],2),([d,e,E,D],0),([i,h_,G,H],3),([h_,f,F,G],2),([f,e,E,F],1)):
        g.polygon(pts,fill=t[n],outline=t[max(n-1,0)])
    g.polygon(top,fill=t[3],outline=t[4])
    g.line([i,h_,f,e],fill=t[4])
    g.line([(G[0],G[1]-1),(F[0],F[1]-1)],fill=t[1])

def gem(g,x,y,t,r=2):
    g.polygon([(x,y-r-1),(x+r,y),(x,y+r),(x-r,y)],fill=t[2],outline=t[0])
    g.line([(x-1,y-1),(x,y-r)],fill=t[4])

# Urutan titik atas sama dengan BASE.
TALL=[(8,20),(10,15),(17,12),(23,17),(23,21),(19,24),(12,23),(9,22)]
FLAT=[(8,21),(11,18),(19,16),(24,20),(23,23),(19,25),(13,24),(9,23)]
# Bongkah kecil di atas badan utama supaya bertingkat seperti tebing.
def cap(g,t,x,y,w,h):
    base=[(x,y),(x+2,y-2),(x+w-2,y-2),(x+w,y),(x+w,y+1),(x+w-2,y+3),(x+2,y+3),(x,y+1)]
    top=[(x+2,y-h),(x+3,y-h-3),(x+w-4,y-h-4),(x+w-2,y-h),(x+w-2,y-h+1),(x+w-3,y-h+2),(x+4,y-h+2),(x+2,y-h+1)]
    block(g,t,top,base)
def rock(g):
    block(g,STONE,TALL); cap(g,STONE,10,17,11,4); g.line([(17,12),(15,17),(17,20)],fill=STONE[1]); g.line([(14,24),(16,27),(15,29)],fill=STONE[0])
def coal(g):
    block(g,COAL,FLAT); cap(g,COAL,9,20,9,4); cap(g,COAL,16,21,8,2)
    for x,y in ((13,17),(19,19),(11,27),(17,27),(22,25)): gem(g,x,y,ramp(34,32,46)); g.point((x,y-1),fill=(214,218,244,255))
def copper(g):
    block(g,COPPER,TALL); cap(g,COPPER,12,18,10,5)
    for x,y in ((13,16),(19,18),(11,26),(17,27),(23,23)): gem(g,x,y,ramp(232,136,60))
def iron(g):
    block(g,IRON,FLAT); cap(g,IRON,9,20,13,5); m=ramp(204,212,228)
    g.line([(9,25),(14,26),(20,27),(23,24)],fill=m[2],width=2); g.line([(11,19),(17,17),(22,20)],fill=m[3])
    for x,y in ((15,20),(12,28)): gem(g,x,y,m)
def mithril(g):
    block(g,MITH,TALL); cap(g,MITH,10,17,9,7); m=ramp(102,240,210)
    g.line([(16,12),(14,17),(17,22),(14,26),(16,30)],fill=m[2],width=2); g.line([(16,12),(14,17),(17,22)],fill=m[4])
    for x,y in ((11,25),(21,19)): gem(g,x,y,m)

# Kristal: prisma dua muka di atas alas batu.
def prism(g,x,base,w,top,lean):
    t=ramp(104,204,244); tip=(x+lean,top-w-2); l=x-w+lean//2; r=x+w+lean//2
    g.polygon([(x-w,base),(l,top),tip,(x,top+2),(x,base+2)],fill=t[3],outline=t[0])
    g.polygon([(x,base+2),(x,top+2),tip,(r,top),(x+w,base)],fill=t[1],outline=t[0])
    g.line([(x,base),(x,top+2),tip],fill=t[4])
def crystal(g):
    t=ramp(110,102,128)
    g.polygon([(8,28),(11,25),(21,25),(24,28),(24,30),(20,33),(12,33),(8,30)],fill=t[1])
    g.polygon([(8,28),(11,25),(21,25),(24,28),(20,30),(12,30)],fill=t[3])
    g.line([(12,30),(12,32)],fill=t[2]); g.line([(20,30),(20,32)],fill=t[0])
    prism(g,11,27,2,19,-2); prism(g,21,27,2,20,2); prism(g,16,28,3,13,0); prism(g,13,30,1,25,-1); prism(g,20,30,1,26,1)

def cell(fn):
    im=Image.new("RGBA",(32,40)); fn(ImageDraw.Draw(im)); a=im.getchannel("A").load(); out=im.copy()
    for y in range(40):
        for x in range(32):
            if not a[x,y] and any(0<=x+i<32 and 0<=y+j<40 and a[x+i,y+j] for i,j in ((1,0),(-1,0),(0,1),(0,-1))):
                out.putpixel((x,y),INK)
    return out

P="assets/sprites/nature.png"; sheet=Image.open(P).convert("RGBA")
for i,fn in ((2,rock),(5,coal),(6,copper),(7,iron),(8,mithril),(9,crystal)):
    sheet.paste(cell(fn),((i%8)*32,(i//8)*40))
sheet.save(P)
