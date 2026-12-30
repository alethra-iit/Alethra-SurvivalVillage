extends RefCounted
# Gambar wilayah di luar desa, pintu keluar, dan tali pancing.
const Areas = preload("res://scripts/areas/areas.gd")
const TownArt = preload("res://scripts/diplomacy/art.gd")

static func paint_exits(w: Node2D) -> void:
	for e in Areas.data().exits:
		if not Areas.Arc.exit_open(e): continue
		var r := Areas.rect(e.rect)
		var cave: bool = e.to in ["cave", "rift"]
		w.draw_rect(r, Color(0.05, 0.03, 0.08, 0.95) if cave else Color(0.82, 0.68, 0.42, 0.75))
		var c := r.get_center()
		# Tulisan digeser ke arah dalam wilayah agar tidak terpotong kamera.
		var inward := Vector2.ZERO
		if r.size.x > r.size.y: inward = Vector2(0, 52 if c.y < 0 else -40)
		else: inward = Vector2(95 if c.x < 0 else -95, 0)
		w.draw_string(ThemeDB.fallback_font, c + inward + Vector2(-70, 5), "Ke %s" % Game.areas[e.to].name,
			HORIZONTAL_ALIGNMENT_CENTER, 140, 16, Color("fff1c0"))

static func paint(w: Node2D, node_painter: Callable) -> void:
	var d := Areas.data()
	var half := Areas.half()
	w.draw_rect(Rect2(-half - Vector2(400, 300), half * 2 + Vector2(800, 600)), Color("101418"))
	w.draw_rect(Rect2(-half, half * 2), Color(str(d.ground)))
	_speckles(w, half, Color(str(d.ground)).darkened(0.18))
	if d.has("water"):
		var a: Array = d.water
		_ellipse(w, Vector2(a[0], a[1]), Vector2(a[2] + 24, a[3] + 24), Color("c8b47a"))
		_ellipse(w, Vector2(a[0], a[1]), Vector2(a[2], a[3]), Color("2f6fb0"))
		_ellipse(w, Vector2(a[0], a[1]), Vector2(a[2] * 0.62, a[3] * 0.62), Color("275f9c"))
		for i in 14:
			var p := Vector2(a[0], a[1]) + Vector2.from_angle(i * 2.4) * Vector2(a[2], a[3]) * (0.25 + 0.05 * (i % 12))
			w.draw_line(p - Vector2(14, 0), p + Vector2(14, 0), Color(1, 1, 1, 0.22), 2)
	for wall in d.get("walls", []):
		var p := Vector2(wall[0], wall[1])
		w.draw_circle(p, float(wall[2]), Color("24202a") if d.get("indoor", false) else Color("575248"))
		w.draw_circle(p + Vector2(-8, -10), float(wall[2]) * 0.72, Color("35303d") if d.get("indoor", false) else Color("6c665a"))
	if d.has("boss"):
		var at := Vector2(d.boss.x, d.boss.y)
		w.draw_arc(at, float(d.boss.arena), 0, TAU, 64, Color("7fd8ff", 0.45), 4)
		for i in 8:
			var p := at + Vector2.from_angle(i * TAU / 8) * float(d.boss.arena)
			w.draw_colored_polygon([p + Vector2(-9, 8), p + Vector2(0, -20), p + Vector2(9, 8)], Color("7fd8ff"))
	if d.has("settlement"): TownArt.paint(w, d.settlement)
	paint_exits(w)
	for t in Areas.things():
		node_painter.call(w, t.k, Vector2(t.x, t.y))

static func _ellipse(w: Node2D, c: Vector2, r: Vector2, col: Color) -> void:
	var points := PackedVector2Array()
	for i in 48: points.append(c + Vector2.from_angle(i * TAU / 48) * r)
	w.draw_colored_polygon(points, col)

# Bintik tanah agar gerakan terlihat.
static func _speckles(w: Node2D, half: Vector2, col: Color) -> void:
	for i in 220:
		var p := Vector2(fposmod(i * 367.0, half.x * 2), fposmod(i * 211.0 + i * i * 7.0, half.y * 2)) - half
		w.draw_circle(p, 3.0 + i % 3, col)

static func fishing_line(w: Node2D) -> void:
	var main = w.get_parent()
	var f = main.fishing
	if f.state == "": return
	var from: Vector2 = main.player.position + Vector2(0, -12)
	var bob: Vector2 = f.bobber
	var bite: bool = f.state == "bite"
	if bite: bob += Vector2(0, 5)
	w.draw_line(from, bob, Color(1, 1, 1, 0.8), 1.5)
	w.draw_circle(bob, 6, Color("e8483c"))
	w.draw_circle(bob + Vector2(0, -3), 3, Color.WHITE)
	if bite:
		var p: Vector2 = main.player.position + Vector2(0, -42)
		w.draw_circle(p, 14, Color("ffd94a"))
		w.draw_string(ThemeDB.fallback_font, p + Vector2(-10, 8), "!", HORIZONTAL_ALIGNMENT_CENTER, 20, 22, Color.BLACK)
