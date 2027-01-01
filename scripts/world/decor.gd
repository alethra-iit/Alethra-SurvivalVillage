extends RefCounted
# Hiasan (peti, tong, lapak, panji, patung, kincir, obor). Sekarang bangunan biasa dengan
# id "deco_<jenis>" (data/buildings.json): bisa dibangun, dipindah, dan dibongkar.
# PIECES = tata letak awal desa. Gambar: tools/make_market.py, make_monuments.py, make_mill.py.
const Lots = preload("res://scripts/world/lots.gd")
const PROPS = preload("res://assets/sprites/market_props.png")
const STALLS = preload("res://assets/sprites/market_stall.png")
const BANNERS := preload("res://assets/sprites/banner.png")
const STATUES := preload("res://assets/sprites/statue.png")
const MILL := preload("res://assets/sprites/mill.png")
const TORCH := preload("res://assets/sprites/torch.png")

# foot = ukuran alas (berpusat di "at"); art = luas gambar relatif terhadap "at".
const KINDS := {
	"barrel": {"cell": 0, "foot": Vector2(28, 14), "art": Rect2(-16, -30, 34, 40)},
	"crate": {"cell": 1, "foot": Vector2(32, 14), "art": Rect2(-18, -30, 38, 40)},
	"fruit": {"cell": 2, "foot": Vector2(32, 14), "art": Rect2(-18, -20, 38, 30)},
	"flag_red": {"flag": 0, "foot": Vector2(20, 10), "art": Rect2(-20, -108, 42, 118)},
	"flag_blue": {"flag": 1, "foot": Vector2(20, 10), "art": Rect2(-20, -108, 42, 118)},
	"guardian": {"statue": 0, "foot": Vector2(60, 20), "art": Rect2(-40, -124, 84, 140)},
	"rooster": {"statue": 1, "foot": Vector2(36, 16), "art": Rect2(-24, -76, 52, 90)},
	"mill": {"mill": true, "foot": Vector2(176, 36), "art": Rect2(-94, -148, 190, 170)},
	"torch": {"torch": true, "foot": Vector2(14, 8), "art": Rect2(-14, -68, 30, 78)},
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
	# Tahap 4D. Patung Penjaga Desa di barat laut api unggun.
	{"k": "guardian", "at": Vector2(-112, -224)},
	# Panji merah mengapit jalan utara dan patung; panji biru di jalan barat.
	{"k": "flag_red", "at": Vector2(-70, -282)},
	{"k": "flag_red", "at": Vector2(82, -276)},
	{"k": "flag_red", "at": Vector2(-192, -232)},
	{"k": "flag_blue", "at": Vector2(-304, -54)},
	{"k": "flag_blue", "at": Vector2(-236, 72)},
	# Sepasang ayam jago batu di jalan selatan.
	{"k": "rooster", "at": Vector2(-76, 254)},
	{"k": "rooster", "at": Vector2(84, 254)},
	# Tahap 4E. Kincir air berkolam di timur laut; obor di patung, jalan selatan, dan pasar.
	{"k": "mill", "at": Vector2(224, -206)},
	{"k": "torch", "at": Vector2(-166, -206)},
	{"k": "torch", "at": Vector2(-60, -212)},
	{"k": "torch", "at": Vector2(108, -204)},
	{"k": "torch", "at": Vector2(-70, 192)},
	{"k": "torch", "at": Vector2(74, 192)},
	{"k": "torch", "at": Vector2(126, 198)},
]
const PREFIX := "deco_"

static func is_deco(id: String) -> bool:
	return id.begins_with(PREFIX)

static func piece(id: String, at: Vector2) -> Dictionary:
	return {"k": id.trim_prefix(PREFIX), "at": at}

static func art(id: String, at: Vector2) -> Rect2:
	var a: Rect2 = KINDS[id.trim_prefix(PREFIX)].art
	return Rect2(at + a.position, a.size)

# Hiasan awal desa sebagai bangunan. Dilewati bila tempatnya sudah terisi.
static func add_village(things: Array, waiting: Array) -> void:
	var taken := (things + waiting).map(func(t): return Lots.ground(t))
	for p in PIECES:
		var id: String = PREFIX + p.k
		var t := {"k":id, "x":p.at.x, "y":p.at.y, "hp":int(Game.buildings[id].hp), "g":-1.0, "level":1,
			"paid":{}, "rotation":0, "under_construction":false, "construction_left":0.0}
		var ground: Rect2 = Lots.ground(t).grow(2)
		if not taken.any(func(r): return r.intersects(ground)): things.append(t)

static func paint(c: CanvasItem, piece: Dictionary) -> void:
	var kind: Dictionary = KINDS[piece.k]
	var at: Vector2 = piece.at
	if kind.has("mill"):
		c.draw_texture_rect_region(MILL, Rect2(at + Vector2(-96, kind.foot.y / 2.0 - 168.0), Vector2(192, 176)),
			Rect2(int(Time.get_ticks_msec() / 160) % 4 * 96, 0, 96, 88))
	elif kind.has("torch"):
		# Hanya api bergerak; efek cahaya dibuat di Tahap 7A.
		var flame := (int(Time.get_ticks_msec() / 130) + int(absf(at.x + at.y)) / 8) % 4
		c.draw_texture_rect_region(TORCH, Rect2(at + Vector2(-16, kind.foot.y / 2.0 - 72.0), Vector2(32, 80)),
			Rect2(flame * 16, 0, 16, 40))
	elif kind.has("flag"):
		# Kibaran 4 frame; tiap panji mulai dari frame berbeda.
		var frame := (int(Time.get_ticks_msec() / 180) + int(absf(at.x + at.y)) / 16) % 4
		c.draw_texture_rect_region(BANNERS, Rect2(at + Vector2(-32, kind.foot.y / 2.0 - 120.0), Vector2(64, 128)),
			Rect2(frame * 32, int(kind.flag) * 64, 32, 64))
	elif kind.has("statue"):
		c.draw_texture_rect_region(STATUES, Rect2(at + Vector2(-48, kind.foot.y / 2.0 - 136.0), Vector2(96, 144)),
			Rect2(int(kind.statue) * 48, 0, 48, 72))
	elif kind.has("stall"):
		c.draw_texture_rect_region(STALLS, Rect2(at + Vector2(-56, -104), Vector2(112, 120)),
			Rect2(int(kind.stall) * 56, 0, 56, 60))
	else:
		c.draw_texture_rect_region(PROPS, Rect2(at + Vector2(-32, kind.foot.y / 2.0 - 72.0), Vector2(64, 80)),
			Rect2(int(kind.cell) * 32, 0, 32, 40))
