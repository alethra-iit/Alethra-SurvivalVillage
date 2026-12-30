#!/usr/bin/env python3
"""Sprite monster -> assets/sprites/mon_<jenis>.png.
Sel 32x32; baris = arah (0=timur, searah jarum jam tiap 45 derajat, 2=selatan),
kolom = 4 frame jalan (frame 0 juga dipakai saat diam).
Tiap monster disusun dari bola 3D (maju, kanan, tinggi) lalu diputar sesuai arah."""
import json, math
from PIL import Image

N, INK, LIGHT = 32, (30, 22, 26, 255), (-.5, -.6, .62)

def rgb(h): h = h.lstrip("#"); return tuple(int(h[i:i+2], 16) for i in (0, 2, 4))
def ramp(c):
    c = rgb(c) if isinstance(c, str) else c
    mix = lambda t, f: tuple(round(a + (b - a) * f) for a, b in zip(c, t)) + (255,)
    return [mix((20, 16, 50), .5), mix((30, 25, 60), .25), c + (255,), mix((255, 250, 210), .35)]

class Model:
    def __init__(s): s.balls = []
    def ball(s, f, r, z, rad, tones, flat=False): s.balls.append((f, r, z, rad, tones, flat))
    def limb(s, a, b, ra, rb, tones, flat=False):
        n = max(2, int(math.dist(a, b) * 2) + 1)
        for i in range(n):
            t = i / (n - 1)
            s.ball(*(p + (q - p) * t for p, q in zip(a, b)), ra + (rb - ra) * t, tones, flat)
    def render(s, d):
        a = d * math.pi / 4; ca, sa = math.cos(a), math.sin(a)
        px, depth = {}, {}
        for f, r, z, rad, tones, flat in s.balls:
            x, y = f * ca - r * sa, f * sa + r * ca
            sx, sy, dz = 15.5 + x, 26 + y * .55 - z * .85, y * .8 + z * .6
            for j in range(int(sy - rad) - 1, int(sy + rad) + 2):
                for i in range(int(sx - rad) - 1, int(sx + rad) + 2):
                    nx, ny = (i - sx) / rad, (j - sy) / rad
                    q = 1 - nx * nx - ny * ny
                    if q < 0 or not (0 <= i < N and 0 <= j < N): continue
                    near = dz + math.sqrt(q) * rad
                    if near <= depth.get((i, j), -1e9): continue
                    lit = nx * LIGHT[0] + ny * LIGHT[1] + math.sqrt(q) * LIGHT[2]
                    depth[i, j] = near
                    px[i, j] = tones[2 if flat else 3 if lit > .85 else 2 if lit > .4 else 1 if lit > 0 else 0]
        im = Image.new("RGBA", (N, N))
        for p, c in px.items(): im.putpixel(p, c)
        for j in range(N):
            for i in range(N):
                if (i, j) not in px and any((i+u, j+v) in px for u, v in ((1,0),(-1,0),(0,1),(0,-1))):
                    im.putpixel((i, j), INK)
        return im

def eyes(m, f, z, gap, col="d2281e", rad=.75):
    for r in (-gap, gap): m.ball(f, r, z, rad, ramp(col), True)

def humanoid(m, fr, skin, body, o):
    s = (0, 1, 0, -1)[fr]; bob = (0, 0, .7, 0)[fr]
    w, hip, chest, head = o["w"], o["hip"], o["chest"], o["head"]
    leg = o.get("leg", ramp(tuple(int(v * .7) for v in skin[2][:3])))
    arm = ramp(tuple(min(255, int(v * 1.18)) for v in skin[2][:3]))
    for side in (-1, 1):
        step = s * side * 2.8
        lift = 1.6 if (fr == 2 and side == 1) or s * side > 0 else 0
        m.limb((0, side * w * .5, hip), (step, side * w * .55, lift), o["thick"], o["thick"], leg)
        sh, hand = (0, side * (w + .6), chest + 1 + bob), (-step * .9 + .5, side * (w + 1.4), hip + bob)
        m.limb(sh, hand, o["thick"], o["thick"] * .85, arm)
        m.ball(*hand, o["thick"] * 1.15, arm)
    m.limb((0, 0, hip + 1 + bob), (.3, 0, chest + bob), w * .8, w, body)
    m.ball(.8, 0, chest + head + 1.2 + bob, head, skin)
    return chest + head + 1.2 + bob, head

def goblin(m, fr, c):
    skin = ramp(c)
    z, h = humanoid(m, fr, skin, ramp("7a5030"), dict(w=2.6, hip=4, chest=7.5, head=3.6, thick=1.1))
    for side in (-1, 1): m.limb((0, side * 3, z), (-1.5, side * 7, z + 2), 1.3, .5, skin)
    m.ball(4.3, 0, z - .3, 1, skin); eyes(m, 4, z + 1, 1.6, "ffd830")

