# Panduan Art Survival Village (Tahap 0)

Acuan: `referensi/acuan_gaya.png`. Contoh arah gaya terbaru: `contoh/contoh_tahap0_v6.png`
(dibuat oleh `tools/make_sample_style.py`, belum dipakai game).

## Palet (gelap ke terang)
| Bahan | Warna |
|---|---|
| Outline | #20140a |
| Rumput | #416a32 #69893c #82913f #8b9545 #a3ad52 |
| Jalan | #9a925a #baaf6f #bba563 #cbb976 #ddcb83 |
| Daun | #1b2f29 #2c472c #416a32 #5f8a36 #8fae45 |
| Kayu | #412e19 #5d4123 #824d26 #a87139 #b79150 |
| Genteng | #5a2418 #8a3a22 #ad5030 #c96a3a #e08c50 |
| Batu | #4a4636 #70633a #8f8a6c #b8b090 #dcd4b0 |

## Aturan gambar
- Sudut pandang top-down 3/4: muka depan dan atap terlihat.
- Cahaya dari kiri atas; sisi kanan lebih gelap.
- Outline gelap 1 px art pada benda; tanah tanpa outline keras.
- Bayangan lonjong transparan di bawah benda, sedikit ke kanan.
- 1 px art = 2 px dunia (sama dengan skala atlas sekarang). Jangan campur skala.

## Resep detail (dari contoh v2)
- Pohon: tajuk disusun dari gumpalan daun kecil 7x7, bukan lingkaran; 4 bentuk
  (lonjong, lebar, rimbun gelap, cemara) dan 3 palet. Zaitun: #1f2a18 #33421f
  #4d5c26 #6b7a2e #8b9238 #bcb450. Gelap: #101f1e #17302c #23463a #2f5c40 #477844 #6d9a4c.
- Tanah: rumpun rumput, semanggi, bunga; jalan punya batu pipih, kerikil, retakan.
- Tepi jalan: rumput menjorok, bayangan 2 px di bibir atas, sorot di bibir bawah.
- Bangunan: minimal satu sayap atau atap tambahan, fondasi batu, detail jendela,
  dan benda pendukung (tong, peti, karung, lapak).
- Karakter: tinggi sekitar 27, outline penuh, 3 nada per bahan.

- WAJIB 8 arah untuk semua makhluk hidup dan semua yang dapat bergerak (pemain,
  penduduk, NPC, monster, hewan, kendaraan). Jangan dibuat 4 arah.
  Urutan baris: 0=timur, searah jarum jam tiap 45 derajat, 2=selatan.
- Gaya karakter mengikuti gambar acuan pengguna (tools/make_sample_chars.py):
  kepala/rambut atau helm besar, bahu lebar, lengan tebal, bayangan bervolume
  5 nada, outline gelap. Sel 96x96 (detail 2x lingkungan), kaki di baris 88,
  rambut helai tipis runcing, tangan mengepal,
  8 arah x 8 frame. Belum dipasang di game (game masih sel 32x32).
- Variasi pohon: skala, cermin, bentuk tajuk, dan rona diacak per posisi.

## Target ukuran (px art, perkiraan dari contoh)
| Benda | Sekarang | Target |
|---|---|---|
| Sel atlas benda | 32x40 | disesuaikan per jenis |
| Rumah | dalam sel 32x40 | sekitar 90x90 |
| Pohon dewasa | dalam sel 32x40 | sekitar 50x65 |
| Karakter (tinggi) | dalam frame 32x32 | sekitar 30 |

## Teknis saat ini
- Layar 960x540, filter tekstur nearest, kamera mengikuti pemain.
- `scripts/art/sprites.gd` menggambar sel 32x40 sebagai 64x80, titik acuan (32,48).
  Sprite lebih besar butuh ukuran sel dan titik acuan per jenis.
- Collision ada di `scripts/world/solid.gd` (`FOOT`), misalnya rumah 52x32 px dunia.
  Bangunan yang diperbesar butuh FOOT, titik interaksi, dan jarak bangun baru.
