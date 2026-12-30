# Membuat semua sprite dan audio proyek (karya sendiri, CC0). Jalankan dari akar proyek.
import json, math, random, struct, wave
from PIL import Image, ImageDraw
random.seed(17)
INK=(30,22,26,255); W=(255,255,255,255); SKIN=(240,192,144,255)
def sheet(path,w,h,fn):
    im=Image.new("RGBA",(w*4,h*8))
    for d in range(8):
        a=d*math.pi/4
        for f in range(4):
            c=Image.new("RGBA",(w,h)); fn(ImageDraw.Draw(c),round(math.cos(a)),round(math.sin(a)),f)
            im.paste(c,(f*w,d*h))
    im.save(f"assets/sprites/{path}.png")
def base(g,dx,dy,f):
    s=[0,1,0,-1][f]; side=dy==0
    leg=(70,48,32,255); far=(48,32,22,255)
    if dx:
        # Samping dan serong: kaki melangkah depan-belakang, telapak tetap di y=18.
        def baris(x0,x1,y,warna):
            # Ditulis untuk hadap kanan, dicerminkan untuk hadap kiri.
            if dx<0: x0,x1=15-x1,15-x0
            g.line([x0,y,x1,y],fill=warna)
        if s==0:
            for y in (15,16,17,18): baris(5,7,y,far); baris(8,10,y,leg)
            baris(11,11,18,leg)
        else:
            blk,dpn=(far,leg) if s>0 else (leg,far)
            for y,m in ((15,0),(16,0),(17,1),(18,2 if side else 1)):
                baris(6-m,8-m,y,blk); baris(8+m if m else 9,10+m,y,dpn)
    else:
        # Depan/belakang: kaki yang melangkah terangkat 1 px dan lebih gelap.
        for x,naik in ((4,s<0),(9,s>0)):
            g.rectangle([x,15,x+2,17 if naik else 18],fill=far if naik else leg)
    for x,o in ((3,s),(12,-s)): g.rectangle([x,10+o,x,13+o],fill=SKIN)
    g.ellipse([3,1,12,9],fill=SKIN,outline=INK)
    hair=(92,56,30,255)
    if dy<0: g.ellipse([4,1,11,8],fill=hair)
    else:
        g.rectangle([5,2,10,3],fill=hair)
        if side: g.rectangle([4 if dx>0 else 10,3,5 if dx>0 else 11,7],fill=hair)
    if dy>=0:
        for x in ([8+2*dx] if side else [6+dx,9+dx]): g.point((x,5),fill=INK); g.point((x,6),fill=INK)
def shirt(g,dx,dy,f):
    g.rectangle([4,9,11,15],fill=W,outline=(120,120,120,255))
    g.line([4,13,11,13],fill=(150,150,150,255))
    if dx: g.line([7+2*dx,10,7+2*dx,12],fill=(190,190,190,255))
def hat(g,dx,dy,f):
    g.rectangle([4,0,11,2],fill=W); g.line([3+dx,3,12+dx,3],fill=(170,170,170,255))
for n,fn in (("human_base",base),("human_shirt",shirt),("human_hat",hat)): sheet(n,16,20,fn)
mons=json.load(open("data/monsters.json"))
def rgb(h,k=1.0):
    h=h.lstrip("#"); return tuple(min(255,int(int(h[i:i+2],16)*k)) for i in (0,2,4))+(255,)
