# Tembok batu (Tahap 4B): batu hangat bersusun, bibir krem, gerigi, lumut, bayangan lembut.
# Gaya referensi/acuan_gaya.png, digambar dari nol. Tembok kayu dibuat tools/make_palisade.py.
# Lembar 80 sel 24x48: mask (N=1 E=2 S=4 W=8) + 16 ujung utara + 32 ujung selatan;
# 64..79 = mask dengan susunan gerigi cermin, untuk pengapit gerbang desa sebelah kiri.
# Baris layar = gy + 24 - tinggi; alas (gy 0..23, tebal 12) sama dengan collision.
# Jalankan dari akar proyek: python3 tools/make_walls3d.py   (perlu Pillow)
import random
from PIL import Image

def rgb(h, a=255): return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (a,)
INK = rgb("20140a"); MORTAR = rgb("4a4636")
# Palet Batu di PANDUAN_ART.md ditambah nada antara yang hangat.
S = [rgb(c) for c in ("4a4636", "70633a", "8f8a6c", "a39c7c", "b8b090", "dcd4b0")]
MOSS = [rgb(c) for c in ("2c472c", "416a32", "5f8a36", "8fae45")]
W, H, TOP, TALL, RISE = 24, 48, 24, 15, 5   # tinggi dinding dan gerigi (sama ke semua arah), px art
LO, HI = 5, 19
MW = 5   # lebar gerigi deret tegak, di kedua tepi lantai
FACE = 12   # deret mendatar digambar tipis (FACE..HI) agar terbaca tampak depan, sejajar pilar gerbang