def orc(m, fr, c):
    skin = ramp(c)
    z, h = humanoid(m, fr, skin, skin, dict(w=3.8, hip=5, chest=10, head=3.3, thick=1.6))
    m.limb((0, -3, 6.5), (0, 3, 6.5), 2.2, 2.2, ramp("5a3a22"))
    for side in (-1, 1):
        m.ball(0, side * 4.2, 12, 2, ramp("8a8890"))
        m.ball(3.9, side * 1.5, z - 1.4, .8, ramp("f4ecd8"), True)
    m.limb((-.5, 0, z + 2), (-2.5, 0, z + 4), 1.2, .6, ramp("2a2024")); eyes(m, 3.8, z + .8, 1.4)

def skeleton(m, fr, c):
    bone, dark = ramp(c), ramp("4a4452")
    s = (0, 1, 0, -1)[fr]; bob = (0, 0, .7, 0)[fr]
    for side in (-1, 1):
        step = s * side * 2.8; lift = 1.6 if (fr == 2 and side == 1) or s * side > 0 else 0
        m.limb((0, side * 1.6, 5), (step, side * 1.8, lift), .8, .8, bone)
        m.ball(step + .8, side * 1.8, lift, 1.1, bone)
        m.limb((0, side * 3.2, 10 + bob), (-step * .9 + .5, side * 4.2, 5.5 + bob), .8, .7, bone)
    m.limb((0, 0, 5 + bob), (0, 0, 10 + bob), .9, .9, bone)
    for z in (7, 8.8, 10.5):
        m.limb((.4, -2.6, z + bob), (.4, 2.6, z + bob), .75, .75, bone)
    m.ball(0, 0, 8.5 + bob, 1.8, dark)
    m.ball(.6, 0, 14.5 + bob, 3.5, bone); eyes(m, 3.8, 14.8 + bob, 1.4, "1e161a", 1.1)
    eyes(m, 4.6, 14.8 + bob, 1.4, "ff5030", .55)

def golem(m, fr, c, crystal=False):
    stone = ramp(c)
    z, h = humanoid(m, fr, stone, stone, dict(w=4.4, hip=4.5, chest=10, head=2.8, thick=2.1, leg=stone))
    for side in (-1, 1): m.ball(-.3, side * 4.6, 11.5, 2.8, stone)
    eyes(m, 3.5, z + .3, 1.2, "ffffff" if crystal else "ffb030", .8)
    if crystal:
        k = ramp("aaebff")
        for r, top, back in ((-4.8, 18, -1), (0, 19, -3.5), (4.8, 17, -1)):
            m.limb((back, r, 11), (back - 2, r * 1.3, top), 1.6, .3, k)
        m.ball(4, 0, 9, 1.4, k)
    else:
        for f, r, zz in ((-3, -2, 11), (-3.5, 2, 8), (3.8, 1.5, 9)): m.ball(f, r, zz, 1.3, ramp("5c8a4a"))

def rift_lord(m, fr, c):
    robe, horn = ramp(c), ramp("e8dcf5")
    s = (0, 1, 0, -1)[fr]; bob = (0, .5, 1, .5)[fr]
    for i, (z, rad) in enumerate(((2, 4.6), (4, 4.3), (6, 3.9), (8, 3.6), (10, 3.8))):
        m.ball(-s * (4 - i) * .35, 0, z + bob, rad, robe)
    for side in (-1, 1):
        m.ball(0, side * 4.2, 11 + bob, 2.2, ramp("4a2a68"))
        hand = (1 - s * side * 2, side * 6.2, 6.5 + bob)
        m.limb((0, side * 4.2, 11 + bob), hand, 1.3, 1, robe); m.ball(*hand, 1.4, ramp("7fffe0"))
        m.limb((0, side * 1.8, 16 + bob), (-1, side * 5.5, 19 + bob), 1.2, .5, horn)
    m.ball(.5, 0, 14.5 + bob, 3, ramp("3a2450")); eyes(m, 3.4, 14.8 + bob, 1.3, "7fffe0")
    m.ball(3.9, 0, 9 + bob, 1.3, ramp("7fffe0"))

