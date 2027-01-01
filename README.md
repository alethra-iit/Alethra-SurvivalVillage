# Cozy Village - fondasi dunia hybrid 2D-3D (Godot 4.4.1)

## Build APK
1. Ekstrak ZIP, unggah seluruh ISI folder ke root repositori GitHub (termasuk folder tersembunyi `.github`).
2. Buka tab Actions > Build APK (jalan otomatis saat push).
3. Unduh `CozyVillage.apk` dari halaman Releases repositori, lalu pasang (cadangan: artifact `CozyVillage-APK` di Actions).

Isi dulu secret KEYSTORE_BASE64 dan KEYSTORE_PASSWORD (Settings > Secrets and variables > Actions). Pakai kunci yang sama selamanya agar APK bisa di-update. Jangan commit kunci ke repositori.

## Kontrol
Sentuh dan geser di separuh kiri layar (di PC: tombol panah). Ikuti jalan tanah untuk pindah map.

## Struktur (scripts/)
terrain, billboard (sprite + bayangan), world (objek + collision), player, joystick, maps (data), state (save), art (sprite), main.

## Belum dibuat (tahap berikutnya)
Gathering, inventory, bangun desa, farming, RPG, NPC, monster.
