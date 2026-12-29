# Changelog

## 1.3.0 (versionCode 4) - Tahap 3: item berbasis data dan inventory grid sentuh
### Baru
- Data item diperkaya di `data/items.json`: 12 item (`wood`, `stone`, `food`, `leather`, `herb`, `iron_ore`, `amber`, `berry`, `tonic`, `potion`, `bundle`, `manual`) lengkap dengan `icon`, `category`, `rarity`, `stack`, `value`, `desc`, dan efek `use`.
- Ikon item digambar lewat kode di `scripts/item_icon.gd` (tanpa aset eksternal).
- Sistem metadata & inventory grid (`scripts/item_db.gd`, `scripts/inventory.gd`): stack per item, kapasitas dasar 24 slot (6x4), gabung/tukar slot, hapus 1 item, dan ekspansi baris otomatis saat migrasi save besar agar tidak ada jumlah yang hilang.
- Layar inventory sentuh (`scripts/inv/inv_ui.gd`, `slot_tile.gd`, `inv_detail.gd`): tombol `TAS` di HUD (keyboard `I`), tab filter (`Semua`, `Bahan`, `Konsumsi`, `Lainnya`), sortir (`Urutan`, `Nama`, `Kategori`, `Rarity`, `Jumlah`), bingkai warna rarity, jumlah stak, panel detail dengan deskripsi/efek, mode pindah/gabung stak, tombol pakai & buang 1, serta pengaturan quick slot `Q1`–`Q4`.
- 4 quick slot di bagian bawah HUD (keyboard `1`–`4`) dengan ikon, warna rarity, jumlah total, dan indikasi redup saat stok 0.
- Efek pakai item aktif: pulih HP (`food`, `herb`, `potion`), HP+stamina (`berry`), stamina penuh (`tonic`), buka bungkusan berhadiah (`bundle`, ditolak bila tas tidak muat), dan tambah XP (`manual`).
- Drop bonus berbasis data di `data/monsters.json` (`bonus`) serta drop sampingan kecil dari pohon (`berry`) dan batu (`iron_ore`).
- Panel debug ditata ulang 3 kolom (3x5) dengan alat baru: `Buat Save v3`, `+Item Uji`, `+Stak Besar`, `Isi Tas`, `Kosongkan Tas`.
- Tes headless `tests/smoke_inv.gd` dan pembaruan `tests/run.sh`.

### Perubahan perilaku
- HUD atas kini menampilkan 4 bahan inti (`Kayu`, `Batu`, `Makanan`, `Kulit`) ditambah ringkasan slot tas (`Tas x/24`) agar tetap rapi di layar landscape.
- Tombol Kembali Android/Esc saat tas terbuka akan membatalkan mode pindah lebih dulu, lalu menutup tas sebelum membuka menu jeda.
- Pembatas posisi `FPS` di panel debug dipindahkan ke kanan atas (di bawah `MUAT`/`SLOT`) agar tidak menimpa quick slot.
- Tombol `DBG` disembunyikan dan mengabaikan sentuhan saat menu atau tas sedang terbuka.

### Migrasi save v1/v2/v3 -> v4
- Otomatis saat dimuat; seluruh isi `inv` lama dipindahkan ke `inventory.slots` (dipecah sesuai batas stack masing-masing item) lalu kunci `inv` dihapus.
- Bila jumlah item pada save lama melebihi 24 slot, kapasitas tas diperlebar per kelipatan 6 slot sehingga **0 item hilang**.
- Save v4 tidak dapat dibaca oleh APK 1.2.0 atau lebih lama setelah disimpan/di-autosave.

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
