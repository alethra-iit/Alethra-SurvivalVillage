# Langkah tes di HP (1.8.0 — Tahap 8)

Pasang APK sebagai pembaruan di atas versi sebelumnya; jangan uninstall agar save lama tetap ada.

1. Pastikan aplikasi terbuka dalam landscape dan menu/save lama tetap berfungsi. Muat save lama v7; pastikan inventory, equipment, bangunan, monster, dan hari tetap terbaca.
2. Buka DBG > `+Tahap 7 Farm`. Pastikan Cangkul, pupuk, dan lima jenis benih masuk ke TAS.
3. Buat Workbench jika belum ada. Buka CRAFT dan buat Cangkul serta benih. Pasang Cangkul melalui CHAR > Main Hand.
4. Bangun petak Farm melalui BANGUN > farm, lalu tekan AKSI di dekat petak. Pesan harus menyatakan tanah dicangkul.
5. Buka CRAFT, pilih Gandum (atau Wortel/Kentang/Tomat/Jagung). Dekati petak dan tekan AKSI untuk menanam. Pastikan stok benih berkurang.
6. Tekan AKSI lagi untuk menyiram. Lewati hari dengan bermain sampai pergantian hari; pertumbuhan harus bertambah hanya setelah petak disiram. Siram lagi pada hari berikutnya sampai matang.
7. Buka CRAFT dan tekan `Pupuk petak terdekat`. Pastikan pupuk berkurang dan status kualitas meningkat. Panen dengan AKSI saat tanaman matang; periksa jumlah hasil dan kualitas pada pesan panen.
8. Ulangi alur untuk minimal lima tanaman: Gandum, Wortel, Kentang, Tomat, Jagung. Pastikan hasil panen sesuai jenis benih.
9. BANGUN > Kandang Ayam, letakkan dengan AKSI. Bangun Kandang Sapi dengan cara sama. Lewati satu hari; periksa telur +2 dan susu +1 per kandang aktif.
10. Kumpulkan bahan hasil panen dan telur. Buka CRAFT, buat Sup Sayur (wortel + kentang + tomat) dan Telur Dadar (2 telur). Gunakan makanan dari TAS/Quick Slot dan pastikan efek HP/stamina bekerja.
11. Simpan, tutup aplikasi, buka kembali, lalu muat save. Pastikan status petak (tanaman, pertumbuhan, siraman, pupuk, kualitas), kandang, jumlah telur/susu, dan hasil masak tetap tersimpan.
12. Uji fitur lama Tahap 1–6: menu dan slot save, inventory, equipment, atribut, resource, crafting alat/senjata, panah, monster, raid, bangunan, autosave, dan kontrol sentuh.
13. DBG > `Tes Petak` menyiapkan petak gandum hampir matang; `Tes Kandang` menambahkan kedua kandang. Gunakan untuk pemeriksaan cepat.

## Verifikasi otomatis
Jalankan `bash tests/run.sh /path/ke/Godot_v4.4.1-stable_linux.x86_64`. Rangkaian mencakup import headless dan smoke test tahap 1–7. Di lingkungan penyusunan ZIP ini Godot 4.4.1 tidak tersedia, sehingga hasil aktual import, smoke test, export APK, dan tes perangkat Android belum diverifikasi.


## Tahap 8 — bangunan dan gudang
1. Buka DBG > +Tahap 8 Bangunan untuk menambah bahan uji.
2. Tekan BANGUN, pilih Gudang. Pastikan ghost preview muncul di depan karakter dan berwarna hijau pada lokasi valid.
3. Buka menu BANGUN lagi, tekan Putar 90° beberapa kali, lalu tutup. Tekan AKSI untuk mulai membangun.
4. Tunggu waktu konstruksi selesai; periksa bar dan hitung mundur di atas bangunan.
5. Periksa TAS: gudang level 1 menambah 12 slot.
6. Dekati gudang, buka BANGUN > Upgrade terdekat. Kapasitas bertambah 12 slot lagi.
7. Uji Bongkar terdekat. Pastikan sebagian bahan kembali dan item di tas tidak hilang.
8. Simpan, keluar, lalu muat save; bangunan, level, dan state konstruksi harus tetap ada.
9. Uji migrasi save v8 melalui tes headless; item lama di atas kapasitas tetap dipertahankan.
