# Survival Village (v1.5.0 - Tahap 5)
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
B bangun, C tempa pedang, V atau tombol CHAR membuka Character, F makan, F5 simpan, F9 muat, Tab ganti slot, P atau Esc jeda.
## Save dan autosave
3 slot. Autosave selalu menulis ke slot permainan yang berjalan, termasuk menimpa simpanan manual di slot itu.
Titik cadangan: JEDA > Simpan ke slot lain. Setelah itu autosave pindah ke slot tersebut dan slot lama tetap
seperti saat terakhir disimpan.
## Cara main
- AKSI di dekat pohon/batu: kumpulkan. Di bangunan rusak: perbaiki.
- BANGUN memilih jenis, AKSI meletakkan. Ladang: AKSI tanam, siram, panen.
- Rumah menambah penduduk (produksi harian). Menara menembak monster.
- Malam hari desa diserang. Monster berpatroli, mengejar, menyerang, lalu kembali ke area asal ketika target hilang. Skeleton dan Orc memiliki statistik serta loot tersendiri.
- TEMPA membuat item Pedang Besi ke TAS; pilih senjata itu di Character untuk memasangnya. Tahap 5 menambahkan Tombak Besi dan Busur Pemburu. Pedang cepat dan dekat, tombak lebih jauh tetapi lebih lambat, busur menembakkan panah tanpa batas amunisi.
- Character menampilkan 9 slot equipment (Head, Body, Legs, Feet, Main Hand, Off Hand, 3 Accessory), statistik item, perbandingan dengan item terpasang, serta enam atribut.
- Setiap level memberi 3 poin atribut. STR menambah serangan; VIT menambah HP maksimum; AGI menambah kecepatan; END menambah stamina maksimum/regenerasi; INT menambah XP; LCK menambah peluang kritis.
- Equipment dapat menambah serangan, pertahanan, HP/stamina, kecepatan, XP, peluang kritis, atau atribut.
## Panel debug
Tombol DBG di atas (keyboard: F1). Untuk menghilangkan dari APK: set `debug/enabled=false` di `project.godot`.
## Tes
`bash tests/run.sh /path/ke/Godot_v4.4.1-stable_linux.x86_64` (juga dijalankan GitHub Actions sebelum build APK). Tahap 5 menambah smoke test senjata, AI monster, loot/pooling, dan migrasi save v5 ke v6.
## Struktur
`data/` monsters, buildings, items (termasuk equipment/senjata), recipes, dan loot_tables (.json).
`scripts/` game (state dan kalkulasi atribut), save (versi & migrasi), equipment, attributes, character_ui, enemies (spawn & raid), enemy, world, player, hud, layout (posisi tombol), settings, debug_panel, main.
`scripts/menu/` menu (kontrol layar), pages (isi menu), slots (pilih slot), widgets.
## Belum ada
Skill, NPC, quest, cuaca/musim, wilayah lain, kerajaan, perdagangan, minimap, audio, sprite pixel art.
## Lisensi aset
Semua grafis digambar lewat kode proyek ini; tidak ada aset pihak ketiga.

## Status validasi paket Tahap 5
- Data JSON dan `tests/run.sh` diperiksa secara lokal.
- Godot 4.4.1 tidak tersedia sebagai executable di lingkungan penyusunan ini. Import headless, smoke test Godot, dan ekspor APK belum dijalankan di sini.
- GitHub Actions menjalankan import, seluruh smoke test termasuk `smoke_combat`, lalu ekspor APK bila smoke test lulus.
- Paket Android tetap `com.survivalvillage.game`; alias keystore `survival` dan secrets `KEYSTORE_BASE64` / `KEYSTORE_PASSWORD` tidak diubah. Folder signing, keystore, dan password tidak ada di ZIP.
