#!/usr/bin/env python3
"""Serigala, Skeleton, Orc, Slime, Laba-laba, Kelelawar, Golem, Penguasa Retakan (Tahap 6B) -> assets/sprites/mon_<jenis>.png. Jalankan dari akar proyek.
Gaya sama dengan tools/make_goblin.py: bola 3D (maju, kanan, tinggi), 5 nada per bahan, cahaya
kiri atas, garis pemisah antar bagian, wajah per piksel, outline #20140a, 1 piksel = 1 px dunia.
Susunan lembar tetap: baris = 8 arah (0=timur, searah jarum jam), kolom 0-3 jalan (0 = diam),
4-6 ancang-ancang serangan, 7-9 serangan.
Posisi = tengah sel; baris telapak mengikuti bayangan di scripts/enemies/art.gd."""
import math
from PIL import Image
from make_goblin import rgb, ramp, INK, LIGHT, SKIN as _G, CLOTH, LEATHER, WOOD, STEEL

# Serigala: abu kebiruan (dingin, lepas dari rumput dan jalan), perut krem.
FUR = ramp("262a40", "424a68", "6a7492", "949eb8", "c4cad8")
CREAM = ramp("6a5a4c", "9a8874", "c8b898", "e8dcbc", "fff6dc")
PINK = ramp("4a2428", "6e3438", "9a4c4c", "bc6c64", "d89084")
# Skeleton: tulang pucat dengan bayangan cokelat, kain nila, besi berkarat.
NOTCH = ramp("3a3440", "5c5660", "8a8688", "bcb8ac", "e8e2cc")
BONE = ramp("5c4a44", "8e7c68", "cabc9a", "ece4c6", "fffbe8")
INDIGO = ramp("18142c", "28224a", "3c356c", "564e8e", "766eac")
RUST = ramp("3a1c14", "6a3018", "9a4c24", "b8b0a0", "e8e2cc")
# Orc: hijau toska gelap, beda dari limau goblin dan hijau rumput.
HIDE = ramp("103434", "1c574c", "2e7e68", "48a882", "7ccca0")
IRON = ramp("1c1a22", "322e3a", "504c58", "76727a", "a8a298")
HAIR = ramp("120c10", "221820", "342630", "4a3844", "68525a")

class Art:
    def __init__(s, d, n, foot, squash=.4):
        a = d * math.pi / 4
        s.d, s.n, s.foot, s.squash = d, n, foot, squash
        s.ca, s.sa, s.cx, s.px = math.cos(a), math.sin(a), n / 2 - .5, {}
        s.tilt = 0                          # condong badan saat menyerang (kaki tetap)

    def project(s, f, r, z):
        x, y = f * s.ca - r * s.sa, f * s.sa + r * s.ca
        return s.cx + x, s.foot + y * s.squash - z * .9, y * .9 + z * .45

    def ball(s, f, r, z, rad, t, part, bias=0):
        if not part.startswith(("leg", "boot", "foot", "paw")): f += s.tilt
        sx, sy, dz = s.project(f, r, z)
        for j in range(int(sy - rad) - 1, int(sy + rad) + 2):
            for i in range(int(sx - rad) - 1, int(sx + rad) + 2):
                if not (0 <= i < s.n and 0 <= j < s.n): continue
                nx, ny = (i - sx) / rad, (j - sy) / rad
                q = 1 - nx * nx - ny * ny
                if q < 0: continue
                near = dz + math.sqrt(q) * rad + bias
                if near <= s.px.get((i, j), (-1e9,))[0]: continue
                lit = nx * LIGHT[0] + ny * LIGHT[1] + math.sqrt(q) * LIGHT[2]
                tone = 4 if lit > .93 else 3 if lit > .72 else 2 if lit > .32 else 1 if lit > -.08 else 0
                s.px[i, j] = (near, tone, t, part)

    def limb(s, p, q, r0, r1, t, part, bias=0):
        n = int(math.dist(p, q) * 3) + 2
        for i in range(n):
            k = i / (n - 1)
            s.ball(*(u + (v - u) * k for u, v in zip(p, q)), r0 + (r1 - r0) * k, t, part, bias)

    def image(s):
        out = Image.new("RGBA", (s.n, s.n))
        for (i, j), (near, tone, t, part) in s.px.items():
            for u, v in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                o = s.px.get((i + u, j + v))
                if o and o[3] != part and o[0] - near > 2.6:
                    tone = max(0, tone - 2); break
            out.putpixel((i, j), t[tone])
        s.out = out
        return out

    def dot(s, i, j, col, on):
        if s.px.get((i, j), (0, 0, 0, None))[3] in on: s.out.putpixel((i, j), col)

    def at(s, f, r, z):
        x, y, _ = s.project(f + s.tilt, r, z)
        return int(round(x)), int(round(y))

    def seen(s, f, r):                      # titik di sisi yang menghadap kamera
        return s.sa > -.5 and f * s.sa + r * s.ca > 1

    def finish(s):
        ring = [(i, j) for j in range(s.n) for i in range(s.n) if s.out.getpixel((i, j))[3] == 0
                and any((i + u, j + v) in s.px for u, v in ((1, 0), (-1, 0), (0, 1), (0, -1)))]
        for p in ring: s.out.putpixel(p, INK)
        return s.out

def gait(fr):
    return ((0, 1, 0, -1)[fr], (0, 0, 1.2, 0)[fr]) if fr < 4 else (0, 0)

