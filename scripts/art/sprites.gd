extends RefCounted
# Menggambar sprite pixel art. Arah: 0=timur, 2=selatan, 6=utara (8 arah).
const PROPS = preload("res://assets/sprites/props.png")
const CELLS = ["trunk","leaf","rock","bush","herb","ore","speck","crystal","moonflower","ancient_tree","house","workbench","blacksmith","tower","kitchen","warehouse","chicken_coop","cow_shed"]
const NATURE_SHEET = preload("res://assets/sprites/nature.png")
# Pohon: kolom = batang+bayangan lalu tajuk per musim. Rimbun dewasa dari
# tools/make_tree.py, sisanya dari tools/make_trees.py.
const TREES_SHEET = preload("res://assets/sprites/trees.png")
const TREE_PURBA = preload("res://assets/sprites/tree_purba.png")
# Baris pertama tiap jenis di trees.png, tahap 0-3 (rimbun dewasa punya berkas sendiri).
const TREE_ROWS := [0, 3, 7, 11]  # rimbun, cemara, lebar, ramping
const TREE_RIMBUN = preload("res://assets/sprites/tree_rimbun.png")
const SEASONS = ["semi", "panas", "gugur", "dingin"]
# Urutan sel nature.png (tools/make_nature.py). Sel tanaman lama tidak lagi digambar
# (lihat crop()), tetapi dibiarkan agar indeks sel lain tidak bergeser.
const NATURE = ["trunk","leaf","rock","bush","herb","coal","copper","iron","mithril","crystal","moonflower","ancient_tree",
	"carrot_0","carrot_1","carrot_2","potato_0","potato_1","potato_2","wheat_0","wheat_1","wheat_2",
	"tomato_0","tomato_1","tomato_2","corn_0","corn_1","corn_2",
	"pine_trunk","pine_leaf","wide_trunk","wide_leaf","slim_trunk","slim_leaf",
	# Tahap tumbuh: 0 bibit, 1 kecil, 2 sedang.
	"trunk_0","leaf_0","trunk_1","leaf_1","trunk_2","leaf_2",
	"pine_trunk_0","pine_leaf_0","pine_trunk_1","pine_leaf_1","pine_trunk_2","pine_leaf_2",
	"wide_trunk_0","wide_leaf_0","wide_trunk_1","wide_leaf_1","wide_trunk_2","wide_leaf_2",
	"slim_trunk_0","slim_leaf_0","slim_trunk_1","slim_leaf_1","slim_trunk_2","slim_leaf_2",
	"ancient_tree_0","ancient_tree_1","ancient_tree_2"]
static var last := {}  # kunci -> [posisi, arah, waktu gerak]
# Tekstur harus dipegang: perintah gambar tidak menahan resource, dan tekstur
# yang terlepas tampil sebagai kotak putih serta dimuat ulang tiap frame.
static var monsters := {}

static func monster_texture(kind: String) -> Texture2D:
	if not monsters.has(kind): monsters[kind] = load("res://assets/sprites/mon_%s.png" % kind)
	return monsters[kind]

static var looks := {}

static func look_texture(id: String) -> Texture2D:
	if not looks.has(id): looks[id] = load("res://assets/sprites/chars/npc_%s.png" % id)
	return looks[id]

static func dir_of(v: Vector2) -> int: return wrapi(roundi(v.angle() / (PI / 4)), 0, 8)

# Arah dan frame dari perpindahan posisi (NPC, penduduk, monster).
static func motion(key, at: Vector2, count := 4, ms := 140) -> Array:
	var now := Time.get_ticks_msec()
	var e: Array = last.get(key, [at, 2, -1000])
	var move: Vector2 = at - e[0]
	if move.length() > 0.05 and move.length() < 60: e = [at, dir_of(move), now]
	else: e[0] = at
	last[key] = e
	return [e[1], int(now / ms) % count if now - e[2] < 150 else 0]

static func frame(c: CanvasItem, tex: Texture2D, p: Vector2, dir: int, f: int, size: Vector2, k: float, tint := Color.WHITE):
	c.draw_texture_rect_region(tex, Rect2(p - size * k / 2, size * k), Rect2(Vector2(f, dir) * size, size), tint)