- Urutan kedalaman memakai `y_sort`.
- Cek juga save lama: bangunan yang sudah diletakkan bisa jadi tumpang tindih.
- Serangan: 6 frame x 8 arah per karakter, sel 144x144, kaki di baris 111, frame 3 = kena.
  Berkas: `contoh/karakter_<nama>_serang.png`.

## Tanah dan air (Tahap 1, sudah dipakai game)
- Dibuat `tools/make_ground.py` (perlu Pillow dan numpy), digambar `scripts/world/ground.gd`.
- Ubin 256x256 px art, abu-abu hangat sebagai pengali warna; warna asli ada di
  `data/calendar.json` (desa per musim), `data/areas.json` (wilayah lain), dan `STYLE` (jalan).
- Pengulangan dipecah oleh bercak besar dan hiasan yang letaknya acak tetap per wilayah.
- Tepi jalan dan alun-alun: rumpun dari `ground_edge.png`; bayangan di bibir atas, sorot di bawah.
- Air: `water_<wilayah>.png` + `_rim.png` berada di dalam elips "water"
  di areas.json. Bentuk tepinya diatur `SHAPE_SEED` di skrip dan ditulis ke `data/water_shape.json`,
  yang juga dipakai tabrakan, pancing, dan minimap.
  Ubah elips atau tambah kolam -> jalankan ulang skrip; kolam di wilayah baru juga
  harus didaftarkan di `WATERS` (ground.gd).
- Tambahan palet air: #cfe3cf #68a096 #508a8c #3f7482 #356274 #2f576a.

## Pohon (Tahap 2A dan 2B, sudah dipakai game)
- Jalankan `python3 tools/make_tree.py` (rimbun dewasa, contoh yang disetujui) dan
  `python3 tools/make_trees.py` (sisanya). Keduanya berbagi fungsi tajuk dan outline.
- `tree_rimbun.png`: rimbun dewasa. `trees.png`: rimbun muda, cemara, lebar, ramping
  (sel 64x72, titik (32,64)). `tree_purba.png`: Pohon Purba 4 tahap (sel 80x88, titik (40,80)).
- Kolom: batang+bayangan, tajuk semi, panas, gugur, dingin. Warna musim dipanggang di
  sprite; `leaf` di calendar.json tidak lagi dipakai pohon.
- Ciri: cemara bertingkat kebiruan; lebar bertajuk zaitun, gugur merah; ramping
  berbatang pucat (birch), gugur kuning; purba toska dengan sedikit buah cahaya.
- Collision hanya batang (`Solid.TRUNKS`, `TRUNK_ANCIENT`, `YOUNG`). Batas bawah sama
  dengan `FOOT`, jadi garis urutan kedalaman tidak berubah. Cemara, lebar, ramping
  setinggi 20 px; dipendekkan menjadi 12 membuat goblin macet di deret berjarak 24 px.
- Kotak tembus pandang per jenis dan tahap: `CROWN` di `scripts/world/art.gd`.
- Sel pohon lama di `nature.png` tidak lagi digambar, tetapi dibiarkan agar indeks sel
  lain tidak bergeser.
- Resep: gumpalan berlapis, tiap gumpalan punya sorot atas-kiri dan bayangan ke
  gumpalan di belakangnya; tajuk menutup pangkal batang; bayangan tanah tiga lapis lembut.

## Semak dan pagar tanaman (Tahap 2C)
- `python3 tools/make_bush.py` -> `bush.png` (dipakai game) dan `hedge.png` (belum dipakai).
- Semak Serat: sel 40x36, titik (20,30) = dasar = 18 px dunia di bawah posisi; 3 variasi
  per posisi, 4 musim; hanya gumpalan daun, tanpa helai runcing.
- Semak tidak padat (`"solid": false`). Urutan kedalaman tetap memakai `Solid.DEFAULT`.
- Pagar tanaman belum ada sebagai benda di game; menunggu keputusan cara pemakaiannya.