def wolf(d, fr):
    a = Art(d, 60, 47.5, .5)
    s, bob = gait(fr)
    tilt, bob, gape = {4: (-1, -1.5, 0), 5: (-3, -3, 0), 6: (-4, -4, 1),
                       7: (3, 1, 4), 8: (5, 0, 3), 9: (3, -1, 0)}.get(fr, (0, bob, 0))
    a.tilt = tilt
    for f, side, ph in ((8, -1, 1), (8, 1, -1), (-9, -1, -1), (-9, 1, 1)):
        lift = 3 if s * ph > 0 else 2 if (fr == 2 and ph == 1) else 0
        foot = (f + s * ph * 5 + 1, side * 6, 1.8 + lift)
        hip = (f, side * 4.2, 13 + bob)
        knee = (f + s * ph * 2 + (1.5 if f > 0 else -3), side * 6, 7 + lift * .5)
        leg = "leg%d%d" % (f > 0, side)
        hip = (hip[0] + tilt, hip[1], hip[2])
        if fr >= 7 and f > 0: foot = (f + 7, foot[1], 6)      # kaki depan menerkam
        a.limb(hip, knee, 3.6 if f < 0 else 3, 2, FUR, leg)
        a.limb(knee, foot, 2, 1.6, FUR, leg)
        a.ball(foot[0] + 1, foot[1], foot[2] - .2, 2.3, CREAM, "paw%d%d" % (f > 0, side))
    a.limb((-9, 0, 15 + bob), (1, 0, 15 + bob), 5.8, 6, FUR, "body")
    a.limb((1, 0, 15.5 + bob), (7, 0, 16 + bob), 6.4, 6.8, FUR, "body")           # dada
    for side in (-1, 1): a.ball(6, side * 3, 15 + bob, 5.6, FUR, "body")       # bahu
    a.limb((-6, 0, 12 + bob), (7, 0, 12 + bob), 3.6, 4.8, CREAM, "body")
    for f in (-7, -3, 1, 5):                                          # surai punggung
        a.limb((f, 0, 20 + bob), (f - 3, 0, 23.5 + bob - abs(f) * .1), 1.9, .5, FUR, "mane")
    a.limb((-13, 0, 17 + bob), (-18, s * 2.5, 19 + bob), 3, 3.6, FUR, "tail")
    a.limb((-18, s * 2.5, 19 + bob), (-22, s * 4, 23 + bob), 3.4, 1, FUR, "tail")
    a.ball(-22, s * 4, 23 + bob, 1.6, CREAM, "tail")
    z = 22 + bob
    a.limb((7, 0, 17 + bob), (11, 0, z - 1), 5, 4.6, FUR, "neck")
    a.ball(12, 0, z, 6.2, FUR, "head")
    for side in (-1, 1):
        a.ball(12, side * 4, z - 2, 2.8, CREAM, "head")                        # pipi
        a.limb((10.5, side * 3.2, z + 4), (9, side * 6, z + 11), 2.6, .5, FUR, "ear%d" % side)
        a.limb((11.6, side * 3.6, z + 5), (10.6, side * 4.8, z + 8.5), 1.1, .5, PINK, "ear%d" % side, 1)
    a.limb((15, 0, z - 1.5), (20.5, 0, z - 2.8), 3.2, 2, CREAM, "muzzle")
    a.limb((15, 0, z + .3), (19, 0, z - 1), 1.8, 1.2, FUR, "muzzle", .5)
    a.ball(21.8, 0, z - 2, 1.6, HAIR, "nose", .8)
    if gape:                                                           # rahang terbuka
        a.limb((13, 0, z - 4), (18.5, 0, z - 4 - gape * 1.5), 2.2, 1.2, CREAM, "maw")
        a.limb((14, 0, z - 4), (18, 0, z - 3.5 - gape), 1.6, 1, PINK, "tongue", .5)
    a.image()
    face = ("head", "muzzle", "neck", "ear-1", "ear1")
    for side in (-1, 1):
        if not a.seen(5, side * 3): continue
        i, j = a.at(17, side * 3, z + 1.2)
        for u in (-1, 0, 1):
            a.dot(i + u, j - 1, INK, face)
            a.dot(i + u, j, rgb("ffd830"), face)
        a.dot(i, j, INK, face); a.dot(i, j + 1, rgb("e89c18"), face)
    if a.sa > .5:                                                       # taring
        i, j = a.at(20, 0, z - 5)
        for u in range(-2, 3): a.dot(i + u, j, INK, face)
        for u in (-2, 2): a.dot(i + u, j + 1, rgb("fff4d8"), face)
    return a.finish()

def skeleton(d, fr):
    a = Art(d, 60, 47.5)
    s, bob = gait(fr)
    pose = {4: ((0, 10, 22), (-.3, .2, .9), -.5), 5: ((-3, 10, 29), (-.7, .2, .7), -1.5),
            6: ((-5, 10, 31), (-.95, .2, .2), -2), 7: ((10, 6, 23), (.9, -.2, .4), 2),
            8: ((11, 1, 16), (.8, -.5, -.2), 3), 9: ((8, 3, 13), (.8, -.2, -.45), 2)}.get(fr)
    a.tilt = pose[2] if pose else 0
    for side in (-1, 1):
        step = s * side * 4.5
        lift = 3 if s * side > 0 else 2 if (fr == 2 and side == 1) else 0
        hip, foot = (0, side * 3, 13 + bob), (step, side * 4.2, 2 + lift)
        knee = (step * .5 + 1.5, side * 4, 7.5 + lift * .5 + bob * .5)
        leg = "leg%d" % side
        a.limb(hip, knee, 1.6, 1.3, BONE, leg); a.ball(*knee, 2, BONE, leg)
        a.limb(knee, foot, 1.3, 1.1, BONE, leg)
        a.limb(foot, (step + 3, side * 4.4, 1.4 + lift), 1.8, 1.4, BONE, "foot%d" % side)
    a.ball(0, 0, 13 + bob, 3.4, BONE, "pelvis")
    a.limb((-1, 0, 13 + bob), (-1, 0, 24 + bob), 1.7, 1.7, BONE, "spine")
    a.ball(-.5, 0, 19 + bob, 3.6, INDIGO, "hollow")                      # rongga dada gelap
    for k, z in enumerate((17, 20, 23)):                                 # tulang rusuk
        w = (4, 5, 5.6)[k]
        for n in range(17):
            t = math.pi * (n / 16 - .5) * 1.7
            a.ball(math.cos(t) * 4.2 - .5, math.sin(t) * w, z + bob, 1.05, BONE, "rib%d" % k)
    a.limb((3.6, 0, 17 + bob), (3.6, 0, 23 + bob), 1, 1, BONE, "sternum", .3)
    for n in range(18):                                                  # ikat pinggang
        t = n * math.tau / 18
        a.ball(math.cos(t) * 3.8, math.sin(t) * 4.4, 13.5 + bob, 1.4, LEATHER, "belt")
    for r, f in ((-2.5, 3), (0, 3.6), (2.5, 3), (-2, -3), (2, -3)):      # cawat sobek
        a.limb((f, r, 13 + bob), (f + .5 - s * .6, r * 1.3, 6.5 + bob + abs(r) * .5), 2.2, .8, INDIGO, "cloth")
    for r in (-3, 0, 3):                                                 # jubah compang-camping
        a.limb((-3.5, r, 24 + bob), (-6 - s, r * 1.5, 10 + bob + abs(r)), 2.6, 1, INDIGO, "cape")
    for side in (-1, 1):
        sw = -s * side * 3.6
        sh, hand = (0, side * 6.4, 23.5 + bob), (sw + 2.5, side * 9, 14 + bob)
        elbow = (sw * .5 - .5, side * 8.8, 18.5 + bob)
        arm = "arm%d" % side
        if pose and side == 1:
            hand = pose[0]
            elbow = ((sh[0] + hand[0]) / 2 - 1, (sh[1] + hand[1]) / 2 + 2, (sh[2] + hand[2]) / 2 - 2)
        a.ball(*sh, 2.3, IRON if side < 0 else BONE, "pad%d" % side, .3)
        a.limb(sh, elbow, 1.3, 1.1, BONE, arm); a.ball(*elbow, 1.6, BONE, arm)
        a.limb(elbow, hand, 1.1, 1.1, BONE, arm)
        a.ball(*hand, 2.1, BONE, "hand%d" % side, .2)
    f, r, z = sw + 2.5, 9, 14 + bob                                       # pedang berkarat
    if pose:
        h, v = pose[0], pose[1]
        a.limb(h, tuple(p + u * 3 for p, u in zip(h, v)), 1.2, 1.2, LEATHER, "grip", .6)
        a.limb(tuple(p + u * 3 for p, u in zip(h, v)), tuple(p + u * 15 for p, u in zip(h, v)), 2.1, .7, NOTCH, "blade", .8)
        a.ball(*(p + u * 7 for p, u in zip(h, v)), 1.1, RUST, "blade", 1.6)
    else:
        a.limb((f - 1, r, z - .5), (f + 1.5, r, z + .5), 1.2, 1.2, LEATHER, "grip", .6)
        a.limb((f + 2, r - 2.4, z + 1), (f + 2, r + 2.4, z + 1), 1.1, 1.1, RUST, "guard", .8)
        a.limb((f + 3, r, z + 2), (f + 9, r + 1, z + 15), 2.1, .7, NOTCH, "blade", .8)
        for k in (.25, .65):                                                 # noda karat
            a.ball(f + 3 + 6 * k, r + k, z + 2 + 13 * k, 1.1, RUST, "blade", 1.6)
    z = 31.5 + bob
    a.ball(.8, 0, z, 7.4, BONE, "head")
    a.ball(2.8, 0, z - 4.6, 4, BONE, "jaw")
    a.image()
    face = ("head", "jaw")
    for side in (-1, 1):
        if not a.seen(5, side * 3.2): continue
        narrow = d in (0, 4)
        i, j = a.at(4.6 if narrow else 7.4, side * 3, z - .4)
        for u in ((-1, 0) if narrow else (-1, 0, 1)):
            for v in (-1, 0, 1, 2):
                if abs(u) == 1 and v in (-1, 2): continue
                a.dot(i + u, j + v, INK, face)
        a.dot(i, j, rgb("ff5030"), face); a.dot(i, j + 1, rgb("c02820"), face)
    if a.sa > .5:
        i, j = a.at(7.6, 0, z - 3)
        a.dot(i, j, INK, face); a.dot(i, j + 1, INK, face)               # hidung
        i, j = a.at(7, 0, z - 5.6)
        for u in range(-3, 4):
            a.dot(i + u, j, INK, face)
            if u % 2 == 0: a.dot(i + u, j + 1, INK, face)
    elif a.sa > -.2:
        i, j = a.at(6.5, 0, z - 5)
        back = 1 if i < a.cx else -1
        for u in range(4): a.dot(i + back * u, j, INK, face)
    return a.finish()

