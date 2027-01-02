# Catatan perubahan

## Slot cepat dan slot senjata
- Enam slot di bawah tengah layar: 1-5 bebas, 6 untuk senjata.
- Layar Tas punya baris "Slot cepat" di bawah slot tas; item bisa dipindah bolak-balik.
- Pedang masuk slot senjata; kalau dilepas, tidak bisa menyerang.
- Tes di HP: pasang menimpa versi lama, cek isi tas utuh dan pedang ada di slot 6; pindahkan kayu ke slot 1-5; coba pindahkan kayu ke slot senjata (ditolak); lepas pedang lalu dekati lendir.

## Tampilan sumur
- Sumur digambar ulang: badan batu bundar, bibir batu, tiang kokoh, katrol dengan ember, atap genteng. Bunga di belakangnya dihilangkan.

## Bayangan di malam hari
- Bayangan jatuh benda memudar saat senja dan hilang di malam hari; bayangan di kaki tetap ada. Bayangan karakter, NPC, dan monster tetap ada.

## Bayangan mengikuti bentuk objek
- Bayangan kotak diganti bayangan sesuai bentuk gambar, dengan bayangan lembut di kaki agar objek menempel di tanah.
- Tes di HP: lihat pagar, rumah, semak, dan lampu; pecahkan batu (bayangan ikut hilang, muncul lagi setelah 120 detik); bangun rumah; perhatikan lama pindah map dan FPS.

## Bayangan mengikuti collision
- Bayangan benda diam tidak lagi oval; pagar yang menyambung tidak belang.

## Bayangan pohon
- Bayangan di bawah pohon dihilangkan di semua map.

## Jamur Liar
- 3 Jamur Liar di Hutan Rindang dengan sprite 8 arah; ancang-ancang lalu menyeruduk.
- Tes di HP: saat jamur merunduk, geser ke samping; seruduknya harus meleset.

## Pengaturan joystick
- Tombol Atur di kanan atas: joystick Tetap (bawaan) atau Mengikuti jempol.
- Tes di HP: coba kedua pilihan, tahan Serang sambil bergerak, tutup lalu buka game (pilihan tetap).

## Tahap 11
- HP, EXP, dan level di kiri atas.
- Pedang dengan ayunan 8 arah; tombol Aksi menjadi Serang saat monster dekat.
- Lendir Hutan di Hutan Rindang: berkeliaran, mengejar, menyerang (berubah jingga dan gepeng sebelum memukul).
- Lendir yang tertutup pohon baru terlihat siluetnya jika pemain dekat.
- Kalah berarti pulang ke desa; tidak ada item yang hilang.

## Tes di HP (Tahap 11)
1. Pasang menimpa versi lama. Cek tas, bangunan, ladang, dan quest masih sama; Level 1, HP 100.
2. Dari desa jalan ke timur dua map sampai Hutan Rindang.
3. Dekati lendir, tahan Serang sambil menggerakkan joystick. Tiga pukulan membunuhnya, EXP +10.
4. Saat lendir jingga, menjauh: pukulannya harus meleset.
5. Kalahkan 3 lendir: Level 2, HP 110.
6. Biarkan diserang sampai pingsan: pulang ke desa, tas utuh.
7. Tutup dan buka game: level, EXP, HP tetap.

## Perbaikan kaki jalan dan lari
- Kaki 8 arah (jalan dan lari, 12 frame) kini diambil dari GIF acuan (assets/kaki.png). Kaki lari tidak lagi terlempar jauh ke depan.
- Langkah Pak Darma disesuaikan dengan panjang langkah baru.

## Animasi jalan dan lari
- Langkah lebih lebar, kaki sedikit lebih panjang saat melangkah.
- Satu siklus jalan 0,83 detik (sama dengan Pak Darma), lari 0,56 detik. Kecepatan pemain tetap.
- Animasi Pak Darma mengikuti jarak yang ditempuh.

## Berlari
- Animasi lari 8 arah, 12 frame, 60 ms per frame mengikuti GIF acuan: lutut terangkat, siku menekuk memompa, badan naik-turun.
- Dorong joystick penuh (PC: Shift) untuk lari; kecepatan 6,5 (jalan 4,5). Berlaku juga saat membawa kapak.

## Perbaikan cara jalan
- Sabuk karakter jadi satu pita utuh dengan gesper emas (sebelumnya dua garis terpisah).
- Animasi jalan 8 arah jadi 12 frame, tempo 90 ms per frame mengikuti GIF acuan: langkah lebih lebar, lutut menekuk, kaki terangkat, lengan bersiku berayun berlawanan dengan kaki.
- Berlaku untuk pemain (termasuk saat membawa kapak) dan Pak Darma.

## Tahap 10
- NPC Pak Darma (Tukang Kayu) di Desa Utama: animasi 8 arah, berjalan mondar-mandir di jalan desa.
- Dialog dan satu quest: antar 10 kayu + 5 batu, hadiah 5 wortel.
- Tombol Bicara, tanda ! dan ?, serta tulisan tugas di kiri atas.
- Save menyimpan kunci "quest"; save lama tetap terbaca.

## Tes di HP
1. Pasang APK menimpa versi lama. Cek tas, bangunan, ladang, dan jam masih sama.
2. Di Desa Utama, dekati Pak Darma (jalan timur). Tombol Aksi berubah jadi Bicara.
3. Tekan Nanti, bicara lagi, lalu Terima.
4. Kumpulkan 10 kayu dan 5 batu; angka tugas ikut naik.
5. Kembali, pastikan muncul tanda ?, tekan Serahkan. Kayu/batu berkurang, wortel +5.
6. Tutup game, buka lagi, bicara: tugas tetap selesai.
7. Coba joystick sambil menekan Bicara, dan tombol kembali Android saat dialog terbuka.
