#!/usr/bin/env python3
"""Goblin (Tahap 6A) -> assets/sprites/mon_goblin.png. Jalankan dari akar proyek.
Sel 60x60, 1 piksel = 1 px dunia (sama dengan karakter); posisi = titik (30,30), telapak di baris 48.
Susunan sama dengan monster lain: baris = 8 arah (0=timur, searah jarum jam), kolom = 4 frame
(0 = diam); kolom 4-9 = tebasan (4-6 ancang-ancang, 7-9 ayunan). Disusun dari bola 3D (maju, kanan, tinggi) seperti make_sample_chars.py, tetapi
digambar langsung di ukuran akhir supaya pikselnya tajam."""
import math
from PIL import Image

N, CX, FOOT, FRAMES = 60, 29.5, 47.5, 10
# Tebasan: tangan pisau (maju, kanan, tinggi), arah bilah, condong badan.
SLASH = {
    4: ((0, 11, 18), (-.3, .3, .9), -.5),
    5: ((-3, 11, 25), (-.8, .3, .5), -1.5),
    6: ((-5, 11, 27), (-.9, .35, .2), -2),
    7: ((10, 5, 17), (.9, -.4, .1), 3),
    8: ((9, -3, 12), (.45, -.89, -.1), 3),
    9: ((6, 6, 10), (.7, -.2, .65), 1),
}
INK = (32, 20, 10, 255)                     # outline PANDUAN_ART
LIGHT = (-.5, -.62, .6)

def rgb(h): return tuple(int(h[i:i+2], 16) for i in (0, 2, 4)) + (255,)
def ramp(*h): return [rgb(c) for c in h]    # 5 nada, gelap -> terang

# Kulit limau lebih terang dan lebih kuning dari rumput; bayangannya kehijauan dingin.
SKIN = ramp("24482c", "4a7a2c", "8cb832", "bcd846", "e4ee7c")
CLOTH = ramp("4a1418", "7c201c", "ac3424", "d25630", "ee8444")    # merah bata
LEATHER = ramp("2c1a10", "4a2c18", "6e4424", "94602e", "b88444")
WOOD = ramp("3a2412", "5d3c1c", "8a5c2a", "b08040", "d4a860")
STEEL = ramp("3c3844", "605c66", "8a8688", "bcb8ac", "e8e2cc")
EAR = ramp("5a2c24", "8a4434", "b86448", "d48460", "e8a47c")      # bagian dalam telinga