def orc(d, fr):
    a = Art(d, 96, 74)
    s, bob = gait(fr)
    # (tangan kanan, sudut kapak dalam derajat: minus = ke belakang, plus = ke depan, condong)
    pose = {4: ((1, 16, 28), -20, -1), 5: ((-3, 15, 38), -45, -2.5), 6: ((-5, 15, 40), -65, -3),
            7: ((11, 13, 34), 40, 2), 8: ((15, 9, 22), 100, 4), 9: ((11, 11, 21), 110, 2)}.get(fr)
    a.tilt = pose[2] if pose else 0
    for side in (-1, 1):
        step = s * side * 5.5
        lift = 4 if s * side > 0 else 2.5 if (fr == 2 and side == 1) else 0
        hip, foot = (0, side * 5, 14 + bob), (step, side * 7, 3 + lift)
        knee = (step * .5 + 1.5, side * 7, 8.5 + lift * .5 + bob * .5)
        leg = "leg%d" % side
        a.limb(hip, knee, 4.6, 3.6, LEATHER, leg)
        a.limb(knee, foot, 3.6, 3.2, IRON, "boot%d" % side)
        a.limb(foot, (step + 4, side * 7.2, 2.4 + lift), 3.8, 2.8, IRON, "boot%d" % side)
    a.limb((0, 0, 15 + bob), (.5, 0, 27 + bob), 7.6, 10, HIDE, "torso")
    for n in range(28):
        t = n * math.tau / 28
        a.ball(math.cos(t) * 7.4, math.sin(t) * 8, 16 + bob, 2, LEATHER, "belt")
    a.ball(8.8, 0, 16 + bob, 2.6, ramp("5a3c10", "8a5e18", "c8942c", "ecc450", "fff09a"), "buckle", .6)
    for r in (-3.5, 0, 3.5):
        a.limb((7, r, 15 + bob), (8 - s * .5, r * 1.2, 7 + bob), 2.8, 1.2, CLOTH, "cloth")
    for side in (-1, 1):                                                  # tali silang dada
        a.limb((8.2, side * 7, 30 + bob), (9.2, -side * 4, 20 + bob), 1.4, 1.4, LEATHER, "strap", 1)
    for side in (-1, 1):
        sw = -s * side * 4
        sh, hand = (0, side * 11.5, 29 + bob), (sw + 3, side * 15.5, 15 + bob)
        elbow = (sw * .5 - .5, side * 15.5, 22 + bob)
        arm = "arm%d" % side
        if pose and side == 1:
            hand = pose[0]
            elbow = ((sh[0] + hand[0]) / 2 - 1, (sh[1] + hand[1]) / 2 + 3, (sh[2] + hand[2]) / 2 - 2)
        a.limb(sh, elbow, 4.2, 3.5, HIDE, arm)
        a.limb(elbow, hand, 3.3, 3.6, HIDE, arm)
        a.limb(tuple(e * .5 + h * .5 for e, h in zip(elbow, hand)), tuple(e * .15 + h * .85 for e, h in zip(elbow, hand)), 3.8, 3.8, LEATHER, "bracer%d" % side, .3)
        a.ball(*hand, 4.2, HIDE, "hand%d" % side, .2)
        a.ball(0, side * 11.5, 31 + bob, 5.6, IRON, "pad%d" % side, .5)          # pelindung bahu
        a.limb((0, side * 13, 34 + bob), (-1, side * 16, 40 + bob), 1.8, .5, CREAM, "spike%d" % side, .5)
    f, r, z = pose[0] if pose else (sw + 3, 15.5, 15 + bob)               # kapak besar
    turn = math.radians(pose[1] if pose else 0)
    def p(df, dr, dz):                      # titik kapak relatif tangan, diputar maju/mundur
        c, n = math.cos(turn), math.sin(turn)
        side = max(0, df - 7) * .6 if pose else 0      # mata kapak sedikit miring agar terlihat dari depan
        return f + df * c + dz * n, r + dr + side, z - df * n + dz * c
    a.limb(p(-1, 0, -6), p(5, 1, 22), 1.5, 1.5, WOOD, "haft", .8)
    a.limb(p(4.2, 1, 18), p(9, 1, 19), 2, 2.4, IRON, "axe", 1)
    for n in range(13):                                                   # mata bulan sabit
        k = n / 12 - .5
        a.limb(p(7, 1, 19 + k * 5), p(14 - 14 * k * k, 1, 19 + k * 18), 1.8, 1.3, STEEL, "axe", 1.2)
    a.limb(p(5, 1, 22), p(6, 1, 27), 1.4, .5, STEEL, "axe", 1)
    z = 38 + bob
    a.ball(2, 0, z, 8, HIDE, "head")
    a.ball(4.5, 0, z - 4, 6.4, HIDE, "jaw")
    for side in (-1, 1):
        a.limb((0, side * 7, z), (-3, side * 11, z + 2), 2.4, .6, HIDE, "ear%d" % side)
    a.limb((9, 0, z), (10, 0, z - 1.5), 2, 1.6, HIDE, "nose", .5)
    for f, top in ((1, 9.5), (-2, 11), (-5, 9)):                          # kuncir
        a.limb((f, 0, z + 6), (f - 4, 0, z + top + 1), 2.6, .8, HAIR, "hair")
    a.image()
    face = ("head", "jaw", "nose", "ear-1", "ear1")
    for side in (-1, 1):
        if not a.seen(6, side * 4): continue
        i, j = a.at(9.6, side * 3.8, z + 1)
        lean = 1 if i < a.cx else -1
        for u in (-1, 0, 1):
            a.dot(i + u, j - 1 - (u == -lean), INK, face)                  # alis galak
            a.dot(i + u, j, rgb("ffb030"), face)
        a.dot(i, j, INK, face); a.dot(i + lean, j - 1, INK, face)
    if a.sa > .5:                                                          # mulut dan gading
        i, j = a.at(10.6, 0, z - 5.5)
        for u in range(-4, 5): a.dot(i + u, j + (abs(u) > 2), INK, face)
        for u in (-3, 3):
            for v in (-2, -1, 0):
                a.dot(i + u, j + v, rgb("fff4d8"), face)
                if v: a.dot(i + u + (1 if u > 0 else -1), j + v + 1, rgb("c8b898"), face)
    elif a.sa > -.2:
        i, j = a.at(10, 0, z - 5.5)
        back = 1 if i < a.cx else -1
        for u in range(5): a.dot(i + back * u, j, INK, face)
        for v in (1, 2, 3): a.dot(i + back, j - v, rgb("fff4d8"), face)
    return a.finish()

