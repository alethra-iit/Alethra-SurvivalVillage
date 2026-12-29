## 1.8.0 (versionCode 11) — Tahap 8: konstruksi dan kapasitas gudang
- Tombol BANGUN kini membuka menu bangunan berbasis data `data/buildings.json`; tidak ada menu placeholder tahap mendatang.
- Ghost preview menunjukkan lokasi valid/tidak valid. Menu menyediakan rotasi 90°, pemilihan bangunan, dan pembatalan mode; AKSI memulai konstruksi.
- Konstruksi memakai durasi per bangunan, hitung mundur dan progress bar; bangunan belum dapat dipakai sebelum selesai.
- Bangunan dapat di-upgrade sesuai biaya dan level maksimum. Bongkar mengembalikan 50% biaya awal.
- Gudang menambah 12 slot tas per level; kapasitas dihitung dari gudang yang telah selesai dibangun.
- Save dinaikkan ke v9. Migrasi v8 menambahkan level 1, rotasi, dan status konstruksi selesai untuk bangunan lama.
- Sanitasi tas tetap memperluas array untuk menampung seluruh tumpukan lama; item yang melebihi kapasitas tidak dibuang.
- Panel debug menambahkan bahan konstruksi dan gudang uji. Smoke test Tahap 8 menguji kapasitas, upgrade, refund, migrasi, dan item overflow.
- APK 1.8.0 / versionCode 11. Package Android `com.survivalvillage.game`, alias `survival`, dan secrets `KEYSTORE_BASE64` / `KEYSTORE_PASSWORD` tidak diubah. Tidak ada keystore atau password dalam ZIP.

## Hotfix Tahap 7.1 — Godot 4.4.1

- Memperbaiki deklarasi variabel `plot` pada `scripts/debug_panel.gd` dengan tipe `Variant` eksplisit. Nilai awal `null` tidak dapat diinferensikan tipenya oleh parser GDScript pada konfigurasi strict/warnings-as-errors tertentu.
- Error `main.menu` pada smoke test merupakan efek lanjutan karena `main.gd` gagal dimuat akibat parse error debug panel, bukan bukti bahwa node menu sengaja dihapus.
- Pesan `cannot connect to daemon at tcp:5037` berasal dari ADB dan terpisah dari parse error Godot; tidak menghalangi import/headless test bila tes tidak membutuhkan perangkat Android.

# Changelog

## 1.7.0 (versionCode 10) — Tahap 7: pertanian, peternakan, memasak
- Menambahkan data `data/farming.json` untuk lima tanaman, waktu tumbuh, kualitas, serta produksi harian kandang ayam dan sapi.
- Menambahkan Cangkul, pupuk, lima benih, lima hasil panen, telur, susu, Sup Sayur, dan Telur Dadar di `data/items.json`.
- Menambahkan resep pembuatan cangkul/benih/pupuk dan resep makanan sederhana di `data/recipes.json`.
- Petak Farm kini memiliki status dicangkul, tanaman, pertumbuhan harian, siraman, pupuk, dan kualitas panen yang tersimpan.
- Menambahkan Kandang Ayam dan Kandang Sapi melalui data bangunan; menghasilkan telur dan susu setiap pergantian hari.
- Memperluas CRAFT untuk memilih benih dan memupuk petak terdekat; tidak menambahkan menu untuk tahap mendatang.
- Panel DBG: +Tahap 7 Farm, Tes Petak, Tes Kandang.
- Save dinaikkan ke v8. Migrasi v7 menginisialisasi field pertanian pada petak lama tanpa menghapus inventaris, bangunan, monster, atau progres sebelumnya.
- Versi aplikasi/APK dinaikkan menjadi 1.7.0 / versionCode 10. Package Android `com.survivalvillage.game`, alias `survival`, dan nama secrets tidak diubah. Tidak ada keystore/password di ZIP.
- Smoke test Tahap 7 ditambahkan dan seluruh tes sebelumnya dipertahankan. Godot 4.4.1 tidak tersedia di lingkungan ini; import headless, smoke test, dan ekspor APK belum dapat dijalankan.

# CHANGELOG

