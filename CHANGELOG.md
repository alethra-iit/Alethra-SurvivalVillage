# Changelog

## Hiasan menjadi bangunan
- Menu BANGUN bisa digulir ke bawah.
- Gapura menjadi gerbang (bukaan 2x gerbang biasa): bisa dibangun, dipindah, dan buka-tutup (save v21).
- Tiap hiasan punya gambar puing sendiri (tools/make_ruins.py).
- Tong, peti, lapak, panji, patung, kincir, dan obor bisa dibangun (tab Hiasan), dipindah, dan dibongkar.
- Save lama (v19) otomatis mendapat hiasan desa sebagai bangunan.

## 1.19.58 - Puing tiap bangunan
- Setiap jenis bangunan (16) punya gambar puing sendiri, seukuran alasnya; tembok dan gerbang ada versi tegak.
- Hanya gambar. Aturan puing, biaya bangun ulang, collision, dan save tidak berubah.

## 1.19.57 - Pagar dan hiasan tidak hilang saat membangun
- Pagar, gerbang desa, lapak, tong, patung, panji, dan obor tidak lagi menghilang karena bangunan di dekatnya.
- Lokasi yang alas bangunannya menimpa benda-benda itu sekarang ditolak (pratinjau merah).
- Bangunan di save lama tidak digeser; benda yang sudah tertimpa alasnya tetap tersembunyi sampai bangunan dipindah.

## 1.19.56 - Perlengkapan dibuat di stasiun
- Halaman Tempa di tab Skill dihapus.
- Workbench: Gada Batu, Tombak, Busur, serta perlengkapan kayu, batu, dan kulit.
- Pandai Besi: Gada Besi dan perlengkapan logam. Pedang tetap seperti dulu.
- Peningkatan Tombak dan Busur di Workbench.
- Bahan, statistik, dan save tidak berubah.

## 1.19.55 - Ikon perlengkapan lengkap
- 18 perlengkapan (helm, zirah, sepatu, perisai, aksesori) kini punya ikon sendiri; semua 24 item lengkap.
- Ikon senjata, data, gameplay, dan save tidak berubah.

## 1.19.54 - Ikon item gaya baru (Tahap 6C)
- Ikon item, perlengkapan, dan item di tanah digambar ulang: warna hangat, 5 nada, outline gelap, bayangan lembut.
- Layar Tas: tombol aksi (Resep, Tutup, Pakai, Pindah ke peti, hapus) kini berbingkai penuh, bukan gaya tab.
- Layar Resep: Kelola Bangunan dan Tutup kini bersebelahan, sehingga bingkai tidak terpotong layar.
- Nama berkas, ukuran, dan susunan sel tidak berubah. Data, gameplay, dan save tidak berubah.

## 1.19.53 - Duri di bawah pemain
- Efek serangan area bos pindah ke lapisan tanah, jadi tidak lagi menutupi pemain. Save tidak berubah.

## 1.19.52 - Efek serangan area bos
- Hantaman Golem Kristal: duri kristal meledak di seluruh lingkaran sasaran. Hantaman Penguasa Retakan: letusan sihir.
- Cincin Penguasa Retakan: letusan di sepanjang daerah berbahaya.
- Hanya gambar. Damage, radius, waktu, AI, dan save tidak berubah.

## 1.19.51 - Efek serangan kedua bos dipertegas
- Sapuan Golem Kristal: busur lebih tebal, kristal mencuat, dan debu. Semburan Penguasa Retakan: sinar lebih besar, percikan berpilin, dan ledakan di ujung.
- Hanya gambar. Damage, jangkauan, AI, dan save tidak berubah.

## 1.19.50 - Serangan kedua untuk bos
- Golem Kristal: sapuan satu lengan dengan busur kristal. Penguasa Retakan: semburan sihir dua tangan.
- Serangan biasa bergantian antara gerakan lama dan baru (3 frame ancang-ancang, 3 frame pukul, 8 arah). Hantaman area dan cincin tetap memakai gerakan lama.
- Hanya gambar. Data, damage, jangkauan, AI, dan save tidak berubah.

## 1.19.49 - Lingkaran serangan dihapus
- Lingkaran merah saat ancang-ancang serangan biasa tidak lagi digambar. Area hantaman dan cincin boss tetap ada.

## 1.19.48 - Efek pukulan enam monster
- Slime: cipratan lendir. Laba-laba: tusukan taring dan bisa. Kelelawar: gelombang jeritan.
- Golem Batu: retakan tanah dan debu. Golem Kristal: pecahan kristal. Penguasa Retakan: ledakan sihir.
- Hanya gambar. Data, damage, jangkauan, AI, dan save tidak berubah.

## 1.19.47 - Animasi serang untuk semua monster
- Slime, Laba-laba, Kelelawar, Golem Batu, Golem Kristal, dan Penguasa Retakan punya animasi serang (3 frame ancang-ancang, 3 frame pukul, 8 arah).
- Slime memipih lalu menerjang, laba-laba mengangkat kaki depan lalu menusuk, kelelawar menukik, golem menghantam dengan dua tinju, Penguasa Retakan melontarkan bola sihir.
- Hantaman Golem Kristal serta hantaman dan cincin Penguasa Retakan memakai animasi yang sama.
- Area merah tetap ditampilkan untuk keenamnya. Data, damage, jangkauan, AI, dan save tidak berubah.

## 1.19.46 - Golem dan Penguasa Retakan (Tahap 6B selesai)
- Golem Batu, Golem Kristal, dan Penguasa Retakan digambar ulang senada dengan goblin (1 piksel = 1 px dunia), 8 arah x 4 frame.
- Golem Batu kini sewarna batu pasir dan jubah Penguasa Retakan magenta, agar lepas dari lantai yang gelap.
- Posisi garis HP disesuaikan. Data, collision, AI, serangan, dan save tidak berubah.

## 1.19.45 - Slime, laba-laba, kelelawar (Tahap 6B)
- Ketiganya digambar ulang senada dengan goblin, lebih tajam (1 piksel = 1 px dunia), 8 arah x 4 frame.
- Warna Slime berubah dari hijau menjadi toska air agar lepas dari rumput.
- Posisi garis HP disesuaikan. Data, collision, AI, serangan, dan save tidak berubah.

## 1.19.44 - Monster gaya baru (Tahap 6B)
- Serigala, Skeleton, dan Orc digambar ulang senada dengan goblin. Skeleton kini tampak membawa pedang dan Orc membawa kapak (hanya gambar).
- Serigala menerkam, Skeleton menebas, Orc mengayun kapak (6 frame serang). Area serangan ketiganya kini busur 120 derajat ke depan seperti goblin, bisa dihindari ke samping atau belakang; mereka berhenti sebentar (0,24 detik) saat mengayun.
- Area merah peringatan goblin, serigala, skeleton, dan orc disembunyikan. Serigala punya efek gigitan, orc hantaman kapak ke tanah.
- Monster yang diam di dekat pemain tetap menghadap pemain di sela serangan.
- Data, collision, AI, dan save tidak berubah.

## 1.19.43 - Tebasan goblin
- Goblin punya animasi menyerang (6 frame, 8 arah).
- Area serangan goblin kini busur tebasan 120 derajat ke depan, bukan lingkaran. Arah dikunci saat ancang-ancang, jadi bisa dihindari ke samping atau belakang.
- Save tidak berubah.

## 1.19.42 - Warna pagi
- Filter pagi kini terlihat sampai pukul 09.00: fajar ungu merah muda, keemasan pukul 07.00-08.00, lalu memudar ke warna siang.
- Smoke test tidak lagi gagal karena error palsu saat import pertama. Save tidak berubah.

## 1.19.41 - Pukulan dan Pedang Kristal
- Tangan kosong punya animasi pukulan (6 frame, 8 arah); garis lengkung putihnya dihapus.
- Pedang Kristal punya sprite pemain sendiri (jalan dan serang) dan ikon baru.
- Ikon tangan kosong di tombol serang dan slot senjata. Save tidak berubah.

