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
- Satu dunia; antar-desa selalu lewat map jalan (seperti Stardew Valley), tanpa lompat langsung.
- Arah konsisten: keluar di timur, masuk dari barat di map sebelah. Atur di scripts/maps.gd (cell dan links).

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
- Karakter di scripts/character.gd: 8 arah digambar sendiri (tanpa cermin), idle 4 frame, jalan 6 frame. Pakai ulang untuk NPC.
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
- Alat digambar sebagai bagian frame karakter (scripts/character.gd): bawa diam 4, bawa jalan 6, tebang 5, semuanya 8 arah; jangan menempelkan sprite alat yang diputar. Kapak selalu dibawa, disimpan saat sasaran batu; kerusakan dihitung pada frame kena. Batu belum memakai alat. Sekop dan beliung belum dibuat.
- Pohon rubuh menjauhi pemain (8 arah) memakai sprite 2D per arah yang digambar dari titik 3D (scripts/fallen.gd); jangan memutar sprite pohon berdiri; kayu keluar di tempat tajuk mendarat.
- Posisi alat ditentukan dalam 3D (depan, kanan, tinggi) lalu diproyeksikan dengan Character.project() untuk semua arah; selalu di tangan kanan.
