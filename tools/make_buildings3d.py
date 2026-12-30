# Bangunan bergaya 3D seperti tebing gua: muka depan terang, sisi kanan gelap,
# muka atas/atap terlihat, alasnya persis kotak collision (Solid.FOOT), tanpa bayangan.
# Jalankan dari akar proyek SETELAH make_assets.py / make_buildings.py:
#   python3 tools/make_buildings3d.py
from PIL import Image, ImageDraw
INK=(30,22,26,255)
WALL=(164,114,70); WOOD=(150,105,64); ROOF=(172,62,52); THATCH=(128,86,58)
STONE=(132,128,136); DARK=(64,42,28); GLASS=(150,210,230); FIRE=(255,138,42)

def sh(c,k):  # k>0 terang, k<0 gelap
    return tuple(int(v+(255-v)*k) if k>0 else int(v*(1+k)) for v in c[:3])+(255,)
def P(g,pts,c): g.polygon(pts,fill=sh(c,0))
def L(g,pts,c,w=1): g.line(pts,fill=sh(c,0),width=w)


# Kotak collision (piksel dunia) -> sisi sel: kiri, atas, kanan, bawah (inklusif).
def foot(x,y,w,h,ax=16,ay=24): return ax-(-x//2), ay+y//2, ax+(x+w)//2-1, ay+(y+h)//2-1
def R(g,b,c): g.rectangle(list(b),fill=sh(c,0))
# Ramp 4 nada (gelap -> terang); bayangan condong ungu, sorot condong kuning.
RED=((94,36,54),(142,48,56),(186,70,58),(226,112,76))
STRAW=((106,70,48),(154,108,56),(196,148,70),(232,192,104))
BARK=((70,44,48),(104,66,52),(140,92,62),(182,128,80))
PLANK=((96,58,48),(136,86,56),(174,116,70),(212,156,96))
PLASTER=((150,114,104),(196,164,132),(228,204,162),(248,232,196))
ROCKS=((76,70,92),(108,102,120),(142,138,150),(186,182,184))
SLATE=((120,120,132),(168,168,176),(210,210,214),(244,244,244))

def px(g,x,y,c): g.point((x,y),fill=sh(c,0))
def shingles(g,l,t,r,b,c,chamfer=3):
    for y in range(t,b+1):
        cut=max(chamfer-(y-t),0); row=(y-t)//3; k=(y-t)%3
        for x in range(l+cut,r-cut+1):
            u=(x-l+row%2*2)%4
            n=0 if (k==2 and u in(0,3)) else 1 if (k==2 or u==0) else 3 if (k==0 and u==1) else 2
            if x>r-4: n=max(n-1,0)
            if x<l+3: n=min(n+1,3)
            px(g,x,y,c[n])
    L(g,[(l+chamfer,t),(r-chamfer,t)],c[3]); L(g,[(l+chamfer,t+1),(r-chamfer,t+1)],c[2]); L(g,[(l+chamfer,t+2),(r-chamfer,t+2)],c[0])
    for x in (l,r-1): R(g,(x,t+chamfer,x+1,b),BARK[2] if x==l else BARK[0])
    L(g,[(l,b-1),(r,b-1)],BARK[2]); L(g,[(l,b),(r,b)],BARK[0])
def planks(g,l,t,r,b,c=PLANK):
    for x in range(l,r+1):
        u=(x-l)%4; n=1 if u==3 else 3 if u==0 else 2
        L(g,[(x,t),(x,b)],c[max(n-1,0) if x>r-4 else n])
    L(g,[(l,t),(r,t)],c[0]); L(g,[(l,t+1),(r,t+1)],c[0])
def bricks(g,l,t,r,b,c=ROCKS):
    R(g,(l,t,r,b),c[0])
    for j,y in enumerate(range(t,b+1,4)):
        for i,x in enumerate(range(l-(j%2)*3,r+1,6)):
            x0,x1,y1=max(x,l),min(x+4,r),min(y+2,b)
            if x0>x1: continue
            n=1 if x>r-8 else 1+(i*7+j*3)%2
            R(g,(x0,y,x1,y1),c[n]); L(g,[(x0,y),(x1,y)],c[n+1])
def timber(g,l,t,r,b):  # dinding plester berangka kayu
    R(g,(l,t,r,b),PLASTER[2]); R(g,(r-3,t,r,b),PLASTER[1]); R(g,(l,t,r,t+1),PLASTER[0])
    for x in (l,r-1): R(g,(x,t,x+1,b),BARK[1])
    bricks(g,l,b-2,r,b)
def door(g,x,b,w,h):
    R(g,(x-1,b-h,x+w,b),BARK[0]); g.point((x-1,b-h),fill=BARK[3])
    for i in range(w): L(g,[(x+i,b-h+1),(x+i,b)],PLANK[0] if i%2 else PLANK[1])
    px(g,x+w-2,b-h//2,(255,214,90)); L(g,[(x-1,b),(x+w,b)],ROCKS[3])
def window(g,x,y,c=((60,92,140),(110,170,208),(206,240,244))):
    R(g,(x-1,y-1,x+4,y+4),BARK[0]); R(g,(x,y,x+3,y+3),c[1]); L(g,[(x,y+3),(x+3,y+3)],c[0])
    px(g,x,y,c[2]); px(g,x+1,y,c[2]); px(g,x,y+1,c[2]); L(g,[(x-1,y+5),(x+4,y+5)],PLANK[3])
FLAME=((196,70,44),(255,150,46),(255,230,130))
def chimney(g,x,y,h=8):
    bricks(g,x,y-h,x+4,y); R(g,(x-1,y-h-2,x+5,y-h-1),ROCKS[2]); L(g,[(x-1,y-h-2),(x+5,y-h-2)],ROCKS[3]); R(g,(x+1,y-h-2,x+3,y-h-2),INK)
def gable(g,cx,top,half,base,c,wall):
    P(g,[(cx-half,base),(cx,top),(cx+half,base)],wall[2])
    L(g,[(cx-half,base),(cx,top)],c[3],2); L(g,[(cx,top),(cx+half,base)],c[0],2)

def house(g,f):
    l,t,r,b=f; timber(g,l,b-10,r,b); shingles(g,l,t-10,r,b-10,RED); chimney(g,21,17,8)
    door(g,18,b,6,8); window(g,7,b-7); gable(g,20,b-17,7,b-9,RED,PLASTER); px(g,20,b-12,BARK[0]); px(g,20,b-11,BARK[0])
    for x,c in ((7,(232,96,110)),(9,(255,218,96)),(11,(232,96,110))): px(g,x,b-2,c)
def kitchen(g,f):
    l,t,r,b=f; timber(g,l,b-10,r,b); shingles(g,l,t-10,r,b-10,STRAW,4); chimney(g,20,20,12)
    window(g,8,b-7,FLAME); door(g,18,b,6,8)
    L(g,[(14,b-8),(16,b-8)],BARK[0]); px(g,14,b-7,(96,160,70)); px(g,16,b-7,(206,72,60))
def warehouse(g,f):
    l,t,r,b=f; planks(g,l,b-13,r,b); shingles(g,l,t-13,r,b-13,BARK,6)
    gable(g,16,b-23,9,b-12,STRAW,PLANK); window(g,14,b-18,FLAME)
    R(g,(9,b-10,23,b),BARK[0]); planks(g,10,b-9,15,b); planks(g,17,b-9,22,b)
    for x in (10,17): L(g,[(x,b-8),(x+5,b-1)],PLANK[3]); L(g,[(x,b-1),(x+5,b-8)],PLANK[0])
def coop(g,f):
    l,t,r,b=f; planks(g,l,b-9,r,b); shingles(g,l,t-9,r,b-9,RED,5)
    g.ellipse([11,b-8,20,b],fill=BARK[0]); g.ellipse([13,b-6,18,b],fill=(250,240,214,255))
    R(g,(14,b-8,16,b-6),(250,240,214)); px(g,15,b-9,(214,62,56)); px(g,14,b-7,INK); px(g,17,b-6,(246,166,44))
    for x in (6,8,24,25): px(g,x,b,STRAW[3]); px(g,x+1,b-1,STRAW[2])
def cow_shed(g,f):
    l,t,r,b=f; planks(g,l,b-11,r,b); shingles(g,l,t-11,r,b-11,STRAW,6)
    R(g,(8,b-9,23,b),BARK[0]); g.ellipse([10,b-8,21,b],fill=(244,238,226,255))
    g.ellipse([11,b-8,15,b-4],fill=(84,62,66,255)); R(g,(8,b-7,10,b-6),(84,62,66)); R(g,(21,b-7,23,b-6),(244,238,226))
    px(g,14,b-5,INK); px(g,18,b-5,INK); R(g,(13,b-3,19,b-1),(236,158,164)); px(g,14,b-2,RED[0]); px(g,18,b-2,RED[0])
    R(g,(8,b,23,b),STRAW[2])
def workbench(g,f):
    l,t,r,b=f; H=7
    for x in (l,r-2): R(g,(x,t-H,x+2,t),BARK[0]); R(g,(x,b-H,x+2,b),BARK[2]); L(g,[(x,b-H),(x,b)],BARK[3])
    R(g,(l,t-H,r,b-H),PLANK[2])
    for y in range(t-H+3,b-H-2,4): L(g,[(l,y),(r,y)],PLANK[1]); L(g,[(l,y+1),(r,y+1)],PLANK[3])
    R(g,(l,b-H-2,r,b-H),PLANK[0]); L(g,[(l,b-H-2),(r,b-H-2)],PLANK[3])
    R(g,(8,19,16,21),ROCKS[3]); 
    for x in range(8,17,2): px(g,x,22,ROCKS[2])
    R(g,(17,18,18,21),RED[2]); R(g,(21,18,25,20),ROCKS[1]); L(g,[(21,18),(25,18)],ROCKS[3]); L(g,[(23,21),(23,25)],BARK[1],2)
def blacksmith(g,f):
    l,t,r,b=f; bricks(g,l,b-12,r,b); shingles(g,l,t-12,r,b-12,ROCKS,3); chimney(g,19,20,13)
    g.pieslice([7,b-12,20,b-1],180,360,fill=ROCKS[3]); R(g,(7,b-6,20,b),ROCKS[3])
    g.pieslice([9,b-10,18,b-2],180,360,fill=INK); R(g,(9,b-6,18,b),INK)
    for pts,c in (([(10,b),(11,b-5),(13,b-3),(15,b-7),(17,b)],FLAME[0]),([(11,b),(13,b-2),(15,b-5),(16,b)],FLAME[1]),([(13,b),(14,b-2),(15,b)],FLAME[2])): P(g,pts,c)
    R(g,(22,b-4,26,b-3),SLATE[1]); R(g,(23,b-2,25,b),SLATE[0])
def tower(g,f):
    l,t,r,b=f; H=18; bricks(g,l,b-H,r,b); R(g,(l,b-H,r,b-H+1),ROCKS[0])
    R(g,(l,t-H,r,b-H),ROCKS[2]); R(g,(l+3,t-H+3,r-3,b-H-3),ROCKS[0]); R(g,(l+4,t-H+5,r-4,b-H-4),PLANK[1])
    for x in (l,l+8,r-3):
        for y in (t-H,b-H-4): R(g,(x,y,x+3,y+3),ROCKS[2]); L(g,[(x,y),(x+3,y)],ROCKS[3]); L(g,[(x,y+3),(x+3,y+3)],ROCKS[0])
    L(g,[(16,t-H+10),(16,3)],BARK[2]); P(g,[(17,3),(23,5),(17,8)],RED[2])
    R(g,(15,b-H+4,16,b-H+8),INK); door(g,13,b,6,7)
def archer(g,f):
    l,t,r,b=f; H=18
    for x in (l,r-2): R(g,(x,t-H,x+2,t),BARK[0])
    L(g,[(l+2,b-2),(r-2,b-H+3)],BARK[1],2); L(g,[(l+2,b-H+3),(r-2,b-2)],BARK[2],2)
    for x in (l,r-2): R(g,(x,b-H,x+2,b),BARK[2]); L(g,[(x,b-H),(x,b)],BARK[3])
    R(g,(l,t-H,r,b-H),PLANK[1])
    g.rectangle([13,5,18,13],fill=(52,128,72,255),outline=INK); g.ellipse([12,1,18,7],fill=(240,196,148,255),outline=INK)
    g.pieslice([12,0,18,6],180,360,fill=(52,128,72,255)); px(g,14,4,INK); px(g,16,4,INK)
    g.arc([20,2,26,15],-80,80,fill=STRAW[3])
    planks(g,l,b-H-5,r,b-H); L(g,[(l,b-H-5),(r,b-H-5)],PLANK[3]); L(g,[(l,b-H),(r,b-H)],BARK[0])

# Desa lain: alas = kotak di Areas.terrain. Atap abu-abu, diwarnai oleh game.
TF=foot(-34,-14,68,46,22,32)
def town_wall(g):
    l,t,r,b=TF; timber(g,l,b-14,r,b); door(g,19,b,7,11)
    for x in (9,31): window(g,x,b-9)
def town_roof(g):
    l,t,r,b=TF; shingles(g,l,t-14,r,b-14,SLATE,5)
    R(g,(l,b-15,r,b-14),SLATE[0]); R(g,(l,t-9,l+1,b-14),SLATE[2]); R(g,(r-1,t-9,r,b-14),SLATE[0])
def town_stall(g):
    for x in (6,36): R(g,(x,16,x+1,46),BARK[1])
    planks(g,6,37,37,46); R(g,(6,36,37,37),PLANK[3])
    for x,c in ((9,(232,72,60)),(16,(255,211,78)),(23,(110,190,90)),(30,(217,138,224))):
        g.ellipse([x,31,x+5,36],fill=sh(c,0),outline=INK); px(g,x+2,32,sh(c,.6)); px(g,x+4,34,sh(c,-.3))
def town_awning(g):
    for i in range(6):
        x=4+i*6; c=SLATE[3] if i%2==0 else SLATE[1]
        R(g,(x,12,x+5,21),c); L(g,[(x,12),(x+5,12)],SLATE[2]); L(g,[(x,20),(x+5,20)],SLATE[0 if i%2 else 2])
        g.pieslice([x,18,x+5,25],0,180,fill=sh(c,-.15))

def cell(fn,w,h):
    im=Image.new("RGBA",(w,h)); fn(ImageDraw.Draw(im)); a=im.load(); out=im.copy(); o=out.load()
    for y in range(h):
        for x in range(w):
            if a[x,y][3] and any(not(0<=x+i<w and 0<=y+j<h) or not a[x+i,y+j][3] for i,j in ((1,0),(-1,0),(0,1),(0,-1))):
                o[x,y]=INK
    return out

S="assets/sprites/"
props=Image.open(S+"props.png").convert("RGBA")
BUILD=((house,(-26,-6,52,32)),(workbench,(-23,0,46,24)),(blacksmith,(-23,-6,46,34)),(tower,(-19,0,38,32)),
    (kitchen,(-26,-6,52,32)),(warehouse,(-29,-8,58,38)),(coop,(-26,-6,52,30)),(cow_shed,(-28,-6,56,34)))
for n,(fn,rc) in enumerate(BUILD):
    i=10+n; props.paste(cell(lambda g:fn(g,foot(*rc)),32,40),((i%6)*32,(i//6)*40))
props.save(S+"props.png")
st=Image.open(S+"structures.png").convert("RGBA"); st.paste(cell(lambda g:archer(g,foot(-20,0,40,22)),32,40),(0,0)); st.save(S+"structures.png")
town=Image.new("RGBA",(176,48))
for i,fn in enumerate((town_wall,town_roof,town_stall,town_awning)): town.paste(cell(fn,44,48),(i*44,0))
town.save(S+"town.png")

# Pratinjau: garis merah = kotak collision.
pv=Image.new("RGBA",(200,144),(90,140,80,255)); marks=[]
for n,(fn,rc) in enumerate(BUILD+((archer,(-20,0,40,22)),)):
    x,y=n%5*40+4,n//5*44+4; i=10+n
    src=st.crop((0,0,32,40)) if fn is archer else props.crop(((i%6)*32,(i//6)*40,(i%6)*32+32,(i//6)*40+40))
    pv.alpha_composite(src,(x,y)); f=foot(*rc); marks.append((x+f[0],y+f[1],x+f[2],y+f[3]))
for k in (0,1): pv.alpha_composite(town.crop((k*44,0,k*44+44,48)),(20,92))
marks.append((20+TF[0],92+TF[1],20+TF[2],92+TF[3]))
pv=pv.resize((1200,864),0); d=ImageDraw.Draw(pv)
for l,t,r,b in marks: d.rectangle([l*6,t*6,r*6+5,b*6+5],outline=(255,30,30,255),width=2)
pv.save("/home/claude/prev.png")
