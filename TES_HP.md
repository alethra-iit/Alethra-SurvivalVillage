# Langkah tes di HP (1.3.0 - Tahap 3)
Pasang APK baru DI ATAS 1.2.0 (jangan uninstall, agar save lama ikut teruji).

## Pembaruan dan migrasi save lama
1. APK terpasang sebagai pembaruan (versionCode 4), terbuka di menu utama, landscape.
2. Bila punya save 1.2.0 (v3): pilih **Lanjutkan** atau **Muat Game**. Catat jumlah Kayu, Batu, Makanan, Kulit, lalu buka tombol **TAS** — seluruh jumlah harus sama persis tanpa hilang.
3. Simpan lalu buka lagi aplikasi; save tetap terbaca di daftar slot dan **Lanjutkan**.
4. Tes migrasi multi-stak: bila ada slot kosong, tekan **DBG > Buat Save v3**, lalu muat slot tersebut. Pastikan Kayu 45 (3 stak: 20/20/5), Batu 30 (20/10), Makanan 25 (15/10), dan Kulit 18 (15/3).

## Tampilan HUD, quick slot, dan area aman
5. Periksa tombol **TAS** (kanan, di atas `BANGUN`) dan 4 **quick slot** di bawah tengah tidak terpotong notch dan tidak bertabrakan dengan joystick, `TEMPA`, atau `MAKAN`.
6. Buka **DBG > FPS**: pastikan teks FPS & Monster muncul di kanan atas (di bawah `MUAT`/`SLOT`) tanpa menimpa quick slot.
7. Buka **TAS** saat bermain: game otomatis dijeda, monster berhenti, dan joystick tidak nyangkut saat **TAS** ditutup.

## Grid sentuh, kategori, rarity, deskripsi, stack
8. Tekan **DBG > +Item Uji** dan **+Stak Besar**, lalu buka **TAS**.
9. Pastikan semua 12 ikon item tampil jelas dengan warna bingkai sesuai rarity (Umum abu, Jarang hijau, Langka biru, Epik ungu).
10. Ketuk tiap item: cek nama, rarity, kategori, jumlah stak (`x/max`), nilai, deskripsi, dan efek tampil rapi tanpa terpotong.
11. Uji pindah/gabung stak: pilih stak Kayu kecil, tekan **Pindah/Gabung**, lalu ketuk stak Kayu lain yang belum penuh — jumlah bergabung. Ketuk slot kosong — item berpindah.
12. Uji tombol Kembali Android saat mode pindah aktif: pertama membatalkan mode pindah, tekan Kembali lagi menutup tas.

## Filter & sortir
13. Ketuk tab filter **Semua**, **Bahan**, **Konsumsi**, **Lainnya** bergantian — hanya item di kategori itu yang muncul.
14. Ketuk tombol **Sortir** berulang (`Urutan` -> `Nama` -> `Kategori` -> `Rarity` -> `Jumlah`) — susunan grid langsung berubah dan stak yang terpisah digabung rapi.

## Pakai item & quick slot
15. Di **TAS**, pilih `Makanan` saat HP penuh -> tombol **Pakai** menampilkan pesan `HP sudah penuh` dan item tidak terbuang.
16. Biarkan HP berkurang (kena monster), lalu pakai `Makanan`, `Buah Liar`, `Daun Obat`, dan `Ramuan HP` dari **TAS**. Pastikan HP/stamina naik sesuai efek.
17. Pakai `Tonik Segar` setelah berlari/menghindar -> stamina kembali penuh.
18. Pakai `Bungkusan Bekal` -> terbuka menjadi +6 Kayu, +4 Batu, +2 Makanan.
19. Pakai `Catatan Latih` -> XP bertambah (+40 XP; cek level naik bila cukup).
20. Pilih item lalu tekan **Q1**–**Q4** di panel detail; ikon item muncul di quick slot HUD dengan tanda `Q` di sudut kotak grid. Tutup **TAS**, ketuk quick slot di HUD untuk memakai item.
21. Ketuk quick slot kosong -> membuka **TAS** dengan pesan panduan.
22. Coba **Buang 1** pada salah satu stak -> jumlah berkurang 1 (hilang bila sisa 0).

## Kapasitas penuh & fitur lama
23. Tekan **DBG > Isi Tas**, lalu coba tebang pohon atau **+Bahan** -> muncul pesan `Tas penuh! ... tidak muat` dan game tidak crash.
24. Coba **Buka Bungkusan** saat tas benar-benar penuh (sisakan 1 ruang saja) -> ditolak dengan pesan ruang tidak cukup, bungkusan tidak hilang.
25. Tekan **DBG > Kosongkan Tas** -> semua kotak kosong, quick slot HUD meredup dengan angka `0`.
26. Uji fitur lama: **DBG > Buat Save v2**, muat slot itu; `BANGUN` + `AKSI`, tanam-siram-panen, perbaiki, `TEMPA`, `MAKAN`, `HINDAR`, raid malam, autosave saat Home/recent apps.
27. Main 10 menit: tidak crash, scroll tas (bila >24 slot) mulus dengan satu jari.