# Slime: toska air, lebih terang dan lebih dingin daripada rumput tepi danau.
GEL = ramp("0e4652", "14787a", "26b49c", "62e0b4", "bcfce0")
CORE = ramp("0a3440", "105660", "167c78", "24a08c", "4cc8a8")
# Laba-laba: ungu anggrek (lepas dari tanah Retakan yang ungu gelap), tanda merah, sendi kuning gading.
CHITIN = ramp("2a1238", "4c2262", "763a8e", "a65cb2", "dc98d4")
MARK = ramp("5a1018", "90161c", "c82c24", "f05434", "ff9460")
# Kelelawar: bulu lembayung terang, selaput merah anggur (lepas dari lantai Gua abu-ungu).
BATFUR = ramp("442c4c", "74507a", "a87ca6", "d0a6c4", "f4d6e4")
WING = ramp("541428", "8c2438", "c43c4c", "e8645c", "ff9c84")

def slime(d, fr):
    a = Art(d, 60, 47.5)
    wide, high, lift, lean = ((15, 19, 0, 0), (17, 15, 0, -1), (13, 21, 6, 2), (16, 17, 1, 1),
                              (17, 15, 0, -2), (19, 12, 0, -4), (20, 11, 0, -5),      # ancang-ancang
                              (12, 23, 6, 4), (18, 13, 0, 6), (16, 17, 0, 2))[fr]     # terjang
    cx, base = a.cx + a.ca * lean, 48.5 - lift + (a.sa * max(0, lean) * .4 if fr >= 4 else 0)
    def dome(x0, y0, w, h, ramp_, part, depth):       # kubah halus beralas agak rata
        for j in range(int(y0 - h) - 1, int(y0) + 2):
            for i in range(int(x0 - w) - 1, int(x0 + w) + 2):
                nx = (i - x0) / w
                ny = (j - (y0 - h * .38)) / (h * (.62 if j < y0 - h * .38 else .40))
                q = 1 - abs(nx) ** 2.2 - abs(ny) ** 2.2
                if q < 0 or not (0 <= i < 60 and 0 <= j < 60): continue
                lit = nx * LIGHT[0] + ny * LIGHT[1] + math.sqrt(q) * LIGHT[2]
                tone = 4 if lit > .95 else 3 if lit > .7 else 2 if lit > .2 else 1 if lit > -.2 else 0
                if ny > .25 and abs(nx) < .65 and q < .45: tone = 2     # pantulan di dasar lendir
                a.px[i, j] = (depth, tone, ramp_, part)
    tx, ty = cx - a.ca * (wide + 3), base - 3 + lift - a.sa * 7        # tetesan yang tertinggal
    dome(min(max(tx, 5), 54), min(ty + 2, 52), 3.5, 5, GEL, "drop", -50 if a.sa > 0 else 50)
    dome(cx, base, wide, high, GEL, "gel", 0)
    a.image()
    on = ("gel",)
    def oval(x, y, rx, ry, col):
        for v in range(-ry, ry + 1):
            for u in range(-rx, rx + 1):
                if (u / (rx + .4)) ** 2 + (v / (ry + .4)) ** 2 <= 1: a.dot(int(round(x)) + u, int(round(y)) + v, col, on)
    # Inti di dalam lendir, di belakang wajah.
    ox, oy = cx - a.ca * 6 + 6 * a.sa, base - high * .27
    oval(ox, oy, 4, 3, CORE[2]); oval(ox - 1, oy - 1, 2, 1, CORE[3])
    for u, v in ((.45, .28), (.6, .45), (-.55, .2)):                      # gelembung
        oval(cx + wide * u, base - high * v, 1, 1, GEL[4])
        a.dot(int(cx + wide * u) + 1, int(base - high * v) + 1, GEL[1], on)
    oval(cx - wide * .45, base - high * .73, 3, 2, rgb("e8fff4"))         # kilap
    oval(cx - wide * .12, base - high * .85, 1, 0, rgb("e8fff4"))
    if a.sa > -.5:                                                        # wajah
        fx, fy = cx + a.ca * wide * .45, base - high * .45 + a.sa * 2
        for side in (-1, 1):
            off = -a.sa * side * 5.5
            if abs(a.ca) > .9 and side != (-1 if a.ca > 0 else 1): off = a.ca * 4.5
            elif abs(a.ca) > .9: off = -a.ca * 1.5
            oval(fx + off, fy, 1, 2, INK)
            a.dot(int(round(fx + off)) - 1, int(round(fy)) - 1, rgb("ffffff"), on)
        mx, my = int(round(fx)), int(round(fy + 4))
        if fr in (7, 8): oval(mx, my, 3, 2, INK); a.dot(mx, my + 1, rgb("ff8090"), on)   # mulut menganga
        else:
            for u in (-2, -1, 0, 1, 2): a.dot(mx + u, my - (abs(u) == 2), INK, on)
    return a.finish()

