"""Papan penunjuk bergaya bangunan (palet PANDUAN_ART.md). Jalankan dari akar proyek."""
from PIL import Image, ImageDraw
OUT, W0, W1, W2, W3, W4 = "#20140a", "#412e19", "#5d4123", "#824d26", "#a87139", "#b79150"
R0, R1, R2, R3, R4 = "#5a2418", "#8a3a22", "#ad5030", "#c96a3a", "#e08c50"
im = Image.new("RGBA", (92, 40), (0, 0, 0, 0))
d = ImageDraw.Draw(im)
d.ellipse((10, 32, 90, 39), fill=(10, 18, 12, 90))           # bayangan agak ke kanan
for x in (12, 73):                                           # tiang dan fondasi batu
    d.rectangle((x, 8, x + 6, 34), fill=W2, outline=OUT)
    d.line((x + 1, 9, x + 1, 33), fill=W3)
    d.line((x + 5, 9, x + 5, 33), fill=W0)
    d.rectangle((x - 2, 33, x + 8, 37), fill="#8f8a6c", outline=OUT)
    d.line((x - 1, 34, x + 4, 34), fill="#dcd4b0")
d.rectangle((2, 10, 89, 28), fill=W1, outline=OUT)           # papan
d.rectangle((3, 11, 88, 12), fill=W0)                        # bayangan atap
d.line((3, 27, 88, 27), fill=W3)
d.line((87, 13, 87, 26), fill=W0)
for x in (5, 84):
    d.rectangle((x, 18, x + 2, 20), fill=W4, outline=OUT)    # paku
d.polygon([(0, 10), (6, 2), (85, 2), (91, 10)], fill=R2, outline=OUT)  # atap genteng
d.line((7, 3, 84, 3), fill=R4)
for y in (6,):
    d.line((4, y, 87, y), fill=R1)
for x in range(9, 84, 8):
    d.line((x, 4, x, 5), fill=R0)
    d.line((x + 4, 7, x + 4, 9), fill=R0)
d.line((1, 10, 90, 10), fill=OUT)
im.save("assets/sprites/sign.png")