def block_id(x, z):
    """Susunan batu pada muka depan; z = baris dari bawah bibir. Berulang tiap 24 px."""
    course = min(2, z // 4)
    cuts = ((0, 9, 16), (4, 12, 20), (1, 8, 17))[course]
    k = 0
    for i, c in enumerate(cuts):
        if x % 24 >= c: k = i + 1
    return course, k % len(cuts), x % 24 in cuts

def front(x, z, height):
    if z <= 1: return S[5] if z == 0 else S[4]          # bibir atas
    if z == 2: return MORTAR
    v = z - 3
    course, k, seam = block_id(x, v)
    if seam or v % 4 == 3: return MORTAR
    n = (2, 3, 2, 4, 3, 2, 3, 4, 2)[(course * 3 + k) % 9]
    if v % 4 == 0: n += 1                               # sorot atas batu
    if v % 4 == 2: n -= 1
    if z >= height - 2: n -= 1                          # pangkal gelap
    r = random.Random(x * 131 + z * 17).random()
    if r < 0.09: n -= 1
    if z >= height - 3 and r > 0.72: return MOSS[1 if r < 0.9 else 2]
    return S[max(1, min(5, n))]

def top_face(x, gy, lit_left, dark_right):
    """Lantai jalan di atas tembok: lebih gelap dari muka atas gerigi."""
    if dark_right: return S[1]
    if lit_left: return S[4]
    if (gy % 6 == 0) or ((x + (gy // 6 % 2) * 4) % 8 == 0): return S[1]
    return S[2] if random.Random(x * 7 + gy * 53).random() > 0.15 else S[3]

def cell(mask, capN, capS, shift=6):
    arms = []
    across = mask & 10 or not mask & 5              # ada lengan mendatar
    south = FACE if mask & 10 else LO
    if mask & 1: arms.append((LO, HI, 0, HI))
    if mask & 4: arms.append((LO, HI, south, 24))
    if mask & 8: arms.append((-8, HI, FACE, HI))      # lewat tepi sel: antar petak menyambung
    if mask & 2: arms.append((LO, 32, FACE, HI))
    if not arms: arms.append((LO, HI, FACE, HI))
    ground = {(x, y) for a, b, c, d in arms for x in range(a, b) for y in range(c, d)}
    # Lantai dilebihkan ke utara agar menyambung; yang di atas -2 hanya untuk hitung tepi.
    if mask & 1 and not capN: ground |= {(x, y) for x in range(LO, HI) for y in range(-6, 0)}
    vol = {p: TALL for p in ground}
    corner = mask & 5 and mask & 10
    for x, y in ground:
        # Gerigi mendatar: di tepi depan, satu bidang dengan muka tembok. Gigi utuh di tiap
        # petak, supaya tidak ada gigi terpotong di ujung tembok.
        if across and FACE <= y < HI and HI - 4 <= y and (x - shift) % 12 < 6 and (mask & 10 or LO <= x < HI):
            if not (mask & 5 and LO <= x < HI): vol[x, y] = TALL + RISE
        # Gerigi tegak: kubus setinggi gerigi mendatar, berjarak sama (tiap 12 px).
        in_run = (mask & 1 and 0 <= y < FACE) or (mask & 4 and y >= HI) or (not across and y >= 0)
        if in_run and (x < LO + MW or x >= HI - MW) and 2 <= y % 12 < 6: vol[x, y] = TALL + RISE
    if corner:   # tiang sudut: selebar tembok tegak, sedikit lebih tinggi dari gerigi
        for x in range(LO, HI):
            for y in range(FACE, HI): vol[x, y] = TALL + RISE + 1

    pix = {}   # (x, baris) -> (warna, permukaan)
    for gy in sorted({y for _, y in vol}):
        for x in [x for x, y in vol if y == gy]:
            h = vol[x, gy]; row = gy + TOP - h
            left = (x - 1, gy) not in vol or vol[x - 1, gy] < h
            right = (x + 1, gy) not in vol or vol[x + 1, gy] < h
            back = (x, gy - 1) not in vol or vol[x, gy - 1] < h
            if h > TALL:   # puncak gigi: terang, bertepi gelap agar terbaca sebagai kubus
                col = S[1] if back or left or right else S[5]
            else:
                col = top_face(x, gy, left or back, right)
            pix[x, row] = (col, h)
            low = vol.get((x, gy + 1), 0)
            if low < h:                      # muka depan sampai permukaan di depannya
                for z in range(h - low):
                    up = h - TALL
                    if low == 0 and z >= up: c = front(x, z - up, TALL)   # badan tembok menerus
                    else:                                                 # muka gigi
                        c = S[4] if z == 0 else S[2]
                        if left or right: c = S[1]
                        if z == h - low - 1: c = S[0]     # pangkal gigi
                    if right and low == 0 and z >= up + 2 and c != MORTAR: c = S[1]
                    pix[x, row + 1 + z] = (c, h)
    body = Image.new("RGBA", (W, H))
    seam = TOP - TALL - 2 if mask & 1 and not capN else -99
    for (x, y), (c, _) in pix.items():
        if 0 <= x < W and max(0, seam) <= y < H:
            edge = any((x + dx, y + dy) not in pix for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))
            body.putpixel((x, y), INK if edge else c)
    # Bayangan tanah lembut: bawah deretan mendatar, kanan deretan tegak.
    out = Image.new("RGBA", (W, H))
    for x in range(W):
        for y in range(24):
            if (x, y) in ground: continue
            a = 0
            for k, al in ((1, 105), (2, 85), (3, 60), (4, 36)):
                if (x - k, y) in ground or (x, y - k) in ground: a = al; break
            if a: out.putpixel((x, y + TOP), (22, 28, 10, a))
    for x in range(W):                      # bayangan di bawah muka depan baris paling selatan
        if (x, 23) in ground and not mask & 4:
            for k, al in ((0, 90), (1, 50)): out.putpixel((x, min(47, 23 + TOP + 1 + k)), (22, 28, 10, al))
    out.alpha_composite(body)
    # Pangkal menyatu dengan tanah: garis bawah tidak hitam lurus, tanah menutup kaki batu.
    soil = (78, 56, 26)
    for x in range(W):
        if mask & 4 and LO <= x < HI: continue      # badan berlanjut ke selatan
        solid = [y for y in range(TOP, H) if body.getpixel((x, y))[3]]
        if not solid: continue
        b = max(solid); r = random.Random(x * 97 + 5)   # per kolom: antar petak menyambung
        out.putpixel((x, b), soil + (255,))
        if r.random() < 0.45: out.putpixel((x, b - 1), soil + (255,))
        if r.random() < 0.3: out.putpixel((x, b - 1), MOSS[r.choice((1, 2))])
        deep = r.choice((2, 2, 3, 3, 4))
        for k in range(1, deep + 2):
            if b + k < H: out.putpixel((x, b + k), soil + (165 if k < 3 else 90,))
    return out

sheet = Image.new("RGBA", (W * 80, H))
for i in range(64): sheet.paste(cell(i % 16, bool(i & 16), bool(i & 32)), (i * W, 0))
for m in range(16): sheet.paste(cell(m, False, False, 0), ((64 + m) * W, 0))
sheet.save("assets/sprites/wall_stone.png")
