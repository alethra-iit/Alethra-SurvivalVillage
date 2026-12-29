# Survival Village (v1.4.0 - Tahap 4)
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
B bangun, C tempa, F makan, I tas/inventory, U layar karakter, 1–4 quick slot, F5 simpan, F9 muat, Tab ganti slot, P atau Esc jeda.
## Save dan autosave
3 slot (format **v5**). Save lama (v1, v2, v3, v4) otomatis dimigrasi saat dimuat:
- Bahan dipindahkan utuh ke inventory grid (kapasitas otomatis melebar bila >24 slot).
- `sword` lama dikonversi menjadi `sword_1`–`sword_5` di slot `T. Utama`.
- Poin atribut diberikan sesuai level (`3 × (lvl - 1)`).
Autosave selalu menulis ke slot permainan yang berjalan.
## Inventory, quick slot, & perlengkapan
- Tombol `TAS` (atau `I`) membuka grid sentuh 6x4 (dapat digulir bila >24 slot) dengan tab filter (`Semua`, `Alat`, `Bahan`, `Pakai`, `Lain`), sortir (`Urutan`, `Nama`, `Kategori`, `Rarity`, `Jumlah`), pindah/gabung stak, buang 1, pakai/pasang item, quick slot `Q1`–`Q4`, dan perbandingan perlengkapan (hijau naik, merah turun, kuning campuran).
- Untuk aksesori, ketuk `A1`/`A2`/`A3` di detail `TAS` untuk melihat perbandingan terhadap slot tersebut sebelum menekan `Pasang`.
- Tombol `KAR` (atau `U`) membuka layar **Karakter** dengan 9 slot perlengkapan (`Kepala`, `Badan`, `Kaki`, `Sepatu`, `T. Utama`, `T. Kiri`, `Aks 1`–`3`), pratinjau visual hero, alokasi 6 atribut (`STR`, `VIT`, `AGI`, `END`, `DEX`, `LUK`), statistik turunan, lepas ke tas, serta daftar item cocok dari tas dengan selisih stat.
- Tombol `TEMPA` (`C`) menempa pedang bertingkat `sword_1`–`sword_5`. Pedang pertama otomatis terpasang bila tangan utama kosong; pedang tingkat berikutnya masuk tas agar bisa dibandingkan.
## Tes otomatis (headless)
Jalankan `tests/run.sh /path/ke/godot` untuk menjalankan `smoke`, `smoke_menu`, `smoke_inv`, dan `smoke_char`.
