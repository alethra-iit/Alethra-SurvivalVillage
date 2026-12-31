"""Ikon tombol skill 24x24 -> assets/sprites/skill_icons.png (whirl, wind, rain, rally)."""
from PIL import Image, ImageDraw
OUT = (38, 26, 30, 255)
def cell(draw):
    a = Image.new("RGBA", (24, 24), (0, 0, 0, 0)); draw(ImageDraw.Draw(a)); out = a.copy()
    for x in range(24):                       # garis tepi 1 px
        for y in range(24):
            if a.getpixel((x, y))[3]: continue
            if any(0 <= x+i < 24 and 0 <= y+j < 24 and a.getpixel((x+i, y+j))[3] for i, j in ((1,0),(-1,0),(0,1),(0,-1))):
                out.putpixel((x, y), OUT)
    return out
def whirl(d):   # serang semua musuh di sekeliling: pedang di tengah lingkaran tebasan
    d.arc((2,2,21,21), 100, 80, fill="#eee6d2", width=2)
    for tri in ([(2,2),(6,4),(4,6)], [(21,2),(19,6),(17,4)], [(21,21),(17,19),(19,17)], [(2,21),(4,17),(6,19)]):
        d.polygon(tri, fill="#e0704a")
    d.polygon([(11,5),(13,7),(13,14),(10,14),(10,7)], fill="#b8bcc6")
    d.line((8,15,15,15), fill="#e6c04c", width=2); d.rectangle((11,16,12,19), fill="#a9713f")
def wind(d):    # pulihkan HP dan tenaga: hati bertanda plus dan petir
    d.ellipse((1,4,10,13), fill="#e05a5a"); d.ellipse((7,4,16,13), fill="#e05a5a")
    d.polygon([(1,10),(16,10),(9,19),(8,19)], fill="#e05a5a")
    d.rectangle((7,7,9,15), fill="#ffffff"); d.rectangle((4,10,12,12), fill="#ffffff")
    d.polygon([(19,2),(15,11),(18,11),(16,19),(22,8),(19,8),(22,2)], fill="#7dff8c")
def rain(d):    # siram dan percepat tanaman: tunas, tetes air, panah naik
    d.rectangle((3,19,20,21), fill="#8a5a32")
    d.rectangle((9,11,10,18), fill="#5fae45")
    d.ellipse((3,9,9,13), fill="#7dd35a"); d.ellipse((10,7,16,11), fill="#7dd35a")
    for x, y in ((4,2),(11,1)): d.polygon([(x+1,y),(x+3,y+4),(x+1,y+5),(x-1,y+4)], fill="#6fc0ff")
    d.polygon([(19,5),(22,9),(16,9)], fill="#ffd34e"); d.rectangle((18,10,20,15), fill="#ffd34e")
def rally(d):   # penjaga/menara lebih kuat dan luka berkurang: perisai dan panah naik
    d.polygon([(2,3),(16,3),(16,11),(9,21),(2,11)], fill="#6c9cc8")
    d.polygon([(4,5),(14,5),(14,10),(9,18),(4,10)], fill="#8fbbe0")
    d.polygon([(9,6),(13,11),(5,11)], fill="#ffd34e"); d.rectangle((8,11,10,14), fill="#ffd34e")
    d.polygon([(19,4),(22,8),(16,8)], fill="#ffd34e"); d.rectangle((18,9,20,14), fill="#ffd34e")
sheet = Image.new("RGBA", (96, 24))
for i, f in enumerate((whirl, wind, rain, rally)): sheet.paste(cell(f), (i*24, 0))
sheet.save("assets/sprites/skill_icons.png")
