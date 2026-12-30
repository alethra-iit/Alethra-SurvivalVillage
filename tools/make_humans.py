#!/usr/bin/env python3
"""Sprite manusia (pemain, penduduk, NPC), satu gaya dengan monster.
Sel 32x32, kaki di baris 26; baris = 8 arah, kolom = 8 frame jalan (frame 0 = diam).
Keluaran: human_base, human_shirt, human_hat, dan npc_<look>. Jalankan dari akar proyek.
Tubuh disusun dari bola 3D; tiap bola punya lapisan, sehingga bagian yang
tertutup badan tidak ikut tergambar di lapisan atasnya."""
import math
from PIL import Image
from make_monsters import Model, ramp, rgb, INK, LIGHT

N, FRAMES = 32, 8
SKIN, HAIR, BOOT, PANTS = ramp("f0c090"), ramp("6a4020"), ramp("4a3020"), ramp("66503a")
# Abu-abu terang: dikalikan dengan warna baju di dalam game.
CLOTH = [(138, 134, 162, 255), (188, 184, 204, 255), (232, 230, 236, 255), (255, 255, 255, 255)]
WHITE, GREY, BLACK = ramp("e8e4da"), ramp("9a9690"), ramp("3a3634")
RED, GOLD, BROWN = ramp("c4453a"), ramp("ffd34e"), ramp("7a4a2a")
STEEL, WOOD, STRAW = ramp("aab4c0"), ramp("8a6236"), ramp("d9c06a")

class Figure(Model):
    """Model dengan lapisan: layer aktif menempel pada bola yang ditambahkan."""
    def __init__(s):
        super().__init__(); s.layer = "base"
    def ball(s, f, r, z, rad, tones, flat=False): s.balls.append((f, r, z, rad, tones, flat, s.layer))
    def layers(s, d):
        a = d * math.pi / 4; ca, sa = math.cos(a), math.sin(a)
        px = {}  # (i,j) -> (dekat, ramp, nada, lapisan)
        for f, r, z, rad, tones, flat, layer in s.balls:
            x, y = f * ca - r * sa, f * sa + r * ca
            sx, sy, dz = 15.5 + x, 26 + y * .55 - z * .85, y * .8 + z * .6
            for j in range(int(sy - rad) - 1, int(sy + rad) + 2):
                for i in range(int(sx - rad) - 1, int(sx + rad) + 2):
                    nx, ny = (i - sx) / rad, (j - sy) / rad
                    q = 1 - nx * nx - ny * ny
                    if q < 0 or not (0 <= i < N and 0 <= j < N): continue
                    near = dz + math.sqrt(q) * rad
                    if (i, j) in px and near <= px[i, j][0]: continue
                    lit = nx * LIGHT[0] + ny * LIGHT[1] + math.sqrt(q) * LIGHT[2]
                    tone = 2 if flat else 3 if lit > .85 else 2 if lit > .4 else 1 if lit > 0 else 0
                    px[i, j] = (near, tones, tone, layer)
        out = {}
        around = ((1, 0), (-1, 0), (0, 1), (0, -1))
        for (i, j), (near, tones, tone, layer) in px.items():
            # Sisi yang tertutup bagian lebih depan digelapkan agar tampak bervolume.
            if any((i+u, j+v) in px and px[i+u, j+v][0] > near + 2.6 for u, v in around):
                tone = max(0, tone - 1)
            out[i, j] = (tones[tone], layer)
        for j in range(N):
            for i in range(N):
                near = [(i+u, j+v) for u, v in around if (i+u, j+v) in px]
                if (i, j) in px or not near: continue
                out[i, j] = (INK, max(near, key=lambda p: px[p][0]))
        return {p: (c, px[l][3] if c == INK and isinstance(l, tuple) else l) for p, (c, l) in out.items()}

def pose(fr):
    """Fase jalan: ayunan kaki (-1..1), angkat kaki kanan/kiri, naik-turun badan."""
    a = fr / FRAMES * math.tau
    s, c = math.sin(a), math.cos(a)
    return s, {1: max(0, c) * 2 if fr else 0, -1: max(0, -c) * 2 if fr else 0}, abs(s) * .9

