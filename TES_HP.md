# Langkah tes di HP (1.2.0)
Pasang APK baru DI ATAS 1.1.0 (jangan uninstall, agar save lama ikut teruji).

## Pembaruan dan save lama
1. APK terpasang sebagai pembaruan, terbuka di menu utama, landscape.
2. Bila punya save lama: "Lanjutkan" muncul. Muat Game menampilkan hari dan level yang benar. Muat: posisi, bahan, bangunan sama.

## Menu utama
3. Semua tombol utuh dan mudah ditekan, tidak tertutup notch.
4. Game Baru di slot kosong: langsung main. Di slot terisi: muncul konfirmasi; Batal tidak mengubah apa pun.
5. Muat Game: slot kosong tidak bisa ditekan.
6. Pengaturan: ubah ketiganya, tutup app total, buka lagi: pilihan tetap. Cek "Layar tetap menyala: Tidak" membuat layar bisa padam.
7. Kredit bisa digeser dengan jari. Keluar menutup aplikasi.

## Jeda
8. JEDA menghentikan monster dan waktu. "Lanjutkan Main" meneruskan.
9. Tombol/gestur Kembali Android: saat main = jeda, saat jeda = lanjut, di submenu = mundur, di menu utama = keluar.
10. Tahan joystick dengan satu jari, tekan JEDA, lepas, lanjut: karakter tidak jalan sendiri.

## Simpan
11. SIMPAN ke slot terisi: ada konfirmasi. Batal, lalu Ya.
12. Ubah SLOT (tulisan "autosave: N" muncul), tunggu autosave, lalu cek di Muat Game bahwa slot lain tidak berubah.

## Autosave (bagian terpenting, belum pernah diuji di HP)
13. DBG > Autosave 5 dtk: "Tersimpan otomatis" muncul berkala. Matikan lagi.
14. Kumpulkan kayu, tekan Home, tunggu, kembali: permainan dalam keadaan jeda.
15. Kumpulkan kayu, tekan Home, lalu geser app dari daftar recent. Buka, Lanjutkan: kayu tetap ada.
16. Sama seperti 15, tetapi langsung buka daftar recent tanpa Home dan geser app.
17. Kumpulkan kayu, kunci layar, buka lagi: jeda, dan progres aman.
18. Saat malam dengan monster: ulangi 15; monster masih ada.
19. Menu Utama dari jeda, Lanjutkan: progres sama.

## Migrasi dan fitur lama
20. DBG > Buat Save v2 (perlu slot kosong), lalu muat slot itu: berhasil.
21. Kumpulkan, BANGUN + AKSI, tanam-siram-panen, perbaiki, TEMPA, MAKAN, HINDAR, raid malam, pingsan.
22. Main 10 menit: tidak crash, tidak tersendat saat autosave.
