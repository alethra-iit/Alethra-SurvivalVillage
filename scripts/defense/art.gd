extends RefCounted
# Gambar bangunan pertahanan, kerusakan, puing, dan penanda arah raid.
const Raid = preload("res://scripts/defense/raid.gd")
const BuildingSystem = preload("res://scripts/building_system.gd")
const Calendar = preload("res://scripts/time/calendar.gd")
const Village = preload("res://scripts/village_system.gd")

const WALL_WOOD = preload("res://assets/sprites/wall_wood.png")
const WALL_STONE = preload("res://assets/sprites/wall_stone.png")
const GATE = preload("res://assets/sprites/gate.png")
const FOOT_GRASS = preload("res://assets/sprites/fence_foot.png")
const VILLAGE_GATE = preload("res://assets/sprites/village_gate.png")

static func _box(w, p: Vector2, size: Vector2, c: Color) -> void:
	w.draw_rect(Rect2(p - size / 2, size), c)

# Baris from..to (koordinat alas, pusat tanah 12,20), diperbesar 2x.
# Baris di atas alas untuk tiang/gerigi, ikut digambar bila from == 0.
# Sel tembok batu dan pagar kayu 24x48 (16 baris atas).
static func wall_piece(w, t: Dictionary, p: Vector2, mask: int, from: int, to: int, fade := Color.WHITE) -> void:
	var tex: Texture2D = WALL_STONE if t.k == "stone_wall" else WALL_WOOD
	var pad := tex.get_height() - 32
	var top := 0 if from == 0 else from + pad
	var rows := to + pad - top
	w.draw_texture_rect_region(tex, Rect2(p + Vector2(-24, -56 - (pad - 8) * 2 + top * 2), Vector2(48, rows * 2)),
		Rect2(mask * 24, top, 24, rows), fade)
	# Digambar bersama potongan paling bawah, jadi selalu di depan pangkal tiang.
	if to >= 32:  # baris 0..2 kaki pagar kayu, 4..6 kaki tembok batu
		var row := posmod(int(p.x + p.y) / 48, 3) + (4 if t.k == "stone_wall" else 0)
		_foot_grass(w, p, Vector2(-24, -72), mask % 16, row, fade)
	if from == 0: damage_cracks(w, t, p)

# Garis tepi untuk ujung mendatar tembok batu yang tidak tersambung apa pun.
# Sisi yang bergerigi di ujung petak (timur, atau barat bila cermin) lebih tinggi.
static func stone_ends(w, p: Vector2, mask: int, links: int, mirror := false) -> void:
	for side in [[8, -24.0, mirror], [2, 22.0, not mirror]]:  # bit W, bit E
		var top := -36.0 if side[2] else -30.0
		if mask & side[0] and not links & side[0]: w.draw_rect(Rect2(p + Vector2(side[1], top), Vector2(2, 12.0 - top)), Color("20140a"))

# Sel 48x72, titik tanah (24,52); lihat tools/make_village_gate.py.
static func village_gate(w, p: Vector2, cell: int) -> void:
	w.draw_texture_rect_region(VILLAGE_GATE, Rect2(p - Vector2(48, 104), Vector2(96, 144)), Rect2(cell * 48, 0, 48, 72))

# Sel 24x48: 8 baris atas untuk tiang tinggi, lalu 40 baris (pusat tanah 12,26).
static func gate_piece(w, t: Dictionary, p: Vector2, open: bool, from: int, to: int, fade := Color.WHITE) -> void:
	var i := (2 if int(t.get("rotation", 0)) % 2 == 1 else 0) + (1 if open else 0)
	var top := 0 if from == 0 else from + 8
	var rows := to + 8 - top
	w.draw_texture_rect_region(GATE, Rect2(p + Vector2(-24, -68 + top * 2), Vector2(48, rows * 2)),
		Rect2(i * 24, top, 24, rows), fade)
	if to >= 40: _foot_grass(w, p, Vector2(-24, -68), i, 3, fade)
	if from == 0: damage_cracks(w, t, p)

# Rumput abu-abu dikalikan warna tanah di situ (alun-alun atau luar), ikut musim.
static func _foot_grass(w, p: Vector2, offset: Vector2, column: int, row: int, fade := Color.WHITE) -> void:
	var season: Dictionary = Calendar.season()
	var inside := maxf(absf(p.x), absf(p.y)) < Village.build_half()
	var c := Color(str(season.plaza if inside else season.ground))
	var tint := Color(minf(c.r * 1.11, 1.0), minf(c.g * 1.11, 1.0), minf(c.b * 1.11, 1.0))
	w.draw_texture_rect_region(FOOT_GRASS, Rect2(p + offset, Vector2(48, 96)),
		Rect2(column * 24, row * 48, 24, 48), tint * fade)

static func _ratio(t: Dictionary) -> float:
	return clampf(float(t.hp) / BuildingSystem.max_hp(t), 0.0, 1.0)

static func damage_cracks(w, t: Dictionary, p: Vector2) -> void:
	if _ratio(t) >= 0.5: return
	w.draw_polyline([p + Vector2(-8, -10), p + Vector2(-1, -2), p + Vector2(-6, 4), p + Vector2(2, 11)], Color("201810"), 2)
	w.draw_polyline([p + Vector2(10, -6), p + Vector2(5, 0), p + Vector2(11, 7)], Color("201810"), 2)

static func damage_bar(w, t: Dictionary, p: Vector2) -> void:
	var ratio := _ratio(t)
	if ratio >= 1.0: return
	_box(w, p + Vector2(0, 28), Vector2(34, 5), Color(0, 0, 0, 0.6))
	w.draw_rect(Rect2(p + Vector2(-16, 26.5), Vector2(32.0 * ratio, 3)), Color("e04a3a").lerp(Color("5fd17a"), ratio))

# Tanda arah datangnya monster di tepi desa.
static func raid_marker(w) -> void:
	if Raid.phase() == "none": return
	var dir := Vector2.from_angle(float(Game.s.raid.dir))
	for k in 3:
		var at := dir * (300.0 + 45.0 * k)
		w.draw_polyline([at + dir.rotated(PI / 2) * 16 + dir * 14, at, at - dir.rotated(PI / 2) * 16 + dir * 14], Color(1, 0.3, 0.2, 0.75), 5)