def spider(d, fr):
    a = Art(d, 60, 42, .62)
    # (condong badan, angkat badan, ujung kaki depan: maju, tinggi)
    pose = {4: (-2, 1, 18, 9), 5: (-4, 2.5, 17, 18), 6: (-5, 3, 16, 22),
            7: (4, 0, 24, 9), 8: (6, -1.5, 23, 1), 9: (3, 0, 20, 1)}.get(fr)
    a.tilt = pose[0] if pose else 0
    bob = pose[1] if pose else (0, .6, 0, .6)[fr]
    for side in (-1, 1):
        for i, (root, knee, foot) in enumerate(((5, 12, 18), (2, 5, 8), (-1, -5, -7), (-3, -11, -17))):
            ph = 0 if pose else (fr + (0 if (i + (side > 0)) % 2 == 0 else 2)) % 4
            step, lift = (0, 3, 0, -3)[ph], (0, 4, 0, 0)[ph]
            out = (15, 19, 19, 16)[i]
            hip = (root, side * 4, 8 + bob)
            kn = (knee + step * .5, side * (out - 6), 17 + lift * .6 - (i in (1, 2)))
            end = (foot + step, side * out, 1 + lift)
            if pose and i == 0:                                        # kaki depan menyerang
                end = (pose[2], side * 9, pose[3])
                kn = (13 + pose[0] * .5, side * 10, max(14, pose[3] + 6))
            leg = "leg%d%d" % (i, side)
            a.limb(hip, kn, 2, 1.7, CHITIN, leg)
            a.limb(kn, end, 1.7, .8, CHITIN, leg)
            a.ball(*kn, 2, CREAM, leg, .5)                               # sendi terang
    a.ball(-9, 0, 13 + bob, 9.5, CHITIN, "abdomen")
    a.ball(-13, 0, 12 + bob, 7, CHITIN, "abdomen")
    a.ball(4, 0, 9 + bob, 6.4, CHITIN, "head")
    for side in (-1, 1):
        gape = {5: 1.5, 6: 2.5, 7: 2.5}.get(fr, 0)
        a.limb((9, side * 2.5, 8 + bob), (11.5 + gape, side * (2.2 + gape), 3 + bob), 1.7, .5, CREAM, "fang%d" % side, .4)
    a.image()
    # Tanda jam pasir di punggung dan bulu halus: diproyeksikan ke permukaan abdomen.
    def back(f, r, col):
        i, j = a.at(f, r, 13 + bob + math.sqrt(max(0, 90 - (f + 9) ** 2 - r * r)))
        for u, v in ((0, 0), (1, 0), (0, 1), (1, 1)): a.dot(i + u, j + v, col, ("abdomen",))
    for k in range(-5, 6):
        w = 1 + abs(k) * .6
        for n in range(int(-w), int(w) + 1):
            back(-9 + k, n, MARK[3] if k < 1 else MARK[2])
    for f, r in ((-6, 6), (-9, 7), (-13, 5), (-6, -6), (-9, -7), (-13, -5)): back(f, r, CHITIN[4])
    face = ("head",)
    for f, r, z, big in ((9.6, -2.4, 11, 1), (9.6, 2.4, 11, 1), (8, -5, 11.5, 0), (8, 5, 11.5, 0), (7, -1.4, 14, 0), (7, 1.4, 14, 0)):
        if not a.seen(f, r): continue
        i, j = a.at(f, r, z + bob)
        cells = ((0, 0), (1, 0), (0, 1), (1, 1)) if big else ((0, 0),)
        for u, v in cells:
            for p, q in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                if (u + p, v + q) not in cells: a.dot(i + u + p, j + v + q, INK, face)
        for u, v in cells: a.dot(i + u, j + v, rgb("ff5030"), face)
        if big: a.dot(i, j, rgb("ffe0a0"), face)
    return a.finish()

