#!/usr/bin/env python3
"""Sprite pemain untuk menu Perlengkapan: model yang sama dengan make_humans.py,
dirender 4x lebih halus, menghadap depan. Sel 128x128, kolom = 8 frame,
baris = napas, tengok, lambai, regang, garuk. Jalankan dari akar proyek."""
import math
from PIL import Image
from make_monsters import ramp, INK, LIGHT
from make_humans import Figure, SKIN, HAIR, BOOT, PANTS, BROWN, CLOTH

S, N, FRAMES = 4, 128, 8
ACTIONS = ["napas", "tengok", "lambai", "regang", "garuk"]

def mix(a, b, t): return tuple(x + (y - x) * t for x, y in zip(a, b))

def pose(m, act, fr):
    w = fr / FRAMES * math.tau
    k = math.sin(fr / (FRAMES - 1) * math.pi)  # 0 > 1 > 0
    k = min(1.0, k * 1.5)
    bob = math.sin(w) * .35 if act == "napas" else 0.0
    yaw = [0, .3, .5, .5, 0, -.3, -.5, 0][fr] if act == "tengok" else 0.0
    for side in (-1, 1):
        m.layer = "base"
        m.limb((0, side * 1.9, 6.5), (0, side * 2.1, 1.2), 1.45, 1.3, PANTS)
        m.ball(.7, side * 2.1, .9, 1.65, BOOT)
        shoulder = (0, side * 3.9, 11.8 + bob)
        elbow, hand = (.15, side * 4.5, 9.7 + bob), (.3, side * 5.1, 7.6 + bob)
        if act == "lambai" and side == 1:
            elbow = mix(elbow, (.8, 7.2, 12.5), k)
            hand = mix(hand, (1.2, 8.2 + math.sin(fr * 2.2) * 1.6, 18), k)
        if act == "regang":
            elbow = mix(elbow, (.5, side * 7, 14.5), k)
            hand = mix(hand, (.8, side * 6.6, 21), k)
        if act == "garuk" and side == -1:
            elbow = mix(elbow, (1, -7.8, 13.5), k)
            hand = mix(hand, (.6, -5.2, 21 + (fr % 2) * .9), k)
        m.layer = "shirt"; m.limb(shoulder, elbow, 1.55, 1.35, CLOTH)
        m.layer = "base"; m.limb(elbow, hand, 1.15, 1.05, SKIN); m.ball(*hand, 1.45, SKIN)
    m.layer = "shirt"; m.limb((0, 0, 7.8 + bob), (.2, 0, 11.4 + bob), 2.9, 3.5, CLOTH)
    m.layer = "base"
    m.limb((0, -1.8, 7 + bob), (0, 1.8, 7 + bob), 1.8, 1.8, BROWN)
    head = len(m.balls)
    m.ball(.4, 0, 17.6 + bob, 4.9, SKIN)
    m.ball(-1.7, 0, 19.9 + bob, 4.5, HAIR)
    m.limb((.8, -2.4, 22.2 + bob), (1.2, 2.4, 21.8 + bob), 1.5, 1.3, HAIR)
    blink = act == "napas" and fr == 6
    for side in (-1, 1):
        m.ball(4.8, side * 2, 19.2 + bob, .5 if blink else 1.05, ramp("241a20"), True)
    c, s = math.cos(yaw), math.sin(yaw)
    for i in range(head, len(m.balls)):
        f, r, *rest = m.balls[i]
        m.balls[i] = (f * c - r * s, f * s + r * c, *rest)

def render(m):
    px = {}
    for f, r, z, rad, tones, flat, layer in m.balls:
        x, y = -r, f  # menghadap kamera
        sx, sy, dz, rr = 63.5 + x * S, 110 + (y * .55 - z * .85) * S, y * .8 + z * .6, rad * S
        for j in range(int(sy - rr) - 1, int(sy + rr) + 2):
            for i in range(int(sx - rr) - 1, int(sx + rr) + 2):
                nx, ny = (i - sx) / rr, (j - sy) / rr
                q = 1 - nx * nx - ny * ny
                if q < 0 or not (0 <= i < N and 0 <= j < N): continue
                near = dz + math.sqrt(q) * rad
                if (i, j) in px and near <= px[i, j][0]: continue
                lit = nx * LIGHT[0] + ny * LIGHT[1] + math.sqrt(q) * LIGHT[2]
                tone = 2 if flat else 3 if lit > .85 else 2 if lit > .4 else 1 if lit > 0 else 0
                px[i, j] = (near, tones, tone, layer)
    around = ((1, 0), (-1, 0), (0, 1), (0, -1))
    out = {}
    for (i, j), (near, tones, tone, layer) in px.items():
        if any((i+u, j+v) in px and px[i+u, j+v][0] > near + 2.6 for u, v in around):
            tone = max(0, tone - 1)
        out[i, j] = (tones[tone], layer)
    # Garis tepi 2 px
    for _ in range(2):
        edge = {}
        for (i, j), (_c, layer) in out.items():
            for u, v in around:
                p = (i+u, j+v)
                if p not in out and 0 <= p[0] < N and 0 <= p[1] < N: edge[p] = (INK, layer)
        out.update(edge)
    return out

sheets = {k: Image.new("RGBA", (N * FRAMES, N * len(ACTIONS))) for k in ("base", "shirt")}
for row, act in enumerate(ACTIONS):
    for fr in range(FRAMES):
        m = Figure(); pose(m, act, fr)
        for (i, j), (col, layer) in render(m).items():
            sheets[layer].putpixel((fr * N + i, row * N + j), col)
for k, im in sheets.items():
    im.save("assets/sprites/doll_%s.png" % k)
