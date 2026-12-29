# Langkah tes di HP (1.4.0 - Tahap 4)
Pasang APK baru DI ATAS 1.3.0 (jangan uninstall, agar save lama ikut teruji).

## Pembaruan dan migrasi save lama
1. APK terpasang sebagai pembaruan (`versionCode 5`), terbuka di menu utama, landscape.
2. Bila punya save 1.3.0 (v4): pilih **Lanjutkan** atau **Muat Game**. Pastikan seluruh isi tas utuh, pedang lama berubah menjadi `Pedang Batu`–`Pedang Damar` di slot **T. Utama**, dan poin atribut tersedia sesuai level (`3 × (lvl - 1)`).
3. Tes migrasi lewat panel debug pada slot kosong:
   - **DBG > Buat Save v3** lalu muat: Kayu 45, Batu 30, Makanan 25, Kulit 18 utuh, `Pedang Batu` terpasang, dan poin atribut = 3 (lvl 2).
   - **DBG > Buat Save v4** lalu muat: `Pedang Tempa` (`sword_3`) terpasang di **T. Utama** dan poin atribut = 9 (lvl 4).
4. Simpan ulang lalu buka lagi aplikasi; pastikan perlengkapan, atribut, dan poin tersimpan utuh.

## Tampilan HUD, tombol KAR, & panel debug
5. Periksa tombol **KAR** (di sebelah kiri **TAS**) tidak bertabrakan dengan **TAS**, **BANGUN**, **AKSI**, `DBG`, atau teks FPS, dan tidak terpotong notch.
6. Tekan **DBG > +5 Poin**: pastikan lencana angka kuning muncul di pojok kanan atas tombol **KAR** dan teks `+5P` muncul di info level kiri atas.
7. Buka **DBG**: pastikan seluruh 19 tombol (grid 4x5) terlihat utuh dan mudah diketuk tanpa terpotong tepi layar.

## Layar Karakter & 6 atribut
8. Ketuk **KAR** (game otomatis dijeda, joystick tidak nyangkut saat ditutup).
9. Pastikan 9 slot perlengkapan (`Kepala`, `Badan`, `Kaki`, `Sepatu`, `T. Utama`, `T. Kiri`, `Aks 1`–`3`) tampil rapi mengelilingi pratinjau hero.
10. Ketuk tombol `+` pada tiap atribut (`STR`, `VIT`, `AGI`, `END`, `DEX`, `LUK`) dan cek statistik turunan langsung berubah (Max HP, ATK, DEF, Max STA, regen, kecepatan lari, biaya hindar, ayun, jangkau, krit, dan drop).

## Pasang, tukar, lepas, & perbandingan
11. Tekan **DBG > +Set Gear** dan **+5 Pedang**.
12. Di **TAS**, pilih filter **Alat**: pastikan ikon semua perlengkapan tampil jelas dengan warna rarity (`Umum` abu, `Jarang` hijau, `Langka` biru, `Epik` ungu).
13. Ketuk pedang tingkat lebih tinggi/rendah: pastikan panel detail menampilkan perbandingan `ATK`/`KRIT`/atribut (hijau naik, merah turun) dan baris `Dampak`.
14. Ketuk salah satu cincin (`Cincin Kuat`, `Cincin Darah`, `Cincin Gesit`, atau `Jimat Damar`): uji tombol `A1`, `A2`, `A3` — pastikan teks perbandingan dan label tombol `Pasang (Aks X)` berubah tanpa langsung memasang. Lalu tekan `Pasang`.
15. Di **KAR**, cek pratinjau hero berubah warna helm/zirah/celana/sepatu/perisai/pedang sesuai yang terpasang, lalu ketuk slot terisi dan tekan **Lepas ke Tas** — pastikan item kembali ke tas.
16. Tutup **KAR** dan cek perubahan visual hero di dunia game, kecepatan gerak, stamina, ayunan kritis (busur kuning), serta pengurangan damage oleh `DEF`.

## Tempa bertingkat
17. Mulai game baru lalu tekan **TEMPA**: pastikan `Pedang Batu` (`sword_1`) otomatis terpasang di **T. Utama**.
18. Tekan **DBG > +Bahan** lalu **TEMPA** lagi: pastikan `Pedang Tajam` (`sword_2`) masuk ke tas untuk dibandingkan (tidak langsung menimpa).