for kind,d in mons.items():
    col=d["col"]
    def mon(g,dx,dy,f,kind=kind,col=col):
        s=[0,1,0,-1][f]; c=rgb(col); dk=rgb(col,.65); lt=rgb(col,1.3)
        if kind=="bat":
            y=6+s*4
            for p in ([(8,11),(0,y),(3,14),(7,15)],[(15,11),(23,y),(20,14),(16,15)]): g.polygon(p,fill=dk,outline=INK)
            g.ellipse([7,7,16,17],fill=c,outline=INK); g.polygon([(8,9),(8,4),(11,8)],fill=c); g.polygon([(15,9),(15,4),(12,8)],fill=c)
        elif kind=="spider":
            for i,y in enumerate((7,12,17)):
                o=s if i%2 else -s
                g.line([8,13,3,y+o,1,y+4+o],fill=dk); g.line([15,13,20,y-o,22,y+4-o],fill=dk)
            g.ellipse([6-dx*2,8-dy*2,17-dx*2,19-dy*2],fill=c,outline=INK); g.ellipse([8+dx*4,9+dy*4,15+dx*4,16+dy*4],fill=lt,outline=INK)
        else:
            big="golem" in kind or kind=="rift_lord"
            g.rectangle([7,18,10,22+min(s,0)],fill=dk,outline=INK); g.rectangle([13,18,16,22-max(s,0)],fill=dk,outline=INK)
            for x,o in ((2 if big else 4,s),(18 if big else 17,-s)): g.rectangle([x,10+o,x+(3 if big else 2),18+o],fill=dk,outline=INK)
            g.rectangle([5 if big else 7,9,18 if big else 16,18],fill=c,outline=INK)
            g.ellipse([7,1,16,11],fill=lt,outline=INK)
            if kind=="skeleton":
                for y in (11,13,15): g.line([8,y,15,y],fill=INK)
            if kind=="orc": g.rectangle([7,15,16,17],fill=(90,58,34,255))
            if kind=="crystal_golem":
                for x in (4,11,18): g.polygon([(x-2,10),(x,3),(x+2,10)],fill=(170,235,255,255),outline=INK)
            if kind=="rift_lord":
                for p in ([(8,4),(2,0),(7,8)],[(15,4),(21,0),(16,8)]): g.polygon(p,fill=(232,220,245,255),outline=INK)
                g.rectangle([10,12,13,15],fill=(127,255,224,255))
        if dy>=0:
            eye=(210,40,30,255)
            for x in ([11+3*dx] if dy==0 else [10+dx,13+dx]): g.rectangle([x,5 if kind!="bat" else 10,x,6 if kind!="bat" else 11],fill=eye)
            if kind=="orc": g.point((10+dx,9),fill=W); g.point((13+dx,9),fill=W)
    sheet("mon_"+kind,24,24,mon)