## Tanaman ladang (Tahap 2D, sudah dipakai game)
- `python3 tools/make_crops.py` -> `crops.png` (perlu Pillow; memakai `outline` dari make_tree.py).
- Sel 32x40, titik (16,24) = posisi petak. Kolom = tahap (tunas, muda, panen) + 3 * variasi;
  baris = wortel, kentang, gandum, tomat, jagung (`CROP_ROWS` di sprites.gd).
- 4 rumpun per petak (gandum muda dan matang 6). Tiap rumpun beroutline sendiri dan punya
  bayangan lembut sedikit ke kanan.
- Ciri panen: wortel bahu umbi jingga, kentang bunga dan umbi, gandum bulir emas rapat,
  tomat buah merah dengan ajir, jagung tinggi bertongkol dan berbunga jantan.
- Tanaman tetap digambar di lapisan tanah (selalu di belakang karakter).
- Sel tanaman lama di `nature.png` tidak lagi digambar.

## Rumah besar (Tahap 3A, contoh sudah disetujui)
- `python3 tools/make_house.py` -> `house.png` (perlu Pillow; memakai `outline` dari make_tree.py).
- Sel 96x96, titik (48,72) = posisi bangunan, dasar dinding di baris 85. Sekitar 81x84 px art.
- Atap genteng pelana, muka segitiga berjendela bundar, plester berangka kayu, fondasi batu,
  sayap kayu bakar beratap papan, cerobong, kanopi pintu, lentera, kotak bunga, tong air.
- Di kode: `Solid.FOOT.house`, `HOUSE_ART`, `HOUSE_DOOR` (samakan bila gambar diubah).
  Jarak bangun dan penataan save lama ada di `scripts/world/lots.gd`.

## Rumah lain (Tahap 3B)
- `python3 tools/make_houses.py` -> `house_barracks.png`, `house_tirta.png`, `house_karang.png`.
  Fungsi gambar bersama ada di `tools/house_parts.py`. Sel dan titik sama dengan Rumah.
- Ciri: Barak beratap jerami, pintu ganda, panji merah, alat kerja; Tirta bergenteng biru
  dengan jemuran ikan; Karang berdinding batu, beratap papan, dengan tungku dan peti bijih.
- Di kode (`solid.gd`): `FOOT.barracks`, `BARRACKS_ART`, `BARRACKS_DOOR`, `TOWN_HOUSE`.
  Lebar alas Barak jangan melebihi 140 (tests/smoke_depth.gd mulai berjalan 80 px dari tengah).
- Belum digambar ulang: rumah Kota Raja (`town.png`), Istana, dan lapak.

## Bengkel / Workbench (Tahap 3C)
- `python3 tools/make_workshop.py` -> `workshop.png` (perlu Pillow; memakai `house_parts.py`). Sel dan titik sama dengan Rumah.
- Ciri: ruang kayu berpelana beratap sirap, papan nama palu-gergaji, teras beratap papan dengan
  gergaji, palu, kapak, meja kerja beragum, batu asah, tumpukan papan, dan kuda-kuda. Tanpa tungku
  (itu ciri Pandai Besi).
- Di kode (`solid.gd`): `FOOT.workbench`, `WORKSHOP_ART`, `WORKSHOP_DOOR`, `DOOR_SPAN` (titik depan
  berupa garis). Sel `workbench` lama di `props.png` tidak lagi digambar, tetapi dibiarkan.

## Kandang Ayam dan Kandang Sapi (Tahap 3D)
- `python3 tools/make_pens.py` -> `coop.png`, `cow_shed.png` (perlu Pillow; memakai `house_parts.py`). Sel dan titik sama dengan Rumah.
- Ciri Ayam: gubuk panggung beratap genteng, tangga ayam, kotak telur, penunjuk angin ayam jago,
  halaman berpagar, karung pakan, tempat minum.
- Ciri Sapi: lumbung beratap jerami, loteng pakan, sapi di bilik berpintu setengah, sayap jerami
  beratap papan, bejana susu, palung.
- Hewan di gambar ini hiasan diam, bukan makhluk yang bergerak. Bila kelak dibuat bergerak,
  berlaku aturan 8 arah dan hewan di sprite harus dihapus.
