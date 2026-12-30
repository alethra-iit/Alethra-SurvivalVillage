extends RefCounted
# Gambar bangunan pertahanan, kerusakan, puing, dan penanda arah raid.
const Raid = preload("res://scripts/defense/raid.gd")
const BuildingSystem = preload("res://scripts/building_system.gd")

static func _box(w, p: Vector2, size: Vector2, c: Color) -> void:
	w.draw_rect(Rect2(p - size / 2, size), c)

# Ukuran segmen tembok mengikuti rotasi (90/270 derajat = tegak).
static func _span(t: Dictionary, long: float, thick: float) -> Vector2:
	return Vector2(thick, long) if int(t.get("rotation", 0)) % 2 == 1 else Vector2(long, thick)

static func wall(w, t: Dictionary, p: Vector2) -> void:
	_box(w, p, _span(t, 48, 22), Color("8a6236"))

static func stone_wall(w, t: Dictionary, p: Vector2) -> void:
	var size := _span(t, 48, 26)
	_box(w, p, size, Color("8d8d96"))
	var along := Vector2(1, 0) if size.x > size.y else Vector2(0, 1)
	var across := Vector2(along.y, along.x)
	w.draw_line(p - along * 24, p + along * 24, Color("5f5f68"), 2)
	for k in [-12, 12]:
		w.draw_line(p + along * k - across * 13, p + along * k, Color("5f5f68"), 2)
		w.draw_line(p + along * (k + 10), p + along * (k + 10) + across * 13, Color("5f5f68"), 2)

static func gate(w, t: Dictionary, p: Vector2, open: bool) -> void:
	var vertical := int(t.get("rotation", 0)) % 2 == 1
	var along := Vector2(0, 1) if vertical else Vector2(1, 0)
	for side in [-1, 1]:
		_box(w, p + along * 20.0 * side, Vector2(12, 34), Color("6d6a63"))
	if open:
		for side in [-1, 1]:
			_box(w, p + along * 13.0 * side, _span(t, 5, 22), Color("a9713f"))
	else:
		_box(w, p, _span(t, 30, 18), Color("a9713f"))
		w.draw_line(p - along * 14, p + along * 14, Color("3a3633"), 2)

static func archer_tower(w, p: Vector2) -> void:
	for x in [-12, 12]: w.draw_line(p + Vector2(x, 22), p + Vector2(x * 0.6, -14), Color("7a5230"), 4)
	w.draw_line(p + Vector2(-12, 8), p + Vector2(10, -6), Color("7a5230"), 2)
	_box(w, p + Vector2(0, -18), Vector2(36, 10), Color("a9713f"))
	w.draw_circle(p + Vector2(0, -32), 5, Color("e9bd8c"))
	_box(w, p + Vector2(0, -25), Vector2(9, 8), Color("2f7a3a"))
	w.draw_arc(p + Vector2(5, -28), 8, -1.2, 1.2, 8, Color("d8c39a"), 2)

static func ruin(w, p: Vector2) -> void:
	for row in [[-14, 6, 14, 8], [2, 2, 18, 10], [-4, 12, 12, 7], [14, 11, 9, 6]]:
		_box(w, p + Vector2(row[0], row[1]), Vector2(row[2], row[3]), Color("5a544d"))
	w.draw_line(p + Vector2(-18, 14), p + Vector2(8, -8), Color("4a3527"), 4)
	w.draw_string(ThemeDB.fallback_font, p + Vector2(-30, -14), "PUING", HORIZONTAL_ALIGNMENT_CENTER, 60, 10, Color("ffb0a0"))

static func damage(w, t: Dictionary, p: Vector2) -> void:
	var full := BuildingSystem.max_hp(t)
	var ratio := clampf(float(t.hp) / full, 0.0, 1.0)
	if ratio >= 1.0: return
	if ratio < 0.5:
		w.draw_polyline([p + Vector2(-8, -10), p + Vector2(-1, -2), p + Vector2(-6, 4), p + Vector2(2, 11)], Color("201810"), 2)
		w.draw_polyline([p + Vector2(10, -6), p + Vector2(5, 0), p + Vector2(11, 7)], Color("201810"), 2)
	_box(w, p + Vector2(0, 28), Vector2(34, 5), Color(0, 0, 0, 0.6))
	w.draw_rect(Rect2(p + Vector2(-16, 26.5), Vector2(32.0 * ratio, 3)), Color("e04a3a").lerp(Color("5fd17a"), ratio))

# Tanda arah datangnya monster di tepi desa.
static func raid_marker(w) -> void:
	if Raid.phase() == "none": return
	var dir := Vector2.from_angle(float(Game.s.raid.dir))
	for k in 3:
		var at := dir * (300.0 + 45.0 * k)
		w.draw_polyline([at + dir.rotated(PI / 2) * 16 + dir * 14, at, at - dir.rotated(PI / 2) * 16 + dir * 14], Color(1, 0.3, 0.2, 0.75), 5)
