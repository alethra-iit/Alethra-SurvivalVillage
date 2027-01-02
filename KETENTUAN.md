# KETENTUAN TETAP
Game Android Cozy Survival, Farming, RPG, Village Building. Godot 4.4.1, GDScript, landscape, sentuh, ringan, modular.

## Gaya visual (acuan: docs/acuan/style.png)
Gambar dipakai sebagai acuan gaya saja. Semua aset harus buatan sendiri atau berlisensi; jangan memotong atau menjiplak gambar acuan.
- Pixel art detail ala 16/32-bit, filter nearest, ukuran piksel seragam, outline gelap hangat.
- Palet hangat: hijau daun dan zaitun, krem jalan, cokelat kayu, terakota, kuning jerami, aksen merah dan biru.
- Cahaya dari kiri atas, 3-4 tingkat warna per benda, bayangan lembut di kaki objek.
- Pohon bertajuk bulat berlapis gugusan daun.
- Bangunan 3/4: atap jerami, genteng, atau papan; dinding batu/plester berbingkai kayu; pintu dan jendela jelas.
- Ground: rumput bertekstur dengan tuft, jalan tanah/batu bertepi tidak rata.
- Desa padat dan hidup: pagar kayu, semak dalam kotak, peti, ladang, lapak, air, kincir.
- Karakter proporsi kecil (kepala agak besar), tetap terbaca di layar HP.

## Dunia hybrid 2D-3D
- Ground, terrain, lingkungan dasar: 3D. Karakter, monster, hewan, pohon, tanaman, bangunan, objek: sprite 2D.
- Top-down/isometrik; posisi, skala, kedalaman sesuai koordinat 3D.
- Depth sorting, collision, bayangan konsisten; sprite tidak melayang.
- Karakter bergerak dan beranimasi 8 arah (NPC dan monster juga).

## Kamera
- Perspektif (FOV 40, miring 45 derajat), tanpa rotasi, seperti Don't Starve. Kamera ortografik lama tersedia lewat tombol sebagai pembanding.
- Semua sprite billboard sejajar layar, pivot di kaki.

## Dunia tersambung
- Satu dunia terbuka seamless (menggantikan "antar-desa lewat map jalan"). Tanpa pindah scene, fade, atau loading.
- Tata letak mengikuti gambar World Map kiriman pemilik (utara = -z). 4 piksel gambar = 1 unit; Desa Utama tetap di (0,0) agar save lama aman.

## Cara kerja
- Lanjutkan proyek yang ada, jangan tulis ulang dari nol.
- Pertahankan fitur yang berfungsi, save lama, nama paket, dan kunci tanda tangan lewat GitHub Secrets.
- Kerjakan hanya tahap yang diminta. Fondasi hybrid didahulukan.
- Uji dengan Godot 4.4.1, sebutkan yang belum teruji.
- Berikan ZIP lengkap yang bisa di-build jadi APK (GitHub Actions, terbit di Releases).
- Kirim screenshot hasil uji.
- Perbarui KETENTUAN.md jika ada keputusan baru.

## Keputusan Tahap 2 (ground, jalan, pohon, semak)
- Aset alam dibuat lewat kode di scripts/nature.gd; ground dan jalan digambar scripts/ground.gdshader. Kerapatan 48 piksel = 1 unit, sama dengan sprite lain.
- Warna ground per map ada di scripts/maps.gd (grass, road).
- Semak ada dua: liar ("bush") dan dalam kotak kayu ("boxes"). Keduanya punya collision.
- Objek baru memakai acak terpisah agar posisi pohon/batu lama tidak bergeser.
- Desa Utama (area membangun) datar penuh: "amp": 0.0 di scripts/maps.gd. Map lain tetap berbukit.

## Keputusan Tahap 3 (bangunan, pagar, properti, karakter)
- Bangunan/pagar/properti digambar di scripts/art.gd; ukuran, collision, dan bayangan tiap jenis ada di Art.KINDS.
- Tata letak diatur di scripts/maps.gd ("fixed" dan "fences").
- Karakter di scripts/character.gd: 8 arah digambar sendiri (tanpa cermin), idle 4 frame, jalan 12 frame 90 ms (kaki berlutut, lengan bersiku). Pakai ulang untuk NPC.
- Benda baru tidak boleh menggeser posisi acak lama; posisi save yang tertimpa digeser ke titik kosong terdekat.
- Proporsi karakter: lebih mendekati manusia (kepala sekitar sepertiga tinggi, kaki panjang), menggantikan "kepala agak besar".