## 1.19.40 - Gada Batu dan Gada Besi
- Gada Batu punya sprite pemain sendiri (jalan dan serang) serta ikon item; sebelumnya tampil sebagai pedang.
- Item baru Gada Besi (langka, Serangan +16, Kekuatan +3), ditempa di KARAKTER > Skill > Tempa: 8 Besi, 4 Batu Bara, 4 Kayu. Diayun seperti pedang.
- Ikon tampil di slot senjata, tombol serang, layar Karakter, Tempa, dan resep. Save tidak berubah.
- Pedang, Tombak, Busur, dan Pedang Kristal juga punya ikon; slot Tangan Utama dan Tangan Kedua tidak lagi selalu menampilkan pedang.

## 1.19.39 - Karakter baru (Tahap 5A)
- Pemain dan 11 NPC memakai gaya contoh yang diperkecil (`tools/make_chars_game.py`), lebih besar dan setara bangunan baru.
- Warna kulit, celana, baju, rambut, dan 6 gaya rambut tetap bisa dipilih. Save tidak berubah.
- Label nama NPC dan potret HUD disesuaikan. Penduduk, penjaga, dan boneka di menu karakter belum diubah.

## Peti penyimpanan
- Tas: pindah ke peti (Tas kiri, peti kanan) dan hapus item.
- Sprite peti 3D (3/4) dan Peti Besar 6x6.
- Peti jadi bangunan (bangun, pindah, bongkar bila kosong), popup 4x4, simpan/ambil, urutkan. Save v19.

## Perbaikan perspektif Tembok Batu
- Gerigi tembok tegak dan mendatar kini berbentuk kubus setinggi sama dengan jarak sama.
- Tembok tegak sedikit lebih lebar (gambar saja), tiang sudut dirapikan, garis putus antar petak dihilangkan.
- Collision, biaya, dan HP tidak berubah.

## 1.19.38 - Kincir air dan obor (Tahap 4E)
- Kincir air berkolam batu dan enam obor di Desa (`tools/make_mill.py`). Roda berputar, air beriak, api bergoyang.
- Hiasan saja: kolam bukan air untuk memancing, dan obor belum menerangi (Tahap 7A).
- Alasnya padat, di luar jalan, jadwal NPC, dan pos penjaga. Tidak masuk save dan mengalah pada bangunan, ladang, tembok, sumber daya, dan bibit.

## 1.19.37 - Panji dan patung (Tahap 4D)
- Desa dihiasi Patung Penjaga Desa, sepasang patung ayam jago, dan lima panji berkibar (`tools/make_monuments.py`).
- Alasnya padat, di luar jalan, jadwal NPC, dan pos penjaga. Tidak masuk save dan mengalah pada bangunan, ladang, tembok, sumber daya, dan bibit.

## 1.19.36 - Peti, tong, dan lapak pasar (Tahap 4C)
- Dua lapak pasar, peti, dan tong menghiasi Desa (`tools/make_market.py`). Lapak sayur berada di tempat dagang Bu Ratna.
- Alasnya padat, di luar jalan, jadwal NPC, dan pos penjaga. Tidak masuk save dan mengalah pada bangunan, ladang, tembok, sumber daya, dan bibit.
- Tes baru `tests/smoke_market.tscn`.

## 1.19.35 - Tembok batu dan gerbang (Tahap 4B)
- Tembok Batu dan Gerbang digambar ulang. Biaya, HP, dan collision tidak berubah.
- Empat celah pagar desa kini diapit gerbang: tembok batu pendek, dua pilar beratap genteng, dan daun pintu terbuka.
- Pilar, daun pintu, dan tembok pengapit padat, tetapi tidak masuk save dan mengalah pada bangunan, sumber daya, dan bibit.
- Tembok batu mendatar tembus pandang bila pemain di baliknya.
- Tes baru `tests/smoke_gate.tscn`.

## 1.19.34 - Hapus slot save
- Layar Muat Game punya tombol "Hapus" di tiap slot terisi (juga slot rusak), dengan konfirmasi.
- Slot yang sedang dimainkan tidak bisa dihapus.

## 1.19.33 - Gudang besar (Tahap 3H)
- Gudang digambar ulang sebagai lumbung besar (`tools/make_warehouse.py`).
- Collision baru. AKSI bisa dari sepanjang muka depan; dipasang lebih jauh dari pemain, dengan pratinjau gambar.
- Gudang tidak bisa menumpuk bangunan lain atau api unggun.
- Save lama: gudang yang tumpang tindih digeser (level, HP, dan kapasitas tetap), sumber daya di bawahnya disisihkan, dan pemain yang tersimpan di dalamnya dikeluarkan.

## 1.19.32 - Pemeriksaan bangunan (Tahap 3G)
- Meja lapak di Desa Tirta, Desa Karang, dan Kota Raja kini padat; pedagang berdiri di belakangnya.
- Perabot samping Barak, Bengkel, Kandang Sapi, Menara Pemanah, Pandai Besi, dan Dapur ikut padat.
- AKSI/TIDUR Rumah dan AKSI Barak bisa dari sepanjang muka depan.
- Bangunan kecil dan tembok tidak bisa di atas api unggun.
- Papan penunjuk di pintu kiri/kanan digeser agar tidak menutup jalan.
- Save lama: pemain yang tersimpan di dalam perabot yang baru padat dikeluarkan. Bangunan tidak dipindah.
- Tes baru `tests/smoke_placement.tscn`.

## 1.19.31 - Stasiun kerja besar (Tahap 3F)
- Pandai Besi dan Dapur digambar ulang lebih besar (`tools/make_stations.py`).
- Collision baru. AKSI bisa dari sepanjang muka depan; dipasang lebih jauh dari pemain, dengan pratinjau gambar.
- Keduanya tidak bisa menumpuk bangunan lain atau api unggun.
- Save lama: stasiun yang tumpang tindih digeser (level dan HP tetap), sumber daya di bawahnya disisihkan, dan pemain yang tersimpan di dalamnya dikeluarkan.
- Menara: atap, tong, dan peti dihapus; kini menara batu dengan api besar di puncaknya.
- Menara Pemanah: ruang di bawah atap dan sela kaki kayu kini tembus pandang (silang belakang dihapus).
- Menara Pemanah: tepi bawah atap dibuat lurus dan tipis, tanpa juntaian.
- Menara Pemanah: tiang belakang menyambung ke dek; tiang depan yang miring dihaluskan.
- Tombol debug "Buat Stasiun" menaruh stasiun lebih renggang.
- Tes baru `tests/smoke_stations.tscn`; `smoke_craft` menaruh Pandai Besi di samping bengkel (bukan menimpanya).

## 1.19.30 - Menara besar (Tahap 3E)
- Menara dan Menara Pemanah digambar ulang lebih tinggi (`tools/make_towers.py`), dengan collision dan urutan kedalaman baru.
- Tembakan keluar dari tungku api atau busur; jangkauan dan kekuatan tidak berubah.
- AKSI bisa dari depan menara. Dipasang dengan pratinjau gambar; tembok boleh berdampingan seperti sebelumnya.
- Penjaga berdiri di samping atau depan menara, di luar alasnya.
- Save lama: menara yang menimpa bangunan lain atau ladang digeser (level dan HP tetap).

## 1.19.29 - Kandang besar (Tahap 3D)
- Kandang Ayam dan Kandang Sapi digambar ulang lebih besar (`tools/make_pens.py`).
- Collision baru. AKSI bisa dari sepanjang pagar depan; dipasang lebih jauh dari pemain, dengan pratinjau gambar.
- Kandang tidak bisa menumpuk bangunan lain atau api unggun.
- Save lama: kandang yang tumpang tindih digeser (level dan HP tetap), sumber daya di bawahnya disisihkan, dan pemain yang tersimpan di dalamnya dikeluarkan.
- Tombol debug "Buat Kandang" menaruh kandang lebih renggang.

