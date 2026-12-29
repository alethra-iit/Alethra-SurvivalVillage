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