## Keputusan Tahap 4 (collision, kontrol, performa)
- Tepi selatan collision maksimal 0,08 unit di depan garis kaki sprite (FRONT di scripts/world.gd). Petak penyebaran acak ("reserved") sengaja terpisah agar tata letak lama tidak bergeser.
- Pemain meluncur sepanjang penghalang dan garis pantai dengan move_and_collide (scripts/player.gd), bukan move_and_slide.
- Benda diam baru harus lewat scripts/decor.gd (MultiMesh per tekstur, bayangan digabung). Sprite3D hanya untuk yang bergerak atau beranimasi.
- Tombol layar memakai scripts/touch_button.gd agar bisa ditekan saat joystick dipegang.
- Zoom lima langkah (0,7 - 1,4 dari ukuran dasar), disimpan di save dengan kunci "zoom"; save lama tetap terbaca.
- Joystick: zona mati 0,14 dan pangkal mengikuti jempol.

## Keputusan Tahap 5 (gathering)
- Aturan pukulan, hasil, dan waktu muncul ada di RULES (scripts/gather.gd): pohon 3 pukulan, 3 kayu, 90 detik; batu 4 pukulan, 2 batu, 120 detik.
- Hanya pohon/batu sebaran yang bisa digarap; pagar alam di tepi map tidak.
- Item diambil otomatis saat didekati. Jumlahnya ("items"), objek hilang ("gone"), dan item di tanah ("drops") disimpan di save.
- Waktu muncul memakai jam perangkat; objek tidak muncul selama pemain berdiri di titiknya.
- Alat digambar sebagai bagian frame karakter (scripts/character.gd): bawa diam 4, bawa jalan 12, tebang 5, semuanya 8 arah; jangan menempelkan sprite alat yang diputar. Alat yang dipegang mengikuti slot cepat terpilih (State.bag.held()); pohon butuh kapak, batu butuh beliung, mencangkul butuh cangkul, menyiram butuh penyiram, cangkul juga meratakan petak belum ditanami; sekop menggali tunggul dan semak; kerusakan dihitung pada frame kena.
- Pohon rubuh menjauhi pemain (8 arah) memakai sprite 2D per arah yang digambar dari titik 3D (scripts/fallen.gd); jangan memutar sprite pohon berdiri; kayu keluar di tempat tajuk mendarat.
- Posisi alat ditentukan dalam 3D (depan, kanan, tinggi) lalu diproyeksikan dengan Character.project() untuk semua arah; selalu di tangan kanan.

## Keputusan Tahap 6 (inventaris)
- Isi tas diatur scripts/bag.gd (Bag.SIZE 24 slot, Bag.STACK 50 per tumpukan, nama item di Bag.NAMES); tampilannya scripts/inventory_ui.gd. Akses lewat State.bag (add, total); jangan menyimpan jumlah item di tempat lain.
- Save memakai "slots" dan "extra"; save lama berkunci "items" dipindahkan otomatis. Kelebihan yang tidak muat disimpan di "extra" (dihitung di total) dan masuk ke slot saat ada ruang.
- Tas penuh: item tetap di tanah dan muncul tulisan "Tas penuh".
- Kontrol tas: tombol Tas di atas Aksi; ketuk-ketuk atau seret (pindah, gabung, tukar), Bagi dua, Rapikan, X atau ketuk di luar. PC: I / Esc; tombol kembali Android menutup tas.
- Saat tas terbuka dunia tetap berjalan, pemain diam, kontrol lain disembunyikan.