## 1.6.0 (versionCode 9) — Tahap 6: resource, tools, crafting, dan panah
### Baru
- Menambahkan resource node kayu, batu, bijih tembaga, bijih besi, batu bara, serat, dan herba melalui `data/resources.json`. Resource yang habis pulih otomatis dengan timer; status timer ikut disimpan.
- Menambahkan Kapak Kayu, Beliung Batu, dan Panah pada `data/items.json`. Kayu/batu dapat dikumpulkan tanpa alat dengan hasil lebih kecil; bijih membutuhkan Beliung.
- Menambahkan Workbench dan Blacksmith sebagai bangunan di `data/buildings.json`.
- Menambahkan resep Kapak, Beliung, Panah, Busur Pemburu, Pedang Besi, Tombak Besi, dan Cincin Tembaga di `data/recipes.json`.
- Tombol TEMPA kini membuka layar crafting dengan daftar resep, biaya bahan, status Workbench/Blacksmith, dan tombol craft yang nonaktif jika syarat belum terpenuhi.
- Busur mengonsumsi satu Panah per tembakan. Membuat Busur Pemburu memberi 12 panah awal.
- Panel debug memiliki `+Resource & Tool` dan `Crafting UI` untuk pengujian cepat.

### Migrasi save v6 → v7
- Seluruh field save v1–v6 tetap dipertahankan melalui migrasi berurutan.
- Pemain yang sudah memiliki Busur Pemburu di equipment atau inventory menerima 12 Panah awal satu kali saat migrasi.
- Saat save dunia lama dimuat, node bijih tembaga, bijih besi, batu bara, serat, dan herba ditambahkan bila belum ada. Node lama dan data bangunan/inventory/monster tidak dihapus.
- Versi save dinaikkan ke v7.

### Android
- Versi aplikasi/APK dinaikkan menjadi 1.6.0 / versionCode 9.
- Nama paket `com.survivalvillage.game`, alias keystore `survival`, dan nama secrets tidak diubah.
- Tidak ada keystore atau password dalam ZIP.

### Validasi
- JSON data diperiksa secara lokal.
- Godot 4.4.1 tidak tersedia pada lingkungan pengerjaan ini. Karena itu `--headless --import`, smoke test Godot, dan export APK belum dapat dijalankan di sini. Workflow GitHub Actions tetap menjalankan tes menggunakan Godot 4.4.1.

---

# Changelog

## 1.4.2 (versionCode 7) - Hotfix smoke test Character
### Diperbaiki
- Memperbaiki pemeriksaan bonus kecepatan pada `tests/smoke_character.gd`. Sebelumnya pengujian mengharapkan multiplier kecepatan di atas 1,0 saat Kapak Perang (-5%) dan Sepatu Gesit (+4%) dipakai bersamaan. Bonus dan penalti tersebut memang menghasilkan multiplier 0,99; kalkulasi permainan sudah benar, ekspektasi tes yang keliru.
- Smoke test kini sementara mengganti Kapak Perang dengan Pedang Besi untuk menguji bonus sepatu (+4%) secara terpisah, menguji bonus XP/kritis dari aksesori, lalu memasang kembali Kapak Perang dan memverifikasi multiplier gabungan 0,99.

### Build dan kompatibilitas
- Versi APK dinaikkan dari 1.4.1 / versionCode 6 menjadi 1.4.2 / versionCode 7.
- Nama paket Android, alias keystore `survival`, dan nama secrets `KEYSTORE_BASE64` serta `KEYSTORE_PASSWORD` tidak diubah.
- Save tetap versi 5; tidak ada perubahan struktur data atau migrasi tambahan.
- Godot 4.4.1 belum dapat dijalankan di lingkungan penyusunan ini. Kegagalan sebelumnya pada smoke test Character telah ditangani di tes; hasil run ulang pada Godot harus dikonfirmasi melalui GitHub Actions.

## 1.4.1 (versionCode 6) - Hotfix Tahap 4
### Diperbaiki
- Mengatasi parse error Godot 4.4.1 pada `scripts/debug_panel.gd`: loop item equipment di aksi `gear_pack` kini menggunakan variabel `gear_id`, bukan `id` yang sudah dipakai sebagai parameter fungsi `run(id)`. Ini memperbaiki kegagalan pemuatan `debug_panel.gd` dan error berantai saat smoke test mengakses `main.menu`.

### Build dan kompatibilitas
- Nomor versi APK dinaikkan dari 1.4.0 / versionCode 5 menjadi 1.4.1 / versionCode 6 agar dapat dipasang sebagai pembaruan.
- Nama paket Android, alias keystore `survival`, dan nama secrets `KEYSTORE_BASE64` serta `KEYSTORE_PASSWORD` tidak diubah.
- Format save tetap v5. Hotfix ini tidak mengubah struktur data save, sehingga tidak memerlukan migrasi tambahan.
- Pemeriksaan headless Godot 4.4.1 dan build APK belum dapat dijalankan ulang di lingkungan penyusunan ini karena binary Godot tidak tersedia dan akses unduhan GitHub gagal. Verifikasi aktual tetap dilakukan oleh workflow GitHub Actions.

