# Cozy Village - fondasi dunia hybrid 2D-3D (Godot 4.4.1)

## Build APK
1. Ekstrak ZIP, unggah seluruh ISI folder ke root repositori GitHub (termasuk folder tersembunyi `.github`).
2. Buka tab Actions > Build APK (jalan otomatis saat push).
3. Unduh `CozyVillage.apk` dari halaman Releases repositori, lalu pasang (cadangan: artifact `CozyVillage-APK` di Actions).

Isi dulu secret KEYSTORE_BASE64 dan KEYSTORE_PASSWORD (Settings > Secrets and variables > Actions). Pakai kunci yang sama selamanya agar APK bisa di-update. Jangan commit kunci ke repositori.

## Kontrol
Sentuh dan geser di separuh kiri layar (di PC: tombol panah). Dorong joystick sampai penuh untuk berlari (PC: tahan Shift). Dekati pohon atau batu, lalu tekan atau tahan tombol Aksi (PC: Enter/Spasi); item diambil dengan mendekatinya. Tombol + dan − di kanan bawah untuk zoom. Di Desa Utama, tombol Bangun (PC: B): pilih Rumah atau Gudang, seret atau ketuk untuk mengatur posisi (hijau boleh, merah tidak), lalu Pasang. Tombol Tas (PC: I) membuka inventaris: ketuk item lalu ketuk slot tujuan, atau seret; ada Bagi dua dan Rapikan; tutup dengan X, ketuk di luar, atau tombol kembali. Di bawah layar ada enam slot cepat (1-5 bebas, 6 senjata); isinya diatur dari layar Tas pada baris di bawah slot tas. FPS tampil di kiri atas. Dunia tersambung tanpa loading: ikuti jalan tanah dan papan penunjuk. Tombol Peta (PC: M) menampilkan seluruh dunia dan posisimu. Di Desa Utama, hadap tanah kosong lalu tekan Aksi: Cangkul, Tanam, Siram (3 kali, jeda 30 detik), Panen wortel. Waktu berjalan dari pagi ke malam (satu hari 10 menit). Batang Kenyang di kiri atas turun pelan; tombol Makan (PC: E) memakai 1 wortel. Perut kosong hanya membuat jalan lebih pelan. Dekati Pak Darma di jalan desa sebelah timur, lalu tekan Bicara (PC: Enter; Esc menutup) untuk mengambil quest antar bahan.

Di Hutan Monster (barat laut), dekati lendir lalu tahan tombol Serang, terpisah di bawah tombol Aksi (PC: F).

Tombol Atur (kanan atas) memilih joystick Tetap atau Mengikuti jempol.

## Struktur (scripts/)
combat (aturan HP, pedang, EXP, level), monster (Lendir Hutan), terrain, billboard (sprite + bayangan), world (objek + collision), decor (gambar berkelompok + sprite_batch.gdshader), player, character (animasi 8 arah), joystick, touch_button, gather (tebang, item jatuh, muncul lagi), farm (ladang wortel), survival (waktu, lapar, makan), night (warna malam + night.gdshader), status_ui (jam dan batang kenyang), maps (isi tetap Desa Utama), world_data + terrain + bridge (ground seluruh dunia), wild (benda alam per chunk), shadow_field, water/falls.gdshader, map_ui (layar peta), state (save), bag (isi tas), inventory_ui (layar tas), build_mode (bangun rumah/gudang), quest (data dan status quest), npc (Pak Darma), dialog_ui (kotak dialog), art (bangunan, pagar, properti), hotbar_ui (slot 1x6 di layar), slot_art (gambar kotak slot), nature (pohon, semak, tekstur ground), main, ground.gdshader.

## Belum dibuat (tahap berikutnya)
Monster lain, senjata lain, equipment, loot.

## Terrain dunia
Bentuk tanah, sungai, jalan, dan wilayah ada di `data/`, dipanggang dari `tools/build_world.py` (titik ditulis dalam piksel gambar referensi). Setelah mengubah: `python3 tools/build_world.py` (perlu numpy, scipy, Pillow). Build APK tidak perlu Python.
