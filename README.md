# Survival Village (v1.2.0 - Tahap 2)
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
B bangun, C tempa, F makan, F5 simpan, F9 muat, Tab ganti slot, P atau Esc jeda.
## Save dan autosave
3 slot. Autosave selalu menulis ke slot permainan yang berjalan, termasuk menimpa simpanan manual di slot itu.
Titik cadangan: JEDA > Simpan ke slot lain. Setelah itu autosave pindah ke slot tersebut dan slot lama tetap
seperti saat terakhir disimpan.
## Cara main
- AKSI di dekat pohon/batu: kumpulkan. Di bangunan rusak: perbaiki.
- BANGUN memilih jenis, AKSI meletakkan. Ladang: AKSI tanam, siram, panen.
- Rumah menambah penduduk (produksi harian). Menara menembak monster.
- Malam hari desa diserang.
## Panel debug
Tombol DBG di atas (keyboard: F1). Untuk menghilangkan dari APK: set `debug/enabled=false` di `project.godot`.
## Tes
`tests/run.sh /path/ke/godot` (juga dijalankan GitHub Actions sebelum build APK).
## Struktur
`data/` monsters, buildings, items, recipes (.json).
`scripts/` game (state), save (versi & migrasi), enemies (spawn & raid), enemy, world, player,
hud, layout (posisi tombol), settings, debug_panel, main.
`scripts/menu/` menu (kontrol layar), pages (isi menu), slots (pilih slot), widgets.
## Belum ada
Inventory grid, slot equipment, atribut, skill, NPC, quest, cuaca/musim, wilayah lain,
kerajaan, perdagangan, minimap, audio, sprite pixel art.
## Lisensi aset
Semua grafis digambar lewat kode proyek ini; tidak ada aset pihak ketiga.