## 1.19.28 - Bengkel (Tahap 3C)
- Workbench digambar ulang sebagai bengkel kayu besar (`tools/make_workshop.py`): papan nama palu-gergaji, dinding perkakas, meja kerja beragum, batu asah, tumpukan papan, dan kuda-kuda.
- Collision seukuran Rumah. AKSI bisa dari sepanjang muka depan; dipasang lebih jauh dari pemain, dengan pratinjau gambar.
- Bengkel tidak bisa menumpuk bangunan lain atau api unggun.
- Save lama: bengkel yang tumpang tindih digeser (level dan HP tetap), sumber daya di bawahnya disisihkan, dan pemain yang tersimpan di dalamnya dikeluarkan.

## Sprite baru rumah Desa Karang
- Memakai gambar pilihan (`referensi/house_karang_art.png`), tungku di kiri dengan collision.

## 1.19.27 - Rumah lain (Tahap 3B)
- Barak Pekerja, rumah Desa Tirta, dan rumah Desa Karang digambar ulang mengikuti rumah contoh.
- Barak: alas lebih besar, bisa dipakai dari depan pintu, dipasang lebih jauh dengan pratinjau gambar.
- Save lama: barak yang tumpang tindih digeser; pohon/batu di bawah barak atau rumah desa dipindah/disisihkan.
- Jemuran ikan di rumah Desa Tirta hanya padat di kaki tiangnya.
- Satu rumah Desa Tirta digeser sedikit agar tidak berdempetan.

## 1.19.26 - Pindah bangunan
- Tombol "Pindah Bangunan" di layar BANGUN, dan "Pindahkan" di layar Kelola.
- Gratis; level, HP, isi ladang, dan konstruksi tetap. Tombol X membatalkan.
- Tidak bisa memindah puing atau saat raid.

## 1.19.25 - Rumah besar (Tahap 3A)
- Rumah digambar ulang lebih besar (`tools/make_house.py`), dengan collision baru.
- AKSI dan TIDUR bisa dari depan pintu. Rumah dipasang lebih jauh dari pemain, dengan pratinjau gambar.
- Rumah tidak bisa menumpuk bangunan lain atau api unggun.
- Save lama: rumah yang tumpang tindih digeser ke tempat kosong; sumber daya yang tertimpa disisihkan.
- Monster berhenti dan menyerang di tepi rumah.

## 1.19.24 - Buat Karakter
- Game Baru kini membuka layar Buat Karakter: nama, 6 gaya rambut, warna kulit, rambut, baju, dan celana, tombol Acak, dan pratinjau.
- Pilihan tersimpan di save. Save lama memakai penampilan bawaan.
- Nama tampil di daftar slot dan judul layar Karakter.
- Perbaikan: `hud.gd` gagal dibaca Godot 4.4.1 (tipe variabel ikon waktu).

## 1.19.23 - Ikon jeda kayu
- Ikon jeda jadi dua balok kayu pixel art.

## 1.19.22 - Jam kotak
- Tombol waktu jadi jam kotak 4 warna dengan jarum, bawahnya sejajar bawah peta.

## 1.19.21 - Warna ikon waktu
- Ikon waktu: pagi merah muda, siang kuning, sore jingga, malam bulan sabit.

## 1.19.20 - Ikon siang dan malam
- Teks JAM diganti ikon matahari (siang) dan bulan sabit (malam).

## 1.19.19 - Ikon jeda
- Teks JEDA diganti ikon dua garis.

## 1.19.18 - Posisi tombol JAM
- Tombol JAM dipindah ke bawah tombol JEDA.

## 1.19.17 - Barak Pekerja
- Bangunan baru Barak Pekerja (14 Kayu, 4 Batu).
- Village Management dibuka lewat barak: ketuk gambarnya atau tekan AKSI di dekatnya. Tombol DESA di HUD dihapus.
- Save lama tetap jalan; penduduk tidak hilang, tetapi perlu membangun barak untuk mengaturnya.

## 1.19.16 - Kotak misi
- Tombol MISI dihapus; ketuk kotak misi di kiri untuk membuka daftar misi.

## 1.19.15 - Resep
- Tombol RESEP di HUD dihapus. AKSI di bangunan membuka resepnya; TAS punya daftar resep.

## 1.19.14 - Ikon skill sesuai fungsi
- Ikon menggambarkan efek skill: serangan area, pemulihan, penyiraman, penguatan pertahanan.

## 1.19.13 - Ikon skill
- Tombol Pusaran, Napas, Hujan, Seruan memakai ikon (tools/make_skill_icons.py).

## 1.19.12 - Posisi notifikasi raid
- Notifikasi raid selebar kotak misi, di kiri, tepat di bawahnya.

## 1.19.11 - Darah bangunan saat diserang
- Bar darah juga tampil selama 4 detik setelah bangunan kena serangan, walau pemain jauh.

## 1.19.10 - Darah bangunan
- Bar darah bangunan hanya tampil bila pemain di dekatnya.

## 1.19.9 - Nama di atas kepala
- Nama NPC, penduduk, dan penjaga tampil di atas kepala.

## 1.19.8 - Papan penunjuk
- Papan bergaya bangunan (tools/make_sign.py), padat, ikut urutan depan/belakang, di pinggir jalan.

## 1.19.7 - Nama tempat di HUD
- Nama tempat tampil di tengah atas; teks nama desa di dunia dan di minimap dihapus.

## 1.19.6 - Sudut bingkai
- Sudut bawah bingkai emas dan baja diperbaiki (cermin sudut atas).

## 1.19.5 - Gaya menu seragam
- Semua menu memakai gaya Perlengkapan: latar gelap, bingkai emas, tombol abu, tab emas.

## 1.19.4 - Ikon tombol KARAKTER
- Teks KARAKTER diganti gambar pemain tampak depan.

## 1.19.3 - Tombol KARAKTER tegak
- KARAKTER kini tegak (66x106), mengisi setengah kiri bekas kotak peta.

## 1.19.2 - Tata letak HUD
- Peta pindah ke pojok kanan atas; tombol menu bergeser ke kirinya.
- KARAKTER mengisi setengah atas bekas kotak peta.

## 1.19.1 - Item jatuh lebih kecil
- Sprite item jatuh dan bayangannya diperkecil 25% (32 -> 24 piksel).

## 1.19.0 - Item jatuh
- Jatuhan monster kini muncul di tanah dan diambil dengan mendekatinya; tidak lagi langsung masuk tas.
- Sprite jatuh untuk semua item (`tools/make_drops.py`, `assets/sprites/drops.png`).
- Gudang penuh: item tetap di tanah (jatuhan boss tetap bisa diambil).
- Save versi 18 (menyimpan item di tanah); save lama dimigrasi otomatis.
- Debug: "Jatuhkan semua item".

## 1.18.6 - Ikon tombol saat membangun
- AKSI berikon palu saat memasang bangunan.
- BANGUN menjadi X untuk membatalkan; PUTAR berikon panah putar.

## 1.18.5 - Kotak bangunan diredupkan
- Di popup BANGUN, bangunan yang bahannya kurang ditampilkan redup.

## 1.18.4 - Popup pilih bangunan
- BANGUN membuka popup grid 2 baris bergambar dengan biaya (merah bila bahan kurang), menggantikan daftar layar penuh.
- Ketuk bangunan untuk memilih; ketuk di luar popup atau X untuk batal.

## 1.18.3 - Tombol BICARA dihapus
- Bicara lewat AKSI. Bila NPC dan bangunan/sumber daya sama-sama dekat, yang terdekat didahulukan.
- Tombol TIDUR pindah ke bekas tempat BICARA.