# Bayangan lonjong di bawah kaki. Digambar sebagai
# poligon karena draw_set_transform akan merusak offset lapisan y-sort.
static func shadow(c: CanvasItem, p: Vector2, k: float, alpha := 1.0) -> void:
	var points := PackedVector2Array()
	for i in 20:
		var a := TAU * i / 20.0
		points.append(p + Vector2(cos(a) * 5.5, 5.5 + sin(a) * 2.2) * k)
	c.draw_colored_polygon(points, Color(0.04, 0.07, 0.05, 0.35 * alpha))

const HUMAN_FRAMES := 8

static func walk(key, at: Vector2) -> Array: return motion(key, at, HUMAN_FRAMES, 85)

# Pemain: lapisan berwarna sesuai pilihan karakter (tools/make_chars_game.py).
# Sel 60x60, 1 piksel = 1 px dunia pada k = 2; titik (30,45) = posisi.
const CHAR_CELL := Vector2(60, 60)
const CHAR_PIVOT := Vector2(30, 45)
const HERO_BASE = preload("res://assets/sprites/chars/hero_base.png")
const HERO_SKIN = preload("res://assets/sprites/chars/hero_skin.png")
const HERO_PANTS = preload("res://assets/sprites/chars/hero_pants.png")
const HERO_SHIRT = preload("res://assets/sprites/chars/hero_shirt.png")
const HERO_HAIR = [preload("res://assets/sprites/chars/hero_hair0.png"), preload("res://assets/sprites/chars/hero_hair1.png"),
	preload("res://assets/sprites/chars/hero_hair2.png"), preload("res://assets/sprites/chars/hero_hair3.png"), preload("res://assets/sprites/chars/hero_hair4.png")]
const Hero = preload("res://scripts/character/hero.gd")

static func character(c: CanvasItem, tex: Texture2D, p: Vector2, dir: int, f: int, s: float, tint := Color.WHITE) -> void:
	c.draw_texture_rect_region(tex, Rect2(p - CHAR_PIVOT * s, CHAR_CELL * s), Rect2(Vector2(f, dir) * CHAR_CELL, CHAR_CELL), tint)

static func hero(c: CanvasItem, p: Vector2, dir: int, f: int, look: Dictionary, alpha := 1.0, k := 2.0):
	shadow(c, p, k, alpha)
	for l in hero_layers(look): character(c, l[0], p, dir, f, k / 2.0, Color(l[1], alpha))

# Pemain bersenjata (tools/make_weapons.py). Sel jalan sama dengan CHAR_CELL.
const ARMED := ["sword", "spear", "bow", "club", "iron_club", "crystal_blade"]
const ATTACK_CELL := Vector2(90, 90)
const ATTACK_PIVOT := Vector2(45, 60)
# Batas akhir tiap frame serangan (bagian dari jeda serangan). Frame kena tampil lebih
# dulu karena damage terjadi saat tombol ditekan.
const ATTACK_FRAMES := [0.1, 0.22, 0.36, 0.55, 0.75, 1.0]
# Busur: tarik cepat (frame 3-5), lalu lepas (0-2). Panah keluar saat t = BOW_RELEASE.
const BOW_RELEASE := 0.25
const BOW_ORDER := [3, 4, 5, 0, 1, 2]
const BOW_FRAMES := [0.07, 0.15, BOW_RELEASE, 0.4, 0.6, 1.0]
static var armed_cache := {}  # tekstur dipegang agar tidak terlepas

static func armed_texture(path: String) -> Texture2D:
	if not armed_cache.has(path): armed_cache[path] = load("res://assets/sprites/chars/%s.png" % path)
	return armed_cache[path]

# t: 0..1 selama serangan; 1 = tidak menyerang (pakai frame jalan f).
static func hero_armed(c: CanvasItem, p: Vector2, dir: int, f: int, look: Dictionary, weapon: String, t: float, alpha := 1.0, k := 2.0) -> void:
	shadow(c, p, k, alpha)
	var attack := t < 1.0
	var cell := ATTACK_CELL if attack else CHAR_CELL
	var pivot := ATTACK_PIVOT if attack else CHAR_PIVOT
	if attack:
		f = attack_frame(weapon, t)
	var prefix := "%s_%s_" % [weapon, "serang" if attack else "jalan"]
	var layers := [["base", Color.WHITE], ["skin", Hero.color(look, "skin")],
		["pants", Hero.color(look, "pants")], ["shirt", Hero.color(look, "shirt")]]
	if int(look.style) < HERO_HAIR.size(): layers.append(["hair%d" % int(look.style), Hero.color(look, "hair")])
	for l in layers:
		c.draw_texture_rect_region(armed_texture(prefix + l[0]), Rect2(p - pivot * k / 2.0, cell * k / 2.0),
			Rect2(Vector2(f, dir) * cell, cell), Color(l[1], alpha))