def body(m, fr):
    s, lift, bob = pose(fr)
    for side in (-1, 1):
        step = s * side * 3.2
        m.layer = "base"
        m.limb((0, side * 1.9, 6.5), (step, side * 2.1, 1.2 + lift[side]), 1.45, 1.3, PANTS)
        m.ball(step + .7, side * 2.1, .9 + lift[side], 1.65, BOOT)
        shoulder, hand = (0, side * 3.9, 11.8 + bob), (-step * .8 + .3, side * 5.1, 7.6 + bob)
        elbow = tuple((a + b) / 2 for a, b in zip(shoulder, hand))
        m.layer = "shirt"; m.limb(shoulder, elbow, 1.55, 1.35, CLOTH)
        m.layer = "base"; m.limb(elbow, hand, 1.15, 1.05, SKIN); m.ball(*hand, 1.45, SKIN)
    m.layer = "shirt"; m.limb((0, 0, 7.8 + bob), (.2, 0, 11.4 + bob), 2.9, 3.5, CLOTH)
    m.layer = "base"
    m.limb((0, -1.8, 7 + bob), (0, 1.8, 7 + bob), 1.8, 1.8, BROWN)  # sabuk
    m.ball(.4, 0, 17.6 + bob, 4.9, SKIN)
    m.ball(-1.7, 0, 19.9 + bob, 4.5, HAIR)
    m.limb((.8, -2.4, 22.2 + bob), (1.2, 2.4, 21.8 + bob), 1.5, 1.3, HAIR)  # poni
    for side in (-1, 1):
        m.ball(4.8, side * 2, 19.2 + bob, 1.05, ramp("241a20"), True)
    return bob

# --- Ciri khas NPC (koordinat: maju, kanan, tinggi) ---
def beard(m, b, t, long):
    m.limb((4.4, -1.9, 15.2 + b), (4.4, 1.9, 15.2 + b), 1.5, 1.5, t)
    m.limb((4.2, 0, 15 + b), (3.9, 0, 15 - long + b), 1.9, .8, t)
def moustache(m, b, t): m.limb((5, -1.9, 15.8 + b), (5, 1.9, 15.8 + b), .9, .9, t)
def longhair(m, b, t):
    m.limb((-2.4, 0, 19 + b), (-3.2, 0, 11 + b), 3.8, 2.6, t)
    for side in (-1, 1): m.limb((.6, side * 4.2, 19 + b), (0, side * 4.4, 13 + b), 1.8, 1.2, t)
def skirt(m, b, t, low):
    m.limb((0, 0, 8 + b), (0, 0, low + b), 3.2, 4.4, t)
def apron(m, b, t): m.limb((3.2, 0, 11 + b), (3.6, 0, 4.5 + b), 1.7, 2.2, t)
def ring(m, z, rad, thick, t, n=16):
    for i in range(n):
        a = i / n * math.tau
        m.ball(math.cos(a) * rad - .5, math.sin(a) * rad, z, thick, t)
def staff(m, b, top=GOLD):
    m.limb((1, 6.2, 0), (1, 6.2, 21 + b), .7, .7, WOOD); m.ball(1, 6.2, 22 + b, 1.6, top)
def cape(m, b, t):
    m.limb((-3.4, 0, 12 + b), (-4.4, 0, 3.5 + b), 2.8, 3.8, t)
def cap(m, b, t, rad=4.3): m.ball(-.9, 0, 21.3 + b, rad, t)

def oldhair(m, b, t):
    m.ball(-1.9, 0, 20.1 + b, 4.9, t)
    m.limb((.9, -2.4, 22.4 + b), (1.3, 2.4, 22 + b), 1.7, 1.5, t)
def elder(m, b):
    oldhair(m, b, WHITE); m.ball(-1.4, 0, 24 + b, 2, WHITE)
    beard(m, b, WHITE, 4.5); staff(m, b)
def blacksmith(m, b):
    ring(m, 20 + b, 4.7, 1, BLACK); beard(m, b, BLACK, 1.5); apron(m, b, BROWN)
    for side in (-1, 1): m.ball(0, side * 4.4, 12 + b, 2.3, ramp("b5562f"))
    m.limb((1.5, 6.4, 4 + b), (1.5, 6.4, 9 + b), .7, .7, WOOD)
    m.limb((-.2, 6.4, 3.5 + b), (3.2, 6.4, 3.5 + b), 1.7, 1.7, STEEL)
def merchant(m, b):
    cap(m, b, RED, 4.7); m.ball(-4.8, 0, 17 + b, 2, RED); skirt(m, b, ramp("8a3d52"), 4)
    m.ball(1, -6.4, 6.5 + b, 2.6, STRAW); ring_z = 9 + b
    m.limb((1, -8, ring_z), (1, -5, ring_z), .7, .7, WOOD)