## 1.18.2 - Pemain hidup di menu Perlengkapan
- Gambar ksatria diganti sprite pemain (`tools/make_doll.py`): diam di tempat, bernapas, berkedip,
  dan acak menengok, melambai, meregang, atau menggaruk kepala.
- Perlengkapan yang dipakai belum mengubah tampilan sprite. Data save tidak diubah.

## Senjata cadangan di Tangan Kedua
- Tangan Kedua bisa diisi perisai atau senjata; Tangan Utama hanya senjata.
- Tombol senjata di game menukar Tangan Utama dan Tangan Kedua, hanya bila Tangan Kedua berisi senjata.
- Bonus senjata cadangan tidak dihitung sampai dipakai di Tangan Utama.

## Menu Karakter baru
- Tampilan mengikuti `referensi/acuan_menu_karakter.png`: ksatria dengan 8 kotak slot (aset: `tools/make_char_ui.py`).
- Tab Tempa diganti tab Skill. Tempa menjadi kategori Skill, di antara Crafting dan Village.
- Tombol SKILL di layar game dihapus (tombol L tetap membuka tab Skill).

## Slot celana dihapus
- Menu Karakter kini 8 slot; slot Kaki (celana) dihapus, slot Telapak (sepatu) tetap.
- Celana Kulit dan Pelindung Kaki tidak bisa ditempa lagi. Milik save lama dibuang dan bahannya dikembalikan.

## Art tahap 2D: tanaman ladang
- Lima tanaman ladang digambar ulang dalam 3 tahap dan 2 variasi per petak (`tools/make_crops.py`).
- Hanya tampilan yang berubah; aturan tanam dan data save tidak disentuh.

## Art tahap 1: tanah dan air
- Tekstur rumput, jalan tanah, batu, dan jalan batu baru dengan warna hangat mengikuti `referensi/acuan_gaya.png`.
- Rumput menjorok ke jalan dan alun-alun; danau dan kolam punya tebing tanah, buih, batu, teratai, dan alang-alang.
- Hiasan baru: bunga berumpun, kerikil, rumput tinggi, semanggi, daun jatuh.
- Danau dan kolam tidak lagi elips: bertepi teluk dan tanjung. Batas jalan kaki, pancing, dan
  minimap mengikuti bentuk itu (hanya menyusut dari batas lama). Data save tidak diubah.

## Sprite manusia bervolume
- Pemain, penduduk, penjaga, dan 11 NPC digambar ulang (`tools/make_humans.py`): sel 32x32, 8 arah dari model 3D, 8 frame jalan, segaya monster.

## Bayangan karakter
- Pemain, NPC, penduduk, dan penjaga punya bayangan di bawah kaki. Potret dialog tidak.

## Tombol ikon
- SERANG, HINDAR, AKSI, TEMPA, MAKAN, dan BANGUN memakai ikon pixel art 24x24 segaya sprite game (`tools/make_hud_icons.py`).

## Bayangan dan tabrakan monster
- Semua monster punya bayangan; bayangan kelelawar terpisah dari badannya.
- Monster darat tertahan pohon, batu, dan bijih, lalu memutar. Kelelawar terbang melewatinya.
- Monster yang bertumpuk saling mendorong pelan.

## Sprite monster 8 arah
- Sepuluh monster digambar ulang (`tools/make_monsters.py`): 8 arah hadap, 4 frame jalan, sel 32x32.

## Tahap tumbuh pohon
- Lima jenis pohon punya 4 ukuran: bibit, kecil, sedang, dewasa.
- Pohon yang ditebang tumbuh bertahap selama waktu respawn (format save tetap v17).
- Pohon kecil dan sedang bisa ditebang dengan hasil kayu lebih sedikit; bibit belum bisa.
- Hutan baru (game baru atau wilayah yang belum dikunjungi) berisi campuran ukuran.

## Variasi pohon
- Empat bentuk pohon (bulat, cemara, rimbun, ramping).

## Tebing batu
- Batu besar di Gunung dan Gua berbentuk 3D tak beraturan (4 variasi); tabrakan mengikuti alasnya.

## Tanah dan jalan
- Tanah, air, dan batu bertekstur dengan hiasan; jalan menuju setiap wilayah dan papan penunjuk.
- Jalan berkelok dengan lebar bervariasi, kecuali di Kota Raja.

## Sprite alam baru
- Pohon, semak, herbal, bunga, mineral bergaya 3D; lima tanaman ladang punya bentuk sendiri per tahap.

## Ikon item baru
- Semua 46 item memakai pixel art 32x32 sendiri (`assets/sprites/items.png`, `tools/make_icons.py`).

## 1.18.1 (versionCode 20) - urutan gambar, collision, dan tembok

### Bug diperbaiki
- Pemain tampak berjalan di atas rumah/pohon saat berada di belakangnya. Benda, pemain, NPC, penduduk, dan monster kini diurutkan menurut posisi kaki (y-sort). Bangunan/pohon yang menutupi pemain dibuat tembus pandang.
- Collision lingkaran seragam diganti kotak sesuai bentuk tiap benda (`scripts/world/solid.gd`). Tembok tidak bisa ditembus di sambungan.
- Tembok bolong di sudut: kini tersambung otomatis (lurus, L, T, silang).
- Tembok, gerbang, menara pemanah, puing, ladang, rumah dan lapak desa lain memakai sprite, bukan kotak polos (`tools/make_buildings.py`).
- Garis krem penanda arah yang menempel pada semua bangunan jadi dihapus (tetap tampil di pratinjau bangun).

### Catatan
- Format save tetap v17.
- Menara istana Kota Raja kini padat.
- Tes baru `tests/smoke_depth.gd`.

## 1.18.0 (versionCode 19) - Tahap 18: perbaikan bug, hemat memori dan baterai, dokumentasi

### Bug diperbaiki
- **Semua monster tampil sebagai kotak putih** (sejak 1.17.0). Teksturnya dilepas begitu selesai dipakai, dan dimuat ulang dari penyimpanan setiap frame untuk setiap monster. Sekarang dimuat sekali dan disimpan.
- **Menara tidak terlihat** (sejak 1.17.0), walau tetap menembak.
- Monster yang mati oleh serangan jarak dekat tidak memunculkan efek dan suara kena.
- Dari wilayah lain, layar Resep bisa membuka "Kelola Bangunan" untuk stasiun desa bila posisinya kebetulan sama.
- Petak ladang yang rusak tidak bisa diperbaiki (AKSI selalu membuka layar Ladang). Sekarang ada tombol "Perbaiki Petak".
- Perbaikan dari layar Kelola Bangunan mengabaikan skill Tukang Andal.

### Hemat baterai dan memori
- Batas 60 FPS saat bermain (ponsel 90/120 Hz tidak lagi menggambar berlebihan); 30 FPS saat menu terbuka.
- Pengaturan baru "Batas FPS": 60 atau 30.
- "Layar tetap menyala" hanya berlaku saat bermain; di menu layar mengikuti waktu tidur ponsel.
- Musik dijeda saat aplikasi di latar belakang atau volume musik 0%.
- Hanya benda yang terlihat di layar yang digambar.
- Tanda misi warga dihitung 4x per detik, bukan tiap frame.
- Lapisan cuaca tidak digambar ulang saat tidak ada partikel; perhitungan panah dan penjaga dilewati bila tidak ada.

### Dokumentasi dan lisensi
- README ditulis ulang sesuai isi game saat ini.
- `assets/LICENSES.md` dan teks CC0 1.0.
- Kredit > Lisensi pihak ketiga: lisensi Godot Engine dan pustaka di dalamnya.

### Alat uji
- Panel debug: halaman "Cek". Baris tambahan di tampilan FPS (batas FPS, draw call, VRAM).
- `tests/smoke_stage18.gd`.

### Save
Format tidak berubah (tetap v17), jadi tidak ada migrasi baru. Save v1-v16 tetap dimigrasi otomatis.
Pengaturan baru disimpan di `settings.cfg`; berkas lama tanpa nilai itu memakai 60.

