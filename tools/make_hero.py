#!/usr/bin/env python3
"""Sprite pemain berlapis untuk menu karakter: model yang sama dengan make_humans.py
dan make_doll.py, tetapi kulit, celana, baju, dan rambut dipisah agar bisa diwarnai.
Lapisan yang diwarnai memakai abu-abu terang (dikalikan dengan warna di dalam game).
Keluaran: hero_<lapisan>.png dan doll_<lapisan>.png. Jalankan dari akar proyek."""
import math
from PIL import Image
import make_doll
from make_humans import (Figure, body, longhair, ring, SKIN, HAIR, PANTS, CLOTH,
    N, FRAMES)

PARTS = ["base", "skin", "pants", "shirt"]
TINTED = {id(SKIN): "skin", id(PANTS): "pants", id(HAIR): "hair"}

# Urutan harus sama dengan STYLES di scripts/character/hero.gd (tanpa "botak").
def pendek(m, b):
    m.ball(-1.7, 0, 19.9 + b, 4.5, CLOTH)
    m.limb((.8, -2.4, 22.2 + b), (1.2, 2.4, 21.8 + b), 1.5, 1.3, CLOTH)
def jabrik(m, b):
    pendek(m, b)
    for f, r, z in ((1.8, -2.4, 25), (.2, 0, 26.2), (1.8, 2.4, 25), (-2.6, -2.6, 24.4), (-2.8, 2.6, 24.4), (-4.6, 0, 23)):
        m.limb((f * .4 - .8, r * .5, 21.5 + b), (f, r, z + b), 1.7, .6, CLOTH)
def panjang(m, b):
    pendek(m, b); longhair(m, b, CLOTH)
def kuncir(m, b):
    pendek(m, b)
    m.ball(-5.4, 0, 20.5 + b, 2.1, CLOTH)
    m.limb((-6.2, 0, 19.5 + b), (-6.6, 0, 12.5 + b), 2, .9, CLOTH)
def cepol(m, b):
    pendek(m, b); m.ball(-2.2, 0, 24.8 + b, 2.7, CLOTH)
STYLES = [pendek, jabrik, panjang, kuncir, cepol]

class Hero(Figure):
    """Memilah bola tubuh ke lapisan warna; rambut bawaan diganti gaya pilihan."""
    hairless = True
    def ball(s, f, r, z, rad, tones, flat=False):
        part = TINTED.get(id(tones))
        if part == "hair" and s.hairless: return
        if tones is CLOTH and s.layer != "hair": part = "shirt"
        if part in ("skin", "pants"): tones = CLOTH
        s.balls.append((f, r, z, rad, tones, flat, "hair" if s.layer == "hair" else part or "base"))

def add_hair(m, style, b):
    m.layer = "hair"
    style(m, b)

def walk_sheets():
    sheets = {k: Image.new("RGBA", (N * FRAMES, N * 8)) for k in PARTS + ["hair%d" % i for i in range(len(STYLES))]}
    for fr in range(FRAMES):
        for style in [None] + STYLES:
            m = Hero(); bob = body(m, fr)
            if style: add_hair(m, style, bob)
            for way in range(8):
                for (i, j), (col, owner) in m.layers(way).items():
                    at = (fr * N + i, way * N + j)
                    if style is None: sheets[owner].putpixel(at, col)
                    elif owner == "hair": sheets["hair%d" % STYLES.index(style)].putpixel(at, col)
    for k, im in sheets.items(): im.save("assets/sprites/hero_%s.png" % k)

def doll_sheets():
    S, F = make_doll.N, make_doll.FRAMES
    names = PARTS + ["hair%d" % i for i in range(len(STYLES))]
    sheets = {k: Image.new("RGBA", (S * F, S * len(make_doll.ACTIONS))) for k in names}
    make_doll.Figure = Hero
    for row, act in enumerate(make_doll.ACTIONS):
        for fr in range(F):
            for style in [None] + STYLES:
                m = Hero(); make_doll.pose(m, act, fr, (lambda b, mm=m, s=style: add_hair(mm, s, b)) if style else None)
                for (i, j), (col, owner) in make_doll.render(m).items():
                    at = (fr * S + i, row * S + j)
                    if style is None: sheets[owner].putpixel(at, col)
                    elif owner == "hair": sheets["hair%d" % STYLES.index(style)].putpixel(at, col)
    for k, im in sheets.items(): im.save("assets/sprites/doll_%s.png" % k)

if __name__ == "__main__":
    walk_sheets()
    doll_sheets()
    print((len(PARTS) + len(STYLES)) * 2, "lembar")
