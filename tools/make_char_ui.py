"""Potong aset menu Karakter dari referensi/acuan_menu_karakter.png ke assets/ui/."""
from PIL import Image

SRC = Image.open("referensi/acuan_menu_karakter.png").convert("RGBA")
K = 420 / 516  # skala acuan -> viewport 960x540

def scaled(box):
    im = SRC.crop(box)
    return im.resize((round(im.width * K), round(im.height * K)), Image.LANCZOS)

def patch(name, box, c, fill_at, e=None):
    """Nine-patch: 4 sudut asli, tepi dari tengah sisi (bebas teks), isi warna polos."""
    im = scaled(box)
    w, h, m = im.width, im.height, 8
    out = Image.new("RGBA", (2 * c + m, 2 * c + m), im.getpixel(fill_at))
    xs, ys = [(0, 0, c), (c, w // 8 * 1, m), (c + m, w - c, c)], [(0, 0, c), (c, h // 2, m), (c + m, h - c, c)]
    if name.startswith(("tab", "btn")):
        xs[1] = (c, c + 2, m)  # tepi atas di dekat sudut: tidak ada teks
    for i, (dx, sx, sw) in enumerate(xs):
        for j, (dy, sy, sh) in enumerate(ys):
            if i == 1 and j == 1:
                continue
            piece = im.crop((sx, sy, sx + sw, sy + sh))
            if e and i == 1:  # sisi atas/bawah: hanya setebal bingkai
                y = 0 if j == 0 else sh - e
                piece, dy = piece.crop((0, y, sw, y + e)), dy + y
            elif e and j == 1:  # sisi kiri/kanan
                x = 0 if i == 0 else sw - e
                piece, dx = piece.crop((x, 0, x + e, sh)), dx + x
            out.paste(piece, (dx, dy))
    if name.startswith("panel"):  # sisi bawah = cermin sisi atas (potongan bawah acuan rusak)
        out.paste(out.crop((0, 0, out.width, c)).transpose(Image.FLIP_TOP_BOTTOM), (0, out.height - c))
    out.save("assets/ui/%s.png" % name)

doll = scaled((37, 111, 452, 627))
# Hapus ksatria acuan: isi tiap baris dengan gradasi dari kedua sisinya.
L, R = 93, 245
for y in range(76, 340):
    a, b = doll.getpixel((L, y)), doll.getpixel((R, y))
    for x in range(L + 1, R):
        t = (x - L) / (R - L)
        doll.putpixel((x, y), tuple(round(p + (q - p) * t) for p, q in zip(a, b)))
doll.save("assets/ui/paperdoll.png")
patch("panel_gold", (721, 111, 1052, 494), 20, (14, 150), e=7)
patch("panel_steel", (461, 111, 711, 494), 18, (20, 300), e=7)
patch("tab_on", (186, 59, 411, 108), 14, (20, 20))
patch("tab_off", (425, 59, 651, 108), 14, (20, 20))
patch("btn_brown", (737, 359, 1036, 413), 12, (20, 22))
patch("btn_slate", (737, 423, 1036, 476), 12, (20, 22))
patch("btn_item", (473, 222, 699, 275), 10, (16, 21))
