# Survival Village (v1.8.0 - Tahap 8)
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
- BANGUN membuka menu konstruksi. Pilih bangunan untuk ghost preview, gunakan Putar 90° untuk rotasi, lalu AKSI untuk memulai konstruksi (waktu berjalan real-time). Menu menyediakan upgrade dan bongkar bangunan terdekat; pembongkaran mengembalikan 50% biaya awal. Gudang menambah 12 slot kapasitas per level. Item save lama di atas kapasitas tetap dipertahankan dan tidak dihapus. Ladang: pasang Cangkul, AKSI mengolah tanah; pilih benih di CRAFT, AKSI menanam/menyiram, siram tiap hari hingga matang lalu AKSI panen.
- Rumah menambah penduduk (produksi harian). Menara menembak monster.
- Malam hari desa diserang. Monster berpatroli, mengejar, menyerang, lalu kembali ke area asal ketika target hilang. Skeleton dan Orc memiliki statistik serta loot tersendiri.
- TEMPA membuat item Pedang Besi ke TAS; pilih senjata itu di Character untuk memasangnya. Tahap 5 menambahkan Tombak Besi dan Busur Pemburu. Pedang cepat dan dekat, tombak lebih jauh tetapi lebih lambat, busur menggunakan Panah sebagai amunisi (ditambahkan pada Tahap 6).
- Character menampilkan 9 slot equipment (Head, Body, Legs, Feet, Main Hand, Off Hand, 3 Accessory), statistik item, perbandingan dengan item terpasang, serta enam atribut.
- Setiap level memberi 3 poin atribut. STR menambah serangan; VIT menambah HP maksimum; AGI menambah kecepatan; END menambah stamina maksimum/regenerasi; INT menambah XP; LCK menambah peluang kritis.
- Equipment dapat menambah serangan, pertahanan, HP/stamina, kecepatan, XP, peluang kritis, atau atribut.
## Panel debug
Tombol DBG di atas (keyboard: F1). Untuk menghilangkan dari APK: set `debug/enabled=false` di `project.godot`.
## Tes
`bash tests/run.sh /path/ke/Godot_v4.4.1-stable_linux.x86_64` (juga dijalankan GitHub Actions sebelum build APK). Tahap 5 menambah smoke test senjata, AI monster, loot/pooling; Tahap 6 menambah tes resource, crafting, dan amunisi. Tahap 7 menambah tes pertanian, kualitas panen, produksi kandang, memasak, dan migrasi save v7 ke v8. Tahap 8 menambah konstruksi, gudang, upgrade, refund bongkar, serta migrasi v8 ke v9.
## Struktur
`data/` menyimpan monsters, buildings, items (termasuk equipment/senjata/benih/hasil panen), recipes, loot_tables, resources, dan farming (.json).
`scripts/` game (state dan kalkulasi atribut), save (versi & migrasi), equipment, attributes, character_ui, enemies (spawn & raid), enemy, world, player, hud, layout (posisi tombol), settings, debug_panel, main.
`scripts/menu/` menu (kontrol layar), pages (isi menu), slots (pilih slot), widgets.
## Belum ada
Skill, NPC, quest, cuaca/musim, wilayah lain, kerajaan, perdagangan, minimap, audio, sprite pixel art.
## Lisensi aset
Semua grafis digambar lewat kode proyek ini; tidak ada aset pihak ketiga.

## Status validasi paket Tahap 8
- Data JSON dan sintaks shell `tests/run.sh` diperiksa secara lokal.
- Godot 4.4.1 tidak tersedia sebagai executable di lingkungan penyusunan ini; percobaan mengambil binary rilis juga gagal. Import headless, seluruh smoke test Godot, dan ekspor APK belum dijalankan di sini.
- GitHub Actions menjalankan import, seluruh smoke test termasuk `smoke_combat`, lalu ekspor APK bila smoke test lulus.
- Paket Android tetap `com.survivalvillage.game`; alias keystore `survival` dan secrets `KEYSTORE_BASE64` / `KEYSTORE_PASSWORD` tidak diubah. Folder signing, keystore, dan password tidak ada di ZIP.


## Tahap 6 — resource, tools, bangunan crafting, dan panah
- Resource node: kayu, batu, bijih tembaga, bijih besi, batu bara, serat, dan herba. Node yang habis akan pulih kembali berdasarkan timer yang disimpan pada data dunia.
- Kapak Kayu dan Beliung Batu dapat dibuat di Workbench dan dipasang melalui Character. Pengumpulan kayu/batu tanpa tool tetap mungkin, tetapi hasilnya lebih sedikit; bijih membutuhkan Beliung.
- Workbench dan Blacksmith dapat dibangun melalui tombol BANGUN. Resep Workbench tersedia setelah Workbench dibangun; resep logam tersedia setelah Blacksmith dibangun.
- Tombol TEMPA membuka layar crafting berisi resep, bahan yang dimiliki/dibutuhkan, dan status stasiun.
- Busur kini mengonsumsi item Panah. Panah dapat dibuat di Workbench; crafting Busur Pemburu memberi 12 panah awal. Pemilik busur pada save v6 atau lebih lama menerima 12 panah saat migrasi v7.
- Save v7 mempertahankan data Tahap 1–5; node resource baru ditambahkan saat memuat dunia lama bila belum tersedia.
- APK 1.8.0 / versionCode 11; package Android dan alias keystore tetap.


## Tahap 7 — pertanian, peternakan, dan memasak
- Cangkul dibuat di Workbench, dipasang di Main Hand, lalu gunakan AKSI pada petak Farm untuk mengolah tanah.
- Buka CRAFT untuk memilih satu dari lima benih, membuat benih di Workbench, dan memberi pupuk pada petak terdekat.
- Gunakan AKSI pada petak yang sudah dicangkul untuk menanam; gunakan AKSI lagi untuk menyiram. Tanaman hanya tumbuh saat disiram dan pertumbuhan dihitung per pergantian hari.
- Saat matang, gunakan AKSI untuk panen. Pupuk menaikkan kualitas; penyiraman lanjutan setelah pupuk dapat menghasilkan kualitas lebih tinggi.
- Pilih BANGUN sampai Kandang Ayam atau Kandang Sapi, lalu letakkan dengan AKSI. Kandang menghasilkan telur/susu saat pergantian hari.
- Resep Sup Sayur dan Telur Dadar tersedia di CRAFT tanpa stasiun tambahan.
- DBG menyediakan +Tahap 7 Farm, Tes Petak, dan Tes Kandang.
