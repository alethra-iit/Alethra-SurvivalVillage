#!/usr/bin/env python3
"""Sprite item jatuh: tiap ikon di items.png diperkecil ke 12x12 + garis tepi, urutan sel sama.
Ditampilkan 2x seperti sprite dunia. Jalankan ulang setelah make_icons.py."""
from PIL import Image

SRC = Image.open("assets/sprites/items.png").convert("RGBA")
OUT_LINE = (38, 26, 30, 255)
out = Image.new("RGBA", (SRC.width // 32 * 12, SRC.height // 32 * 12))
for cy in range(SRC.height // 32):
    for cx in range(SRC.width // 32):
        cell = SRC.crop((cx * 32, cy * 32, cx * 32 + 32, cy * 32 + 32))
        box = cell.getbbox()
        if not box: continue
        art = cell.crop(box)
        k = 10 / max(art.size)  # sisakan 1 px untuk garis tepi
        art = art.resize((max(1, round(art.width * k)), max(1, round(art.height * k))), Image.LANCZOS)
        art.putalpha(art.getchannel("A").point(lambda a: 255 if a > 100 else 0))
        im = Image.new("RGBA", (12, 12))
        im.paste(art, ((12 - art.width) // 2, (12 - art.height) // 2))
        a, done = im.getchannel("A").load(), im.copy()
        for y in range(12):
            for x in range(12):
                if not a[x, y] and any(0 <= x+i < 12 and 0 <= y+j < 12 and a[x+i, y+j] for i, j in ((1,0),(-1,0),(0,1),(0,-1))):
                    done.putpixel((x, y), OUT_LINE)
        out.paste(done, (cx * 12, cy * 12))
out.save("assets/sprites/drops.png")