def render(d, fr):
    a = d * math.pi / 4; ca, sa = math.cos(a), math.sin(a)
    s = (0, 1, 0, -1)[fr] if fr < 4 else 0   # ayunan kaki
    bob = (0, 0, 1.2, 0)[fr] if fr < 4 else 0
    pose = SLASH.get(fr)
    tilt = pose[2] if pose else 0
    px = {}                                  # (i,j) -> (kedalaman, nada, ramp, bagian)

    def project(f, r, z):
        x, y = f * ca - r * sa, f * sa + r * ca
        return CX + x, FOOT + y * .4 - z * .9, y * .9 + z * .45

    def ball(f, r, z, rad, t, part, bias=0):
        if not part.startswith(("leg", "boot")): f += tilt
        sx, sy, dz = project(f, r, z)
        for j in range(int(sy - rad) - 1, int(sy + rad) + 2):
            for i in range(int(sx - rad) - 1, int(sx + rad) + 2):
                if not (0 <= i < N and 0 <= j < N): continue
                nx, ny = (i - sx) / rad, (j - sy) / rad
                q = 1 - nx * nx - ny * ny
                if q < 0: continue
                near = dz + math.sqrt(q) * rad + bias
                if near <= px.get((i, j), (-1e9,))[0]: continue
                lit = nx * LIGHT[0] + ny * LIGHT[1] + math.sqrt(q) * LIGHT[2]
                tone = 4 if lit > .93 else 3 if lit > .72 else 2 if lit > .32 else 1 if lit > -.08 else 0
                px[i, j] = (near, tone, t, part)

    def limb(p, q, r0, r1, t, part, bias=0):
        n = int(math.dist(p, q) * 3) + 2
        for i in range(n):
            k = i / (n - 1)
            ball(*(u + (v - u) * k for u, v in zip(p, q)), r0 + (r1 - r0) * k, t, part, bias)

    # Kaki pendek bengkok dan telapak besar.
    for side in (-1, 1):
        step = s * side * 4.5 if not pose else (-side * 3.5 if fr >= 7 else -side * 1.5)
        lift = 3 if s * side > 0 else 2 if (fr == 2 and side == 1) else 0
        hip, foot = (0, side * 3.4, 9 + bob), (step, side * 4.6, 2 + lift)
        knee = (step * .5 + 2, side * 5, 5.5 + lift * .5 + bob * .5)
        leg = "leg%d" % side
        limb(hip, knee, 2.4, 1.9, SKIN, leg)
        limb(knee, foot, 1.9, 1.6, SKIN, leg)
        limb(foot, (step + 3, side * 4.8, 1.6 + lift), 2.3, 1.8, LEATHER, "boot%d" % side)

    # Badan agak membungkuk: tunik merah, sabuk, gesper, cawat.
    limb((-.5, 0, 10 + bob), (.8, 0, 17 + bob), 5.2, 5.6, CLOTH, "tunic")
    for r in (-3.5, 0, 3.5):                              # ujung tunik bergerigi
        limb((1.5, r, 10 + bob), (2, r * 1.15, 6.5 + bob), 2, .7, CLOTH, "hem")
    for n in range(20):                                   # sabuk mengelilingi pinggang
        t = n * math.tau / 20
        ball(math.cos(t) * 4.8, math.sin(t) * 5.2, 11 + bob, 1.3, LEATHER, "belt")
    ball(5.7, 0, 11 + bob, 1.6, ramp("5a3c10", "8a5e18", "c8942c", "ecc450", "fff09a"), "buckle", .5)

    # Lengan panjang; tangan kanan memegang pisau bergerigi.
    for side in (-1, 1):
        sw = -s * side * 3.6
        arm = "arm%d" % side
        sh, hand = (.5, side * 6, 18 + bob), (sw + 2.5, side * 9.2, 10 + bob)
        elbow = (sw * .5 - .5, side * 8.8, 13.5 + bob)
        if pose and side == 1:
            hand = pose[0]
            elbow = ((sh[0] + hand[0]) / 2 - 1, (sh[1] + hand[1]) / 2 + 2, (sh[2] + hand[2]) / 2 - 2)
        ball(*sh, 2.7, LEATHER, "pad%d" % side, .3)       # pelindung bahu
        limb(sh, elbow, 2, 1.7, SKIN, arm)
        limb(elbow, hand, 1.7, 1.9, SKIN, arm)
        ball(*hand, 2.4, SKIN, "hand%d" % side, .2)
        if side == 1:
            f, r, z = hand
            limb((f - 1, r, z), (f + 1, r, z + .5), 1.4, 1.4, WOOD, "grip", .6)
            limb((f + 1.5, r - 1.6, z + .8), (f + 1.5, r + 1.6, z + .8), .9, .9, LEATHER, "guard", .8)
            if pose:
                v = pose[1]
                limb(tuple(h + u * 2 for h, u in zip(hand, v)), tuple(h + u * 10 for h, u in zip(hand, v)), 1.7, .5, STEEL, "blade", .8)
            else:
                limb((f + 2, r, z + 1.5), (f + 5.5, r + .8, z + 8), 1.7, .5, STEEL, "blade", .8)

    # Syal, lalu kepala besar dengan telinga lebar.
    limb((1, -3.6, 19.5 + bob), (1, 3.6, 19.5 + bob), 2.8, 2.8, CLOTH, "scarf")
    limb((-4, 1, 19 + bob), (-8 - s, 2.5, 14 + bob + abs(s)), 2, .8, CLOTH, "tail")
    z = 26.5 + bob
    ball(1.2, 0, z, 8, SKIN, "head")
    ball(2.6, 0, z - 3, 5.6, SKIN, "head")                # rahang
    for side in (-1, 1):
        root, mid, tip = (.5, side * 6.5, z), (-3.5, side * 11, z + 3), (-9, side * 15, z + 7.5 - abs(s) * .8)
        ear = "ear%d" % side
        limb(root, mid, 3.2, 2.4, SKIN, ear)
        limb(mid, tip, 2.4, .6, SKIN, ear)
        limb((.6, side * 8, z + .5), (-3, side * 11.4, z + 3.2), 1.3, .7, EAR, ear, 1.2)
    limb((8, 0, z - .8), (11, 0, z - 2), 2.1, 1.2, SKIN, "nose", .6)   # hidung mancung
    for f, r, h in ((1, 0, 9.5), (-2, -1.8, 8), (-2, 2, 7)):   # jambul
        limb((0, r * .5, z + 6), (f - 3, r, z + h + 1.5), 1.6, .5, LEATHER, "tuft")

    # Warna, lalu garis pemisah antar bagian supaya bentuknya terbaca.
    out = Image.new("RGBA", (N, N))
    for (i, j), (near, tone, t, part) in px.items():
        for u, v in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            o = px.get((i + u, j + v))
            gap = .6 if o and o[3].startswith("ear") and part == "head" else 3.2
            if o and o[3] != part and o[0] - near > gap:
                tone = max(0, tone - 2); break
        out.putpixel((i, j), t[tone])

    # Wajah: digambar per piksel, hanya bila bagian depan kepala terlihat.
    def dot(i, j, col, on=("head", "nose", "ear-1", "ear1")):
        if px.get((i, j), (0, 0, 0, None))[3] in on: out.putpixel((i, j), col)

    y_front = sa                                          # 1 = menghadap kamera
    if y_front > -.5:
        for side in (-1, 1):
            f, r = 7.6 + tilt, side * 3.4
            if f * sa + r * ca < 1.5: continue            # mata di sisi belakang
            sx, sy, _ = project(f, r, z + .8)
            i, j = int(round(sx)), int(round(sy))
            lean = 1 if (CX - i) > 0 else -1              # arah ke tengah wajah
            narrow = abs(d - 2) == 2 or d == 6            # tampak samping
            cols = (-lean, 0, lean) if narrow else (-1, 0, 1)
            for u in cols:
                dot(i + u, j, rgb("ffd830")); dot(i + u, j + 1, rgb("e89c18"))
                dot(i + u, j - 1, INK)                    # alis
            dot(i + lean, j - 2, INK)
            dot(i, j, INK); dot(i, j + 1, INK)            # pupil
            dot(i - 1 if i > CX else i + 1, j, rgb("fff8c0"))
        if y_front > .5:                                  # mulut dan taring
            sx, sy, _ = project(7.8 + tilt, 0, z - 4.6)
            i, j = int(round(sx)), int(round(sy))
            for u in range(-3, 4): dot(i + u, j - (abs(u) == 3), INK)
            for u in (-2, 2): dot(i + u, j - 1, rgb("fff4d8"))
        elif y_front > -.2:                               # profil: garis mulut dan satu taring
            sx, sy, _ = project(7.2 + tilt, 0, z - 4.4)
            i, j = int(round(sx)), int(round(sy))
            back = 1 if i < CX else -1
            for u in range(3): dot(i + back * u, j, INK)
            dot(i + back, j - 1, rgb("fff4d8"))

    # Outline luar 1 px.
    ring = [(i, j) for j in range(N) for i in range(N) if (i, j) not in px
            and any((i + u, j + v) in px for u, v in ((1, 0), (-1, 0), (0, 1), (0, -1)))]
    for p in ring: out.putpixel(p, INK)
    return out

def main():
    sheet = Image.new("RGBA", (N * FRAMES, N * 8))
    for d in range(8):
        for fr in range(FRAMES): sheet.paste(render(d, fr), (fr * N, d * N))
    sheet.save("assets/sprites/mon_goblin.png")
    print("goblin")

if __name__ == "__main__":
    main()