## 1.4.0 (versionCode 5) - Tahap 4: equipment, atribut, dan Character
### Baru
- Sembilan slot perlengkapan: Head, Body, Legs, Feet, Main Hand, Off Hand, dan Accessory 1-3.
- Item equipment didefinisikan di `data/items.json`, termasuk slot yang cocok, rarity, statistik, dan deskripsi. Item dapat dipasang/dilepas tanpa menghilangkan instance dari tas.
- Layar `Character` melalui tombol `CHAR` di HUD atau tombol `V`: menampilkan equipment, daftar item yang sesuai untuk slot terpilih, statistik item, serta perbandingan perubahan terhadap item terpasang.
- Enam atribut dasar (nilai awal 5): Strength, Vitality, Agility, Endurance, Intelligence, dan Luck. Setiap naik level memberi 3 poin atribut yang bisa dialokasikan di layar Character.
- Efek nyata atribut: STR +2 serangan/poin; VIT +8 HP maksimum/poin; AGI +2,5% kecepatan/poin; END +5 stamina maksimum dan +0,5 regenerasi stamina/detik/poin; INT +3% XP/poin; LCK +1% peluang kritis/poin.
- Efek equipment: bonus serangan, pertahanan (mengurangi damage), HP/stamina, kecepatan gerak, regenerasi stamina, XP, peluang kritis, dan bonus atribut.
- `TEMPA` kini membuat item Pedang Besi ke inventory; item tersebut perlu dipasang pada Main Hand agar bonus serangnya aktif.
- Panel debug: `+Equipment`, `Level +1`, dan `Buat Save v4` untuk pengujian cepat.
- Smoke test headless `tests/smoke_character.gd` untuk slot, perbandingan, efek atribut/equipment, save v5, dan migrasi pedang lama.

### Migrasi save v1-v4 -> v5
- Semua migrasi lama v1-v4 tetap dipertahankan: inventory lama (`inv`) tetap dipindahkan ke grid `bag`, data monster, raid, dan `saved_at` tetap dipulihkan sesuai versi asal.
- Field `sword` lama dikonversi ke item `iron_sword` yang otomatis dipasang di Main Hand. Nilai upgrade lama dipertahankan sebagai bonus serangan (+6 per level lama), sehingga save tidak kehilangan kekuatan pedang.
- Save ditambah `equipment`, enam nilai `attributes` (masing-masing 5), dan `attribute_points` (0 untuk save lama). Save versi lebih baru dari 5 tetap ditolak.

### Build Android
- Versi aplikasi dinaikkan ke 1.4.0 / versionCode 5. Nama paket Android dan nama secrets/alias keystore tidak diubah. Tidak ada keystore atau password dalam paket proyek.

## 1.3.0 (versionCode 4) - Tahap 3: item berbasis data dan inventory grid
### Baru
- Definisi item lengkap di `data/items.json`: kategori (`material`, `food`, `medicine`), rarity (`common`, `uncommon`, `rare`, `epic`), `max_stack`, warna/ikon prosedural, deskripsi, dan efek (`heal`, `stamina`, `xp`).
- Item baru siap pakai: Beri, Apel Emas, Herba, Perban, Tonik Stamina, Ramuan HP, Eliksir Penuh.
- Modul `scripts/item_db.gd` dan `scripts/inventory.gd`.
- Layar inventory grid sentuh `TAS` (`scripts/inv/`): `inventory_ui.gd`, `detail_panel.gd`, `quick_bar.gd`, `slot_cell.gd`, `item_icon.gd`.
- Filter kategori (Semua, Bahan, Makanan, Obat), sortir (Kategori, Rarity, Nama, Jumlah), aksi Pakai/Bagi/Pindah, dan 4 Quick Slot (`Q1`-`Q4`) di HUD.
- Panel debug ditambah: `+Item Uji`, `Penuhi Tas`, `Kosongkan Tas`, `Buat Save v3`.
- Smoke test headless `tests/smoke_inv.gd`.

### Migrasi save v1/v2/v3 -> v4
Otomatis saat dimuat: seluruh jumlah bahan di `inv` dipindahkan ke `bag` sesuai `max_stack` dan diperluas kelipatan 6 bila melebihi 24 slot agar tidak ada item yang hilang.