def wolf(m, fr, c):
    fur, belly = ramp(c), ramp("cfc8c0")
    s = (0, 1, 0, -1)[fr]; bob = (0, 0, .6, 0)[fr]
    for f, side, ph in ((3.8, -1, 1), (3.8, 1, -1), (-4.2, -1, -1), (-4.2, 1, 1)):
        foot = (f + s * ph * 2.4, side * 2.4, 1.6 if s * ph > 0 or (fr == 2 and ph == 1) else 0)
        m.limb((f, side * 2.1, 5.5 + bob), foot, 1.4, .9, fur)
    m.limb((-4, 0, 6.5 + bob), (3, 0, 7 + bob), 2.9, 3.4, fur)
    m.limb((-2, 0, 5.2 + bob), (3.5, 0, 5.5 + bob), 1.9, 2.3, belly)
    m.limb((-6, 0, 7.5 + bob), (-9.2, s * 1.2, 10 + bob), 1.6, .8, fur)
    m.ball(6, 0, 10 + bob, 3, fur)
    m.limb((7.5, 0, 9.3 + bob), (10, 0, 8.8 + bob), 1.7, 1.1, belly)
    m.ball(10.8, 0, 9.1 + bob, .8, ramp("221a20"))
    for side in (-1, 1): m.limb((5.5, side * 1.9, 12 + bob), (5, side * 2.6, 15.5 + bob), 1.2, .4, fur)
    eyes(m, 8.6, 11.2 + bob, 1.5, "ffd830", .65)

def slime(m, fr, c):
    gel = ramp(c)
    wide, high, hop = ((6, 5, 0), (7, 3.8, 0), (5, 6.4, 2), (6.4, 4.6, .6))[fr]
    lean = (0, -.8, 1, .4)[fr]
    for f, r in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)):
        m.ball(f * (wide - 4), r * (wide - 4), 2.6 + hop, 4.4, gel)
    m.ball(lean, 0, high + hop, wide - 1.6, gel)
    m.ball(-1.5, -1.5, high + 3.2 + hop, 1.1, ramp("eaffea"), True)
    eyes(m, lean + wide - 1.4, high + 1 + hop, 1.9, "14241a", 1)
    if fr == 1: m.ball(-8, 2, 0, 1.2, gel)

def spider(m, fr, c):
    body, leg = ramp(c), ramp(tuple(int(v * .65) for v in rgb(c)))
    for side in (-1, 1):
        for i, f in enumerate((3, 1.2, -.8, -2.6)):
            ph = fr % 4 if (i + (side > 0)) % 2 == 0 else (fr + 2) % 4
            step, lift = (0, 1.6, 0, -1.6)[ph], (0, 1.8, 0, 0)[ph]
            knee = (f * 1.4 + step * .5, side * 5.5, 6.5 + lift)
            m.limb((f, side * 2, 4), knee, .8, .8, leg)
            m.limb(knee, (f * 2 + step, side * 8.2, lift), .8, .5, leg)
    m.ball(-4, 0, 5.5, 4.4, body); m.ball(2.5, 0, 4.5, 3, body)
    m.ball(-5, 0, 9.6, 1.3, ramp("d03a3a"), True)
    eyes(m, 5.4, 5.6, 1.7, "ff4030", .7)
    for side in (-1, 1): m.ball(5.6, side * .9, 3, .7, ramp("f4ecd8"), True)
    m.balls = [(f, r, z + 1.8, *rest) for f, r, z, *rest in m.balls]

def bat(m, fr, c):
    fur, skin = ramp(c), ramp(tuple(int(v * .65) for v in rgb(c)))
    tip, mid, z = ((12, 11, 9), (7, 9, 8.4), (5, 8, 9), (9, 11, 9.8))[fr]
    for side in (-1, 1):
        elbow, end = (-1.5, side * 6, mid + 1), (-5, side * 10, tip)
        m.limb((0, side * 2, z + 1), elbow, .9, .8, skin); m.limb(elbow, end, .8, .5, skin)
        for t in (.25, .5, .75):
            top = tuple(p + (q - p) * t for p, q in zip(elbow, end))
            m.limb(top, (-4.5, side * (3 + 5.5 * t), top[2] - 3.5 + t), 1.2, .6, skin)
        m.limb((0, side * 2, z), (-2, side * 4.5, mid - 2), 1.8, 1, skin)
        m.limb((1, side * 1.8, z + 3), (.5, side * 3.2, z + 7), 1.2, .4, fur)
    m.ball(0, 0, z, 3.6, fur); m.ball(1.2, 0, z + 2.2, 2.7, fur)
    eyes(m, 3.7, z + 2.8, 1.2, "ff3828", .75)
    for side in (-1, 1): m.ball(3.8, side * .7, z + .9, .55, ramp("ffffff"), True)

KINDS = dict(goblin=goblin, orc=orc, skeleton=skeleton, stone_golem=golem,
    crystal_golem=lambda m, fr, c: golem(m, fr, c, True), rift_lord=rift_lord,
    wolf=wolf, slime=slime, spider=spider, bat=bat)

if __name__ == "__main__":
    mons = json.load(open("data/monsters.json"))
    for kind, d in mons.items():
        sheet = Image.new("RGBA", (N * 4, N * 8))
        for fr in range(4):
            m = Model(); KINDS[kind](m, fr, d["col"])
            for way in range(8): sheet.paste(m.render(way), (fr * N, way * N))
        sheet.save("assets/sprites/mon_%s.png" % kind)
    print(len(mons), "monster")
