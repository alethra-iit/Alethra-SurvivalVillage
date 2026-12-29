# Changelog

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
- Tes headless `tests/smoke_menu.gd`.

### Perubahan perilaku
- Game kini mulai di menu utama.
- Autosave menulis ke slot permainan yang berjalan (slot terakhir dipakai Game Baru, Muat, atau Simpan).
  Simpanan manual di slot itu akan diperbarui oleh autosave.
- Tombol SLOT hanya memilih slot untuk SIMPAN/MUAT, tidak memindahkan autosave.
- MUAT slot lain menyimpan permainan berjalan lebih dulu.
- Tombol Kembali Android tidak lagi langsung menutup aplikasi.

### Migrasi save v1/v2 -> v3
Otomatis saat dimuat; menambah `saved_at`. File berubah setelah disimpan (termasuk autosave),
dan sejak itu tidak bisa dibaca APK 1.1.0 atau lebih lama.

## 1.1.0 (versionCode 2) - Tahap 1: stabil dan mudah diuji
### Baru
- Panel debug: +Bahan (20 tiap jenis), Isi HP, Ke Malam, Ke Pagi, Hapus Monster, FPS + jumlah monster.
- Smoke test headless; job `smoke` di GitHub Actions wajib lolos sebelum APK dibuat.
- Save versi 2: menyimpan semua monster (posisi, HP), status raid harian, dan timer spawn.

### Diubah
- Tombol diperbesar, ditata ulang, label di tengah, mengikuti area aman (notch/kamera).
- Data dipecah ke `data/monsters|buildings|items|recipes.json`.
- Logika monster pindah ke `enemies.gd`, save ke `save.gd`.

### Diperbaiki
- Muat ulang tidak lagi menghapus monster atau raid.
- Jari kedua di sisi kiri tidak merebut joystick; joystick dilepas saat app diminimalkan.
- Save rusak atau dari versi lebih baru ditolak dengan pesan.
- Save ditulis lewat file sementara agar tidak rusak bila app ditutup saat menyimpan.

### Migrasi save v1 -> v2
Otomatis saat MUAT; file baru berubah setelah SIMPAN. Save v1 tidak pernah menyimpan monster,
jadi save yang dibuat saat malam akan memunculkan raid malam itu lagi (penuh).
