# Langkah tes di HP (1.4.1 - Tahap 4 hotfix)

Pasang APK baru DI ATAS versi 1.3.0 atau 1.4.0 (jangan uninstall, agar save Tahap 3 tetap teruji).

1. Pastikan APK terpasang sebagai pembaruan (versionCode 6 / 1.4.1), terbuka di menu utama landscape.
2. Muat save 1.3.0 yang memiliki upgrade pedang: pastikan item Pedang Besi otomatis terpasang di Main Hand dan bonus serangan setara dengan jumlah upgrade lama. Pastikan bahan, inventory, monster, dan hari tetap terbaca.
3. Buka `CHAR` di HUD. Pastikan sembilan slot tampil: Head, Body, Legs, Feet, Main Hand, Off Hand, Accessory 1, Accessory 2, Accessory 3.
4. Ketuk slot Main Hand, pilih Pedang Besi atau Kapak Perang dari daftar, periksa perubahan serangan, lalu ketuk `Pasang`. Pastikan senjata sebelumnya kembali ke TAS. Uji `Lepas` dan pasang lagi.
5. Uji slot Head/Body/Legs/Feet/Off Hand dan ketiga slot Accessory. Pastikan item yang tidak cocok tidak muncul untuk slot yang dipilih, dan item yang dipasang tidak lagi ada di TAS.
6. Uji perbandingan sebelum memasang item: bonus/penurunan serangan, pertahanan, HP, stamina, kecepatan, XP, peluang kritis, dan atribut ditampilkan sesuai item.
7. Naikkan level dengan mengalahkan monster atau gunakan `DBG > Level +1`. Pastikan memperoleh 3 poin atribut per level.
8. Gunakan poin satu per satu untuk STR, VIT, AGI, END, INT, dan LCK. Pastikan serangan, HP maksimum, kecepatan gerak, stamina maksimum/regenerasi, XP, dan peluang kritis berubah sesuai atribut.
9. Uji efek perlengkapan saat menerima serangan: item dengan pertahanan harus mengurangi damage. Uji juga sepatu, jimat, cincin, dan liontin.
10. Simpan, tutup aplikasi, lalu buka kembali dan muat save. Pastikan item terpasang, level, nilai atribut, poin tersisa, HP, inventory, dan slot save tetap benar.
11. Uji fitur lama Tahap 1-3: kumpulkan bahan, bangun/perbaiki, ladang, `TEMPA` untuk membuat item pedang, `MAKAN`, Quick Slot, inventory grid/sortir, hindar, raid malam, pingsan, menu jeda, pergantian slot, dan autosave.
12. Panel debug: uji `+Equipment`, `Level +1`, `Buat Save v2`, `Buat Save v3`, dan `Buat Save v4`. Muat save v4 uji dan pastikan `sword=2` berubah menjadi Pedang Besi +2 dengan bonus setara +12 serangan.

Catatan: smoke test Godot headless tercantum di `tests/run.sh`; pengujian fisik di Android tetap diperlukan untuk sentuhan, tata letak landscape, dan kompatibilitas instalasi di atas versi sebelumnya.
