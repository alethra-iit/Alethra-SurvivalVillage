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