def bat(d, fr):
    a = Art(d, 60, 44.5, .55)
    # pergelangan, ujung sayap, tinggi badan, maju
    wz, tz, bz, a.tilt = ((22, 30, 18, 0), (25, 22, 19, 0), (20, 9, 20, 0), (23, 19, 18.5, 0),
                          (26, 31, 21, -2), (29, 32, 23, -3), (30, 32, 23, -3),
                          (20, 12, 19, 3), (14, 8, 15, 4), (20, 20, 17, 2))[fr]
    def tri(p, q, r_, tone, part):
        v = [a.project(k[0] + a.tilt, k[1], k[2]) for k in (p, q, r_)]
        (x0, y0, z0), (x1, y1, z1), (x2, y2, z2) = v
        den = (y1 - y2) * (x0 - x2) + (x2 - x1) * (y0 - y2)
        if abs(den) < 1e-6: return
        for j in range(max(0, int(min(y0, y1, y2))), min(60, int(max(y0, y1, y2)) + 2)):
            for i in range(max(0, int(min(x0, x1, x2))), min(60, int(max(x0, x1, x2)) + 2)):
                u = ((y1 - y2) * (i - x2) + (x2 - x1) * (j - y2)) / den
                w = ((y2 - y0) * (i - x2) + (x0 - x2) * (j - y2)) / den
                if min(u, w, 1 - u - w) < -.02: continue
                near = u * z0 + w * z1 + (1 - u - w) * z2
                if near > a.px.get((i, j), (-1e9,))[0]: a.px[i, j] = (near, tone, WING, part)
    for side in (-1, 1):
        part = "wing%d" % side
        sh, wr = (0, side * 4, bz + 3), (0, side * 15, wz)
        tip = (-9, side * (21 if fr >= 4 else 26), tz)
        low = (wz + tz) / 2
        edge = [tip, (-6, side * 21, low - 7), (-9, side * 18, low - 14), (-4, side * 13, bz - 5),
                (-6, side * 8, bz - 11), (-2, side * 3, bz - 4)]
        inner = (-2, side * 11, (wz + bz) / 2 - 3)
        pts = [sh, wr] + edge
        for k in range(len(pts)):
            tri(inner, pts[k], pts[(k + 1) % len(pts)], (3, 2, 2, 1, 2, 1, 2, 2)[k], part)
        a.limb(sh, wr, 1.8, 1.4, BATFUR, part, .5)                         # tulang sayap
        a.limb(wr, tip, 1.3, .6, BATFUR, part, .5)
        for end in (edge[2], edge[4]): a.limb(wr, end, .9, .5, BATFUR, part, .3)
        a.limb(wr, (4, side * 15, wz + 3), 1, .5, CREAM, part, .8)          # cakar
    a.ball(0, 0, bz, 6.4, BATFUR, "body")
    a.ball(2.5, 0, bz - 1, 3.6, CREAM, "body")
    z = bz + 7
    a.ball(2, 0, z, 6.6, BATFUR, "head")
    for side in (-1, 1):
        a.limb((1, side * 3.6, z + 3), (0, side * 7.5, z + 12), 2.8, .5, BATFUR, "ear%d" % side)
        a.limb((2.4, side * 3.9, z + 4), (1.4, side * 6.2, z + 9), 1.1, .5, PINK, "ear%d" % side, 1.4)
        a.limb((0, side * 2, bz - 5), (-1, side * 2.6, bz - 9), 1.1, .7, BATFUR, "talon%d" % side)
    a.ball(8, 0, z - 1.6, 2, PINK, "head", .3)
    a.image()
    face = ("head",)
    for side in (-1, 1):
        if not a.seen(6, side * 3): continue
        i, j = a.at(8, side * 3, z + 1)
        for u in (-1, 0, 1):
            a.dot(i + u, j - 1, INK, face); a.dot(i + u, j, rgb("ffd830"), face)
            a.dot(i + u, j + 1, rgb("e89c18"), face)
        a.dot(i, j, INK, face); a.dot(i, j + 1, INK, face)
    if fr in (6, 7, 8) and a.seen(8, 0):                                     # mulut menganga
        i, j = a.at(8.4, 0, z - 4.5)
        for u in range(-2, 3):
            for v in range(0, 4):
                if abs(u) + max(0, v - 1) < 4: a.dot(i + u, j + v, INK, ("head", "body"))
        for u in (-2, 2): a.dot(i + u, j + 1, rgb("fff4d8"), ("head", "body"))
        a.dot(i, j + 2, rgb("e8645c"), ("head", "body"))
    elif a.sa > .5:                                                          # mulut dan taring
        i, j = a.at(8.4, 0, z - 4)
        for u in range(-2, 3): a.dot(i + u, j, INK, face)
        for u in (-2, 2): a.dot(i + u, j + 1, rgb("fff4d8"), face)
    return a.finish()

# Golem Batu: batu pasir hangat (terang di lantai gua ungu-abu), lumut, mata jingga.
SAND = ramp("3c3028", "6a5844", "988460", "c2ae84", "e6d8ae")
MOSS = ramp("1b2f29", "2c472c", "4a7030", "6e9438", "9cb848")
# Golem Kristal: batu biru malam, kristal sian terang.
SLATE = ramp("161a30", "28304e", "404c70", "5e6e94", "8898b8")
CYAN = ramp("14506e", "1c86a8", "38c0d8", "8ce8f0", "e8ffff")
# Penguasa Retakan: jubah magenta (lepas dari lantai ungu gelap), lis emas, tanduk gading.
ROBE = ramp("34082c", "66104a", "9c2068", "cc3c88", "f070ac")
MANTLE = ramp("120c22", "221838", "362852", "504070", "726094")
GOLD = ramp("4a2c0c", "845414", "c08a24", "e8bc40", "ffec90")
TEAL = ramp("0c4a48", "149078", "3cd0a8", "90f8d4", "eafff6")

def rock(a, f, r, z, rad, t, part, bias=0):
    """Bongkah bersegi: cahaya per bidang, siluet agak kotak."""
    sx, sy, dz = a.project(f, r, z)
    faces = ((0, 0, 1), (-.55, -.6, .58), (.5, -.65, .57), (-.85, .15, .5),
             (.85, .1, .5), (-.3, .8, .52), (.45, .75, .48))
    for j in range(int(sy - rad) - 1, int(sy + rad) + 2):
        for i in range(int(sx - rad) - 1, int(sx + rad) + 2):
            if not (0 <= i < a.n and 0 <= j < a.n): continue
            nx, ny = (i - sx) / rad, (j - sy) / rad
            q = 1 - abs(nx) ** 2.6 - abs(ny) ** 2.6
            if q < 0: continue
            near = dz + math.sqrt(q) * rad * .8 + bias
            if near <= a.px.get((i, j), (-1e9,))[0]: continue
            h = math.sqrt(max(0, 1 - nx * nx - ny * ny))
            n = max(faces, key=lambda v: v[0] * nx + v[1] * ny + v[2] * h)
            lit = sum(u * v for u, v in zip(n, LIGHT))
            tone = 4 if lit > .9 else 3 if lit > .62 else 2 if lit > .3 else 1 if lit > -.1 else 0
            a.px[i, j] = (near, tone, t, part)

def shard(a, base, tip, w, t, part):
    """Kristal runcing dua bidang: kiri terang, kanan gelap."""
    b, p = a.project(*base), a.project(*tip)
    dx, dy = p[0] - b[0], p[1] - b[1]
    ln = math.hypot(dx, dy) or 1
    ux, uy = dx / ln, dy / ln
    vx, vy = -uy, ux
    if vx > 0: vx, vy = -vx, -vy                      # sisi "kiri"
    x0, y0 = int(min(b[0], p[0]) - w - 1), int(min(b[1], p[1]) - w - 1)
    for j in range(max(0, y0), min(a.n, int(max(b[1], p[1]) + w + 2))):
        for i in range(max(0, x0), min(a.n, int(max(b[0], p[0]) + w + 2))):
            k = ((i - b[0]) * ux + (j - b[1]) * uy) / ln
            o = (i - b[0]) * vx + (j - b[1]) * vy
            if not 0 <= k <= 1: continue
            half = w if k < .65 else w * (1 - k) / .35
            if abs(o) > half: continue
            near = b[2] + (p[2] - b[2]) * k + w * .5
            if near <= a.px.get((i, j), (-1e9,))[0]: continue
            tone = 4 if abs(o) < .7 else 3 if o > 0 else 1
            if k > .8 and o > 0: tone = 4
            a.px[i, j] = (near, tone, t, part)

def crack(a, i, j, steps, col, on):
    for u, v in steps:
        i, j = i + u, j + v
        a.dot(i, j, col, on)

