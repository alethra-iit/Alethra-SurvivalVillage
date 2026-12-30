extends RefCounted
# Menggambar sprite pixel art. Arah: 0=timur, 2=selatan, 6=utara (8 arah).
const HB = preload("res://assets/sprites/human_base.png")
const HS = preload("res://assets/sprites/human_shirt.png")
const HH = preload("res://assets/sprites/human_hat.png")
const PROPS = preload("res://assets/sprites/props.png")
const CELLS = ["trunk","leaf","rock","bush","herb","ore","speck","crystal","moonflower","ancient_tree","house","workbench","blacksmith","tower","kitchen","warehouse","chicken_coop","cow_shed"]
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
static func motion(key, at: Vector2) -> Array:
	var now := Time.get_ticks_msec()
	var e: Array = last.get(key, [at, 2, -1000])
	var move: Vector2 = at - e[0]
	if move.length() > 0.05 and move.length() < 60: e = [at, dir_of(move), now]
	else: e[0] = at
	last[key] = e
	return [e[1], int(now / 140) % 4 if now - e[2] < 150 else 0]

static func frame(c: CanvasItem, tex: Texture2D, p: Vector2, dir: int, f: int, size: Vector2, k: float, tint := Color.WHITE):
	c.draw_texture_rect_region(tex, Rect2(p - size * k / 2, size * k), Rect2(Vector2(f, dir) * size, size), tint)

static func human(c: CanvasItem, p: Vector2, dir: int, f: int, shirt: Color, hat = null, k := 2.0):
	var at := p + Vector2(0, -3) * k
	frame(c, HB, at, dir, f, Vector2(16, 20), k, Color(1, 1, 1, shirt.a))
	frame(c, HS, at, dir, f, Vector2(16, 20), k, shirt)
	if hat != null: frame(c, HH, at, dir, f, Vector2(16, 20), k, hat)

static func prop(c: CanvasItem, id: String, p: Vector2, tint := Color.WHITE):
	var i := CELLS.find(id)
	c.draw_texture_rect_region(PROPS, Rect2(p - Vector2(32, 48), Vector2(64, 80)), Rect2((i % 6) * 32, (i / 6) * 40, 32, 40), tint)

static func monster(c: CanvasItem, kind: String, size: float, dir: int, f: int, tint := Color.WHITE):
	frame(c, monster_texture(kind), Vector2.ZERO, dir, f, Vector2(24, 24), maxf(1.75, size * 2.8 / 20.0), tint)
