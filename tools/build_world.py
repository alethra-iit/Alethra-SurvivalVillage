#!/usr/bin/env python3
"""Memanggang terrain dunia ke data/. Jalankan: python3 tools/build_world.py
Butuh numpy, scipy, Pillow. Semua titik ditulis dalam PIKSEL gambar World Map
referensi (1456x816, utara di atas); 4 piksel = 1 unit dunia, (704,400) = pusat desa."""
import json, os
import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import distance_transform_edt, gaussian_filter, map_coordinates

OUT = os.path.join(os.path.dirname(__file__), "..", "data")
X0, Z0, NX, NZ = -224, -128, 449, 257          # grid 1 unit
SEA, RIVER, FLOOR = -3.2, -0.35, -4.8
FALL_Z = 62.0                                   # garis air terjun

def W(px, py):  # piksel gambar -> dunia
    return ((px - 704) / 4.0, (py - 400) / 4.0)

gx, gz = np.meshgrid(np.arange(NX) + X0, np.arange(NZ) + Z0)
rng = np.random.default_rng(7)

def noise(scale, seed):
    r = np.random.default_rng(seed).random((int(NZ / scale) + 4, int(NX / scale) + 4))
    return map_coordinates(r, [(gz - Z0) / scale, (gx - X0) / scale], order=3, mode="reflect") * 2 - 1

n_big, n_mid, n_small = noise(22, 1), noise(9, 2), noise(4, 3)
warp_x, warp_z = noise(11, 4) * 3.0, noise(11, 5) * 3.0

def smooth(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)

def polygon_mask(pts):  # raster 4x agar tepi halus
    im = Image.new("L", (NX * 4, NZ * 4), 0)
    ImageDraw.Draw(im).polygon([((W(*p)[0] - X0) * 4, (W(*p)[1] - Z0) * 4) for p in pts], fill=255)
    return np.array(im) > 127

def signed_distance(pts):  # + di dalam, satuan unit, tepi digoyang noise
    m = polygon_mask(pts)
    d = (distance_transform_edt(m) - distance_transform_edt(~m)) / 4.0
    return map_coordinates(d, [(gz + warp_z - Z0) * 4, (gx + warp_x - X0) * 4], order=1, mode="nearest")

def line_distance(pts_world, X=None, Z=None):
    X = gx if X is None else X
    Z = gz if Z is None else Z
    best = np.full(X.shape, 1e9)
    for (ax, az), (bx, bz) in zip(pts_world[:-1], pts_world[1:]):
        dx, dz = bx - ax, bz - az
        t = np.clip(((X - ax) * dx + (Z - az) * dz) / (dx * dx + dz * dz + 1e-9), 0, 1)
        best = np.minimum(best, np.hypot(X - ax - dx * t, Z - az - dz * t))
    return best