# Kolom sheet serang untuk waktu t.
static func attack_frame(weapon: String, t: float) -> int:
	var ends: Array = BOW_FRAMES if weapon == "bow" else ATTACK_FRAMES
	var i := 0
	while i < ends.size() - 1 and t >= ends[i]: i += 1
	return BOW_ORDER[i] if weapon == "bow" else i

# Pasangan [tekstur, warna], dari bawah ke atas (dipakai juga potret HUD).
static func hero_layers(look: Dictionary) -> Array:
	var layers := [[HERO_BASE, Color.WHITE], [HERO_SKIN, Hero.color(look, "skin")],
		[HERO_PANTS, Hero.color(look, "pants")], [HERO_SHIRT, Hero.color(look, "shirt")]]
	if int(look.style) < HERO_HAIR.size(): layers.append([HERO_HAIR[int(look.style)], Hero.color(look, "hair")])
	return layers

# Penduduk (tools/make_villagers_doll.py): badan + lapisan baju yang diwarnai per profesi.
const VILLAGERS = [
	[preload("res://assets/sprites/chars/villager0_base.png"), preload("res://assets/sprites/chars/villager0_shirt.png")],
	[preload("res://assets/sprites/chars/villager1_base.png"), preload("res://assets/sprites/chars/villager1_shirt.png")]]
const GUARD = preload("res://assets/sprites/chars/guard.png")

# variant: nomor tetap per orang (genap = pria, ganjil = wanita).
static func villager(c: CanvasItem, p: Vector2, dir: int, f: int, shirt: Color, variant: int, s := 1.0) -> void:
	var layers: Array = VILLAGERS[posmod(variant, VILLAGERS.size())]
	shadow(c, p, 2.0 * s)
	character(c, layers[0], p, dir, f, s)
	character(c, layers[1], p, dir, f, s, shirt)

static func guard(c: CanvasItem, p: Vector2, dir: int, f: int) -> void:
	shadow(c, p, 2.0)
	character(c, GUARD, p, dir, f, 1.0)

# Rumah (tools/make_house.py): sel 96x96, titik (48,72) = posisi bangunan.
const HOUSE = preload("res://assets/sprites/house.png")

# Barak (tools/make_houses.py): ukuran sel dan titik sama dengan Rumah.
const BARRACKS := preload("res://assets/sprites/house_barracks.png")
# Bengkel / Workbench (tools/make_workshop.py): ukuran sel dan titik sama dengan Rumah.
const WORKSHOP := preload("res://assets/sprites/workshop.png")
# Menara (tools/make_towers.py): sel 96x128, titik (48,104).
const TOWER := preload("res://assets/sprites/tower.png")
const TOWER_ARCHER := preload("res://assets/sprites/tower_archer.png")
# Kandang (tools/make_pens.py): ukuran sel dan titik sama dengan Rumah.
const COOP := preload("res://assets/sprites/coop.png")
const COW_SHED := preload("res://assets/sprites/cow_shed.png")
# Pandai Besi dan Dapur (tools/make_stations.py): ukuran sel dan titik sama dengan Rumah.
const BLACKSMITH := preload("res://assets/sprites/blacksmith.png")
const KITCHEN := preload("res://assets/sprites/kitchen.png")
# Gudang (tools/make_warehouse.py): ukuran sel dan titik sama dengan Rumah.
const WAREHOUSE := preload("res://assets/sprites/warehouse.png")
const BIG := {"warehouse": WAREHOUSE, "house": HOUSE, "barracks": BARRACKS, "workbench": WORKSHOP,
	"chicken_coop": COOP, "cow_shed": COW_SHED,
	"tower": TOWER, "archer_tower": TOWER_ARCHER,
	"blacksmith": BLACKSMITH, "kitchen": KITCHEN}

static func prop(c: CanvasItem, id: String, p: Vector2, tint := Color.WHITE):
	if BIG.has(id):
		# Titik bangunan selalu 24 px art di atas tepi bawah sel.
		var cell: Vector2 = BIG[id].get_size()
		c.draw_texture_rect(BIG[id], Rect2(p - Vector2(cell.x, (cell.y - 24.0) * 2.0), cell * 2.0), false, tint)
		return
	_prop_cell(c, id, p, tint)

