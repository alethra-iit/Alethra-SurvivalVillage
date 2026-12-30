# Langkah tes di HP (1.7.0)
Pasang APK baru DI ATAS versi lama (jangan uninstall) agar migrasi save v1-v7 dapat diuji. Buat cadangan slot penting terlebih dahulu.

## Migrasi dan fitur lama
1. Muat save lama: bahan, peralatan, bangunan, monster, dan posisi tetap benar.
2. Simpan, keluar, lalu muat ulang. Pastikan slot tidak rusak dan item pertanian baru mulai dari 0.
3. Uji Tas, quick slot, Karakter, crafting lama, senjata, monster, raid, autosave, jeda, dan tombol Kembali Android.

## Pertanian
4. Bangun Workbench, buat Cangkul dan beberapa benih (Wortel, Kentang, Gandum, Tomat, Jagung).
5. Bangun Ladang, dekati, tekan AKSI. Layar Ladang harus terbuka.
6. Tekan Cangkul, pilih benih, tekan Tanam, lalu Siram.
7. Keluar dari layar Ladang dan biarkan game berjalan. Kembali setelah pertumbuhan berlangsung; siram lagi jika air habis.
8. Buat Pupuk di Workbench, berikan sebelum panen, lalu panen saat 100%. Pastikan kualitas Unggul dan hasil bertambah.
9. Uji panen tanpa pupuk tetapi dengan sisa air (Bagus), serta panen tanpa pupuk dan tanpa sisa air (Biasa).
10. Simpan dan muat saat tanaman sedang tumbuh. Periksa pertumbuhan, air, dan status pupuk tetap tersimpan.

## Ternak dan memasak
11. Bangun Kandang Ayam dan Kandang Sapi. Lewati satu hari game; pastikan Telur dan Susu bertambah.
12. Bangun Dapur, dekati, tekan AKSI. Buat Sup Sayur dan Roti; pastikan bahan berkurang dan makanan masuk Tas.
13. Pakai Sup Sayur/Roti dari Tas atau quick slot dan pastikan HP pulih.

## Debug dan pemeriksaan akhir
14. DBG > +Paket Tani, Buat Kandang, Panen Siap. Pastikan alat, benih, pupuk, kandang, dan panen uji tersedia.
15. DBG > Buat Save v7 di slot kosong, muat, dan pastikan migrasi ke save v8 berhasil.
16. Uji build APK landscape, tombol sentuh, area aman/notch, dan performa setelah beberapa hari game.