def golem_body(a, fr, t, k):
    """Badan golem bersama; k = skala (1 = Golem Batu)."""
    # (tinju: maju, samping, tinggi; condong; turun badan)
    pose = {4: ((10, 22, 28), -1, 0), 5: ((4, 21, 47), -3, 1), 6: ((0, 19, 55), -4, 1.5),
            7: ((17, 17, 40), 2, 0), 8: ((21, 13, 9), 6, -4), 9: ((17, 16, 12), 3, -2),
            # 10-15: sapuan satu lengan (hanya bos): tangan kanan ditarik ke samping-belakang, lalu menyapu.
            10: ((-6, 30, 34), -1, 0), 11: ((-15, 31, 39), -2, 0), 12: ((-19, 29, 42), -3, .5),
            13: ((21, 35, 34), 1, -1), 14: ((35, 3, 31), 5, -2), 15: ((21, -24, 29), 3, -1)}.get(fr)
    s = 0 if pose else (0, 1, 0, -1)[fr]
    bob = pose[2] if pose else (0, .5, 1.5, .5)[fr]
    a.tilt = pose[1] * k if pose else 0
    P = lambda f, r, z: (f * k, r * k, z * k)
    def R(f, r, z, rad, tone, part, bias=0):
        x, y, h = P(f, r, z)
        if not part.startswith(("leg", "foot")): x += a.tilt
        rock(a, x, y, h, rad * k, tone, part, bias)
    for side in (-1, 1):
        step = s * side * 5
        lift = 4 if s * side > 0 else 0
        R(step * .4, side * 9, 14 + bob * .5 + lift * .5, 6, t, "leg%d" % side)
        R(step + 2, side * 11, 5 + lift, 7.5, t, "foot%d" % side)
    R(0, 0, 19 + bob, 9, t, "pelvis")
    R(0, 0, 31 + bob, 15, t, "torso")
    for side in (-1, 1):
        R(1, side * 8, 34 + bob, 9, t, "chest%d" % side)
        sw = -s * side * 5
        R(-.5, side * 17, 37 + bob, 10.5, t, "pad%d" % side, 1)
        elbow, hand = (sw * .5, side * 21, 26 + bob), (sw + 2, side * 22, 15 + bob)
        if pose and fr < 10:
            f, r, z = pose[0]
            hand = (f, side * r, z)
            elbow = (f * .45, side * 23, (z + 37 + bob) / 2)
        elif pose and side == 1:
            f, r, z = hand = pose[0]
            elbow = (f * .45, (r + 22) / 2 + 3, (z + 37 + bob) / 2)
        elif pose:                                    # tangan kiri bertahan di depan
            elbow, hand = (3, -23, 28 + bob), (12, -18, 27 + bob)
        R(*elbow, 6.5, t, "arm%d" % side)
        if fr >= 13 and side == 1:                    # lengan terjulur: sambung lengan bawah
            R(*((e + h) / 2 for e, h in zip(elbow, hand)), 7, t, "arm%d" % side)
        R(*hand, 9, t, "hand%d" % side, 1)
    R(4, 0, 47 + bob, 8.5, t, "head", 2)
    R(8, 0, 43 + bob, 4.5, t, "jaw", 2)
    return s, bob

def golem_eyes(a, k, bob, col, glow):
    for side in (-1, 1):
        if not a.seen(9 * k, side * 4 * k): continue
        i, j = a.at(11.5 * k, side * 3.8 * k, (48 + bob) * k)
        w = max(1, round(1.4 * k))
        for u in range(-w - 1, w + 2):
            for v in range(-w, w + 1):
                edge = abs(u) > w or abs(v) == w
                a.dot(i + u, j + v, INK if edge else col, ("head", "jaw"))
        a.dot(i, j, glow, ("head", "jaw"))

def stone_golem(d, fr):
    a = Art(d, 96, 76)
    s, bob = golem_body(a, fr, SAND, 1)
    for f, r, z, rad in ((-3, -17, 46, 5), (-1, -13, 47, 3.5), (-10, 6, 40, 6), (-8, 11, 36, 4), (0, 0, 54, 4)):
        a.ball(f, r, z + bob, rad, MOSS, "moss", 1.5)
    a.image()
    for f, r, z, path in ((14, -6, 36, ((0, 1), (1, 1), (0, 1), (-1, 1), (0, 1), (1, 1))),
                          (14, 7, 30, ((1, 1), (1, 0), (0, 1), (1, 1), (0, 1))),
                          (-13, -4, 36, ((1, 1), (0, 1), (1, 0), (1, 1), (0, 1))),
                          (2, 27, 17, ((0, 1), (-1, 1), (0, 1), (0, 1)))):
        if a.seen(f, r):
            i, j = a.at(f, r, z + bob)
            crack(a, i, j, path, SAND[0], ("torso", "chest-1", "chest1", "hand1", "pelvis"))
    golem_eyes(a, 1, bob, rgb("ffb030"), rgb("fff4a0"))
    return a.finish()

def crystal_golem(d, fr):
    a = Art(d, 160, 127)
    k = 1.65
    s, bob = golem_body(a, fr, SLATE, k)
    P = lambda f, r, z: (f * k + max(a.tilt, 0), r * k, (z + bob) * k)
    for base, tip, w in (((-8, -6, 40), (-18, -11, 68), 5), ((-10, 2, 38), (-24, 3, 72), 6),
                         ((-7, 9, 40), (-15, 17, 62), 4.5), ((-2, -18, 43), (-6, -29, 61), 4.5),
                         ((0, -15, 44), (1, -18, 57), 3), ((-2, 18, 43), (-7, 28, 58), 4),
                         ((2, -3, 52), (0, -7, 66), 2.6), ((2, 4, 52), (1, 8, 63), 2.2),
                         ((2, 22, 17), (7, 31, 25), 2.6), ((2, -22, 17), (7, -31, 25), 2.6)):
        shard(a, P(*base), P(*tip), w * k, CYAN, "crystal%d%d" % (base[0], base[1]))
    if a.seen(14, 0):                                            # inti di dada
        x = 15
        shard(a, P(x, 0, 30), P(x + 1, 0, 40), 4 * k, CYAN, "core")
        shard(a, P(x, 0, 30), P(x + 1, 0, 23), 4 * k, CYAN, "core")
    a.image()
    for f, r, z, path in ((23, -13, 58, ((1, 1),) * 4 + ((0, 1),) * 4 + ((-1, 1),) * 3),
                          (23, 13, 56, ((-1, 1),) * 4 + ((0, 1),) * 4 + ((1, 1),) * 3),
                          (1, 37, 30, ((0, 1), (1, 1), (0, 1), (0, 1), (-1, 1), (0, 1)))):
        if a.seen(f, r):
            i, j = a.at(f, r, z + bob * k)
            crack(a, i, j, path, CYAN[2], ("torso", "chest-1", "chest1", "hand1", "hand-1"))
    golem_eyes(a, k, bob, CYAN[3], rgb("ffffff"))
    return a.finish()

