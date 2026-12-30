extends RefCounted
# Gambar bangunan pertahanan, kerusakan, puing, dan penanda arah raid.
const Raid = preload("res://scripts/defense/raid.gd")
const BuildingSystem = preload("res://scripts/building_system.gd")

const WALL_WOOD = preload("res://assets/sprites/wall_wood.png")
const WALL_STONE = preload("res://assets/sprites/wall_stone.png")
const GATE = preload("res://assets/sprites/gate.png")

static func _box(w, p: Vector2, size: Vector2, c: Color) -> void:
	w.draw_rect(Rect2(p - size / 2, size), c)

# Baris from..to (koordinat alas, pusat tanah 12,20), diperbesar 2x.
# Sel 24x40: 8 baris teratas untuk tiang/gerigi, ikut digambar bila from == 0.
static func wall_piece(w, t: Dictionary, p: Vector2, mask: int, from: int, to: int) -> void:
	var tex: Texture2D = WALL_STONE if t.k == "stone_wall" else WALL_WOOD
	var top := 0 if from == 0 else from + 8
	var rows := to + 8 - top
	w.draw_texture_rect_region(tex, Rect2(p + Vector2(-24, -56 + top * 2), Vector2(48, rows * 2)),
		Rect2(mask * 24, top, 24, rows))
	if from == 0: damage_cracks(w, t, p)

# Sel 24x40 (pusat tanah 12,26).
static func gate_piece(w, t: Dictionary, p: Vector2, open: bool, from: int, to: int) -> void:
	var i := (2 if int(t.get("rotation", 0)) % 2 == 1 else 0) + (1 if open else 0)
	w.draw_texture_rect_region(GATE, Rect2(p + Vector2(-24, -52 + from * 2), Vector2(48, (to - from) * 2)),
		Rect2(i * 24, from, 24, to - from))
	if from == 0: damage_cracks(w, t, p)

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
