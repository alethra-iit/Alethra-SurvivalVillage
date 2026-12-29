# Langkah tes di HP (1.7.0 — Tahap 7)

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
