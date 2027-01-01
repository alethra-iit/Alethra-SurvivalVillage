# Survival Village (v1.19.16)
Game bertahan hidup dan membangun desa untuk Android (landscape), Godot 4.4.1, GDScript.
Berbahasa Indonesia. Tanpa internet, iklan, atau pembelian.

Isi: desa dengan bangunan dan penduduk, pertanian dan ternak, crafting, perlengkapan, skill,
pertempuran dan raid malam, 5 wilayah jelajah, 2 desa lain dan 1 kota (perdagangan, diplomasi),
memancing, waktu/musim/cuaca, cerita 6 bab dengan pilihan dan 2 boss.

## Menjalankan di komputer
Buka `project.godot` dengan Godot 4.4.1, tekan F5.

## Build APK (GitHub Actions)
1. Unggah isi folder ini (termasuk `.github`) ke repository GitHub, branch `main`.
2. Isi Settings > Secrets and variables > Actions:
   - `KEYSTORE_BASE64`: isi `signing_RAHASIA/keystore_base64.txt`
   - `KEYSTORE_PASSWORD`: password di `signing_RAHASIA/password.txt`
3. Tab Actions > Build Android APK (otomatis saat push, atau Run workflow). Smoke test dijalankan dulu.
4. Unduh artifact `survival-village-apk` (atau dari Releases), pasang di ponsel.

Folder `signing_RAHASIA/` TIDAK disertakan di ZIP. Pakai salinan milik Anda, simpan cadangannya,
jangan unggah ke repository. Tanpa kunci yang sama, APK baru tidak bisa dipasang di atas yang lama.

Nama paket `com.survivalvillage.game`, alias kunci `survival`. Arsitektur armeabi-v7a dan arm64-v8a.
Saat merilis, naikkan `version/code` dan `version/name` di `export_presets.cfg` serta `config/version`
di `project.godot`.

## Kontrol
Joystick kiri (dorong penuh = lari), tombol di kanan dan atas. Minimap membuka peta dunia.

Keyboard: panah gerak, Shift lari, Spasi serang, K hindar, E aksi, B bangun, V putar, T bicara,
Q misi, C tempa, F makan, I Tas, H Karakter, R Resep, M Desa, 1-4 quick slot, L skill,
5-8 ability, N kalender, Z tidur, G peta, F5 simpan, F9 muat, Tab ganti slot, P/Esc jeda, F1 debug.

## Cara main
- **Kumpulkan**: AKSI dekat pohon/batu/semak. Kapak dan Beliung menambah hasil; bijih butuh Beliung.
- **Bangun**: BANGUN, pilih, PUTAR bila perlu, AKSI untuk meletakkan. Dekati bangunan untuk upgrade,
  bongkar (refund 50%), atau AKSI untuk memperbaiki. Puing bisa dibangun ulang.
- **Gudang**: kapasitas dasar 500, Gudang +200 per level. Item lama yang melebihi tidak dihapus.
- **Ladang dan ternak**: Cangkul, tanam, siram; pupuk untuk kualitas Unggul. Kandang panen harian.
- **Crafting**: Workbench, Pandai Besi, Dapur (tekan AKSI di dekatnya; daftar resep ada di TAS). Perlengkapan kayu, batu, kulit, dan tulang dibuat di Workbench; yang dari logam di Pandai Besi.
- **Karakter**: 8 slot, 3 poin atribut per level. Skill: 1 poin per level, tombol ability di atas quick slot.
- **Senjata**: pedang (cepat, lebar), tombak (panjang, menembus), busur (butuh Panah).
- **Desa** (DESA): rekrut penduduk (butuh Rumah), tugaskan profesi. Makanan habis harian.
- **Raid**: malam hari, didahului peringatan arah. Tembok, gerbang, menara, dan penjaga membantu.
  Bila kamu di wilayah lain sampai pagi, desa bertahan sendiri dan bisa rusak.
- **Tidur**: sejak sore di dekat Rumah (pulih penuh) atau api unggun (setengah).
- **Wilayah**: Hutan (barat), Danau (selatan), Gunung (utara), Gua (dari Gunung), Retakan (cerita).
  Memancing di Danau butuh Joran.