## Keputusan Tahap 7 (mode bangun)
- Hanya di Desa Utama. Jenis, gambar, dan biaya di BuildMode.TYPES (scripts/build_mode.gd): rumah 20 kayu + 10 batu, gudang 15 kayu + 6 batu.
- Tidak boleh di jalan, tepi desa, dekat pemain, benda padat, item jatuh, atau tempat tumbuh pohon/batu (walau sedang hilang). Kisi 0,5 unit.
- Bangunan disimpan di save dengan kunci "builds" ([jenis, x, z]) dan dipasang setelah sebaran acak.
- Gudang belum punya fungsi simpan; bongkar/pindah bangunan belum ada.

## Keputusan Tahap 8 (bertani)
- Satu tanaman: wortel, hanya di Desa Utama (scripts/farm.gd). Petak 1x1 di depan pemain; tidak boleh di jalan, tepi desa, benda padat, atau tempat tumbuh pohon/batu.
- Urutan lewat tombol Aksi: Cangkul, Tanam, Siram, Panen. Pohon/batu dalam jangkauan didahulukan.
- Tiap siraman menaikkan satu tahap setelah Farm.GROW (30 detik, jam perangkat), lalu tanah kering; 3 tahap sampai matang. Tanaman tidak mati.
- Benih tak terbatas. Panen memberi 1 wortel dan petak tetap tercangkul; tas penuh: tanaman tetap di ladang.
- Disimpan di save dengan kunci "farm" ("x,z": [tahap, waktu]). Bangunan tidak boleh menimpa petak.
- Cangkul dan gembor digambar sebagai bagian frame karakter ("hoe", "water").

## Keputusan Tahap 9 (siang-malam, lapar, makan)
- Aturan di scripts/survival.gd. Satu hari 10 menit bermain; save baru/lama mulai Hari 1 pukul 07.00. Waktu hanya berjalan saat game aktif, bukan jam perangkat (pohon, batu, dan ladang tetap jam perangkat).
- Malam adalah satu lapisan warna perkalian (scripts/night.gd + night.gdshader) di bawah tombol; cahaya lampu, jendela rumah, dan pemain (maks. 16) diatur World.lights. Siang lapisannya disembunyikan.
- Lapar santai: kenyang 100 habis dalam 20 menit. Kosong hanya membuat jalan 0,7x; tidak ada HP, pingsan, atau mati.
- Tombol Makan (PC: E): 1 wortel = +25. Ditolak jika kenyang di atas 95, agar wortel tidak terbuang. Makanan baru cukup ditambah di Survival.FOOD.
- Disimpan di save dengan kunci "time" dan "food".
- Belum ada tidur atau efek malam selain tampilan.

## Keputusan Tahap 10 (NPC dan quest)
- Satu NPC: Pak Darma, Tukang Kayu, hanya di Desa Utama (scripts/npc.gd). Data, dialog, dan quest di scripts/quest.gd.
- Quest: antar 10 kayu + 5 batu, hadiah 5 wortel, sekali saja. Disimpan di save dengan kunci "quest" (0 belum, 1 aktif, 2 selesai); save lama = belum diambil.
- NPC mondar-mandir hanya di jalan desa (Quest.ROUTE), karena jalan tidak bisa dibangun atau dicangkul. Berhenti dan menghadap pemain yang mendekat.
- Bicara lewat tombol Aksi (berubah jadi "Bicara"), didahulukan dari gathering dan ladang.
- Tampilan NPC dibuat dari parameter look di scripts/character.gd; bingkai pemain tidak berubah.

## Keputusan Tahap 11 (tempur)
- Angka HP, pedang, monster, EXP, level, dan titik muncul ada di scripts/combat.gd; AI dan sprite monster di scripts/monster.gd.
- HP 100 (+10 per level). Satu senjata: pedang (10 serang, +2 per level), selalu dimiliki, tidak masuk tas, hanya tampak saat mengayun.
- Satu monster: Lendir Hutan, 6 ekor, hanya di Hutan Rindang. HP 30, serang 8, EXP 10, muncul lagi 60 detik (jam perangkat).
- Jamur Liar (3 ekor, Hutan Rindang): HP 45, serang 12, EXP 18, muncul lagi 90 detik; menyeruduk lurus setelah ancang-ancang. Sprite di assets/jamur.png dipotong dari lembar kiriman pemilik proyek (menggantikan "satu monster").
- Butuh EXP = level x 30; naik level memulihkan HP. HP pulih 3/detik setelah 6 detik tidak terkena.
- Kalah: kembali ke Desa Utama dengan HP penuh; item, EXP, dan level tetap.
- Siluet tembus pohon/rumah pada monster hanya tampak jika jaraknya ke pemain maksimal 3,5 (Combat.GHOST_NEAR); lebih jauh, monster tertutup objek seperti biasa.
- Monster diam saat tas atau dialog terbuka. Monster dalam jangkauan didahulukan dari gathering ("Serang").
- HP hanya berkurang oleh monster; lapar tetap hanya memperlambat (menggantikan "tidak ada HP" di Tahap 9).
- Save: kunci "level", "xp", "hp"; save lama = level 1, HP penuh.

