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


# Tambahan tes HP — Tahap 8 (v1.8.0)
Pasang APK v1.8.0 di atas versi lama (jangan uninstall) agar migrasi save v1-v8 dapat diuji. Buat cadangan slot penting terlebih dahulu.

## Menu dan penempatan bangunan
1. Tekan BANGUN. Pastikan daftar bangunan tampil dan dapat digulir.
2. Pilih Rumah atau Workbench. Menu tertutup dan ghost preview tampil di depan karakter.
3. Gerakkan karakter dan pastikan preview mengikuti arah hadap.
4. Tekan PUTAR beberapa kali; indikator berubah 0°, 90°, 180°, 270°. Tombol V juga memutar.
5. Coba lokasi terhalang: preview merah dan AKSI tidak boleh menghabiskan bahan.
6. Tempatkan di lokasi valid: bahan terpotong dan timer konstruksi tampil.
7. Tunggu sampai selesai; bangunan berubah menjadi siap digunakan.

## Upgrade dan bongkar
8. Dekati bangunan selesai dan tekan AKSI. Upgrade bangunan; pastikan bahan terpotong dan timer upgrade berjalan.
9. Tunggu selesai dan periksa level/HP bangunan. Ulangi sampai Lv 3 dan pastikan upgrade berikutnya tidak tersedia.
10. Bongkar bangunan; pastikan 50% bahan biaya pembangunan dan upgrade dikembalikan.

## Gudang dan item lama
11. Buat Gudang dari menu BANGUN. Tunggu konstruksi selesai; kapasitas bertambah 200 per level.
12. Upgrade Gudang; setelah selesai kapasitas bertambah lagi 200.
13. Muat save lama dengan jumlah item di atas 500. Pastikan jumlah item tidak berkurang setelah migrasi.
14. Saat inventaris penuh, coba ambil item baru. Pastikan item lama tidak terhapus dan HUD menampilkan kapasitas.
15. Bongkar Gudang saat inventaris di atas kapasitas baru. Pastikan item tetap ada walaupun kapasitas sekarang terlampaui.

## Regresi dan debug
16. Gunakan Workbench, Pandai Besi, dan Dapur; resep lama tetap dapat dibuat.
17. Uji pertanian, panen, ternak, crafting, combat, Tas, Karakter, save, load, dan autosave.
18. Buka DBG/F1. Gunakan Buat Gudang, Selesaikan Bangunan, dan Tes Kapasitas.
19. Tutup/minimalkan aplikasi ketika konstruksi berjalan, buka kembali, dan pastikan timer berlanjut dari save terakhir.


## Tahap 9 — Penduduk dan Village Management
1. Buka menu BANGUN dan bangun Rumah; tunggu konstruksi selesai.
2. Buka tombol DESA (atau tekan M) dan periksa kapasitas penduduk.
3. Rekrut penduduk; pastikan nama, profesi awal Petani, dan Happiness tampil.
4. Rekrut sampai kapasitas rumah penuh; rekrut berikutnya harus ditolak.
5. Ubah profesi ke Penebang, Penambang, dan Penjaga. Pastikan hanya satu profesi aktif per penduduk.
6. Tunggu satu hari game. Pastikan penebang menambah kayu, penambang menambah batu, petani menambah makanan, dan kebutuhan makanan dikonsumsi.
7. Kosongkan makanan melalui panel debug; lewati satu hari dan pastikan Happiness turun.
8. Periksa karakter penduduk tergambar di peta, berpindah titik visual sesuai profesi/area kerja.
9. Naikkan XP desa dan pastikan Village Level bertambah.
10. Simpan, tutup game, muat ulang, lalu pastikan nama, profesi, Happiness, dan Village Level tetap ada.
11. Muat save Tahap 8; pastikan bangunan, item, inventory overflow, pertanian, ternak, crafting, dan combat tetap tersedia.
