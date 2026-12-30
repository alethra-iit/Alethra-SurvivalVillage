extends RefCounted
# Menggambar sprite pixel art. Arah: 0=timur, 2=selatan, 6=utara (8 arah).
const HB = preload("res://assets/sprites/human_base.png")
const HS = preload("res://assets/sprites/human_shirt.png")
const HH = preload("res://assets/sprites/human_hat.png")
const PROPS = preload("res://assets/sprites/props.png")
const CELLS = ["trunk","leaf","rock","bush","herb","ore","speck","crystal","moonflower","ancient_tree","house","workbench","blacksmith","tower","kitchen","warehouse","chicken_coop","cow_shed"]
const NATURE_SHEET = preload("res://assets/sprites/nature.png")
# Urutan sel nature.png (tools/make_nature.py). Tanaman ladang: <jenis>_<tahap 0-2>.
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
	if not looks.has(id): looks[id] = load("res://assets/sprites/npc_%s.png" % id)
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

# Manusia: sel 32x32, 8 frame jalan, kaki di baris 26 (tools/make_humans.py).
const HUMAN_FRAMES := 8

static func walk(key, at: Vector2) -> Array: return motion(key, at, HUMAN_FRAMES, 85)

# k = skala dunia karakter; dipakai juga untuk lapisan tambahan (ciri NPC).
static func person(c: CanvasItem, tex: Texture2D, p: Vector2, dir: int, f: int, k: float, tint := Color.WHITE) -> void:
	frame(c, tex, p + Vector2(0, -3.75) * k, dir, f, Vector2(32, 32), k * 0.875, tint)

static func human(c: CanvasItem, p: Vector2, dir: int, f: int, shirt: Color, hat = null, k := 2.0, grounded := true):
	if grounded: shadow(c, p, k, shirt.a)
	person(c, HB, p, dir, f, k, Color(1, 1, 1, shirt.a))
	person(c, HS, p, dir, f, k, shirt)
	if hat != null: person(c, HH, p, dir, f, k, hat)

static func prop(c: CanvasItem, id: String, p: Vector2, tint := Color.WHITE):
	var i := CELLS.find(id)
	c.draw_texture_rect_region(PROPS, Rect2(p - Vector2(32, 48), Vector2(64, 80)), Rect2((i % 6) * 32, (i / 6) * 40, 32, 40), tint)

static func nature(c: CanvasItem, id: String, p: Vector2, tint := Color.WHITE):
	var i := NATURE.find(id)
	c.draw_texture_rect_region(NATURE_SHEET, Rect2(p - Vector2(32, 48), Vector2(64, 80)), Rect2((i % 8) * 32, (i / 8) * 40, 32, 40), tint)

static func monster(c: CanvasItem, kind: String, size: float, dir: int, f: int, tint := Color.WHITE):
	frame(c, monster_texture(kind), Vector2.ZERO, dir, f, Vector2(32, 32), maxf(1.75, size * 2.8 / 20.0), tint)
