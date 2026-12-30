# Panduan Art Survival Village (Tahap 0)

Acuan: `referensi/acuan_gaya.png`. Contoh arah gaya terbaru: `contoh/contoh_tahap0_v6.png`
(dibuat oleh `tools/make_sample_style.py`, belum dipakai game).

## Palet (gelap ke terang)
| Bahan | Warna |
|---|---|
| Outline | #20140a |
| Rumput | #416a32 #69893c #82913f #8b9545 #a3ad52 |
| Jalan | #9a925a #baaf6f #bba563 #cbb976 #ddcb83 |
| Daun | #1b2f29 #2c472c #416a32 #5f8a36 #8fae45 |
| Kayu | #412e19 #5d4123 #824d26 #a87139 #b79150 |
| Genteng | #5a2418 #8a3a22 #ad5030 #c96a3a #e08c50 |
| Batu | #4a4636 #70633a #8f8a6c #b8b090 #dcd4b0 |

## Aturan gambar
- Sudut pandang top-down 3/4: muka depan dan atap terlihat.
- Cahaya dari kiri atas; sisi kanan lebih gelap.
- Outline gelap 1 px art pada benda; tanah tanpa outline keras.
- Bayangan lonjong transparan di bawah benda, sedikit ke kanan.
- 1 px art = 2 px dunia (sama dengan skala atlas sekarang). Jangan campur skala.

## Resep detail (dari contoh v2)
- Pohon: tajuk disusun dari gumpalan daun kecil 7x7, bukan lingkaran; 4 bentuk
  (lonjong, lebar, rimbun gelap, cemara) dan 3 palet. Zaitun: #1f2a18 #33421f
  #4d5c26 #6b7a2e #8b9238 #bcb450. Gelap: #101f1e #17302c #23463a #2f5c40 #477844 #6d9a4c.
- Tanah: rumpun rumput, semanggi, bunga; jalan punya batu pipih, kerikil, retakan.
- Tepi jalan: rumput menjorok, bayangan 2 px di bibir atas, sorot di bibir bawah.
- Bangunan: minimal satu sayap atau atap tambahan, fondasi batu, detail jendela,
  dan benda pendukung (tong, peti, karung, lapak).
- Karakter: tinggi sekitar 27, outline penuh, 3 nada per bahan.

- WAJIB 8 arah untuk semua makhluk hidup dan semua yang dapat bergerak (pemain,
  penduduk, NPC, monster, hewan, kendaraan). Jangan dibuat 4 arah.
  Urutan baris: 0=timur, searah jarum jam tiap 45 derajat, 2=selatan.
- Gaya karakter mengikuti gambar acuan pengguna (tools/make_sample_chars.py):
  kepala/rambut atau helm besar, bahu lebar, lengan tebal, bayangan bervolume
  5 nada, outline gelap. Sel 96x96 (detail 2x lingkungan), kaki di baris 88,
  rambut helai tipis runcing, tangan mengepal,
  8 arah x 8 frame. Belum dipasang di game (game masih sel 32x32).
- Variasi pohon: skala, cermin, bentuk tajuk, dan rona diacak per posisi.

## Target ukuran (px art, perkiraan dari contoh)
| Benda | Sekarang | Target |
|---|---|---|
| Sel atlas benda | 32x40 | disesuaikan per jenis |
| Rumah | dalam sel 32x40 | sekitar 90x90 |
| Pohon dewasa | dalam sel 32x40 | sekitar 50x65 |
| Karakter (tinggi) | dalam frame 32x32 | sekitar 30 |

## Teknis saat ini
- Layar 960x540, filter tekstur nearest, kamera mengikuti pemain.
- `scripts/art/sprites.gd` menggambar sel 32x40 sebagai 64x80, titik acuan (32,48).
  Sprite lebih besar butuh ukuran sel dan titik acuan per jenis.
- Collision ada di `scripts/world/solid.gd` (`FOOT`), misalnya rumah 52x32 px dunia.
  Bangunan yang diperbesar butuh FOOT, titik interaksi, dan jarak bangun baru.
- Urutan kedalaman memakai `y_sort`.
- Cek juga save lama: bangunan yang sudah diletakkan bisa jadi tumpang tindih.
- Serangan: 6 frame x 8 arah per karakter, sel 144x144, kaki di baris 111, frame 3 = kena.
  Berkas: `contoh/karakter_<nama>_serang.png`.

## Tanah dan air (Tahap 1, sudah dipakai game)
- Dibuat `tools/make_ground.py` (perlu Pillow dan numpy), digambar `scripts/world/ground.gd`.
- Ubin 256x256 px art, abu-abu hangat sebagai pengali warna; warna asli ada di
  `data/calendar.json` (desa per musim), `data/areas.json` (wilayah lain), dan `STYLE` (jalan).
- Pengulangan dipecah oleh bercak besar dan hiasan yang letaknya acak tetap per wilayah.
- Tepi jalan dan alun-alun: rumpun dari `ground_edge.png`; bayangan di bibir atas, sorot di bawah.
- Air: `water_<wilayah>.png` + `_rim.png` berada di dalam elips "water"
  di areas.json. Bentuk tepinya diatur `SHAPE_SEED` di skrip dan ditulis ke `data/water_shape.json`,
  yang juga dipakai tabrakan, pancing, dan minimap.
  Ubah elips atau tambah kolam -> jalankan ulang skrip; kolam di wilayah baru juga
  harus didaftarkan di `WATERS` (ground.gd).
- Tambahan palet air: #cfe3cf #68a096 #508a8c #3f7482 #356274 #2f576a.