## 1.17.0 (versionCode 18) - Tahap 17: pixel art, animasi 8 arah, efek, audio
- Sprite 8 arah (4 frame jalan) untuk pemain, NPC, penduduk, penjaga, dan monster.
- Sprite pohon, batu, semak, tanaman, bijih, kristal, rumah, menara, dan stasiun.
- Masih digambar lewat kode: tembok, gerbang, menara panah, ladang, reruntuhan, peta/medan, ikon item, senjata.
- Efek percikan saat kena, memungut, naik level, dan monster mati.
- Musik siang/malam dan 7 efek suara. Semua buatan sendiri (`tools/make_assets.py`), dirilis CC0 1.0.
- Pengaturan volume musik dan efek (0-100%), disimpan di settings.cfg.
- Panel debug: halaman "Media". Tes `tests/smoke_media.gd`.
- Aturan gameplay tidak diubah. Format save tetap v17, tidak perlu migrasi.

## 1.16.0 (versionCode 17) - Tahap 16: alur cerita, pilihan, boss terakhir, penyeimbangan

### Baru
- Cerita 6 bab dari desa kecil sampai tamat. Misi utama baru m7-m12, melanjutkan m6.
- 4 pilihan permanen (ketuk dua kali untuk memastikan):
  - Sungai: bela Tirta, bela Karang, atau damaikan (150 koin, 40 Kayu, 30 Batu).
  - Urat Kristal: segel (raid lebih lemah, pertahanan naik) atau tempa (serangan naik, raid lebih kuat).
  - Panji: Raja (boss melemah, kiriman ramuan) atau merdeka (penjaga dan HP lebih kuat).
  - Akhir: tutup Retakan atau jaga Retakan.
- Wilayah Retakan (pintu timur Gua), terbuka saat misi "Penguasa Retakan" diterima.
- Boss terakhir Penguasa Retakan: hantaman, cincin (aman bila menempel atau di luar), mengamuk dan memanggil Laba-laba.
- Layar Jurnal Cerita dengan epilog sesuai pilihan. Permainan bisa diteruskan setelah tamat.
- Pelacak misi menunjuk arah Gua / Retakan untuk misi boss.
- Panel debug: halaman "Cerita". Tes `tests/smoke_story.gd`.

### Penyeimbangan
- XP misi m7-m12: 200, 250, 350, 300, 300, 500, ditambah bahan bekal (ramuan, panah).
- Tiap bab punya level saran (tampil di dialog misi dan jurnal). Bukan penghalang.
- Bila level di bawah saran: XP dari monster +35% (bab 3), +50% (bab 4-5), +60% (bab 6). Bab 1-2 tidak berubah.
- XP desa dari misi utama saja sudah cukup untuk syarat Village Level 3 di bab 5.
- Misi m1-m6, harga, resep, dan kekuatan dasar raid tidak diubah.

### Diubah
- Tombol di panel debug sedikit lebih rapat agar halaman umum tetap muat.
- `tests/smoke_quest.gd`: setelah m6 cerita berlanjut ke m7.
- File JSON di `data/` yang diubah ditulis ulang dengan indentasi seragam.

### Migrasi save v1-v16 -> v17
Otomatis. Misi, koin, reputasi, dan bangunan tidak diubah. Bila m6 sudah selesai, m7 langsung tersedia.
Kemenangan atas Golem Kristal sebelumnya tetap dihitung. Sumber daya di Gua yang menutupi pintu Retakan dipindah.
Setelah tersimpan ulang, save tidak bisa dibaca APK 1.15.0 atau lebih lama.

## 1.15.0 (versionCode 16) - Tahap 15: desa lain, kota kerajaan, perdagangan, reputasi, diplomasi

### Baru
- Desa Tirta (nelayan, pintu timur Danau), Desa Karang (tambang, pintu barat Gunung), Kota Raja Mandala (pintu selatan Hutan). Masing-masing punya kepala/utusan, pedagang, rumah, dan jadwal.
- Pasar: harga berbeda per tempat dan bergoyang ±10% tiap hari. Stok beli dan permintaan jual terbatas per hari.
- Reputasi per tempat (-100..100): Dimusuhi, Curiga, Netral, Dipercaya, Sahabat. Memengaruhi harga; bila Dimusuhi, pasar dan misinya tertutup. Berdagang menambah reputasi (maks +3 per hari).
- Diplomasi (bicara dengan kepala/utusan):
  - Upeti: 50 koin, +5 reputasi, sekali sehari.
  - Pakta Dagang (reputasi 20, 100 koin): harga 5% lebih baik, stok dan permintaan 1,5x.
  - Aliansi (pakta, reputasi 55, Village Level 2; kota 3; 200 koin): kiriman harian, HP penyerang raid -7% per sekutu.
  - Aliansi dengan Tirta atau Karang menurunkan reputasi saingannya 15, kecuali keduanya sudah damai.
  - Membatalkan perjanjian: reputasi -20 (perlu dua ketukan). Perjanjian ditangguhkan bila reputasi turun di bawah syarat.
- 11 misi antardesa, dibuka oleh "Surat untuk Tetangga" (Mbah Surya, setelah misi pertama). Termasuk pilihan memihak Tirta atau Karang (hanya satu) dan misi damai "Jembatan Damai".
- Daftar misi, pelacak (panah antarwilayah), peta dunia, dan minimap mengenali tempat baru.
- Panel debug: halaman "Antardesa". Tes `tests/smoke_diplo.gd`.
- Data: `data/settlements.json` (pasar, harga, angka diplomasi), `data/npcs.json`, `schedules.json`, `quests.json`, `areas.json`. Kode: `scripts/diplomacy/`.

### Diubah
- Hutan, Danau, dan Gunung mendapat satu pintu baru.
- NPC bisa tinggal di wilayah selain desa (`area` di `data/npcs.json`).
- `tests/smoke_world.gd` memeriksa versi save terbaru, `tests/smoke_quest.gd` mengenal target misi `trade`.

### Migrasi save v1-v15 -> v16
Otomatis. Reputasi mulai 0 tanpa perjanjian. Misi, koin, hubungan NPC, dan bangunan tidak diubah. Sumber daya di Hutan/Danau/Gunung yang menutupi pintu baru dipindah ke tempat kosong.
Setelah tersimpan ulang, save tidak bisa dibaca APK 1.14.0 atau lebih lama.

## 1.14.0 (versionCode 15) - Tahap 14: wilayah, peta, memancing, bahan langka, boss
### Baru
- 4 wilayah terpisah: Hutan (barat desa), Danau (selatan), Gunung (utara), Gua (lewat mulut gua di Gunung). Berjalan ke jalur di tepi peta untuk pindah; autosave saat pindah.
- Tiap wilayah punya sumber daya, monster, dan medan sendiri (air di Danau, tebing di Gunung dan Gua). Gua selalu remang dan tidak terkena cuaca.
- Monster baru: Laba-laba, Kelelawar, Golem Batu.
- Minimap di HUD; ketuk (keyboard G) untuk PETA DUNIA: posisi, sambungan wilayah, rincian, dan status boss.
- Memancing di Danau: butuh Joran (Workbench atau toko Bu Ratna). AKSI di tepi air, tunggu tanda !, tekan TARIK!. Ikan sulit butuh 2-3 tarikan. Data: `data/fishing.json`.
- 5 jenis ikan/tangkapan, termasuk Ikan Bulan (malam) dan Mutiara Danau.
- Bahan langka: Kayu Tua, Bunga Bulan, Kristal Gua, Mithril, Mutiara, Jantung Kristal. Rarity baru: Epik.
- Resep baru: Joran, Ikan Bakar, Sup Ikan, Eliksir Bulan, Pedang Kristal, Zirah Mithril, Cincin Mutiara.
- Boss Golem Kristal di ujung Gua: hantaman area (keluar dari lingkaran), mengamuk di bawah 50% HP dan memanggil Kelelawar. Hadiah: Jantung Kristal, Kristal, 2 Ramuan, 100 koin, 400 XP. Muncul lagi 3 hari kemudian.
- Panel debug: halaman "Dunia". Tes `tests/smoke_world.gd`.

