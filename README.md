# Survival Village (v1.4.2 - Tahap 4 hotfix)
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
- Malam hari desa diserang.
- TEMPA membuat item Pedang Besi ke TAS; pilih senjata itu di Character untuk memasangnya.
- Character menampilkan 9 slot equipment (Head, Body, Legs, Feet, Main Hand, Off Hand, 3 Accessory), statistik item, perbandingan dengan item terpasang, serta enam atribut.
- Setiap level memberi 3 poin atribut. STR menambah serangan; VIT menambah HP maksimum; AGI menambah kecepatan; END menambah stamina maksimum/regenerasi; INT menambah XP; LCK menambah peluang kritis.
- Equipment dapat menambah serangan, pertahanan, HP/stamina, kecepatan, XP, peluang kritis, atau atribut.
## Panel debug
Tombol DBG di atas (keyboard: F1). Untuk menghilangkan dari APK: set `debug/enabled=false` di `project.godot`.
## Tes
`bash tests/run.sh /path/ke/Godot_v4.4.1-stable_linux.x86_64` (juga dijalankan GitHub Actions sebelum build APK). Tahap 4 menambah smoke test equipment, atribut, perbandingan item, save v5, dan migrasi save v4.
## Struktur
`data/` monsters, buildings, items (termasuk equipment dan statistik), recipes (.json).
`scripts/` game (state dan kalkulasi atribut), save (versi & migrasi), equipment, attributes, character_ui, enemies (spawn & raid), enemy, world, player, hud, layout (posisi tombol), settings, debug_panel, main.
`scripts/menu/` menu (kontrol layar), pages (isi menu), slots (pilih slot), widgets.
## Belum ada
Skill, NPC, quest, cuaca/musim, wilayah lain, kerajaan, perdagangan, minimap, audio, sprite pixel art.
## Lisensi aset
Semua grafis digambar lewat kode proyek ini; tidak ada aset pihak ketiga.

## Status validasi paket Tahap 4 hotfix 1.4.2
- Memperbaiki assertion pada `tests/smoke_character.gd`: pengujian bonus sepatu kini mengisolasi bonus Sepatu Gesit (+4%) dari penalti Kapak Perang (-5%). Dengan kedua item terpasang, kecepatan gabungan memang 0,99x; perilaku itu benar dan bukan kegagalan kalkulasi equipment.
- Menambahkan assertion bahwa setelah senjata Kapak Perang dipasang kembali, bonus/penalti kecepatan menghasilkan multiplier 0,99x.
- Versi APK dinaikkan ke 1.4.2 / versionCode 7. Nama paket Android, alias keystore `survival`, serta nama secrets `KEYSTORE_BASE64` dan `KEYSTORE_PASSWORD` tetap sama. Skema save tetap v5; tidak ada migrasi save tambahan untuk hotfix ini.
- JSON, metadata Android, dan perubahan berkas diperiksa secara statis. Godot 4.4.1 tidak tersedia sebagai executable yang bisa dijalankan di lingkungan penyusunan ini; unduhan binary yang tersisa berukuran 0 byte. Karena itu import headless, smoke test engine, dan ekspor APK belum dapat dijalankan ulang di sini.
- Jalankan GitHub Actions setelah mengunggah proyek ini untuk memastikan seluruh smoke test benar-benar lulus dan APK berhasil diekspor.
