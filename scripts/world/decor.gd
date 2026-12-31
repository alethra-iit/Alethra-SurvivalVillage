extends RefCounted
# Peti, tong, dan lapak pasar hiasan di Desa (Tahap 4C). Bukan bangunan: tidak masuk save,
# tidak bisa diserang atau dipindah. Posisinya tetap dan dipilih di luar jalan, jadwal NPC,
# dan pos penjaga. Alasnya padat (pemain, warga, monster darat). Benda yang berdekatan
# dengan bangunan, ladang, sumber daya, atau bibit disembunyikan, jadi aturan membangun tetap.
# Gambar: tools/make_market.py. Cek dengan tests/smoke_market.tscn.
const Solid = preload("res://scripts/world/solid.gd")
const Areas = preload("res://scripts/areas/areas.gd")
const Lots = preload("res://scripts/world/lots.gd")
const PROPS = preload("res://assets/sprites/market_props.png")
const STALLS = preload("res://assets/sprites/market_stall.png")

# foot = ukuran alas (berpusat di "at"); art = luas gambar relatif terhadap "at".
const KINDS := {
	"barrel": {"cell": 0, "foot": Vector2(28, 14), "art": Rect2(-16, -30, 34, 40)},
	"crate": {"cell": 1, "foot": Vector2(32, 14), "art": Rect2(-18, -30, 38, 40)},
	"fruit": {"cell": 2, "foot": Vector2(32, 14), "art": Rect2(-18, -20, 38, 30)},
	"stack": {"cell": 4, "foot": Vector2(48, 16), "art": Rect2(-28, -56, 58, 68)},
	"stall_veg": {"stall": 0, "foot": Vector2(64, 16), "art": Rect2(-54, -98, 108, 108)},
	"stall_bread": {"stall": 1, "foot": Vector2(64, 16), "art": Rect2(-54, -98, 108, 108)},
}
const PIECES := [
	# Pasar di timur desa; lapak sayur tepat di depan tempat Bu Ratna berdagang.
	{"k": "stall_veg", "at": Vector2(82, 84)},
	{"k": "stack", "at": Vector2(150, 82)},
	{"k": "stall_bread", "at": Vector2(232, 164)},
	{"k": "fruit", "at": Vector2(284, 164)},
	{"k": "crate", "at": Vector2(172, 196)},
	{"k": "barrel", "at": Vector2(206, 200)},
	# Timur laut: bekal pandai besi.
	{"k": "barrel", "at": Vector2(238, -100)},
	{"k": "crate", "at": Vector2(270, -100)},
	# Barat laut (peti desa sekarang bangunan: chest.gd).
	{"k": "barrel", "at": Vector2(-276, -148)},
	# Barat daya: hasil panen.
	{"k": "stack", "at": Vector2(-138, 130)},
	{"k": "fruit", "at": Vector2(-96, 134)},
]
const REACH := 340.0  # semua alas berada di dalam kotak ini

static func rect(piece: Dictionary) -> Rect2:
	var size: Vector2 = KINDS[piece.k].foot
	return Rect2(piece.at - size / 2.0, size)

static func art(piece: Dictionary) -> Rect2:
	var a: Rect2 = KINDS[piece.k].art
	return Rect2(piece.at + a.position, a.size)

# false bila ada benda (atau bibit) terlalu dekat: celah ke alasnya minimal 24 px,
# dan bangunan/ladang tidak boleh tertutup gambarnya.
static func shown(piece: Dictionary) -> bool:
	var near := rect(piece).grow(24)
	var picture := art(piece)
	for list in [Game.s.things, Game.s.depleted]:
		for t in list:
			var at := Vector2(t.x, t.y)
			if absf(at.x - piece.at.x) > 200.0 or absf(at.y - piece.at.y) > 240.0: continue
			var taken: Rect2
			if Lots.big(t.k): taken = Lots.art(at, t.k).merge(Lots.lot(at, t.k))
			elif Game.resources.has(t.k):
				var foot: Rect2 = Solid.FOOT.get(t.k, Solid.DEFAULT)
				taken = Rect2(foot.position + at, foot.size)
			else: taken = Rect2(at - Vector2(24, 24), Vector2(48, 48))
			if taken.intersects(near): return false
			if not Game.resources.has(t.k) and taken.intersects(picture): return false
	return true

# Benda yang sedang berdiri. Hanya ada di Desa.
static func standing() -> Array:
	if Areas.away(): return []
	return PIECES.filter(shown)

static func touching(area: Rect2) -> Array:
	# Tolak cepat: dipanggil tiap frame oleh pemain dan monster.
	if Areas.away() or not Rect2(-REACH, -REACH, REACH * 2, REACH * 2).intersects(area): return []
	return PIECES.filter(func(p): return rect(p).intersects(area) and shown(p))

static func hits(area: Rect2) -> bool:
	return not touching(area).is_empty()

# Menabrak benda yang belum ditempati di "here" (yang telanjur di dalam bisa keluar).
static func bumps(here: Rect2, there: Rect2) -> bool:
	return touching(there).any(func(p): return not rect(p).intersects(here))

static func paint(c: CanvasItem, piece: Dictionary) -> void:
	var kind: Dictionary = KINDS[piece.k]
	var at: Vector2 = piece.at
	if kind.has("stall"):
		c.draw_texture_rect_region(STALLS, Rect2(at + Vector2(-56, -104), Vector2(112, 120)),
			Rect2(int(kind.stall) * 56, 0, 56, 60))
	else:
		c.draw_texture_rect_region(PROPS, Rect2(at + Vector2(-32, kind.foot.y / 2.0 - 72.0), Vector2(64, 80)),
			Rect2(int(kind.cell) * 32, 0, 32, 40))