### Aturan saat pergi dari desa
- Ladang, ternak, konstruksi, dan penduduk tetap berjalan.
- Raid tidak dimulai saat kamu pergi; minimap menulis DESA TERANCAM!. Pulang di malam yang sama = raid mulai.
- Bila kamu tidak pulang sampai pagi, menara dan penjaga bertahan sendiri. Tanpa hadiah; bila kurang kuat, sampai 3 bangunan rusak (bisa hancur).
- Selama raid berlangsung kamu tidak bisa meninggalkan desa.
- Pingsan di wilayah lain: dibawa pulang, kehilangan 25% kayu seperti biasa.

### Diubah
- Tombol BICARA dan TIDUR digeser sedikit untuk memberi ruang minimap.
- Minimap disembunyikan di desa selama spanduk raid tampil.
- Tombol BANGUN hanya ada di desa.

### Migrasi save v1-v14 -> v15
Otomatis. Pemain tetap di desa, wilayah lain belum dijelajahi, boss siap. Data lama tidak diubah.
Setelah tersimpan ulang, save tidak bisa dibaca APK 1.13.0 atau lebih lama.

## 1.13.0 (versionCode 14) - Tahap 13: waktu, musim, cuaca, jadwal NPC, tidur
### Baru
- Jam di HUD (06.00 sampai 06.00; 1 hari tetap 3 menit). Malam mulai 18.00, peringatan raid sekitar 15.10.
- Kalender: Senin-Minggu, 4 musim (Semi, Panas, Gugur, Dingin) masing-masing 7 hari, dan tahun. Tombol JAM di HUD (keyboard N) membuka layar KALENDER: musim, cuaca, prakiraan besok, Hari Pasar, kecepatan tumbuh.
- Cuaca harian menurut musim: Cerah, Mendung, Hujan, Badai, Terik, Kabut, Salju.
  - Tanaman: hujan/badai menyiram petak; terik menguras air 1,8x; mendung/kabut/salju menghemat air; tiap tanaman punya musim cepat dan semua lambat di musim Dingin (tetap bisa tumbuh).
  - Monster: badai lebih cepat dan kuat; terik dan salju lebih lamban; kabut memendekkan penglihatan tapi spawn lebih sering; hujan menambah Slime; salju menambah Serigala. Berlaku juga saat raid (kecuali bobot jenis dan spawn liar).
- Warna langit (fajar, senja, malam), efek hujan/salju/kabut/kilat, warna tanah dan daun per musim.
- Jadwal NPC per jam: bekerja, makan, pulang, tidur (tanda Zzz). Berteduh saat hujan/salju pada siang hari. Hari Pasar tiap Minggu 14.00-18.00 di api unggun. Kapten berjaga malam.
- Penduduk (selain penjaga) pulang ke rumah saat malam dan cuaca buruk. Hasil harian tidak berubah.
- Tidur: tombol TIDUR (keyboard Z) muncul sejak sore di dekat Rumah (pulih penuh) atau api unggun desa (tenaga penuh, HP dan MP +50%).
  - Raid tidak bisa dilompati: bila raid hari ini belum terjadi, kamu terbangun saat malam. Tidur sampai pagi setelah raid selesai.
  - Ditolak saat raid atau bila ada monster dekat. Tanaman, konstruksi, sumber daya, dan cooldown ikut berjalan selama tidur. Autosave saat bangun.
- Panel debug: halaman "Waktu". Tes `tests/smoke_time.gd`.
- Data: `data/calendar.json`, `data/weather.json`, `data/schedules.json`; musim tanaman di `data/crops.json`. Kode: `scripts/time/`.

### Diubah
- Jadwal NPC dipindah dari `data/npcs.json` ke `data/schedules.json`.
- Di musim yang cocok, tanaman tumbuh 30% lebih cepat (Semi: Wortel).

### Migrasi save v1-v13 -> v14
Otomatis saat dimuat. Kalender mulai 1 Musim Semi pada hari yang sedang dimainkan (angka "Hari" tidak berubah), cuaca cerah. Data lain tidak diubah.
Setelah tersimpan ulang, save tidak bisa dibaca APK 1.12.0 atau lebih lama.

## 1.12.0 (versionCode 13) - Tahap 12: skill tree dan ability aktif
### Baru
- Skill tree 5 cabang (Combat, Survival, Farming, Crafting, Village), 22 skill. Tombol SKILL di HUD (keyboard L).
- 1 poin skill per naik level (terpisah dari poin atribut).
- 4 ability aktif (keyboard 5-8). Tombolnya muncul di atas quick slot setelah dipelajari:
  - Tebasan Pusaran (Combat): 35 tenaga, cooldown 8 dtk.
  - Napas Kedua (Survival): 25 MP, cooldown 25 dtk.
  - Hujan Berkah (Farming): 20 MP, cooldown 30 dtk.
  - Seruan Desa (Village): 30 MP, cooldown 45 dtk.
- MP (bar biru): dasar 50, +2 per level, pulih 1,5 per detik, penuh saat naik level.
- Efek visual untuk tiap ability dan aura selama Seruan Desa.
- Biaya dan cooldown tidak terpakai bila ability tidak bisa bekerja (HP/tenaga penuh, tidak ada tanaman).
- Data: `data/skills.json`. Kode: `scripts/skills/`. Tes: `tests/smoke_skill.gd`. Panel debug: halaman "Skill".

### Diubah
- Atribut Kecerdasan kini juga memberi +4 MP maksimum per poin (termasuk poin yang sudah dibagikan).
- Bar HP dan tenaga digeser sedikit ke atas untuk memberi tempat bar MP.

### Migrasi save v1-v12 -> v13
Otomatis saat dimuat. Memberi poin skill sebanyak level - 1, MP penuh, skill kosong. Data lain tidak diubah.
Setelah tersimpan ulang, save tidak bisa dibaca APK 1.11.0 atau lebih lama.

## 1.11.0 (versionCode 12) - Tahap 11: warga, misi, koin, dan toko
### Baru
- 5 NPC: Mbah Surya (Tetua), Pak Wiro (Pandai Besi), Bu Ratna (Pedagang), Pak Darmo (Petani), Kapten Jaya (Kapten Penjaga).
  Jadwal pagi/siang/sore/malam; saat raid berkumpul di dekat pusat desa. NPC tidak bisa dilukai dan tidak menghalangi jalan.
- Dialog: sapaan menurut hubungan dan waktu, topik obrolan (sebagian terbuka setelah Kenalan).
- Hubungan 0-100 (Asing, Kenalan, Teman, Sahabat): obrolan harian +3, hadiah kesukaan +10 (sekali sehari), hadiah misi.
  Saat pertama menjadi Teman, NPC memberi bingkisan. Hubungan dengan Bu Ratna memberi potongan harga 5/10/15%.
- Main quest Bab 1 (6 misi), 9 side quest (2 di antaranya bisa diulang tiap hari).
- Pelacak misi di HUD dengan panah ke NPC, layar MISI (Aktif, Tersedia, Selesai, pilih misi yang dilacak).
- Koin (awal 20) dan toko Bu Ratna (Beli/Jual). Toko buka pagi sampai sore, tutup saat malam dan raid.
- Tombol BICARA (muncul di dekat NPC, keyboard T) dan MISI (keyboard Q). AKSI juga bicara bila tidak ada benda di dekat.
- Data: `data/npcs.json`, `data/quests.json`, `data/shop.json`.
- Panel debug: halaman "Misi & NPC". Tes `tests/smoke_quest.gd`.