- Di kode (`solid.gd`): `FOOT.chicken_coop`, `FOOT.cow_shed`, `COOP_ART`, `SHED_ART`, `COOP_DOOR`,
  `SHED_DOOR`, `DOOR_SPAN`. Sel kandang lama di `props.png` tidak lagi digambar, tetapi dibiarkan.

## Menara dan Menara Pemanah (Tahap 3E)
- `python3 tools/make_towers.py` -> `tower.png`, `tower_archer.png` (perlu Pillow; memakai `house_parts.py`).
- Sel 96x128, titik (48,104), dasar di baris 117. Tinggi sekitar 120 px art; pintu setinggi pemain.
- Menara: batu, gerigi, tungku api besar terbuka (tanpa atap), panji dinding. Menara Pemanah: kaki kayu
  bersilang, tangga, dek berpagar, pemanah (hiasan diam, seukuran pemain), atap sirap, sasaran.
- Di kode (`solid.gd`): `FOOT.tower`, `FOOT.archer_tower`, `TOWER_ART`, `ARCHER_ART`, `TOWER_DOOR`,
  `SHOT` (titik keluar tembakan), `TOWER_WALL_GAP` (tembok boleh sedekat aturan lama).
  Pos penjaga di sekitar menara diatur `post_of` di `defense/guards.gd`.
- Bila menambah gambar yang lebih tinggi dari 208 px dunia, perbesar tepi `visible_rect` di `art.gd`.
- Sel `tower` di `props.png` dan sel 0 `structures.png` tidak lagi digambar, tetapi dibiarkan.

## Pandai Besi dan Dapur (Tahap 3F)
- `python3 tools/make_stations.py` -> `blacksmith.png`, `kitchen.png` (perlu Pillow; memakai `house_parts.py`). Sel dan titik sama dengan Rumah.
- Ciri Pandai Besi: tungku batu bercerobong tinggi, puputan, arang, landasan dengan besi membara, palu,
  tong celup, rak senjata, perisai, atap sirap batu gelap berlambang landasan.
- Ciri Dapur: pondok genteng berjendela saji bertenda merah, oven kubah berisi roti, kuali di atas api,
  meja roti-ikan-wortel, peti sayur, kayu bakar, untaian bawang dan cabai, lambang panci.
- Benda depan digambar berlapis (`layer`) supaya tiap perabot punya outline sendiri.
- Di kode (`solid.gd`): `FOOT.blacksmith`, `FOOT.kitchen` (lebar tetap 140), `STATION_EXTRA` (perabot di
  samping), `BLACKSMITH_ART`, `KITCHEN_ART`, `STATION_DOOR`, `DOOR_SPAN`. Sel lama di `props.png` tidak lagi
  digambar, tetapi dibiarkan.

## Aturan collision dan penempatan (Tahap 3G)
- Alas utama bangunan besar tetap selebar 140; perabot yang menonjol masuk `Solid.SIDE_EXTRA`, mulai dari y 4.
  Jangan sampai dua bangunan yang dipasang serapat mungkin menyisakan celah di bawah 16 px.
- Gambar bangunan baru: cek AKSI dari sepanjang muka depan (`DOORS`, `DOOR_SPAN`) dan jalankan `tests/smoke_placement.tscn`.
- Meja lapak: `Solid.STALL`. Jadwal pedagang tidak boleh berada di dalamnya.

## Gudang (Tahap 3H, sudah dipakai game)
- `python3 tools/make_warehouse.py` -> `warehouse.png` (perlu Pillow; memakai `house_parts.py`). Sel dan titik sama dengan Rumah.
- Ciri: atap genteng perisai berbubungan mendatar, loteng muat berkatrol dengan peti tergantung,
  pintu ganda berpalang besi, tong, peti, dan karung.
- Di kode (`solid.gd`): `FOOT.warehouse`, `WAREHOUSE_ART`, `STATION_DOOR`, `DOOR_SPAN`, `SIDE_EXTRA`.
  Sel `warehouse` lama di `props.png` tidak lagi digambar, tetapi dibiarkan.