def farmer(m, b):
    ring(m, 21.4 + b, 6, 1.3, STRAW); ring(m, 22 + b, 3.6, 1.8, STRAW)
    m.ball(-.5, 0, 23.4 + b, 2.6, STRAW); m.ball(-.5, 0, 25 + b, 1.2, ramp("a8924a"))
    m.limb((1, 6.4, 0), (1, 6.4, 17 + b), .7, .7, WOOD)
    m.limb((1, 6.4, 17 + b), (4.4, 6.4, 16 + b), 1.3, 1, STEEL)
def captain(m, b):
    cap(m, b, STEEL, 5); m.limb((1.5, 0, 25 + b), (-3.5, 0, 24 + b), 1.3, 1.1, RED)
    for side in (-1, 1):
        m.ball(0, side * 4.4, 12.4 + b, 2.3, STEEL)
    cape(m, b, RED)
    m.limb((1.2, 6.2, 7 + b), (4.5, 6.6, 18 + b), .8, .6, STEEL)
    m.limb((.2, 5.3, 8.4 + b), (2.8, 7.4, 7.8 + b), .7, .7, GOLD)
def tirta_lead(m, b):
    longhair(m, b, BLACK); skirt(m, b, ramp("2c5f86"), 3)
    ring(m, 22.6 + b, 3.2, .8, GOLD, 12); m.ball(1.5, 4.2, 21 + b, 1.6, ramp("f08cb0"))
    m.limb((3.4, -2, 12.4 + b), (3.4, 2, 12.4 + b), .8, .8, ramp("f2e8c9"))
def tirta_trade(m, b):
    ring(m, 21.6 + b, 4.6, 1, WOOD); cap(m, b, WOOD, 3.6); moustache(m, b, HAIR)
    m.limb((1, 6.2, 3), (2, 7.4, 26 + b), .55, .55, STRAW)
    m.ball(2.4, 7.4, 19 + b, 1.4, ramp("5fb6e0")); m.limb((2.2, 7.4, 25 + b), (2.4, 7.4, 20 + b), .4, .4, WHITE)
def karang_lead(m, b):
    oldhair(m, b, GREY); ring(m, 20.4 + b, 4.8, .9, BROWN)
    beard(m, b, GREY, 3); staff(m, b, ramp("f4ecd8"))
    ring(m, 13 + b, 3.3, 1.7, ramp("5a4030"), 14)
def karang_trade(m, b):
    ring(m, 20.6 + b, 4.7, 1, RED); m.ball(-1.5, 0, 24 + b, 2.1, HAIR)
    skirt(m, b, BROWN, 4); apron(m, b, ramp("d98a4a"))
    m.ball(1.6, -6, 7 + b, 2.1, ramp("b5763f")); m.ball(2, -6.3, 8.6 + b, 1, ramp("e8a866"))
def kota_lead(m, b):
    ring(m, 22 + b, 3.7, 1.1, GOLD, 14)
    for i in range(5):
        a = i / 5 * math.tau
        m.ball(math.cos(a) * 3.7 - .5, math.sin(a) * 3.7, 24 + b, .9, GOLD)
    m.ball(-.5, 0, 23.4 + b, 2.6, RED); moustache(m, b, BLACK); cape(m, b, RED)
    for side in (-1, 1): m.ball(.6, side * 3.9, 12.6 + b, 1.8, GOLD)
def kota_trade(m, b):
    cap(m, b, BLACK, 4.4); m.ball(-.6, 0, 25.2 + b, 1.2, RED); moustache(m, b, BLACK)
    skirt(m, b, ramp("8a322c"), 3)
    for z in (7, 9.5, 12): m.ball(3.9, 0, z + b, .8, GOLD, True)
    m.ball(2, 6, 6 + b, 2.2, GOLD)

def helmet(m, b):
    cap(m, b, CLOTH, 4.9); ring(m, 20.8 + b, 4.7, .9, CLOTH)

LOOKS = [elder, blacksmith, merchant, farmer, captain, tirta_lead, tirta_trade,
    karang_lead, karang_trade, kota_lead, kota_trade]

def sheet(name, extra, layer):
    im = Image.new("RGBA", (N * FRAMES, N * 8))
    for fr in range(FRAMES):
        m = Figure(); bob = body(m, fr)
        if extra:
            m.layer = "look"; extra(m, bob)
        for way in range(8):
            for (i, j), (col, owner) in m.layers(way).items():
                if owner == layer: im.putpixel((fr * N + i, way * N + j), col)
    im.save("assets/sprites/%s.png" % name)

if __name__ == "__main__":
    sheet("human_base", None, "base")
    sheet("human_shirt", None, "shirt")
    sheet("human_hat", helmet, "look")
    for fn in LOOKS: sheet("npc_" + fn.__name__, fn, "look")
    print(3 + len(LOOKS), "lembar")
