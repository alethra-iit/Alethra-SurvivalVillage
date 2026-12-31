extends RefCounted
# Gambar wilayah di luar desa, pintu keluar, dan tali pancing.
const Areas = preload("res://scripts/areas/areas.gd")
const Ground = preload("res://scripts/world/ground.gd")
const Calendar = preload("res://scripts/time/calendar.gd")

# Seberapa kuat warna musim menutupi warna khas wilayah (semi = warna asli).
const SEASON_MIX := {"panas":0.35, "gugur":0.45, "dingin":0.75}

static func paint_exits(w: Node2D) -> void:
	for e in Areas.data().exits:
		if not Areas.Arc.exit_open(e): continue
		var r := Areas.rect(e.rect)
		var c := r.get_center()
		if e.to in ["cave", "rift"]:  # mulut gua di ujung jalan
			Ground.ellipse(w, c, Vector2(62, 40), Ground.ROCK, Color("5a5260"))
			Ground.ellipse(w, c, Vector2(46, 28), Ground.ROCK, Color("120d18"))

const SIGN = preload("res://assets/sprites/sign.png")

# Titik "at" = tengah papan; dasar tiang 26 px di bawahnya. Skala 2x.
static func sign_board(w: CanvasItem, at: Vector2, text: String) -> void:
	w.draw_texture_rect(SIGN, Rect2(at + Vector2(-92, -50), Vector2(184, 80)), false)
	w.draw_string_outline(ThemeDB.fallback_font, at + Vector2(-72, -6), text, HORIZONTAL_ALIGNMENT_CENTER, 144, 14, 4, Color("20140a"))
	w.draw_string(ThemeDB.fallback_font, at + Vector2(-72, -6), text, HORIZONTAL_ALIGNMENT_CENTER, 144, 14, Color("fff1c0"))

static func paint_ground(w: Node2D, view: Rect2) -> void:
	var d := Areas.data()
	var half := Areas.half()
	w.draw_rect(Rect2(-half - Vector2(400, 300), half * 2 + Vector2(800, 600)), Color("101418"))
	var col := Color(str(d.ground))
	var winter := false
	# Gua dan Retakan ada di dalam ruangan, jadi tidak ikut musim.
	if not Areas.indoor():
		var season := Calendar.season()
		col = col.lerp(Color(str(season.ground)), float(SEASON_MIX.get(season.id, 0.0)))
		winter = season.id == "dingin"
	Ground.base(w, half, col, view)
	Ground.scatter(w, view, col, winter)
	if d.has("water"): Ground.water(w, Vector2(d.water[0], d.water[1]), col)
	if d.has("settlement"): Ground.town_square(w, view, col, 0.55 if winter else 0.18)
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
