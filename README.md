# Survival Village (v1.16.0 - Tahap 16)
## Menjalankan
Buka `project.godot` dengan Godot 4.4.1, tekan F5.
## Build APK
1. Unggah isi folder ini (termasuk `.github`) ke repository GitHub, branch `main`.
2. Tab Actions > Build Android APK (otomatis saat push, atau Run workflow).
3. Unduh artifact `survival-village-apk`, pasang di ponsel.

Folder `signing_RAHASIA/` TIDAK disertakan di ZIP ini. Pakai salinan milik Anda, simpan cadangannya, jangan unggah ke repository.

APK ditandatangani dengan kunci release. Sebelum build, isi di Settings > Secrets and variables > Actions:
- `KEYSTORE_BASE64`: isi `signing_RAHASIA/keystore_base64.txt`
- `KEYSTORE_PASSWORD`: password di `signing_RAHASIA/password.txt`
## Kontrol
Joystick kiri (dorong penuh = lari). Keyboard: panah, Shift, Spasi serang, K hindar, E aksi,
B bangun, V putar bangunan, T bicara, Q misi, C tempa, F makan, I Tas, H Karakter, R Resep, 1-4 quick slot, L skill, 5-8 ability, N kalender, Z tidur, F5 simpan, F9 muat, Tab ganti slot, P atau Esc jeda.
## Save dan autosave
3 slot. Autosave selalu menulis ke slot permainan yang berjalan, termasuk menimpa simpanan manual di slot itu.
Titik cadangan: JEDA > Simpan ke slot lain. Setelah itu autosave pindah ke slot tersebut dan slot lama tetap
seperti saat terakhir disimpan.
## Cara main
- AKSI di dekat pohon/batu: kumpulkan. Di bangunan rusak: perbaiki.
- BANGUN membuka menu bangunan; pilih bangunan untuk ghost preview. PUTAR/V mengubah arah, AKSI meletakkan. Konstruksi dan upgrade memakai waktu game. Dekati bangunan untuk upgrade atau bongkar (refund 50%).
- Rumah menambah penduduk (produksi harian). Menara menembak monster.
- Malam hari desa diserang.
## Tas dan item
- TAS (kanan atas) membuka inventory; game dijeda selama terbuka.
- Filter: Semua / Bahan / Konsumsi, dan rarity. Urut: Jenis, Nama, Rarity, Jumlah.
- Ketuk kotak untuk melihat rincian, memakai, atau memasang ke quick slot 1-4.
- Quick slot di bawah layar: ketuk untuk memakai; slot kosong membuka Tas.
- Kapasitas dasar inventaris 500; Gudang menambah 200 per level. Item save lama yang melebihi kapasitas tidak dihapus; item baru tidak dapat ditambahkan sampai ruang tersedia. "Stack" adalah jumlah maksimum per kotak; kelebihannya jadi kotak baru.
- Item baru: tambah di `data/items.json` (kategori dan rarity di `data/item_meta.json`).
  `use` mendukung `heal` dan `stamina`. Bentuk `icon`: log, stone, hide, apple, meat, bottle.
## Karakter, peralatan, atribut
- KARAKTER (kanan atas) membuka layar; game dijeda. Titik kuning = ada poin belum dibagikan.
- Perlengkapan: 9 slot. Pilih slot, pilih item di tas, lihat perbandingan, Pasang atau Lepas.
- Atribut: 3 poin per naik level. Poin yang dibagikan tidak bisa ditarik kembali.
- Tempa: buat peralatan (masing-masing satu) atau tingkatkan pedang. Tombol TEMPA di HUD tetap untuk pedang.
- Pertahanan: kerusakan x 20 / (20 + pertahanan).
- Data: `data/equipment.json` (alat), `data/attributes.json` (efek per poin), `data/recipes.json` (biaya).
## Pertempuran
- Ganti senjata: tempa di KARAKTER > Tempa, lalu pasang di slot Tangan Utama.
- Pedang: cepat, ayunan lebar. Tombak: panjang, sempit, menembus. Busur: jarak jauh, memakai item Panah,
  membidik bantu ke monster di arah hadap.
- Monster: patroli, kejar, serang (lingkaran merah = ancang-ancang, hindari), lalu kembali bila kehilangan
  jejak atau terlalu jauh dari rumah, sambil pulih.