## Keputusan kaki karakter
- Kaki jalan dan lari memakai assets/kaki.png (potongan dari GIF acuan pemilik proyek; baris 0..7 jalan, 8..15 lari, kolom = frame). Badan, lengan, kepala, dan alat tetap digambar scripts/character.gd. Ubah bentuk kaki di PNG, bukan dengan rumus.

## Keputusan bayangan pohon
- Pohon (tree dan pine) tidak memakai bayangan di tanah. Benda lain tetap berbayangan.

## Keputusan bayangan benda
- Pengecualian: pagar tegak tidak memakai bayangan.
- Bayangan benda diam mengikuti bentuk sprite (jatuh ke kanan-belakang, cahaya kiri atas) ditambah bayangan kontak di kaki (scripts/shadow_mask.gd), bukan tapak collision. Digambar ke satu mask per map yang dibaca ground.gdshader, jadi tidak menumpuk/belang. Karakter dan monster tetap memakai bayangan lembut. Di malam hari bayangan jatuh benda diam disembunyikan (Night.shadows), bayangan di kaki tetap; bayangan karakter, NPC, dan monster tetap.

## Keputusan joystick
- Di mode bangun/pindah joystick tetap aktif (selalu mode Tetap): pemain berjalan, benda ikut di depannya. Seret layar menggeser benda saja.
- Bawaan Tetap (sentuhan diterima dalam radius 2x dari pangkal). Pilihan Mengikuti jempol di menu Atur (scripts/settings_ui.gd), disimpan di save "stick_fixed".

## Keputusan slot cepat dan slot senjata
- Enam slot 1x6 di bawah tengah layar (scripts/hotbar_ui.gd): slot 1-5 bebas, slot 6 khusus senjata. Gambar kotak bersama layar tas di scripts/slot_art.gd.
- Isinya bagian dari State.bag (indeks 24-29), jadi tetap dihitung untuk makan, quest, dan membangun. Diatur dari layar Tas di bawah slot tas (ketuk atau seret).
- Item yang dipungut hanya menambah tumpukan sejenis yang sudah ada di slot cepat; slot cepat kosong hanya diisi pemain. Rapikan tidak mengubah slot cepat.
- Pedang kini item tas yang tidak menumpuk (menggantikan "tidak masuk tas" di Tahap 11). Menyerang hanya bisa jika pedang terpasang di slot senjata. Save lama otomatis mendapat pedang di slot senjata.
- Slot di layar main baru tampilan; mengetuk untuk memakai item belum dibuat.

## Keputusan Tahap 16 (ground dunia)
- Ukuran data 448x256 unit; terrain dipanggang tools/build_world.py ke data/ (jangan diedit tangan). export_presets.cfg harus tetap memuat data/*.bin dan data/world.json di include_filter.
- Chunk 32x32 unit: mesh dibuat saat didekati (radius 72), benda alam dimuat radius 28 dan dilepas radius 40 (scripts/wild.gd).
- Semua progres tetap memakai kunci map "desa"; posisi dan item dari map lama dipindahkan (Maps.OLD).
- Tebing curam, puncak gunung, sungai, dan laut tidak bisa dipijak; seberangi sungai lewat jembatan.
- Bangun dan bertani tetap hanya di Desa Utama. Lahan Kota Dwarf, Kota Manusia, Kerajaan, dan Desa Lain sengaja dikosongkan (Wild.PADS).
- Lendir dan Jamur pindah dari Hutan Rindang ke Hutan Monster.