### Migrasi save v1-v11 -> v12
Otomatis saat dimuat. Menambah koin awal, hubungan, dan misi kosong; data lain tidak diubah.
Bangunan dan penduduk yang sudah ada langsung dihitung untuk target misi. Setelah tersimpan ulang, save tidak bisa dibaca APK lama.

## 1.10.0 (versionCode 11) - Tahap 10: pertahanan desa dan raid
### Baru
- Bangunan: Tembok Batu (HP 500), Gerbang (dilewati pemain, menahan monster), Menara Pemanah (kerusakan dan jangkauan naik per level).
- Tembok, Tembok Batu, dan Gerbang menempel ke kisi 48 piksel sehingga bisa disusun rapat; PUTAR menentukan arah mendatar/tegak.
- Peringatan raid sekitar 27 detik sebelum malam: arah, jumlah gelombang, jumlah monster, dan penanda di peta.
- Raid bergelombang. Penyerang datang dari satu arah dan mengincar bangunan.
- Kesulitan (gelombang, jumlah, jenis, HP, serangan) mengikuti Village Level, bukan nomor hari. Lihat `data/raids.json`.
- Penjaga bertarung di gerbang/menara (maks. 6 aktif), bisa terluka, pulih saat pagi. Kekuatannya mengikuti Happiness dan Village Level (`data/guards.json`).
- Kerusakan bangunan: bar HP, retakan, dan puing. Puing tidak berfungsi; bisa dibangun ulang (setengah biaya) atau dibersihkan.
- Hadiah raid: bahan, XP, XP desa; bonus 50% bahan bila tidak ada bangunan hancur.
- Panel debug: halaman "Pertahanan". Tes headless `tests/smoke_defense.gd`.

### Diubah
- Bangunan yang HP-nya habis menjadi puing, tidak lagi lenyap.
- Malam diperpanjang sampai raid selesai (batas 150 detik); setelah itu sisa monster mundur tanpa hadiah.
- Pingsan saat raid mengakhiri raid tanpa hadiah.
- Jumlah monster raid tidak lagi `2 + hari`. Pemain di hari tinggi dengan Village Level rendah akan mendapat raid lebih ringan.
- Menara lama tidak menembak selagi pertama kali dibangun.
- Tabel raid pindah dari `data/spawns.json` ke `data/raids.json`.

### Diperbaiki
- **Village Level dan XP desa ter-reset ke 1 / 0 setiap save dimuat** (bug 1.9.0). Nilai yang sudah terlanjur tersimpan ulang sebagai 1 tidak bisa dikembalikan.
- Monster bisa menembus tembok bila ada pohon/batu yang lebih dekat.

### Migrasi save v1-v10 -> v11
Otomatis saat dimuat. Menambah keadaan raid kosong. Penduduk, Village Level, bangunan, dan inventaris dipertahankan.
Setelah tersimpan ulang, save tidak bisa dibaca APK 1.9.0 atau lebih lama.

## 1.8.0 (versionCode 9) - Tahap 8: bangunan dan gudang
### Baru
- Menu bangunan dengan ghost preview hijau/merah dan penempatan melalui tombol AKSI.
- Rotasi bangunan per 90 derajat melalui tombol PUTAR atau tombol keyboard V; orientasi tersimpan.
- Konstruksi memakai waktu game dan progresnya disimpan. Bangunan lama langsung dianggap selesai.
- Upgrade maksimal Lv 3 dengan biaya dan waktu konstruksi; HP maksimum bertambah per level.
- Bongkar bangunan mengembalikan 50% biaya pembangunan dan upgrade yang tercatat.
- Gudang menambah kapasitas 200 item per level; kapasitas dasar inventaris 500.
- Penambahan item baru dibatasi kapasitas. Item lama yang sudah melebihi kapasitas tidak pernah dipotong saat migrasi atau bongkar gudang.
- Panel debug: Buat Gudang, Selesaikan Bangunan, Tes Kapasitas.
- Tes headless `tests/smoke_buildings.gd`.

### Migrasi save v1-v8 -> v9
Otomatis saat dimuat. Bangunan lama tetap ada dan langsung dianggap selesai; level dimulai dari 1. Biaya bangunan lama tidak diasumsikan sehingga tidak memberi refund palsu. Inventaris lama tidak dipangkas meskipun jumlah item melebihi kapasitas awal.

---


## 1.7.0 (versionCode 8) - Tahap 7: pertanian, ternak, dan memasak
### Baru
- Petak ladang memiliki alur cangkul, tanam, siram, tumbuh, pupuk, dan panen melalui layar Ladang.
- 5 tanaman: Wortel, Kentang, Gandum, Tomat, dan Jagung; benih dibuat di Workbench.
- Tanaman tumbuh selama persediaan air masih ada. Pupuk memberi kualitas panen Unggul; panen dengan sisa air memberi kualitas Bagus.
- Kandang Ayam menghasilkan Telur dan Kandang Sapi menghasilkan Susu setiap hari.
- Dapur dan resep Sup Sayur serta Roti.
- Panel debug: +Paket Tani, Buat Kandang, Panen Siap, Buat Save v7.
- Tes headless `tests/smoke_farming.gd`.

### Migrasi save v1-v7 -> v8
Otomatis saat dimuat. Item pertanian baru dimulai dari 0. Petak Ladang lama tetap ada dan mendapat field pertanian baru; data lama lainnya dipertahankan.

## 1.6.0 (versionCode 7) - Tahap 6: sumber daya dan crafting
### Baru
- Bahan: Serat, Herbal, Batu Bara, Tembaga, Besi.
- Sumber daya muncul kembali, termasuk pohon dan batu.
- Alat: Kapak dan Beliung.
- Bangunan Workbench dan Pandai Besi; monster bisa merusaknya.
- Layar Resep (tombol RESEP atau AKSI di stasiun): alat, panah, ramuan, dan 4 perlengkapan logam.
- Panel debug: +Bahan Baru, Respawn Kini, Buat Stasiun, Buat Save v6. Kini 5 kolom.
- Tes headless `tests/smoke_craft.gd`.

### Diubah
- Busur memakai Panah (dibuat dari Kayu, Batu, Serat; atau Kayu, Besi, Serat).
- Tulisan bangun di HUD memakai nama bangunan dan bahan yang mudah dibaca.

### Migrasi save v1-v6 -> v7
Otomatis saat dimuat.
- Pemilik Busur (terpasang atau di tas) mendapat 50 Panah.
- Semak, herbal, dan bijih ditambahkan ke peta tanpa menimpa bangunan.
- Pohon/batu awal yang sudah habis dijadwalkan muncul kembali.
- Bahan, peralatan, dan bangunan tidak berubah.
Setelah tersimpan ulang, save tidak bisa dibaca APK 1.5.0 atau lebih lama.

## 1.5.0 (versionCode 6) - Tahap 5: senjata dan monster
### Baru
- Tombak dan Busur (bisa ditingkatkan) di samping Pedang, dengan jangkauan, jeda, dan animasi berbeda.
- Panah tak terbatas.
- Monster Skeleton dan Orc; bahan baru Tulang.
- AI: patroli, kejar, serang dengan ancang-ancang, kembali dan pulih. Dipukul dari jauh = mengejar.
- Tabel jatuhan `data/loot.json` dan tabel kemunculan `data/spawns.json`.
- Object pooling untuk monster dan panah.
- Panel debug: Ganti Senjata, +Skeleton, +Orc, +30 Monster, Lihat AI, Buat Save v5; FPS menampilkan isi pool.
- Tes headless `tests/smoke_combat.gd`.

### Perubahan perilaku
- Serangan monster tidak lagi langsung: ada ancang-ancang 0,25-0,6 detik yang bisa dihindari.
- Monster liar diam-diam berpatroli dan menyerah bila dikejar terlalu jauh.
- Raid kini bisa berisi Skeleton (hari 2+) dan Orc (hari 4+); Orc liar muncul di timur mulai hari 3.
- Statistik Pedang, Gada, dan tangan kosong tidak berubah.