- Data: `data/weapons.json`, `monsters.json`, `loot.json` (jatuhan), `spawns.json` (kemunculan per hari).
## Sumber daya dan crafting
- Semak (Serat) dan Tanaman Herbal bisa dipetik tangan. Batu Bara, Tembaga, Besi butuh Beliung.
- Kapak: Kayu +2 per tebangan. Beliung: Batu +2 per pukulan. Cukup ada di Tas.
- Sumber daya yang habis muncul kembali (waktu di `data/resources.json`), bila tempatnya kosong.
- BANGUN: Workbench (alat, benih, pupuk, panah, ramuan), Pandai Besi (perlengkapan tembaga/besi), dan Dapur.
- AKSI di stasiun atau tombol RESEP membuka layar resep. Membuat hanya bisa di dekat stasiunnya.
- Stasiun rusak: AKSI memperbaiki dulu (bila Kayu cukup).
## Bangunan dan gudang
- Menu BANGUN menampilkan seluruh bangunan; ghost hijau berarti lokasi valid, merah berarti terhalang/di luar area.
- Tombol PUTAR atau V memutar orientasi 90 derajat.
- Konstruksi dan upgrade berproses selama game berjalan; progres tersimpan.
- Dekati bangunan biasa untuk upgrade atau bongkar. Bongkar mengembalikan 50% bahan pembangunan dan upgrade.
- Gudang memberi +200 kapasitas per level (maksimal Lv 3). Kapasitas tidak menghapus item lama yang sudah overflow.
- Data biaya, waktu, level, dan kapasitas ada di `data/buildings.json`.

## Pertanian, ternak, dan memasak
- Bangun Ladang, buat Cangkul di Workbench, lalu AKSI di petak untuk membuka layar Ladang.
- Pilih salah satu dari 5 benih, cangkul, tanam, dan siram. Tanaman hanya tumbuh selama air tersedia; siram lagi bila air habis.
- Pupuk meningkatkan kualitas panen menjadi Unggul dan menambah hasil. Panen saat pertumbuhan 100%.
- Kandang Ayam menghasilkan Telur dan Kandang Sapi menghasilkan Susu setiap pergantian hari.
- Bangun Dapur; dekat Dapur tekan AKSI atau RESEP untuk membuat Sup Sayur dan Roti.
- Data tanaman dan ternak ada di `data/crops.json` dan `data/animals.json`; resep tetap di `data/recipes.json`.

## Desa lain, kota, dan diplomasi
- Tirta: timur Danau. Karang: barat Gunung. Kota Raja: selatan Hutan.
- BICARA dengan pedagang untuk Pasar, dengan kepala/utusan untuk Diplomasi (pagi sampai sore).
- Harga, stok, syarat pakta/aliansi: `data/settlements.json`. Kode: `scripts/diplomacy/`.

## Panel debug
Tombol DBG di atas (keyboard: F1). Untuk menghilangkan dari APK: set `debug/enabled=false` di `project.godot`.
## Tes
`tests/run.sh /path/ke/godot` (juga dijalankan GitHub Actions sebelum build APK).
## Struktur
`data/` resources, weapons, loot, spawns, monsters, buildings, items, item_meta, equipment, attributes, recipes, crops, animals (.json).
`scripts/` game (state), save (versi & migrasi), enemies (spawn & raid), enemy, world, player,
hud, layout (posisi tombol), settings, debug_panel, main.
`scripts/combat/` combat (serangan), arrow, weapon_art. `scripts/enemies/` art, loot. `scripts/pool.gd`.
`scripts/crafting/` crafting (aturan), screen (layar Resep). `scripts/farming.gd` aturan tanaman/ternak; `scripts/farm_screen.gd` layar Ladang. `scripts/world/` gen (peta), art.
`scripts/defense/` raid (aturan), banner, towers, guards, art, debug_defense.
`scripts/character/` gear (aturan peralatan dan atribut), screen (layar Karakter).
`scripts/inventory/` items (aturan), screen (layar Tas), icon (gambar item).
`scripts/menu/` menu (kontrol layar), pages (isi menu), slots (pilih slot), widgets.
## Tahap 10 — Pertahanan dan raid
- Susun Tembok Batu dan Gerbang (menempel kisi; PUTAR untuk arah). Gerbang bisa dilewati pemain.
- Sebelum malam muncul peringatan arah serangan. Kesulitan mengikuti Village Level (lihat layar DESA).
- Menara Pemanah menembak otomatis; tugaskan penduduk sebagai Penjaga di layar DESA.
- Bangunan hancur menjadi puing: dekati, AKSI, lalu Bangun ulang.
- Data: `data/raids.json` (gelombang dan hadiah), `data/guards.json`, `data/buildings.json` (`attack`, `segment`, `passable`).