## 1.2.0 (versionCode 3) - Tahap 2: menu dan save
### Baru
- Menu utama: Lanjutkan (save terbaru, muncul bila ada save), Game Baru, Muat Game, Pengaturan, Kredit, Keluar.
- 3 slot save dengan ringkasan hari, level, dan waktu simpan.
- Menu jeda (tombol JEDA, tombol Kembali Android, Esc/P): Lanjutkan Main, Simpan, Muat, Pengaturan, Menu Utama.
- Autosave berkala (30/60/180 detik, bawaan 60), saat aplikasi diminimalkan/kehilangan fokus, saat jendela ditutup, dan saat kembali ke menu utama.
- Aplikasi diminimalkan saat bermain: otomatis dijeda.
- Konfirmasi sebelum menimpa save (SIMPAN, menu jeda, Game Baru).
- Pengaturan: interval autosave, ketebalan latar tombol, layar tetap menyala.
- Panel debug: Autosave Kini, Autosave 5 dtk, Tes Minimize, Buat Save v2 (hanya di slot kosong).

### Perubahan perilaku
- Game kini mulai di menu utama.
- Autosave menulis ke slot permainan yang berjalan (slot terakhir dipakai Game Baru, Muat, atau Simpan). Simpanan manual di slot itu akan diperbarui oleh autosave.
- Tombol SLOT hanya memilih slot untuk SIMPAN/MUAT, tidak memindahkan autosave.
- MUAT slot lain menyimpan permainan berjalan lebih dulu.
- Migrasi save v1/v2 -> v3 otomatis saat dimuat.

## 1.1.0 (versionCode 2) - Tahap 1: stabil dan mudah diuji
### Baru
- Panel debug dan smoke test headless.
- Save versi 2: menyimpan semua monster (posisi, HP), status raid harian, dan timer spawn.
- Data monster, bangunan, item, dan resep berada di folder `data/`.

### Diperbaiki
- Muat ulang tidak lagi menghapus monster atau raid.
- Jari kedua di sisi kiri tidak merebut joystick; joystick dilepas saat app diminimalkan.
- Save rusak atau dari versi lebih baru ditolak.
- Save ditulis lewat file sementara agar tidak rusak bila app ditutup saat menyimpan.

## v1.5.0 — Tahap 5: senjata, AI monster, loot, dan object pooling
- Menambahkan senjata Pedang Besi, Tombak Besi, dan Busur Pemburu sebagai equipment tangan utama. Data jangkauan, damage, cooldown/kecepatan serangan, jenis animasi, serta kecepatan panah berada di `data/items.json`.
- Serangan pedang memakai animasi tebas cepat dan jangkauan dekat; tombak memakai animasi tusuk, jangkauan lebih jauh, serta cooldown lebih lambat; busur melepas proyektil dengan jangkauan terjauh. Panah tidak memakai item amunisi dan jumlahnya tidak terbatas.
- Menambahkan monster Skeleton dan Orc dengan data HP, serangan, kecepatan, jarak deteksi, XP, warna, jangkauan serang, cooldown, dan radius patroli di `data/monsters.json`.
- AI monster memiliki state patroli, mengejar pemain, menyerang saat berada dalam jangkauan, serta kembali ke titik patroli/asal. Monster raid kembali menuju desa ketika kehilangan target.
- Loot dipindahkan ke `data/loot_tables.json` dan menggunakan peluang serta rentang jumlah per monster. Loot dapat berupa material maupun equipment.
- Menambahkan object pooling untuk instance monster dan proyektil panah. Instance yang mati/selesai dipakai ulang, bukan terus-menerus membuat dan membuang node.
- Panel debug menambahkan alat untuk memberikan tiga senjata Tahap 5, spawn Skeleton/Orc, dan melihat statistik pool.
- Save dinaikkan dari v5 ke v6. Migrasi v5→v6 menambahkan default state AI untuk monster lama; data posisi, HP, raid, dan cooldown monster lama tetap dipakai. Save v1–v4 tetap melewati migrasi berurutan yang sudah ada.
- Versi aplikasi/APK dinaikkan ke 1.5.0 / versionCode 8. Nama paket Android `com.survivalvillage.game`, alias keystore `survival`, serta nama secrets tetap tidak berubah.
- Tidak ada keystore atau password yang disertakan.
- Ditambahkan `tests/smoke_combat.gd` untuk memeriksa statistik senjata, tembakan busur, data monster, pooling, dan migrasi save v5.

### Validasi Tahap 5
- Pemeriksaan JSON dan shell script dilakukan secara lokal.
- Godot 4.4.1 tidak tersedia sebagai executable di lingkungan ini. Karena itu `--headless --import`, seluruh smoke test Godot, dan ekspor APK belum dapat dijalankan di sini. Workflow GitHub Actions tetap menjalankan rangkaian tes tersebut saat tersedia runner dengan Godot 4.4.1.
