# Catatan perubahan

## Ketuk untuk pindah
- Jari yang sedikit bergoyang kini tetap dihitung ketuk, bukan geser.
- Tombol Pindah tidak lagi tampil saat menaruh benda.

## Posisi dan ukuran tombol
- Serang di bawah, Aksi di atasnya. Kedua tombol dan ikonnya diperkecil.

## Tombol Serang terpisah
- Serang punya tombol sendiri di atas tombol Aksi (PC: F). Tombol Aksi tidak lagi berubah jadi Serang saat monster dekat.

## Pagar tegak ikut perspektif
- Pagar tegak kini 3 pancang terpisah (tiap pancang punya collision, dalam satu body), termasuk pratinjau di mode bangun. Ukuran tapak, biaya, dan simpanan lama tidak berubah.

## Pantai landai
- Tepi pantai dilandaikan (data dipanggang ulang), air laut dangkal tembus pandang dengan ombak maju mundur, pasir basah diperhalus.

## Air terjun lebih alami
- Bibir dan dasar tidak segaris, jatuhan melengkung, ditambah batu, buih, dan percikan.

## Perbaikan jembatan
- Ujung jembatan digeser menyusuri jalan sampai menapak daratan (tools/build_world.py); data/world.json dan data/map.png dipanggang ulang.

## Dunia tersambung (ground dan terrain)
- Tujuh map kecil diganti satu dunia sesuai gambar World Map: pegunungan, sungai, jembatan, air terjun, pantai, laut, hutan, dan lahan kota.
- Terrain per chunk tanpa loading; benda alam memakai aset yang sudah ada.
- Tombol Peta baru. Monster pindah ke Hutan Monster.
- Jalan desa bertambah ke utara, barat, dan jalan melingkar; 4 pohon/batu/semak lama yang tertimpa tidak muncul lagi.
- Tes di HP: FPS dan sendatan saat jalan di hutan lebat, jembatan, tepi tebing, buka save lama.

## Pagar tegak tanpa bayangan
- Pagar tegak tidak lagi berbayangan.

## Tombol Tas
- Hanya ikon tas (assets/tas.png), tanpa latar, di kiri slot cepat 1.

## Tombol Aksi tanpa teks
- Tombol Aksi hanya menampilkan ikon. Ikon baru untuk Bicara: balon obrolan putih bertitik tiga (assets/bicara.png).

## Menu Bangun
- Tombol Pindah di dalam popup, di atas tombol Pasang, hanya di tab Building dan Hiasan.
- Objek yang bahannya belum cukup tampil redup (semua tab).

## Joystick di mode bangun
- Saat menaruh atau memindah, joystick menggerakkan pemain dan benda ikut di depannya. Seret layar hanya menggeser benda.
- Tombol Menu dipindah ke kanan agar tidak menutupi joystick.

## Ayunan lengan selang-seling
- Saat jalan dan lari, tangan yang maju kini berlawanan dengan kaki yang maju.

## Kecepatan disejajarkan dengan animasi
- Jalan 2,2 (sebelumnya 4,5), lari 4,0 (sebelumnya 6,5). Tidak ada lagi kecepatan analog, jadi animasi tidak slowmo.
- Tempo animasi tetap: jalan 0,83 detik, lari 0,56 detik per siklus.

## Sekop: senjata dan animasi gali
- Sekop bisa dipasang di slot senjata; menyerang memakai ayunan sekop yang lama.
- Menggali memakai animasi baru: tusuk, congkel, lempar tanah.

## Ikon tinju
- Tombol Serang tanpa senjata memakai ikon tinju.

## Ikon tangan
- Tombol aksi memakai ikon tangan untuk aksi tanpa alat.

## Sudut pagar rata
- Pagar tegak mengunci 0,15 di kiri/kanan garis kisi, sehingga tepinya rata dengan ujung pagar mendatar.

## Pindah bangunan
- Tombol Pindah di kiri bawah menu Bangun: ketuk bangunan buatan sendiri, geser, lalu Pasang. Tanpa biaya bahan; Batal mengembalikan.

