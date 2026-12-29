# Survival Village (v1.3.0 - Tahap 3)
## Menjalankan
Buka `project.godot` dengan Godot 4.4.1, tekan F5.
## Build APK
1. Unggah isi folder ini (termasuk `.github`) ke repository GitHub, branch `main`.
2. Tab Actions > Build Android APK (otomatis saat push, atau Run workflow).
3. Unduh artifact `survival-village-apk`, pasang di ponsel.

Folder `signing_RAHASIA/` TIDAK disertakan di ZIP ini. Pakai salinan milik Anda, simpan cadangannya, jangan unggah ke repository.

APK ditandatangani dengan kunci release. Sebelum build, isi di Settings > Secrets and variables > Actions:
- `KEYSTORE_BASE64`: isi `signing_RAHASIA/keystore_base64.txt`
- `KEYSTORE_PASSWORD`: password di `signing_RAHASIA/password.txt`
## Kontrol
Joystick kiri (dorong penuh = lari). Keyboard: panah, Shift, Spasi serang, K hindar, E aksi,
B bangun, C tempa, F makan, I tas/inventory, 1–4 quick slot, F5 simpan, F9 muat, Tab ganti slot, P atau Esc jeda.
## Save dan autosave
3 slot (format v4). Save lama (v1, v2, v3) otomatis dimigrasi saat dimuat, termasuk memindahkan seluruh
bahan ke inventory grid baru tanpa kehilangan jumlah (kapasitas otomatis diperlebar bila >24 slot).
Autosave selalu menulis ke slot permainan yang berjalan.
## Inventory & quick slot
- Tombol `TAS` (atau `I`) membuka grid sentuh 6x4 (dapat digulir bila >24 slot).
- Mendukung stack per item, kategori (`Bahan`, `Konsumsi`, `Lainnya`), warna rarity (`Umum`, `Jarang`, `Langka`, `Epik`), deskripsi, filter, sortir, pindah/gabung stak, pakai item, buang 1, dan quick slot `Q1`–`Q4`.
## Cara main
- AKSI di dekat pohon/batu: kumpulkan (sesekali ada bonus Buah Liar / Bijih Besi). Di bangunan rusak: perbaiki.
- BANGUN memilih jenis, AKSI meletakkan. Ladang: AKSI tanam, siram, panen.
- Rumah menambah penduduk (produksi harian). Menara menembak monster.
- Malam hari desa diserang.
## Panel debug
Tombol DBG di atas (keyboard: F1). Untuk menghilangkan dari APK: set `debug/enabled=false` di `project.godot`.
## Tes
`tests/run.sh /path/ke/godot` (menjalankan `smoke`, `smoke_menu`, dan `smoke_inv`; juga dijalankan GitHub Actions sebelum build APK).
## Struktur
`data/` monsters, buildings, items, recipes (.json).
`scripts/` game (state), save (versi & migrasi), item_db (metadata item), inventory (logika grid), item_icon (ikon kode),
enemies (spawn & raid), enemy, world, player, hud, layout (posisi tombol & quick slot), settings, debug_panel, main.
`scripts/menu/` menu (kontrol layar), pages (isi menu), slots (pilih slot), widgets.
`scripts/inv/` inv_ui (layar tas), slot_tile (kotak grid), inv_detail (panel detail & quick slot), inv_migrate (konversi & normalisasi save).
## Belum ada
Slot equipment, atribut, skill, NPC, quest, cuaca/musim, wilayah lain,
kerajaan, perdagangan, minimap, audio, sprite pixel art.
## Lisensi aset
Semua grafis digambar lewat kode proyek ini; tidak ada aset pihak ketiga.
