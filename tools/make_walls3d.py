# Tembok 3D: kayu = deretan tiang runcing, batu = benteng bergerigi.
# Lembar 64 sel 24x40: mask (N=1 E=2 S=4 W=8) + 16 ujung utara + 32 ujung selatan.
# Baris layar = gy + 16 - tinggi; alas (gy 0..23) sama dengan collision.
# Jalankan dari akar proyek: python3 tools/make_walls3d.py
from PIL import Image, ImageDraw
INK=(30,22,26,255)
W=[(78,48,40,255),(118,76,48,255),(160,108,66,255),(196,142,84,255),(232,190,120,255)]
S=[(72,68,88,255),(104,100,118,255),(140,136,150,255),(178,174,184,255),(216,212,214,255)]

def stake(g,x,w,gy):
    b=gy+16; t=b-17; m=x+w//2
    g.polygon([(x,b),(x,t+4),(m-1,t),(m,t),(x+w-1,t+4),(x+w-1,b)],fill=W[2],outline=INK)
    g.line([(x+1,t+4),(x+1,b-1)],fill=W[3])
    g.line([(x+w-2,t+5),(x+w-2,b-1)],fill=W[1])
    g.polygon([(x+1,t+4),(m-1,t+1),(m-1,t+5)],fill=W[4])
    g.polygon([(m,t+1),(x+w-2,t+4),(m,t+5)],fill=W[3])
    for y in (b-9,b-3):   # tali pengikat
        g.line([(x+1,y),(x+w-2,y)],fill=W[0]); g.line([(x+1,y-1),(m,y-1)],fill=W[4])

def block(g,x0,x1,g0,g1,h,z=0):   # kotak: muka atas terang, muka depan gelap
    top=g0+16-h; lip=g1+16-h; bottom=g1+16-z
    g.rectangle([x0,top,x1,bottom],fill=S[1],outline=INK)
    g.rectangle([x0+1,top+1,x1-1,lip],fill=S[3])
    g.line([(x0+1,top+1),(x1-1,top+1)],fill=S[4]); g.line([(x0+1,lip),(x1-1,lip)],fill=S[4])
    g.line([(x0+1,lip+1),(x1-1,lip+1)],fill=S[0]); g.line([(x1-1,lip+2),(x1-1,bottom-1)],fill=S[0])

def cell(mask,half,stone,capN,capS):
    lo,hi=12-half,12+half
    im=Image.new("RGBA",(24,40)); g=ImageDraw.Draw(im); items=[]
    if not stone:
        for y in (7,15,23):
            if (y<lo and mask&1) or (y>hi and mask&4) or (lo<=y<=hi and mask&5):
                items.append((y,lambda y=y:stake(g,lo,half*2,y)))
        for x in ([0,6] if mask&8 else [])+([12,18] if mask&2 else []):
            items.append((hi-1,lambda x=x:stake(g,x,6,hi-1)))
    else:
        H=11
        def bricks(x0,x1,y0,y1):   # batu satu per satu, nada berselang
            g.rectangle([x0,y0,x1,y1],fill=S[0])
            for r,y in enumerate(range(y0,y1+1,4)):
                for i,x in enumerate(range(-(r%2)*4,24,8)):
                    a,b,c=max(x,x0),min(x+6,x1),min(y+2,y1)
                    if a>b: continue
                    n=1+(i+r)%2
                    g.rectangle([a,y,b,c],fill=S[n]); g.line([(a,y),(b,y)],fill=S[n+1])
        def floor(x0,x1,g0,g1,front,back):
            top,bot=g0+16-H,g1+16-H
            g.rectangle([x0,top,x1,bot],fill=S[2])
            for y in range(top,bot+1):   # ubin lantai jalan, sambung per 8 px
                for x in range(x0,x1+1):
                    if (y+H)%8==0 or (x+((y+H)//8%2)*4)%8==0: g.point((x,y),fill=S[1])
            for x,d in ((lo,1),(hi-1,-1)):
                if x0<=x<=x1 and not mask&(8 if d>0 else 2):
                    g.line([(x,top),(x,bot)],fill=INK); g.line([(x+d,top),(x+d,bot)],fill=S[4 if d>0 else 1])
            if back: g.line([(x0,top),(x1,top)],fill=INK)
            if front:
                bricks(x0,x1,bot+1,g1+16)
                g.line([(x0,bot+1),(x1,bot+1)],fill=S[4]); g.line([(x0,bot+2),(x1,bot+2)],fill=S[0])
                g.line([(x0,g1+16),(x1,g1+16)],fill=INK)
                for x in (lo,hi-1):
                    if x0<=x<=x1 and not mask&(8 if x==lo else 2): g.line([(x,bot+1),(x,g1+16)],fill=INK)
        def cube(x,gy,base=H):   # kubus tampak depan: muka atas + muka depan, simetris
            f=gy+11-base
            g.rectangle([x,f-4,x+7,f+5],fill=S[2],outline=INK)
            g.rectangle([x+1,f-3,x+6,f-1],fill=S[4])
            g.line([(x+1,f),(x+6,f)],fill=S[0])
            g.line([(x+1,f+1),(x+6,f+1)],fill=S[3])
            g.line([(x+1,f+4),(x+6,f+4)],fill=S[1])
        if mask&1: floor(lo,hi-1,0,lo,False,capN)
        floor(lo,hi-1,lo,hi-1,not mask&4,not mask&1)
        if mask&8: floor(0,lo,lo,hi-1,True,True)
        if mask&2: floor(hi-1,23,lo,hi-1,True,True)
        if mask&4: floor(lo,hi-1,hi-1,23,capS,False)
        pillar=mask&5 and mask&10
        # Satu jenis kubus, di tengah tembok, jarak 12 px di kedua arah.
        spots=[]
        if not mask&10:
            spots+=[(8,y) for y in (7,19) if (y<12 and mask&1) or (y>12 and mask&4)]
        if not mask&5:
            spots+=[(x,13) for x in (2,14) if (x<8 and mask&8) or (x>8 and mask&2)]
        for x,y in spots: items.append((y,lambda x=x,y=y:cube(x,y)))
        if pillar:
            def post():
                x0,x1=lo-1,hi
                g.rectangle([x0,lo,x1,hi+15],fill=S[0],outline=INK)
                bricks(x0+1,x1-1,hi,hi+14)
                g.rectangle([x0+1,lo+1,x1-1,hi-1],fill=S[2]); g.line([(x0+1,hi-1),(x1-1,hi-1)],fill=S[4])
                cube(8,13,16)
            items.append((hi,post))
    for _,draw in sorted(items,key=lambda i:i[0]): draw()
    return im

for name,half,stone in (("wall_wood",5,False),("wall_stone",6,True)):
    sheet=Image.new("RGBA",(24*64,40))
    for i in range(64): sheet.paste(cell(i%16,half,stone,bool(i&16),bool(i&32)),(i*24,0))
    sheet.save(f"assets/sprites/{name}.png")
