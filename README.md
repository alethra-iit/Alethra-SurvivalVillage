# Survival Village (fondasi Tahap 1)
## Menjalankan
Buka `project.godot` dengan Godot 4.4.1, tekan F5.
## Build APK
1. Unggah isi folder ini (termasuk `.github`) ke repository GitHub, branch `main`.
2. Tab Actions > Build Android APK (otomatis saat push, atau Run workflow).
3. Unduh artifact `survival-village-apk`, pasang di ponsel.

APK ditandatangani dengan kunci release. Sebelum build, isi di Settings > Secrets and variables > Actions:
- `KEYSTORE_BASE64`: isi `signing_RAHASIA/keystore_base64.txt`
- `KEYSTORE_PASSWORD`: password di `signing_RAHASIA/password.txt`
## Kontrol
Joystick kiri (dorong penuh = lari). Keyboard: panah, Shift, Spasi serang, K hindar, E aksi,
B bangun, C tempa, F makan, F5 simpan, F9 muat, Tab ganti slot.
## Cara main
- AKSI di dekat pohon/batu: kumpulkan. Di bangunan rusak: perbaiki.
- BANGUN memilih jenis, AKSI meletakkan. Ladang: AKSI tanam, siram, panen.
- Rumah menambah penduduk (produksi harian). Menara menembak monster.
- Malam hari desa diserang.
## Struktur
`scripts/` (game=data & save, world=gathering/farming/building, player, enemy, hud, main),
`data/data.json` (monster & bangunan).
## Belum ada
Menu utama, inventory grid, slot equipment, atribut, skill, NPC, quest, cuaca/musim, wilayah lain,
kerajaan, perdagangan, minimap, audio, sprite pixel art.
## Lisensi aset
Semua grafis digambar lewat kode proyek ini; tidak ada aset pihak ketiga.