## Pagar kayu runcing (Tahap 4A, sudah dipakai game)
- `python3 tools/make_palisade.py` -> `wall_wood.png` (64 sel 24x48) dan `gate.png` (4 sel 24x48); perlu Pillow.
  `make_walls3d.py` kini hanya membuat tembok batu; `make_buildings.py` tidak lagi menyimpan `gate.png`.
- Ciri: gelondong rapat berkulit kayu berbintik, ujung rautan terang, celah gelap, tanpa tali,
  bayangan lembut. Pangkal tidak bergaris: ujung bawah membulat, tanah tipis, dan rumpun
  dari `fence_foot.png` (abu-abu, dikalikan warna tanah musim di `defense/art.gd`). Tinggi tiang 23 px art (gerbang 27). Alas dan collision tidak berubah.
- Deretan tegak memakai log yang sama persis dengan deretan mendatar (lebar 6, tinggi 23), jarak 6 px;
  tingginya dibaca dari bayangan bergerigi di kanan dan log paling depan.
- Pagar hiasan desa: `scripts/world/palisade.gd`. Berdiri 60 px di luar area bangun dan ikut melebar
  saat level naik; tengah sisi (celah 192 px) dan sudut terbuka; bangunan tidak bisa diletakkan di atasnya; petak hanya disembunyikan bila
  sudah tertimpa (save lama, pagar melebar, sumber daya, bibit). Padat bagi pemain, warga, dan monster darat. Tidak masuk save,
  tidak bisa diserang. Cek dengan `tests/smoke_palisade.tscn`.
- Tembok kayu mendatar (termasuk hiasan) tembus pandang bila pemain di baliknya.

## Tembok batu dan gerbang (Tahap 4B, sudah dipakai game)
- `python3 tools/make_walls3d.py` -> `wall_stone.png` (80 sel 24x48: 0..63 sama susunannya
  dengan `wall_wood.png`, 64..79 gerigi cermin untuk pengapit gerbang sebelah kiri).
  Batu hangat berlapis, bibir krem, lumut di pangkal, bayangan lembut. Deret mendatar digambar tipis
  (FACE..HI) dengan gerigi di muka depan, sejajar pilar gerbang; deret tegak bergigi kecil di kedua sisi.
  Tinggi dinding 15 px art, gerigi +7. Pilar gerbang desa selalu digambar di depan tembok pengapit. Collision tidak berubah. Deret mendatar tembus pandang bila
  pemain di baliknya; ujung mendatar bebas diberi garis tepi (`stone_ends` di `defense/art.gd`).
- `python3 tools/make_palisade.py` -> `gate.png` (tiang bergelang besi berumpak batu, daun berpelat besi)
  dan `fence_foot.png` (baris 4..6 = kaki tembok batu).
- `python3 tools/make_village_gate.py` -> `village_gate.png` (5 sel 48x72, titik (24,52)): pilar batu
  beratap genteng berpanji, daun pintu serong (sisi atas/bawah) dan tampak depan (sisi kiri/kanan).
- Penataan: `world/palisade.gd`. Di tiap celah: petak pertama jadi tembok batu, lalu pilar di 90 px
  dari tengah sisi (`POST_ACROSS`, `POST_ALONG`) dan daun pintu terbuka. Sama seperti pagar: tidak masuk
  save, tidak bisa diserang, dan tidak bisa ditimpa bangunan baru.
- Jarak pilar jangan dikurangi: jalan berkelok sampai ±63 px dari tengah di garis pagar.
  Cek dengan `tests/smoke_palisade.tscn` dan `tests/smoke_gate.tscn`.

## Peti, tong, dan lapak pasar (Tahap 4C, sudah dipakai game)
- `python3 tools/make_market.py` -> `market_props.png` (5 sel 32x40, dasar di baris 36: tong, peti kayu,
  peti buah, peti besi, tumpukan) dan `market_stall.png` (2 sel 56x60, dasar di baris 56: lapak sayur
  bertenda biru, lapak roti dan tembikar bertenda merah); perlu Pillow, memakai `outline` dari make_tree.py.
