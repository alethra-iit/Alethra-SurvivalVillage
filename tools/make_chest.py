# Peti tampak depan lurus: permukaan atas + muka depan. Bingkai tertutup + terbuka.
from PIL import Image, ImageDraw
O, G, GD, H, DARK = "#24130a", "#e8b23c", "#a87522", "#ffe79a", "#140a04"

def make(name, W, Hh, bh, lh, th):
    im = Image.new("RGBA", (W * 2, Hh))
    g = ImageDraw.Draw(im)
    for x, opened in ((0, False), (W, True)):
        x0, x1, bot = x + 2, x + W - 3, Hh - 3
        by = bot - bh      # tepi atas badan
        ly = by - lh       # tepi depan permukaan atas
        ty = ly - th       # tepi belakang permukaan atas
        bands = (x0 + 3, x1 - 4)
        def rows(y0, y1, colors, a=x0, b=x1):  # bidang bergradasi per pita
            for y in range(y0, y1 + 1):
                g.line([a, y, b, y], fill=colors[(y - y0) * len(colors) // (y1 - y0 + 1)])
        def straps(y0, y1, color):
            for s in bands: g.rectangle([s, y0, s+1, y1], fill=color)
        def edge(y0, y1):
            g.rectangle([x0, y0, x1, y1], outline=O)
            g.line([x0+1, y0+1, x0+1, y1-1], fill="#c98d4e"); g.line([x1-1, y0+1, x1-1, y1-1], fill="#4a2912")
        g.ellipse([x0, bot-3, x1, bot+2], fill=(0, 0, 0, 80))
        rows(by, bot, ["#9b5d2c", "#8a5026", "#73411e", "#5c3318"]); straps(by, bot, G); edge(by, bot)
        g.line([x0+2, (by+bot)//2, x1-2, (by+bot)//2], fill="#4a2912")
        if opened:
            rows(1, by - th, ["#5a3418", "#432610", "#331c0b"]); straps(2, by-th, GD); edge(1, by - th)
            g.rectangle([x0, by-th, x1, by], fill="#a86834", outline=O)     # bibir badan
            g.rectangle([x0+2, by-th+2, x1-2, by-2], fill=DARK)             # rongga
            for i in range(x0+4, x1-5, 3):
                cy = by - 4 - (i % 2) * 2
                g.rectangle([i, cy, i+2, cy+1], fill=G); g.point((i, cy), fill=H)
        else:
            rows(ty, ly, ["#8a5228", "#c07e42", "#e6ab69", "#d29052", "#b8773c"]); straps(ty, ly, G); edge(ty, ly)
            rows(ly, by, ["#a86834", "#8f5528", "#6e3e1c"]); straps(ly, by, GD); edge(ly, by)
            for cx in (x0, x1): g.point((cx, ty), fill=(0, 0, 0, 0))       # sudut membulat
            for cx in (x0+1, x1-1): g.point((cx, ty+1), fill=O)
            for s in bands: g.point((s, (ty+ly)//2), fill=H)
        mx = x + W // 2 - 1
        g.rectangle([mx-2, by-2, mx+3, by+3], fill=G, outline=O); g.rectangle([mx, by, mx+1, by+1], fill=O)
    im.save("assets/sprites/%s.png" % name)

make("chest", 32, 32, 10, 5, 8)
make("big_chest", 48, 40, 13, 7, 11)
