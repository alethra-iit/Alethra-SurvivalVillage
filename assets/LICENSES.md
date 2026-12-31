# Lisensi aset

## Dibuat untuk proyek ini: CC0 1.0 (domain publik)
Teks lengkap: `LICENSE-CC0-1.0.txt`. Semua berkas di bawah dihasilkan oleh `tools/make_assets.py`
dari kode, tanpa sampel, gambar, atau font pihak ketiga.

| Berkas | Isi |
|---|---|
| `sprites/human_base.png`, `human_shirt.png`, `human_hat.png` | Karakter 8 arah |
| `sprites/hero_*.png`, `doll_*.png` | Pemain berlapis: kulit, rambut, baju, celana (`tools/make_hero.py`) |
| `sprites/mon_*.png` (10 berkas) | Monster 8 arah |
| `sprites/items.png` | Ikon item (`tools/make_icons.py`) |
| `sprites/nature.png` | Pohon, tumbuhan, tanaman, mineral (`tools/make_nature.py`) |
| `sprites/ground_*.png` | Tekstur tanah, air, dan hiasan (`tools/make_ground.py`) |
| `sprites/props.png` | Sumber daya, rumah, menara, stasiun |
| `audio/day.wav`, `night.wav` | Musik siang dan malam |
| `audio/attack.wav`, `hit.wav`, `hurt.wav`, `pickup.wav`, `level.wav`, `cast.wav`, `click.wav` | Efek suara |

Gambar lain (medan, tembok, gerbang, menara pemanah, ladang, senjata, HUD) digambar
langsung oleh kode di `scripts/`, tanpa berkas gambar.

Membuat ulang aset (butuh Python 3 dan Pillow), dari akar proyek: `python3 tools/make_assets.py`

## Pihak ketiga yang ikut di dalam APK
- **Godot Engine** (lisensi MIT/Expat) beserta pustaka di dalamnya, termasuk FreeType, HarfBuzz, dan
  font bawaan (OFL 1.1). Daftar lengkap, pemegang hak cipta, dan teks lisensinya tampil di dalam game:
  Menu Utama > Kredit > Lisensi pihak ketiga (diambil langsung dari mesin).
- **Logo Godot Engine** (CC BY 4.0, Andrea Calabrò): proyek ini belum punya ikon aplikasi sendiri,
  sehingga APK memakai ikon dan layar pembuka bawaan Godot.

## Yang belum ditentukan
Lisensi CC0 di atas hanya untuk grafis dan audio. Kode, data, dan teks cerita proyek belum diberi
lisensi; itu keputusan pemilik proyek. Tanpa berkas lisensi, hak cipta tetap pada pemiliknya.