### Migrasi save v1-v5 -> v6
Otomatis saat dimuat. Monster lama mulai berpatroli; Tulang mulai dari 0; data lain tidak berubah.
Setelah tersimpan ulang, save tidak bisa dibaca APK 1.4.0 atau lebih lama.

## 1.4.0 (versionCode 5) - Tahap 4: peralatan dan atribut
### Baru
- 9 slot: Kepala, Badan, Kaki, Telapak, Tangan Utama, Tangan Kedua, 3 Aksesori.
- 16 peralatan (termasuk Pedang) yang ditempa dari Kayu, Batu, dan Kulit, dengan perbandingan sebelum dipasang.
- 6 atribut: Kekuatan, Kelincahan, Vitalitas, Daya Tahan, Kecerdasan, Keberuntungan. 3 poin per level.
- Pertahanan dari peralatan mengurangi kerusakan monster ke pemain.
- Serangan kritis (1,5x) dari Keberuntungan.
- Layar Karakter (Perlengkapan, Atribut, Tempa).
- Panel debug: +1 Level, +Semua Alat, Reset Atribut, Buat Save v4. Kini 4 kolom.
- Tes headless `tests/smoke_character.gd`.

### Diubah
- Upgrade pedang menjadi item "Pedang +N". Serangan (+6 per tingkat) dan biaya tempa tidak berubah.
- HUD menampilkan angka Serang, bukan "Pedang +N".
- Bar tenaga kini proporsional terhadap tenaga maksimum.

### Migrasi save v1-v4 -> v5
Otomatis saat dimuat. Pedang +N menjadi item di Tangan Utama. Level yang sudah dicapai memberi
(level - 1) x 3 poin atribut. Bahan, item, dan quick slot tidak berubah. Setelah tersimpan ulang,
save tidak bisa dibaca APK 1.3.0 atau lebih lama.

## 1.3.0 (versionCode 4) - Tahap 3: item dan inventory
### Baru
- Layar Tas berupa grid sentuh: stack, filter kategori dan rarity, 4 cara urut, rincian item, Pakai.
- 4 quick slot di HUD (tersimpan di save). Bawaan: slot 1 = Makanan.
- Data item lengkap (kategori, rarity, stack, deskripsi, efek) di `data/items.json` dan `data/item_meta.json`.
- 3 item konsumsi baru sebagai jatuhan tambahan monster: Daging Asap (serigala 25%),
  Tonik Tenaga (goblin 12%), Ramuan Herbal (slime 8%). Jatuhan lama tidak berubah.
- Panel debug: +Semua Item, +250 Kayu, HP & Tenaga Turun, Buat Save v3. Kini 3 kolom.
- Tes headless `tests/smoke_inventory.gd`.

### Diubah
- `+Bahan` tetap menambah 4 bahan lama saja.
- Tulisan FPS pindah ke kanan atas agar tidak tertimpa quick slot.
- MAKAN tetap memakai Makanan; bila HP penuh kini muncul pesan.

### Migrasi save v1/v2/v3 -> v4
Otomatis saat dimuat. Jumlah Kayu, Batu, Makanan, Kulit tidak diubah; item baru mulai dari 0;
quick slot diisi bawaan. Setelah tersimpan ulang (termasuk autosave), save tidak bisa dibaca
APK 1.2.0 atau lebih lama.

## 1.2.0 (versionCode 3) - Tahap 2: menu dan save
### Baru
- Menu utama: Lanjutkan (save terbaru, muncul bila ada save), Game Baru, Muat Game, Pengaturan, Kredit, Keluar.
- 3 slot save dengan ringkasan hari, level, dan waktu simpan.
- Menu jeda (tombol JEDA, tombol Kembali Android, Esc/P): Lanjutkan Main, Simpan, Muat, Pengaturan, Menu Utama.
- Autosave berkala (30/60/180 detik, bawaan 60), saat aplikasi diminimalkan/kehilangan fokus, saat jendela ditutup, dan saat kembali ke menu utama.
- Aplikasi diminimalkan saat bermain: otomatis dijeda.
- Konfirmasi sebelum menimpa save (SIMPAN, menu jeda, Game Baru).
- Pengaturan: interval autosave, ketebalan latar tombol, layar tetap menyala.
- Panel debug: Autosave Kini, Autosave 5 dtk, Tes Minimize, Buat Save v2 (hanya di slot kosong).
- Tes headless `tests/smoke_menu.gd`.

### Perubahan perilaku
- Game kini mulai di menu utama.
- Autosave menulis ke slot permainan yang berjalan (slot terakhir dipakai Game Baru, Muat, atau Simpan).
  Simpanan manual di slot itu akan diperbarui oleh autosave.
- Tombol SLOT hanya memilih slot untuk SIMPAN/MUAT, tidak memindahkan autosave.
- MUAT slot lain menyimpan permainan berjalan lebih dulu.
- Tombol Kembali Android tidak lagi langsung menutup aplikasi.

### Migrasi save v1/v2 -> v3
Otomatis saat dimuat; menambah `saved_at`. File berubah setelah disimpan (termasuk autosave),
dan sejak itu tidak bisa dibaca APK 1.1.0 atau lebih lama.

## 1.1.0 (versionCode 2) - Tahap 1: stabil dan mudah diuji
### Baru
- Panel debug: +Bahan (20 tiap jenis), Isi HP, Ke Malam, Ke Pagi, Hapus Monster, FPS + jumlah monster.
- Smoke test headless; job `smoke` di GitHub Actions wajib lolos sebelum APK dibuat.
- Save versi 2: menyimpan semua monster (posisi, HP), status raid harian, dan timer spawn.

### Diubah
- Tombol diperbesar, ditata ulang, label di tengah, mengikuti area aman (notch/kamera).
- Data dipecah ke `data/monsters|buildings|items|recipes.json`.
- Logika monster pindah ke `enemies.gd`, save ke `save.gd`.

### Diperbaiki
- Muat ulang tidak lagi menghapus monster atau raid.
- Jari kedua di sisi kiri tidak merebut joystick; joystick dilepas saat app diminimalkan.
- Save rusak atau dari versi lebih baru ditolak dengan pesan.
- Save ditulis lewat file sementara agar tidak rusak bila app ditutup saat menyimpan.

### Migrasi save v1 -> v2
Otomatis saat MUAT; file baru berubah setelah SIMPAN. Save v1 tidak pernah menyimpan monster,
jadi save yang dibuat saat malam akan memunculkan raid malam itu lagi (penuh).


## v1.9.0 — Tahap 9
- Menambahkan rekrutmen penduduk dengan nama, profesi, dan happiness.
- Menambahkan penugasan petani, penebang, penambang, dan penjaga.
- Aktivitas penduduk divisualisasikan pada peta dekat area kerja yang relevan.
- Menambahkan produksi sumber daya harian berdasarkan profesi dan konsumsi makanan harian.
- Menambahkan Village Level dan XP desa.
- Menambahkan layar Village Management dan tombol DESA / pintasan M.
- Menambahkan data konfigurasi penduduk di `data/villagers.json`.
- Save v10: migrasi v1–v9 menambahkan state desa kosong tanpa menghapus item, bangunan, atau data lama.
- Menambahkan smoke test `smoke_village` dan alat debug rumah/rekrut/profesi/kelaparan.

## Pemain memegang senjata
- Sprite jalan dan serang untuk pedang, tombak, busur (`tools/make_weapons.py`).

## Sprite karakter baru: penduduk, penjaga, boneka menu
- `tools/make_villagers_doll.py` menghasilkan sprite di `assets/sprites/chars/`.
- `human_*.png` dan `doll_*.png` di `assets/sprites/` tidak dipakai lagi.
