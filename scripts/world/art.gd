extends RefCounted
const Sprites = preload("res://scripts/art/sprites.gd")
# Gambar peta, sumber daya, dan bangunan.
const Defense = preload("res://scripts/defense/art.gd")
const BuildingSystem = preload("res://scripts/building_system.gd")
const Calendar = preload("res://scripts/time/calendar.gd")
const Areas = preload("res://scripts/areas/areas.gd")
const AreaArt = preload("res://scripts/areas/art.gd")

static func box(w, p, x, y, c): w.draw_rect(Rect2(p - Vector2(x, y) / 2, Vector2(x, y)), c)

static func ore(w, p, speck):
	w.draw_circle(p, 16, Color("5f5f68"))
	for o in [Vector2(-6,-4), Vector2(5,-7), Vector2(2,6)]: w.draw_circle(p + o, 4, speck)

# Api unggun desa: tempat tidur darurat dan tempat berkumpul Hari Pasar.
static func campfire(w):
	var p = Vector2(Game.calendar.campfire[0], Game.calendar.campfire[1])
	for i in 8: w.draw_circle(p + Vector2.from_angle(i * TAU / 8) * 14, 4, Color("8d8d96"))
	w.draw_line(p + Vector2(-9, 5), p + Vector2(9, -3), Color("6b4423"), 4)
	w.draw_line(p + Vector2(9, 5), p + Vector2(-9, -3), Color("6b4423"), 4)
	if float(Game.s.t) >= float(Game.calendar.sleep_from):
		w.draw_colored_polygon([p + Vector2(-7, 2), p + Vector2(0, -17), p + Vector2(7, 2)], Color("ff8a2a"))
		w.draw_colored_polygon([p + Vector2(-4, 2), p + Vector2(0, -9), p + Vector2(4, 2)], Color("ffd34e"))

static func resource(w, k: String, p: Vector2):
	var ores = {"coal":"141418", "copper":"e0813c", "iron":"d9dde6", "mithril":"5affd8"}
	if k == "tree":
		Sprites.prop(w, "trunk", p)
		Sprites.prop(w, "leaf", p, Color(str(Calendar.season().leaf)))
	elif ores.has(k):
		Sprites.prop(w, "ore", p)
		Sprites.prop(w, "speck", p, Color(ores[k]))
	else:
		if k in ["moonflower", "crystal"]: w.draw_circle(p, 24, Color(0.6, 0.85, 1.0, 0.2))
		Sprites.prop(w, k, p)

static func paint(w):
	if Areas.away():
		AreaArt.paint(w, resource)
		AreaArt.fishing_line(w)
		for sh in w.shots: w.draw_line(sh[0], sh[1], sh[3], 2)
		return
	var season = Calendar.season()
	box(w, Vector2.ZERO, 2400, 1600, Color(str(season.ground)))
	w.draw_circle(Vector2.ZERO, 420, Color(str(season.plaza)))
	AreaArt.paint_exits(w)
	campfire(w)
	for t in Game.s.things:
		var p = w.pos(t)
		if t.get("ruined", false):
			Defense.ruin(w, p)
			continue
		if Game.resources.has(t.k):
			resource(w, t.k, p)
			continue
		match t.k:
			"farm":
				box(w, p, 40, 40, Color("6e4b2a"))
				if t.get("soil", false): box(w, p, 34, 34, Color("4a2d1b"))
				if t.get("crop", "") != "":
					var growth = float(t.get("growth", 0.0))
					var crop_col = Color("e8c547") if growth >= 1.0 else Color("8fd14f")
					for x in [-9, 0, 9]:
						w.draw_line(p + Vector2(x, 10), p + Vector2(x, 10 - 18 * growth), crop_col, 3)
					if t.get("fertilized", false): w.draw_circle(p + Vector2(14,-14), 3, Color("e8d64a"))
			"house":
				Sprites.prop(w, "house", p)
				var walk = p + Vector2(sin(Game.s.t * 40 + p.x) * 34, 34)
				var m := Sprites.motion("home%d" % int(p.x * 7 + p.y), walk)
				Sprites.human(w, walk, m[0], m[1], Color("c9a070"), null, 1.3)
			"wall": Defense.wall(w, t, p)
			"stone_wall": Defense.stone_wall(w, t, p)
			"gate": Defense.gate(w, t, p, _someone_near(w, p))
			"archer_tower": Defense.archer_tower(w, p)
			"workbench", "blacksmith", "chicken_coop", "cow_shed", "kitchen", "warehouse":
				Sprites.prop(w, t.k, p)
	Defense.raid_marker(w)
	for t in Game.s.things:
		if Game.buildings.has(t.k) and not t.get("ruined", false): Defense.damage(w, t, w.pos(t))
	for t in Game.s.things:
		if t.get("ruined", false): continue
		if t.get("under_construction", false):
			var bp = w.pos(t)
			w.draw_arc(bp, 29, 0, TAU, 32, Color("ffd34e"), 3)
			w.draw_string(ThemeDB.fallback_font, bp + Vector2(-24,-34), "%ds" % ceili(float(t.get("construction_left", 0.0))), HORIZONTAL_ALIGNMENT_CENTER, 48, 12, Color.WHITE)
		elif Game.buildings.has(t.k) and int(t.get("level", 1)) > 1:
			w.draw_string(ThemeDB.fallback_font, w.pos(t) + Vector2(-10,-25), "Lv%d" % int(t.level), HORIZONTAL_ALIGNMENT_CENTER, 30, 11, Color.WHITE)
	for t in Game.s.things:
		if Game.buildings.has(t.k) and BuildingSystem.working(t):
			var direction = Vector2.RIGHT.rotated(float(t.get("rotation", 0)) * PI / 2.0)
			w.draw_line(w.pos(t) + direction * 15.0, w.pos(t) + direction * 25.0, Color("fff1a8"), 2)
	if w.selected_build_id() != "":
		var pl = w.get_parent().player
		var id = w.selected_build_id()
		var f = BuildingSystem.snap(id, pl.position + pl.face * 56)
		if Game.buildings[id].has("attack"):
			w.draw_arc(f, float(Game.buildings[id].attack.range), 0, TAU, 64, Color(1, 1, 1, 0.3), 2)
		var tint = Color(0,1,0,0.4) if w.can_place(f) else Color(1,0,0,0.4)
		box(w, f, 48, 48, tint)
		w.draw_arc(f, 30, 0, TAU, 32, Color.WHITE, 2)
		var facing = Vector2.RIGHT.rotated(float(w.build_rotation) * PI / 2.0)
		w.draw_line(f, f + facing * 24.0, Color.WHITE, 4)
		w.draw_string(ThemeDB.fallback_font, f + Vector2(-24,-34), "%d°" % (w.build_rotation * 90), HORIZONTAL_ALIGNMENT_CENTER, 48, 12, Color.WHITE)
	for sh in w.shots: w.draw_line(sh[0], sh[1], sh[3], 2)

static func _someone_near(w, p: Vector2) -> bool:
	if w.get_parent().player.position.distance_to(p) < 52: return true
	return w.guards.spots.values().any(func(at): return at.distance_to(p) < 40)