def rift_lord(d, fr):
    a = Art(d, 192, 152)
    # (tangan: maju, samping, tinggi; jari-jari bola; condong)
    pose = {4: ((14, 40, 68), 8, -1), 5: ((8, 38, 86), 10, -3), 6: ((4, 34, 96), 12, -4),
            7: ((30, 30, 76), 12, 3), 8: ((44, 22, 52), 11, 6), 9: ((28, 32, 48), 8, 3),
            # 10-15: kedua tangan mengumpulkan satu bola besar di depan dada, lalu mendorongnya.
            10: ((24, 24, 58), 9, -1), 11: ((20, 17, 60), 13, -3), 12: ((16, 14, 62), 17, -4),
            13: ((36, 13, 62), 16, 3), 14: ((48, 12, 60), 12, 7), 15: ((38, 20, 54), 7, 3)}.get(fr)
    s = 0 if pose else (0, 1, 0, -1)[fr]
    bob = (2, 3, 4, 1, 0, 1)[(fr - 4) % 6] if pose else (0, 2, 4, 2)[fr]
    a.tilt = pose[4 - 2] if pose else 0
    # Jubah: lapisan cincin dari ujung melebar ke pinggang.
    for n in range(15):
        k = n / 14
        a.ball(-s * (1 - k) * 3, 0, 14 + 52 * k + bob, 30 - 14 * k + 3 * max(0, k - .6) * 2.5, ROBE, "robe")
    for n in range(14):                                                   # rumbai ujung jubah
        t = n * math.tau / 14
        f, r = math.cos(t) * 26, math.sin(t) * 26
        wave = math.sin(n * 2.4 + fr * math.pi / 2) * 3
        a.limb((f, r, 18 + bob), (f * 1.15 - s * 2, r * 1.15 + wave, 2 + bob + abs(wave)), 6.5, 1, ROBE, "tail%d" % (n % 2))
    for side in (-1, 1):                                                  # lipatan lis emas
        a.limb((17, side * 6, 66 + bob), (31 - s * 2, side * 10, 16 + bob), 1.8, 2.4, GOLD, "trim%d" % side, 1.5)
    a.limb((19, 0, 60 + bob), (31 - s * 2, 0, 18 + bob), 3, 6, MANTLE, "stole", 1)
    for n in range(48):                                                   # sabuk emas
        t = n * math.tau / 48
        a.ball(math.cos(t) * 21, math.sin(t) * 21, 46 + bob, 2.6, GOLD, "belt", .5)
    for side in (-1, 1):                                                  # mantel bahu
        a.ball(0, side * 19, 76 + bob, 13, MANTLE, "pad%d" % side, 1)
        a.limb((0, side * 23, 84 + bob), (-6, side * 36, 101 + bob), 5, .8, MANTLE, "spike%d" % side, 1)
        a.ball(3, side * 21, 79 + bob, 4, GOLD, "stud%d" % side, 8)
        sw = -s * side * 5
        elbow, hand = (2, side * 33, 62 + bob), (10 + sw, side * 40, 48 + bob)
        if pose:
            f, r, z = pose[0]
            hand = (f, side * r, z)
            elbow = (f * .4, side * 34, (z + 74) / 2 - 4)
        a.limb((0, side * 22, 74 + bob), elbow, 7, 5.5, ROBE, "arm%d" % side)
        a.limb(elbow, hand, 5.5, 8, ROBE, "arm%d" % side)
        a.ball(*hand, 5, MANTLE, "hand%d" % side, 2)
        for c in (-1, 0, 1):
            a.limb(hand, (hand[0] + 6, hand[1] + c * 4, hand[2] - 8 + abs(c)), 2, .5, CREAM, "claw%d" % side, 2)
        orb = (hand[0] + 3, hand[1] + side * 2, hand[2] + 14 + (fr % 2) * 2)
        if fr < 10: a.ball(*orb, pose[1] if pose else 6.5, TEAL, "orb%d" % side, 3)
    if fr >= 10:                                                          # bola gabungan
        a.ball(pose[0][0] + 10, 0, pose[0][2] + 2, pose[1], TEAL, "orb", 3)
    a.limb((0, -15, 80 + bob), (0, 15, 80 + bob), 10, 10, MANTLE, "collar")
    z = 94 + bob
    a.ball(1, 0, z, 14, MANTLE, "head", 2)                                # tudung
    a.ball(9, 0, z - 2, 9, ramp("06040c", "0c0816", "140e22", "1e1630", "2a2040"), "face", 4)
    for side in (-1, 1):                                                  # tanduk melengkung
        p0, p1, p2, p3 = (0, side * 9, z + 8), (-2, side * 23, z + 13), (-3, side * 29, z + 25), (1, side * 24, z + 38)
        for u, v, w0, w1 in ((p0, p1, 5.5, 4.6), (p1, p2, 4.6, 3.2), (p2, p3, 3.2, .7)):
            a.limb(u, v, w0, w1, CREAM, "horn%d" % side, 2)
    for r, h in ((-7, 24), (0, 30), (7, 24)):                             # mahkota
        shard(a, (4, r, z + 10), (2, r * 1.2, z + h), 3, GOLD, "crown%d" % r)
    if a.seen(18, 0):
        shard(a, (21, 0, 66 + bob), (22, 0, 76 + bob), 6, TEAL, "gem")
        shard(a, (21, 0, 66 + bob), (22, 0, 57 + bob), 6, TEAL, "gem")
    a.image()
    for side in (-1, 1):
        if not a.seen(14, side * 4): continue
        i, j = a.at(18, side * 4, z - 1)
        lean = 1 if i < a.cx else -1
        for u in range(-2, 3):
            tilt = 1 if u * lean > 0 else 0
            for v in (0, 1, 2): a.dot(i + u, j + v + tilt, TEAL[3], ("face", "head"))
        a.dot(i, j + 1, rgb("ffffff"), ("face", "head"))
    return a.finish()

# jenis: (penggambar, ukuran sel). Semua: 4 frame jalan + 3 ancang-ancang + 3 serangan.
KINDS = {"wolf": (wolf, 60), "skeleton": (skeleton, 60), "orc": (orc, 96),
         "slime": (slime, 60), "spider": (spider, 60), "bat": (bat, 60),
         "stone_golem": (stone_golem, 96), "crystal_golem": (crystal_golem, 160),
         "rift_lord": (rift_lord, 192)}
FRAMES = 10
# Bos punya serangan kedua: 3 ancang-ancang (10-12) + 3 pukul (13-15).
BOSS_FRAMES = {"crystal_golem": 16, "rift_lord": 16}

def main():
    for kind, (render, n) in KINDS.items():
        frames = BOSS_FRAMES.get(kind, FRAMES)
        sheet = Image.new("RGBA", (n * frames, n * 8))
        for d in range(8):
            for fr in range(frames): sheet.paste(render(d, fr), (fr * n, d * n))
        sheet.save("assets/sprites/mon_%s.png" % kind)
        print(kind)

if __name__ == "__main__":
    main()