## Pagar bisa diputar
- Menu Bangun hanya punya satu "Pagar"; tombol Putar mengganti arah mendatar/tegak.
- Pagar tegak punya gambar dan collision baru (1 unit ke belakang).

## Posisi joystick
- Joystick Tetap digeser ke kanan 35 dan ke atas 15.

## Menu Bangun bertab
- Tombol Bangun membuka popup: Building, Alat, Hiasan, dengan bahan di bawah daftar.
- Alat buatan masuk ke tas sebagai cadangan (alat awal tetap dimiliki).

## Animasi menunduk
- Aksi baru "reach": tangan kanan terjulur ke depan (turun sedikit) dan badan menunduk tipis, 5 frame, 8 arah.
- Dipakai saat menanam, memetik beri, dan panen; hasilnya muncul di frame terakhir.
- Tes di HP: tanam, petik, dan panen sambil menghadap beberapa arah.

## Menanam dan memetik beri
- Yang digali sekop (tunggul, semak, tanaman beri) tidak tumbuh lagi, dan tempatnya bisa dipakai.
- Tanaman beri liar bisa dipetik (2 Buah Beri), lalu tampil kosong dan berbuah lagi setelah 180 detik.
- Gali tanaman beri: dapat Bibit Beri; kalau masih berbuah, juga 2 Buah Beri.
- Bibit ditanam di desa (rumput bebas atau petak kosong), gundul sampai disiram; 60 detik kemudian jadi tanaman beri berbuah.
- Tes di HP: petik, gali, tanam, siram, petik lagi, gali tunggul lalu tunggu 2 menit, tutup dan buka game.

## Sekop menggali, cangkul meratakan
- Sekop: gali tunggul (1 kayu), semak liar (1 kayu), dan semak beri (2 beri). Semak tumbuh lagi setelah 180 detik.
- Item baru Beri (makanan, kenyang +10). Sebagian semak liar jadi semak beri.
- Cangkul meratakan petak yang belum ditanami (tekan lagi); untuk menanam, ganti ke tangan kosong atau item lain yang bukan makanan.
- Tes di HP: tebang lalu gali tunggul, gali semak beri, makan beri, cangkul lalu ratakan.

## Cangkul dan Penyiram
- Dua item baru dengan ikon dan pose memegang. Cangkul untuk mencangkul petak, Penyiram untuk menyiram.
- Sekop sekarang meratakan petak kosong kembali jadi rumput. Tanam dan panen tetap tanpa alat.
- Save lama mendapat keduanya di tas; pindahkan ke slot cepat lewat Tas.
- Tes di HP: cangkul, tanam, siram, panen, ratakan; cek pose memegang cangkul dan penyiram saat jalan dan lari.

## Slot cepat terpilih
- Ketuk slot 1-5 (PC: tombol 1-5) untuk memegang isinya; ketuk lagi untuk tangan kosong. Pilihan disimpan.
- Tombol Aksi menampilkan ikon item dan aksinya: Kapak tebang pohon, Beliung pecah batu, Sekop gali petak, Palu bangun (desa), Wortel makan.
- Tanam, siram, dan panen tetap lewat tombol Aksi tanpa alat khusus.
- Tombol Makan dan Bangun dihapus. Alat di tas dipindah otomatis ke slot cepat yang kosong.
- Tes di HP: pilih tiap slot, tebang, pecah batu, gali lalu tanam, makan, bangun rumah, serang lendir.

## Ikon alat
- Item baru Kapak, Sekop, Beliung, dan Palu dengan ikon sendiri; satu per slot, tanpa angka. Game baru dan save lama langsung mendapatkannya.
- Baru ikon dan item: cara menebang, memukul batu, dan berladang belum berubah.
- Tes di HP: buka Tas, cek empat ikon; pindahkan ke slot 1-5; coba pindahkan ke slot senjata (ditolak); tutup lalu buka game.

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
