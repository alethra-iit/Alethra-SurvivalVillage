# Cozy Village - fondasi dunia hybrid 2D-3D (Godot 4.4.1)

## Build APK
1. Ekstrak ZIP, unggah seluruh ISI folder ke root repositori GitHub (termasuk folder tersembunyi `.github`).
2. Buka tab Actions > Build APK (jalan otomatis saat push).
3. Unduh `CozyVillage.apk` dari halaman Releases repositori, lalu pasang (cadangan: artifact `CozyVillage-APK` di Actions).

Isi dulu secret KEYSTORE_BASE64 dan KEYSTORE_PASSWORD (Settings > Secrets and variables > Actions). Pakai kunci yang sama selamanya agar APK bisa di-update. Jangan commit kunci ke repositori.

## Kontrol
Sentuh dan geser di separuh kiri layar (di PC: tombol panah). Dekati pohon atau batu, lalu tekan atau tahan tombol Aksi (PC: Enter/Spasi); item diambil dengan mendekatinya. Tombol + dan − di kanan bawah untuk zoom. FPS tampil di kiri atas. Ikuti jalan tanah untuk pindah map.

## Struktur (scripts/)
terrain, billboard (sprite + bayangan), world (objek + collision), decor (gambar berkelompok + sprite_batch.gdshader), player, character (animasi 8 arah), joystick, touch_button, gather (tebang, item jatuh, muncul lagi), maps (data, tata letak pagar/properti), state (save), art (bangunan, pagar, properti), nature (pohon, semak, tekstur ground), main, ground.gdshader.

## Belum dibuat (tahap berikutnya)
Layar inventory, bangun desa, farming, RPG, NPC, monster.