- Meja lapak sengaja rendah (10 px art) supaya pedagang di belakangnya terlihat.
- Penataan: `world/decor.gd` (`PIECES`). Posisi tetap di Desa, di luar jalan, jadwal NPC, dan pos penjaga.
  Alasnya padat bagi pemain, warga, dan monster darat. Tidak masuk save, tidak bisa diserang.
- Bangunan, ladang, dan tembok tidak bisa diletakkan di atas alasnya (celah 2 px). Benda hanya
  disembunyikan bila alasnya sudah tertimpa (save lama, sumber daya, bibit).
- Lapak dan tumpukan tembus pandang bila pemain di baliknya.
- Menambah atau memindah benda: jalankan `tests/smoke_market.tscn`.

## Panji dan patung (Tahap 4D, sudah dipakai game)
- `python3 tools/make_monuments.py` -> `banner.png` (sel 32x64, dasar 60; 4 frame kibaran; baris merah, biru)
  dan `statue.png` (sel 48x72, dasar 68; Patung Penjaga Desa, ayam jago batu); perlu Pillow, memakai `make_market.py`.
- Lambang panji: atap rumah di atas bulir padi. Marmer krem hangat, sulur dan petak bunga di kaki patung.
- Penataan dan aturan sama dengan benda pasar: `world/decor.gd` (`PIECES`). Cek dengan `tests/smoke_market.tscn`.

## Kincir air dan obor (Tahap 4E, sudah dipakai game)
- `python3 tools/make_mill.py` -> `mill.png` (4 frame 96x88, dasar 84) dan `torch.png` (4 frame 16x40, dasar 36);
  perlu Pillow, memakai `make_market.py`.
- Kolam kincir bagian dari sprite, bukan wilayah air (`areas.json` tidak berubah).
- Tahap 7A: cahaya obor bisa dipasang pada entri `torch` di `world/decor.gd` (`PIECES`); ujung api sekitar 56 px dunia di atas posisinya.

## Karakter pemain dan NPC (Tahap 5A, sudah dipakai game)
- `python3 tools/make_chars_game.py` (sekitar 2 menit, perlu Pillow) -> `assets/sprites/chars/`.
  Sumber gambar: `make_sample_chars.py` dan `make_sample_npc.py`, diperkecil 96 -> 60 lalu dirapikan.
- Sel 60x60, titik (30,45), 8 arah x 8 frame. 1 piksel = 1 px dunia (khusus karakter; bangunan 2 px).
- Lapisan pemain: base, skin, pants, shirt, hair0..4. Digambar `Sprites.character()`.
- `human_*.png` (penduduk, penjaga) dan `doll_*.png` (menu) masih gaya lama. `hero_*.png` dan
  `npc_*.png` lama di `assets/sprites/` tidak lagi digambar.

## Monster (Tahap 6A, contoh goblin, disetujui)
- `python3 tools/make_goblin.py` -> `mon_goblin.png` (perlu Pillow). `make_monsters.py` melewati goblin.
- Lembar goblin 10 kolom: 0-3 jalan, 4-6 ancang-ancang tebasan, 7-9 ayunan.
- Sel 60x60, 1 piksel = 1 px dunia, telapak di baris 48; 8 arah x 4 frame (susunan tidak berubah).
- Agar lepas dari latar: kulit limau lebih terang dari rumput, pakaian merah bata, outline #20140a.
- Di kode: `Sprites.MONSTER_HD` dan `BAR_Y` (`enemies/art.gd`). Data, collision, dan AI tidak berubah.

## Monster (Tahap 6B: serigala, skeleton, orc)
- `python3 tools/make_monsters_hd.py` -> `mon_wolf.png`, `mon_skeleton.png`, `mon_orc.png` (perlu Pillow;
  memakai warna dan cahaya dari `make_goblin.py`). `make_monsters.py` melewati ketiganya.