# Atlas benda 32x40; titik (16,24) = posisi di dunia.
atlas=Image.new("RGBA",(32*6,40*3)); idx=[0]
def cell(fn):
    c=Image.new("RGBA",(32,40)); fn(ImageDraw.Draw(c)); i=idx[0]; atlas.paste(c,(i%6*32,i//6*40)); idx[0]+=1
def R(g,b,c): g.rectangle(b,fill=c,outline=INK)
def E(g,b,c): g.ellipse(b,fill=c,outline=INK)
def speckle(g,b,n,c):
    for _ in range(n): g.point((random.randint(b[0],b[2]),random.randint(b[1],b[3])),fill=c)
WOOD=(150,105,64,255); DARK=(80,54,34,255); ROOF=(163,59,50,255); STONE=(125,120,112,255); FIRE=(255,138,42,255)
def roof(g,c,top=4): g.polygon([(2,19),(16,top),(30,19)],fill=c,outline=INK)
def trunk(g): R(g,[13,24,18,36],DARK)
def leaf(g):
    E(g,[5,6,27,28],(230,230,230,255)); speckle(g,(10,10,22,23),25,W); speckle(g,(10,12,22,25),18,(160,160,160,255))
def rock(g): g.polygon([(7,31),(9,21),(16,16),(24,20),(26,31)],fill=STONE,outline=INK); g.line([12,21,17,19],fill=(180,176,168,255))
def bush(g):
    for b in ([6,20,18,32],[14,20,26,32],[10,15,22,27]): E(g,b,(125,165,60,255))
def herb(g):
    for x in (9,16,23): g.line([x,32,x,21],fill=(47,122,58,255)); E(g,[x-3,17,x+3,23],(217,138,224,255))
def speck(g):
    for x,y in ((11,21),(19,19),(16,27)): g.rectangle([x,y,x+2,y+2],fill=W)
def crystal(g):
    for x,y in ((10,16),(22,18),(16,10)): g.polygon([(x-4,32),(x,y),(x+4,32)],fill=(127,216,255,255),outline=INK)
def moon(g):
    g.line([16,34,16,22],fill=(47,122,58,255))
    for i in range(5):
        x=16+6*math.cos(i*1.256); y=20+6*math.sin(i*1.256); E(g,[x-4,y-4,x+4,y+4],(207,224,255,255))
    E(g,[13,17,19,23],(255,211,78,255))
def ancient(g):
    R(g,[11,22,21,38],DARK)
    for b in ([1,8,18,26],[14,8,31,26],[7,1,25,20]): E(g,b,(47,107,74,255))
    speckle(g,(8,6,24,20),10,(255,211,78,255))
def house(g): R(g,[5,19,27,36],WOOD); roof(g,ROOF); R(g,[13,26,19,36],DARK); R(g,[7,23,11,27],(150,210,230,255))
def bench(g): R(g,[4,20,28,26],(195,146,85,255)); R(g,[7,26,10,35],DARK); R(g,[22,26,25,35],DARK); g.line([11,18,21,18],fill=(200,204,212,255),width=2)
def smith(g): R(g,[21,4,26,16],DARK); R(g,[4,15,28,37],STONE); R(g,[10,23,22,35],FIRE); speckle(g,(12,26,20,33),10,(255,220,90,255))
def tower(g):
    R(g,[9,12,23,39],STONE); R(g,[6,6,26,14],DARK)
    for y in (20,27,34): g.line([10,y,22,y],fill=INK)
def kitchen(g): R(g,[23,6,27,18],STONE); R(g,[4,17,28,36],WOOD); roof(g,(120,90,70,255),9); R(g,[10,27,22,33],FIRE)
def warehouse(g): R(g,[1,17,30,38],WOOD); roof(g,(109,73,51,255),2); R(g,[11,24,21,38],DARK); g.line([11,24,21,38],fill=WOOD)
def coop(g): R(g,[5,20,27,35],WOOD); roof(g,ROOF,8); E(g,[18,28,25,35],(242,231,201,255))
def cow(g): R(g,[2,18,30,37],WOOD); roof(g,(107,68,52,255),6); E(g,[9,23,23,35],(238,233,223,255)); E(g,[10,24,15,29],(81,68,61,255))
for fn in (trunk,leaf,rock,bush,herb,rock,speck,crystal,moon,ancient,house,bench,smith,tower,kitchen,warehouse,coop,cow): cell(fn)
atlas.save("assets/sprites/props.png")
# --- Audio: sintesis gelombang sendiri ---
RATE=22050
def save(name,s):
    with wave.open(f"assets/audio/{name}.wav","wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(RATE)
        w.writeframes(b"".join(struct.pack("<h",int(max(-1,min(1,v))*32000)) for v in s))
def tone(f0,f1,sec,vol=.4,noise=0.0):
    n=int(sec*RATE); ph=0; out=[]
    for i in range(n):
        ph+=(f0+(f1-f0)*i/n)/RATE
        v=(1 if ph%1<.5 else -1)*(1-noise)+random.uniform(-1,1)*noise
        out.append(v*vol*min(1,i/80)*(1-i/n))
    return out
save("attack",tone(500,120,.12,.3,.8)); save("hit",tone(220,70,.1,.45,.4)); save("hurt",tone(330,90,.25,.4,.15))
save("pickup",tone(660,660,.05,.25)+tone(990,990,.09,.25)); save("level",sum((tone(f,f,.11,.3) for f in (523,659,784,1047)),[]))
save("cast",tone(200,900,.3,.3,.2)); save("click",tone(700,500,.04,.2))
def music(name,roots,mel,beat,vol):
    s=[0.0]*int(len(mel)*beat*RATE)
    def note(at,semi,sec,v):
        f=220*2**(semi/12); a=int(at*RATE)
        for i in range(min(int(sec*RATE),len(s)-a)):
            t=i/RATE; s[a+i]+=v*(2/math.pi)*math.asin(math.sin(2*math.pi*f*t))*min(1,t*40)*(1-t/sec)
    for i,m in enumerate(mel):
        if m is not None: note(i*beat,m,beat*1.8,vol)
        r=roots[(i//8)%len(roots)]
        if i%4==0: note(i*beat,r-12,beat*4,vol*.9)
        note(i*beat,r+[0,7,12,7][i%4],beat,vol*.35)
    save(name,s)
N=None
music("day",[3,10,0,8],[15,N,19,22,19,N,15,17,17,N,14,17,22,N,17,N,12,N,15,19,24,19,15,N,20,N,19,15,17,N,N,N],.28,.22)
music("night",[0,8,5,7],[12,N,N,15,N,N,19,N,20,N,N,N,15,N,N,N,17,N,N,20,N,N,24,N,23,N,19,N,N,N,N,N],.45,.18)
