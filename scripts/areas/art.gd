extends RefCounted
# Gambar wilayah di luar desa, pintu keluar, dan tali pancing.
const Areas = preload("res://scripts/areas/areas.gd")
const Ground = preload("res://scripts/world/ground.gd")

static func paint_exits(w: Node2D) -> void:
	for e in Areas.data().exits:
		if not Areas.Arc.exit_open(e): continue
		var r := Areas.rect(e.rect)
		var c := r.get_center()
		if e.to in ["cave", "rift"]:  # mulut gua di ujung jalan
			Ground.ellipse(w, c, Vector2(62, 40), Ground.ROCK, Color("5a5260"))
			Ground.ellipse(w, c, Vector2(46, 28), Ground.ROCK, Color("120d18"))
		# Papan digeser ke arah dalam wilayah agar tidak terpotong kamera.
		var inward := Vector2.ZERO
		if r.size.x > r.size.y: inward = Vector2(0, 62 if c.y < 0 else -50)
		else: inward = Vector2(95 if c.x < 0 else -95, -56)
		Ground.sign_board(w, c + inward, "Ke %s" % Game.areas[e.to].name)

static func paint_ground(w: Node2D, view: Rect2) -> void:
	var d := Areas.data()
	var half := Areas.half()
	w.draw_rect(Rect2(-half - Vector2(400, 300), half * 2 + Vector2(800, 600)), Color("101418"))
	var col := Color(str(d.ground))
	Ground.base(w, half, col, view)
	Ground.scatter(w, view, col)
	if d.has("water"): Ground.water(w, Vector2(d.water[0], d.water[1]), col)
	if d.has("settlement"): Ground.town_square(w, view, col)
	Ground.roads(w, view, col)
	for wall in d.get("walls", []): Areas.Cliffs.shadow(w, wall)
	if d.has("boss"):
		var at := Vector2(d.boss.x, d.boss.y)
		w.draw_arc(at, float(d.boss.arena), 0, TAU, 64, Color("7fd8ff", 0.45), 4)
		for i in 8:
			var p := at + Vector2.from_angle(i * TAU / 8) * float(d.boss.arena)
			w.draw_colored_polygon([p + Vector2(-9, 8), p + Vector2(0, -20), p + Vector2(9, 8)], Color("7fd8ff"))
	paint_exits(w)

static func fishing_line(w: Node2D, main: Node) -> void:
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