- 8 arah x 10 frame seperti goblin: 0-3 jalan, 4-6 ancang-ancang, 7-9 serang. Serigala dan skeleton sel 60x60; orc 96x96 (telapak baris 74,
  mengikuti bayangan). 1 piksel = 1 px dunia.
- Ciri: serigala abu kebiruan berperut krem; skeleton tulang pucat, kain nila, pedang berkarat;
  orc toska gelap, pelindung bahu besi, kain merah, kapak besar.
- Di kode: `Sprites.MONSTER_HD`, `BAR_Y` (`enemies/art.gd`). Serangan memakai `"arc": 120` di
  `data/monsters.json` seperti goblin (frame dari `windup` dan `swing`). Area merahnya tidak digambar.
  Efek gigitan serigala dan hantaman orc: `enemies/strike_fx.gd`.

## Monster (Tahap 6B lanjutan: slime, laba-laba, kelelawar)
- `python3 tools/make_monsters_hd.py` juga membuat `mon_slime.png`, `mon_spider.png`, `mon_bat.png`.
  Sel 60x60, 1 piksel = 1 px dunia, susunan tetap 8 arah x 4 frame jalan (tanpa frame serang).
- Ciri: slime toska air mengilap dengan inti dan tetesan; laba-laba ungu anggrek, sendi kuning gading,
  jam pasir merah; kelelawar lembayung bersayap merah anggur.

## Monster (Tahap 6B akhir: golem dan Penguasa Retakan)
- `python3 tools/make_monsters_hd.py` juga membuat `mon_stone_golem.png` (sel 96), `mon_crystal_golem.png`
  (sel 160), dan `mon_rift_lord.png` (sel 192). 8 arah x 4 frame jalan, 1 piksel = 1 px dunia.
- Ciri: Golem Batu batu pasir hangat berlumut, mata jingga; Golem Kristal batu biru malam dengan
  kristal sian; Penguasa Retakan jubah magenta, lis emas, tanduk gading, bola toska.
- Semua monster sudah digambar ulang; `make_monsters.py` tidak lagi menulis berkas apa pun.
- Serangan kedua bos (1.19.50): lembar `mon_crystal_golem.png` dan `mon_rift_lord.png` berisi 16 kolom;
  10-12 ancang-ancang, 13-15 pukul. Dipakai bergantian dengan serangan pertama (`alt` di `enemy.gd`),
  efeknya `_sweep` / `_lance` di `enemies/strike_fx.gd`. Contoh: `contoh/bos_2_serangan_1.19.50.gif`.

## Puing bangunan
- `python3 tools/make_ruins.py` -> `ruins.png` (sel 96x64, titik (48,40), 1 piksel = 2 px dunia; urutan
  `Ruins.CELLS` di `scripts/world/ruins.gd`). Satu per jenis bangunan, ditambah tembok dan gerbang tegak.
  Digambar di lapisan tanah. Bangunan baru wajib punya selnya.

## Ikon item (Tahap 6C, sudah dipakai game)
- Urutan: `python3 tools/make_icons.py` -> `items.png` (8 kolom, sel 32x32, urutan `data/items.json`),
  `python3 tools/make_gear_icons.py` -> `gear_icons.png` (24 sel, urutan `Icon.GEAR`; kepalan dari `hud.png`),
  `python3 tools/make_drops.py` -> `drops.png` (sel 12x12, dari `items.png`). Perlu Pillow.
- Gaya: outline #20140a, ramp hangat 5 nada (daun, kayu, genteng, batu dari palet di atas), cahaya kiri
  atas, bayangan lonjong transparan sedikit ke kanan. `part()` membuat volume otomatis; detail
  (serat, retakan, sisik, kilau) ditambahkan sesudahnya.
- Keterbacaan HP: siluet mengisi 28-30 px; warna pengenal item dipertahankan.
- `drops.png` dibuat tanpa bayangan ikon dan tanpa outline lama, lalu dicerahkan agar lepas dari rumput.
- Ikon tombol (`hud.png`, `skill_icons.png`) belum diubah.