static func _prop_cell(c: CanvasItem, id: String, p: Vector2, tint: Color) -> void:
	var i := CELLS.find(id)
	c.draw_texture_rect_region(PROPS, Rect2(p - Vector2(32, 48), Vector2(64, 80)), Rect2((i % 6) * 32, (i / 6) * 40, 32, 40), tint)

static func nature(c: CanvasItem, id: String, p: Vector2, tint := Color.WHITE):
	var i := NATURE.find(id)
	c.draw_texture_rect_region(NATURE_SHEET, Rect2(p - Vector2(32, 48), Vector2(64, 80)), Rect2((i % 8) * 32, (i / 8) * 40, 32, 40), tint)

# Dasar batang: 26 px di bawah posisi pohon (Pohon Purba 30 px).
static func _tree_cells(c: CanvasItem, tex: Texture2D, cell: Vector2, row: int, base: Vector2, season: String) -> void:
	var at := Rect2(base - Vector2(cell.x, cell.y * 2 - 16), cell * 2)
	for col in [0, 1 + maxi(SEASONS.find(season), 0)]:
		c.draw_texture_rect_region(tex, at, Rect2(Vector2(col, row) * cell, cell))

# shape: Trees.shape(); stage: 0 bibit, 1 kecil, 2 sedang, 3 dewasa.
static func tree(c: CanvasItem, p: Vector2, shape: int, stage: int, season: String) -> void:
	if shape == 0 and stage >= 3: _tree_cells(c, TREE_RIMBUN, Vector2(64, 72), 0, p + Vector2(0, 26), season)
	else: _tree_cells(c, TREES_SHEET, Vector2(64, 72), TREE_ROWS[shape] + mini(stage, 3), p + Vector2(0, 26), season)

static func ancient_tree(c: CanvasItem, p: Vector2, stage: int, season: String) -> void:
	_tree_cells(c, TREE_PURBA, Vector2(80, 88), mini(stage, 3), p + Vector2(0, 30), season)

# Semak (tools/make_bush.py): 3 variasi tetap per posisi; dasar 18 px di bawah posisi.
const BUSH_SHEET = preload("res://assets/sprites/bush.png")

static func bush(c: CanvasItem, p: Vector2, season: String) -> void:
	var cell := Vector2(40, 36)
	var from := Vector2(maxi(SEASONS.find(season), 0), absi(hash(Vector2i(p))) % 3) * cell
	c.draw_texture_rect_region(BUSH_SHEET, Rect2(p - Vector2(40, 42), cell * 2), Rect2(from, cell))

# Tanaman ladang (tools/make_crops.py): sel 32x40, titik (16,24) = posisi petak.
# Kolom = tahap + 3 * variasi (tetap per posisi), baris = CROP_ROWS.
const CROP_SHEET = preload("res://assets/sprites/crops.png")
const CROP_ROWS = ["carrot", "potato", "wheat", "tomato", "corn"]

static func crop(c: CanvasItem, id: String, stage: int, p: Vector2) -> void:
	var row := CROP_ROWS.find(id)
	if row < 0: return
	var col := stage + 3 * (absi(hash(Vector2i(p))) % 2)
	var cell := Vector2(32, 40)
	c.draw_texture_rect_region(CROP_SHEET, Rect2(p - Vector2(32, 48), cell * 2), Rect2(Vector2(col, row) * cell, cell))

# Monster yang sudah digambar ulang (make_goblin.py, make_monsters_hd.py): sel besar, 1 piksel = 1 px dunia.
# Titik tengah sel = posisi. Jenis lain masih sel 32x32 yang diperbesar.
const MONSTER_HD := {"goblin": Vector2(60, 60), "wolf": Vector2(60, 60), "skeleton": Vector2(60, 60), "orc": Vector2(96, 96),
	"slime": Vector2(60, 60), "spider": Vector2(60, 60), "bat": Vector2(60, 60),
	"stone_golem": Vector2(96, 96), "crystal_golem": Vector2(160, 160), "rift_lord": Vector2(192, 192)}

static func monster(c: CanvasItem, kind: String, size: float, dir: int, f: int, tint := Color.WHITE):
	if MONSTER_HD.has(kind):
		frame(c, monster_texture(kind), Vector2.ZERO, dir, f, MONSTER_HD[kind], 1.0, tint)
		return
	frame(c, monster_texture(kind), Vector2.ZERO, dir, f, Vector2(32, 32), maxf(1.75, size * 2.8 / 20.0), tint)