## Tahap 11 — Warga, misi, dan toko
- Dekati warga lalu tekan BICARA (atau AKSI). Tanda `!` = ada misi, `?` = siap dilaporkan.
- MISI: daftar dan pilihan misi yang dilacak. Toko ada di dialog Bu Ratna.
- Menambah NPC/misi/barang: `data/npcs.json`, `data/quests.json`, `data/shop.json`. Jenis target misi:
  `talk`, `give`, `have`, `build` (`segment` = tembok/gerbang), `recruit`, `guard`, `kill`, `crop`, `sell`, `raid`.
- Kode: `scripts/npc/`, `scripts/quest/`, `scripts/shop/`.

## Tahap 12 — Skill dan ability
- SKILL: pilih cabang, tekan Pelajari (1 poin). Sebagian skill punya syarat. Tidak bisa dibatalkan (kecuali lewat panel debug).
- Ability: ketuk tombol di atas quick slot. Angka di tombol = sisa cooldown; redup = tenaga/MP kurang.
- Data: `data/skills.json` (cabang, peringkat, syarat, bonus, biaya, cooldown). Kode: `scripts/skills/`.
- Menambah skill pasif cukup lewat data bila memakai kunci bonus yang sudah ada.

## Tahap 13 — Waktu, musim, cuaca, tidur
- JAM: kalender, cuaca hari ini dan besok. 7 hari per musim, 4 musim.
- TIDUR: sejak sore di dekat Rumah atau api unggun. Raid tidak bisa dilompati.
- Data: `data/calendar.json` (jam, musim, bobot cuaca, aturan tidur), `data/weather.json` (efek), `data/schedules.json` (jadwal NPC), `data/crops.json` (`season`).
- Kode: `scripts/time/`. Tes: `tests/smoke_time.gd`.

## Tahap 14 — Wilayah dan peta
- Hutan, Danau, Gunung, Gua: jalan ke jalur di tepi peta. Ketuk minimap (G) untuk peta dunia.
- Memancing di Danau dengan Joran. Boss di Gua. Aturan raid saat pergi ada di CHANGELOG.
- Data: `data/areas.json`, `data/fishing.json`; boss di `data/monsters.json` (`boss`).
- Kode: `scripts/areas/`, `scripts/map/`, `scripts/fishing/`, `scripts/enemies/boss.gd`, `scripts/defense/away.gd`.

## Tahap 16 — Cerita dan boss terakhir
- 6 bab, misi utama m1-m12. MISI > Jurnal Cerita menampilkan bab, pilihan, dampak, dan akhir cerita.
- Data: `data/story.json` (bab, level saran, bonus XP, pilihan, efek, epilog), `data/quests.json`, `data/monsters.json` (`rift_lord`).
- Kode: `scripts/story/`, `scripts/enemies/rift_lord.gd`. Panel debug: halaman "Cerita". Tes `tests/smoke_story.gd`.

## Belum ada
Kerajaan, perdagangan antarwilayah, audio, sprite pixel art.
## Lisensi aset
Semua grafis digambar lewat kode proyek ini; tidak ada aset pihak ketiga.


## Tahap 8 — Bangunan dan gudang
- Menu bangunan dengan ghost preview, penempatan, dan rotasi 90 derajat.
- Konstruksi dan upgrade memakai waktu game.
- Bangunan dapat dibongkar dengan refund 50% bahan yang tercatat.
- Gudang menambah kapasitas inventaris; kapasitas dasar 120 dan gudang menambah 200 per level.
- Item dari save lama yang melebihi kapasitas tidak dihapus. Penambahan item baru dibatasi sampai ruang tersedia.


## Tahap 9 — Village Management
Buka layar **DESA** di HUD atau tekan **M**. Rumah yang sudah selesai menyediakan dua tempat penduduk per level. Rekrutmen memakai 5 makanan dan 3 kayu. Tetapkan penduduk sebagai petani, penebang, penambang, atau penjaga. Hasil kerja dan konsumsi makanan diproses setiap hari game. Penduduk dan level desa disimpan di save v10.