def spline(pts, step=0.5):  # Catmull-Rom -> titik dunia rapat
    p = [np.array(W(*q)) for q in pts]
    p = [p[0] * 2 - p[1]] + p + [p[-1] * 2 - p[-2]]
    out = []
    for i in range(1, len(p) - 2):
        a, b, c, d = p[i - 1:i + 3]
        n = max(2, int(np.linalg.norm(c - b) / step))
        for k in range(n):
            t = k / n
            out.append(0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    out.append(p[-2])
    return out

def ellipse(px, py, rx, ry, soft):  # 1 di dalam, turun selebar `soft` unit
    cx, cz = W(px, py)
    a, b = rx / 4.0, ry / 4.0
    k = np.hypot((gx + warp_x * .6 - cx) / a, (gz + warp_z * .6 - cz) / b)
    return 1 - smooth(-soft / 2, soft / 2, (k - 1) * min(a, b))

# ---------------- garis pantai ----------------
COAST = [(10,20),(200,-30),(500,-70),(800,-60),(1100,-80),(1350,-20),(1455,60),(1500,250),(1470,420),(1510,560),
    (1480,720),(1380,800),(1150,835),(960,815),(880,765),(775,735),(722,690),(713,646),(664,646),(648,695),(600,738),
    (500,765),(420,752),(368,715),(340,672),(300,655),(240,632),(170,615),(110,590),(60,560),(-30,540),(-60,420),
    (-20,250),(-50,120)]
coast = signed_distance(COAST)
beach = signed_distance([(-140,480),(120,500),(260,535),(355,590),(400,700),(330,740),(-140,660)])
beach_w = smooth(-6, 6, beach)

# ---------------- elevasi ----------------
h = n_big * 0.5 + n_mid * 0.15
def hills(mask, amp, detail=0.35):
    global h
    h = h + mask * amp * (n_mid * 0.8 + n_small * detail + 0.25)

hills(ellipse(170,140,230,170,14), 2.2)          # Hutan Monster
hills(ellipse(170,370,210,120,12), 0.9)          # Hutan Elf
hills(ellipse(1330,390,190,140,12), 1.7)         # Hutan timur
dark = ellipse(1190,690,310,150,14)
h = h + dark * (np.abs(n_mid) * 5.0 + n_small * 0.9 - 1.3)   # Hutan Gelap: bukit & lembah
h = np.maximum(h, -1.7)

def ridge(pts, height, width):
    d = line_distance([W(*p) for p in pts], gx + warp_x * 1.6, gz + warp_z * 1.6)
    return height * np.exp(-(d / width) ** 2) * (0.85 + 0.3 * n_mid + 0.2 * np.abs(n_small))

mountain = np.maximum.reduce([
    ridge([(250,0),(360,25),(450,30),(520,5),(640,0),(730,25),(800,5)], 15, 11),
    ridge([(415,30),(430,90),(420,150)], 10, 7),
    ridge([(755,40),(762,100),(765,140)], 8, 6),
    ridge([(850,10),(940,45),(1040,25),(1120,50),(1200,5),(1330,25),(1420,60)], 13, 10),
    ridge([(30,40),(120,10),(220,5),(320,0)], 7, 8)])
h = h + mountain

def plateau(mask, level):
    global h
    h = h * (1 - mask) + level * mask

plateau(ellipse(590,128,140,64,9), 3.0)          # Kota Dwarf
plateau(ellipse(955,170,140,70,9), 0.6)          # Kota Manusia
plateau(ellipse(1262,188,132,80,8), 2.2)         # Kerajaan
plateau(ellipse(1012,385,92,62,8), 0.0)          # Desa Lain
plateau(ellipse(880,470,48,34,7), 0.0)           # dusun cadangan
head_w = ellipse(470,718,96,36,1.6)              # tanjung bertebing
head_e = ellipse(800,718,84,34,1.6)
plateau(head_w, 2.6); plateau(head_e, 2.4)
plateau(ellipse(704,400,150,100,14), 0.0)        # Desa Utama + ladang

# pantai landai; tempat lain berupa tebing laut
h = h * (1 - beach_w) + beach_w * np.minimum(h, SEA - 0.06 + 2.76 * smooth(0, 24, coast) ** 1.2)
cliff_w = 1.8
h = np.where(coast < 0, FLOOR + (h - FLOOR) * smooth(-cliff_w, 0, coast) * (1 - beach_w)
             + beach_w * (np.maximum(SEA - 0.16 + coast * 0.22, FLOOR) - FLOOR * (1 - 0)) * 1.0, h)
h = np.where((coast < 0) & (beach_w > 0.5), np.maximum(SEA - 0.16 + coast * 0.22, FLOOR), h)
h = np.maximum(h, FLOOR)

# ---------------- jalan ----------------
ring = [(704 + 124 * np.cos(a), 400 + 100 * np.sin(a)) for a in np.linspace(0, 2 * np.pi, 25)]
ROADS = [
    [(704,400),(780,400)], [(704,400),(704,476)], [(704,400),(628,400)], [(704,400),(704,324)], ring,
    [(704,324),(690,300),(630,272),(590,235),(575,190),(578,150)],                      # ke Dwarf
    [(590,235),(520,216),(440,218),(360,214),(322,170),(270,155),(205,132)],            # ke Hutan Monster
    [(630,272),(540,285),(478,262),(448,270),(418,294),(390,316),(358,304),(325,245),(322,170)],            # jembatan barat laut
    [(590,235),(680,232),(750,205),(850,205),(900,245),(955,240),(962,195)],            # Dwarf - Manusia
    [(704,324),(780,300),(860,280),(900,245)],
    [(955,240),(1045,262),(1090,285),(1135,268),(1200,262),(1258,245),(1262,205)],      # ke Kerajaan
    [(780,400),(828,400),(900,410),(955,398),(1012,385),(1085,392),(1165,378),(1230,395),(1320,390),(1410,420)],
    [(1012,385),(1000,440),(1050,480),(1118,500),(1190,505),(1275,470),(1320,390)],
    [(955,240),(960,300),(1012,385)],
    [(628,400),(560,392),(500,378),(452,402),(408,408),(350,400),(280,392),(240,370),(175,368)],  # Hutan Elf
    [(628,400),(585,445),(540,472),(492,512),(460,540),(400,555),(330,560),(270,560),(200,548),(130,530)],  # Pantai
    [(175,368),(140,430),(190,500),(200,548)],
    [(704,476),(706,500),(735,535),(775,565),(795,606),(806,645),(850,668),(880,706),(960,722),(1080,700),(1190,668)],
    [(1190,505),(1230,560),(1215,620),(1190,668)],                                       # Hutan - Hutan Gelap
    [(806,645),(765,668),(755,690),(790,712)],                                           # tanjung timur
    [(440,549),(478,585),(505,620),(520,660),(480,690),(455,705)],                                 # tanjung barat
]
roads = [spline(r) for r in ROADS]

RIVERS = [
    [(345,215),(372,240),(395,266),(425,290),(440,322),(434,356),(420,386),(416,420),(386,440),(378,466),(396,496),
     (440,520),(480,546),(525,568),(580,578),(640,590),(676,602),(688,624),(688,656)],
    [(1048,240),(1085,262),(1115,288),(1155,310),(1168,346),(1160,386),(1168,426),(1160,456),(1144,486),(1110,508),
     (1060,532),(1015,562),(975,578),(925,588),(870,598),(800,606),(740,606),(700,602),(676,602)],
    [(845,35),(832,85),(800,115),(790,152),(796,200),(780,236),(752,250)],
]
HALF_W = [3.6, 3.6, 2.6]
rivers = [spline(r) for r in RIVERS]
PONDS = [(752,252,20,13), (205,325,22,14), (1352,445,30,15)]   # mata air, kolam elf, kolam hutan

river_d = np.full(gx.shape, 1e9)       # jarak ke tepi air (negatif = di dalam)
for pts, w in zip(rivers, HALF_W):
    river_d = np.minimum(river_d, line_distance(pts, gx + warp_x * .25, gz + warp_z * .25) - w)
for px, py, rx, ry in PONDS:
    cx, cz = W(px, py)
    river_d = np.minimum(river_d, (np.hypot((gx - cx) / (rx / 4), (gz - cz) / (ry / 4)) - 1) * min(rx, ry) / 4)
river_d = np.where(gz > FALL_Z + 0.5, 1e9, river_d)

# ---------------- jalan diratakan agar selalu bisa dilalui ----------------
def sample(a, x, z):
    return float(map_coordinates(a, [[z - Z0], [x - X0]], order=1, mode="nearest")[0])

# tinggi tiap titik jalan: diperhalus; di atas air disamakan dengan tebing sungai (dek jembatan)
acc = np.zeros(gx.shape); wsum = np.zeros(gx.shape); road_d = np.full(gx.shape, 1e9)
road_h = []
for pts in roads:
    ys = np.array([sample(h, *p) for p in pts])
    wet = np.array([sample(river_d, *p) < 2.0 for p in pts])
    near = np.convolve(wet, np.ones(13), "same") > 0
    ys = np.where(near, 0.0, ys)
    ys = gaussian_filter(ys, 6, mode="nearest")
    for _ in range(40):  # batas kemiringan 0,3
        for i in range(1, len(ys)):
            ys[i] = np.clip(ys[i], ys[i - 1] - 0.15, ys[i - 1] + 0.15)
        for i in range(len(ys) - 2, -1, -1):
            ys[i] = np.clip(ys[i], ys[i + 1] - 0.15, ys[i + 1] + 0.15)
    road_h.append(ys)
best_d = np.full(gx.shape, 1e9); best_y = np.zeros(gx.shape)
for pts, ys in zip(roads, road_h):
    for (x, z), y in zip(pts, ys):
        i0, j0 = int(x - X0) - 7, int(z - Z0) - 7
        sl = (slice(max(j0, 0), j0 + 15), slice(max(i0, 0), i0 + 15))
        d = np.hypot(gx[sl] - x, gz[sl] - z)
        w = np.exp(-(d / 1.6) ** 2) + 1e-9
        acc[sl] += w * y; wsum[sl] += w
        road_d[sl] = np.minimum(road_d[sl], d)
road_y = np.where(wsum > 0, acc / np.maximum(wsum, 1e-12), h)
blend = (1 - smooth(2.0, 6.5, road_d)) * (coast > -0.5)
h = h * (1 - blend) + road_y * blend

# ---------------- ukir sungai ----------------
bank = smooth(0.0, 3.2, river_d)
h = np.where(river_d < 3.2, np.where(river_d < 0, np.minimum(h, RIVER - 0.35 - 0.8 * smooth(0, 2.0, -river_d)),
     h * bank + (RIVER - 0.28) * (1 - bank)), h)
water = np.where((river_d < 2.5) & (gz <= FALL_Z), RIVER, SEA)
h[(gz > FALL_Z) & (coast < 0) & (np.abs(gx - W(688,0)[0]) < 9)] = FLOOR

# Di daratan sekitar sungai tidak boleh ada cekungan di bawah muka air (tepi jadi bergerigi)
h = np.where((river_d > 1.8) & (river_d < 9) & (coast > 3) & (beach_w < 0.2), np.maximum(h, -0.12), h)

# Desa Utama datar penuh seperti sebelumnya
h[(np.abs(gx) <= 23) & (np.abs(gz) <= 21)] = 0.0

# ---------------- jembatan: di mana jalan melintasi air ----------------
bridges = []
ends = []
for pts, ys in zip(roads, road_h):
    wet = [sample(river_d, *p) < 0.6 for p in pts]
    i = 0
    while i < len(pts):
        if not wet[i]:
            i += 1; continue
        j = i
        while j + 1 < len(pts) and wet[j + 1]:
            j += 1
        a, b = max(i - 4, 0), min(j + 4, len(pts) - 1)
        p, q = pts[a], pts[b]
        mid = (p + q) / 2
        if all(np.linalg.norm(mid - np.array([(o[0] + o[2]) / 2, (o[1] + o[3]) / 2])) > 7 for o in bridges):
            bridges.append([round(float(v), 2) for v in (p[0], p[1], q[0], q[1])] + [1.7, 0.0, 0])
            ends.append((pts, a, b))
        i = j + 1
stone = np.array(W(795,606))
for b in bridges:
    if np.hypot((b[0] + b[2]) / 2 - stone[0], (b[1] + b[3]) / 2 - stone[1]) < 8:
        b[4], b[6] = 2.2, 1
    b[5] = round(max(sample(h, b[0], b[1]), sample(h, b[2], b[3]), 0.0), 2)

# geser tiap ujung menyusuri jalan sampai seluruh lebar dek menapak daratan, lalu tambah 1 unit
LAND = -0.15
for b, (pts, i, j) in zip(bridges, ends):
    def dry(k, m):
        u = pts[k] - pts[m]
        side = np.array([-u[1], u[0]]) / np.linalg.norm(u) * b[4]
        return all(sample(h, *(pts[k] + side * o)) >= LAND for o in (-0.6, -0.3, 0, 0.3, 0.6))
    for _ in range(3):  # arah dek berubah saat ujung bergeser
        while i > 0 and not dry(i, j):
            i -= 1
        while j < len(pts) - 1 and not dry(j, i):
            j += 1
    p, q = pts[max(i - 2, 0)], pts[min(j + 2, len(pts) - 1)]
    b[0:4] = [round(float(v), 2) for v in (p[0], p[1], q[0], q[1])]

# ---------------- wilayah, warna ground, material ----------------
# id, nama, warna rumput, (px, py, rx, ry)
REGIONS = [
    ("Padang Rumput", "86a24a", None),
    ("Desa Utama", "86a24a", (704,400,150,105)),
    ("Hutan Monster", "55605a", (165,140,215,150)),
    ("Hutan Elf", "4e9468", (170,365,200,115)),
    ("Pantai", "a2aa56", (170,580,230,100)),
    ("Pegunungan", "858d70", None),
    ("Kota Dwarf", "9c987c", (590,128,155,80)),
    ("Kota Manusia", "8ea44e", (955,170,150,82)),
    ("Kerajaan", "93aa58", (1262,188,145,90)),
    ("Hutan", "5b7d41", (1325,390,185,130)),
    ("Hutan Gelap", "493f5c", (1190,690,290,140)),
    ("Desa Lain", "92a84c", (1012,385,100,68)),
    ("Tebing Air Terjun", "7f9a4c", (660,680,240,75)),
]
rid = np.zeros(gx.shape, np.uint8)
best = np.full(gx.shape, 1.25)
for i, (_, _, e) in enumerate(REGIONS):
    if e:
        cx, cz = W(e[0], e[1])
        k = np.hypot((gx + warp_x - cx) / (e[2] / 4), (gz + warp_z - cz) / (e[3] / 4))
        rid = np.where(k < best, i, rid); best = np.minimum(best, k)
rid = np.where((mountain > 3.0) & (rid != 6), 5, rid).astype(np.uint8)

palette = np.array([[int(c[k:k + 2], 16) for k in (0, 2, 4)] for _, c, _ in REGIONS], float)
color = gaussian_filter(palette[rid], (3.5, 3.5, 0))
color = np.clip(color, 0, 255).astype(np.uint8)

stonecity = ellipse(590,128,112,48,3)          # lantai batu kota dwarf
sand = np.clip(np.maximum(beach_w * smooth(0.5, -0.9, h + n_small * 0.25),
                          smooth(-0.05, -0.4, h - RIVER) * (water == RIVER) * 0.8), 0, 1)
rock = np.clip(np.maximum.reduce([smooth(4.5, 7.5, mountain + n_small), stonecity * 0.75, (coast < 0.4) * (1 - beach_w)]), 0, 1)
road_mask = np.where((h < SEA + 0.15) | (h < water - 0.1), 8.0, road_d)

mask = np.zeros((NZ, NX, 4), np.uint8)
mask[..., 0] = np.clip(road_mask / 8.0 * 255, 0, 255)
mask[..., 1] = (sand * 255).astype(np.uint8)
mask[..., 2] = (rock * 255).astype(np.uint8)
mask[..., 3] = rid

h.astype("<f4").tofile(os.path.join(OUT, "height.bin"))
water.astype("<f4").tofile(os.path.join(OUT, "water.bin"))
color.tofile(os.path.join(OUT, "color.bin"))
mask.tofile(os.path.join(OUT, "mask.bin"))

# papan penunjuk di tepi jalan menuju tiap wilayah
signs = []
for name, px, py in [("Hutan Monster",330,190),("Hutan Elf",300,392),("Pantai",300,560),("Kota Dwarf",578,198),
        ("Kota Manusia",962,232),("Kerajaan",1190,262),("Hutan",1215,396),("Hutan Gelap",900,712),("Desa Lain",940,405)]:
    p = np.array(W(px, py))
    for off in [(0,-2.2),(2.2,0),(-2.2,0),(0,2.2),(2,-2),(-2,-2)]:
        q = p + off
        if sample(road_d, *q) > 1.5 and sample(river_d, *q) > 1.5:
            signs.append([name, round(float(q[0]), 2), round(float(q[1]), 2)]); break

json.dump({"x0": X0, "z0": Z0, "nx": NX, "nz": NZ, "sea": SEA, "river": RIVER, "fall_z": FALL_Z,
    "bridges": bridges, "signs": signs, "regions": [r[0] for r in REGIONS]},
    open(os.path.join(OUT, "world.json"), "w"), indent=1)

# ---------------- gambar peta untuk tombol Peta ----------------
gy, gxx = np.gradient(h)
col = color.astype(float)
def mix(c, w):
    return col * (1 - w[..., None]) + np.array(c, float) * w[..., None]
col = mix((224, 200, 140), sand)
col = mix((140, 140, 134), np.maximum(rock, smooth(0.6, 1.1, np.hypot(gxx, gy))))
col = mix((235, 240, 244), smooth(9.5, 12, h))
for rd, forest in [(2,.5),(3,.45),(9,.55),(10,.5),(0,.06)]:  # bintik pohon
    dots = (rid == rd) & (rng.random(gx.shape) < forest * .45) & (road_d > 2)
    col[dots] *= 0.68
col = mix((208, 180, 122), 1 - smooth(0.8, 1.6, road_mask))
col = col * np.clip(1 + (gxx * 0.5 + gy * 0.35) * 0.5, 0.65, 1.3)[..., None]
wet = h < water
col[wet] = np.where((water == RIVER)[wet][:, None], (70, 176, 214), (52, 128, 186))
img = Image.fromarray(np.clip(col, 0, 255).astype(np.uint8)).resize((NX * 2, NZ * 2), Image.BILINEAR)
dr = ImageDraw.Draw(img)
for b in bridges:
    dr.line([((b[0] - X0) * 2, (b[1] - Z0) * 2), ((b[2] - X0) * 2, (b[3] - Z0) * 2)],
            fill=(205, 200, 190) if b[6] else (122, 80, 46), width=int(b[4] * 4))
img.save(os.path.join(OUT, "map.png"))

if os.environ.get("DUMP_ROADS"):  # untuk uji jalan kaki
    json.dump([[[round(float(v), 2) for v in p] for p in r] for r in roads], open(os.environ["DUMP_ROADS"], "w"))
print("jembatan:", len(bridges))
for b in bridges:
    print("  ", b, "panjang %.1f" % np.hypot(b[2] - b[0], b[3] - b[1]))

# pemeriksaan: semua wilayah terhubung lewat darat yang bisa dilalui dari desa
from scipy.ndimage import label
walk = (h > water - 0.1) & (np.hypot(gxx, gy) < 0.85) & (h < 7)
for b in bridges:
    walk |= line_distance([(b[0], b[1]), (b[2], b[3])]) < b[4]
lab, _ = label(walk)
home = lab[-Z0, -X0]
for name, px, py in [("Hutan Monster",205,132),("Hutan Elf",175,368),("Kota Dwarf",578,150),("Kota Manusia",962,195),
        ("Kerajaan",1262,205),("Hutan",1320,390),("Hutan Gelap",1190,668),("Pantai",200,548),("Desa Lain",1012,385),
        ("Tanjung barat",455,705),("Tanjung timur",790,712)]:
    x, z = W(px, py)
    print(("OK   " if lab[int(round(z)) - Z0, int(round(x)) - X0] == home else "PUTUS") , name)