- **Desa lain**: Tirta (timur Danau), Karang (barat Gunung), Kota Raja (selatan Hutan).
  Pedagang membuka Pasar, kepala/utusan membuka Diplomasi (pagi sampai sore).
- **Cerita**: warga bertanda `!` memberi misi, `?` siap dilaporkan. MISI > Jurnal Cerita.

## Save
3 slot di penyimpanan aplikasi (`user://slotN.json`), ditulis lewat file sementara. Autosave selalu
menulis ke slot permainan yang berjalan, termasuk menimpa simpanan manual di slot itu. Cadangan:
JEDA > Simpan ke slot lain. MUAT di HUD langsung memuat tanpa konfirmasi.
Menghapus aplikasi menghapus save.

Versi format saat ini: **17**. Save v1-v16 dimigrasi otomatis (`scripts/save.gd`); save dari versi
lebih baru ditolak. Riwayat tiap versi ada di komentar `save.gd` dan `CHANGELOG.md`.

## Pengaturan
Selang autosave, latar tombol, layar tetap menyala (saat bermain), volume musik dan efek,
batas FPS (60 atau 30 untuk hemat baterai). Disimpan di `user://settings.cfg`.

## Panel debug
Tombol DBG (F1). Halaman: umum, Pertahanan, Misi & NPC, Skill, Waktu, Dunia, Antardesa, Cerita,
Media, Cek. **Panel ini aktif juga di APK.** Sebelum dibagikan ke pemain, set `debug/enabled=false`
pada bagian `[survival]` di `project.godot`, lalu build ulang (tes memakai panel ini, jadi
kembalikan ke `true` untuk menjalankan tes).

## Tes
`tests/run.sh /path/ke/godot`. Semua harus menulis `SMOKE ... OK`. Tes berjalan headless, jadi
TIDAK memeriksa tampilan; cek gambar di perangkat (lihat `TES_HP.md`).

## Struktur
| Folder | Isi |
|---|---|
| `data/` | Item, monster, resep, bangunan, misi, cerita, dan angka lain (JSON) |
| `scripts/` | `game` (state), `save`, `main`, `world`, `player`, `enemy`, `enemies`, `hud`, `layout`, `settings` |
| `scripts/<fitur>/` | `areas`, `art`, `audio`, `character`, `combat`, `crafting`, `defense`, `diplomacy`, `enemies`, `fishing`, `inventory`, `map`, `menu`, `npc`, `quest`, `shop`, `skills`, `story`, `time`, `world` |
| `assets/` | Sprite, audio, dan lisensinya |
| `tools/` | `make_assets.py`, `make_buildings.py` (tidak ikut ke APK) |
| `tests/` | Smoke test (tidak ikut ke APK) |

Menambah isi: item `data/items.json` (+ `item_meta.json`), resep `recipes.json`, bangunan
`buildings.json` (+ sprite di `props.png` atau gambar di `world/art.gd`), monster `monsters.json`,
`loot.json`, `spawns.json` (+ `mon_<id>.png`), misi `quests.json`, warga `npcs.json` dan
`schedules.json`.

## Lisensi
Grafis dan audio buatan sendiri, CC0 1.0. Godot Engine dan pustakanya berlisensi masing-masing.
Lihat `assets/LICENSES.md`.

## Tombol AKSI dan SERANG
- Quick slot 1-4 di layar game hanya untuk menyorot atau melepas. Mengisinya di layar TAS: pilih item, lalu tekan slot 1-4 di pojok kanan bawah.
- AKSI memakai isi slot yang disorot (makan, tebang, tambang, cangkul, tanam, pupuk, pancing); tanpa sorotan, mengikuti benda di dekat pemain.
- Ikon SERANG mengikuti senjata di Tangan Utama: kepalan, pedang, tombak, atau busur.
- Pedang pertama ditempa di Workbench atau Pandai Besi; peningkatannya hanya di Pandai Besi (`forge_at`/`upgrade_at` di `data/recipes.json`).
- TAS ada di kiri quick slot. Slot abu-abu di kanan khusus senjata: tekan untuk menukar Tangan Utama dengan senjata di Tangan Kedua (tidak berfungsi bila kosong atau berisi perisai).
