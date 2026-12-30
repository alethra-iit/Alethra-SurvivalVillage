extends RefCounted
const Sprites = preload("res://scripts/art/sprites.gd")
# Gambar peta, sumber daya, dan bangunan.
const Defense = preload("res://scripts/defense/art.gd")
const BuildingSystem = preload("res://scripts/building_system.gd")
const Calendar = preload("res://scripts/time/calendar.gd")
const Areas = preload("res://scripts/areas/areas.gd")
const AreaArt = preload("res://scripts/areas/art.gd")
const TownArt = preload("res://scripts/diplomacy/art.gd")
const Solid = preload("res://scripts/world/solid.gd")
const Village = preload("res://scripts/village_system.gd")
const STRUCTURES = preload("res://assets/sprites/structures.png")

# Bangunan yang digambar lewat kode; sisanya memakai sprite di props.png.
const DRAWN = ["farm", "wall", "stone_wall", "gate", "archer_tower"]

static func has_art(k: String) -> bool:
	return k in DRAWN or k in Sprites.CELLS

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

static func structure(c: CanvasItem, i: int, p: Vector2, tint := Color.WHITE) -> void:
	c.draw_texture_rect_region(STRUCTURES, Rect2(p - Vector2(32, 48), Vector2(64, 80)), Rect2(i * 32, 0, 32, 40), tint)

static func _seen(view: Rect2) -> Array:
	return Areas.things().filter(func(t): return view.has_point(Vector2(t.x, t.y)))

# Tanah, ladang, puing: benda rata yang boleh diinjak. "c" lapisan paling bawah.
static func paint_ground(c: Node2D) -> void:
	var w = c.get_parent()
	var view := visible_rect(w)
	if Areas.away():
		AreaArt.paint_ground(c, view)
	else:
		var season = Calendar.season()
		box(c, Vector2.ZERO, 2400, 1600, Color(str(season.ground)))
		c.draw_circle(Vector2.ZERO, 420, Color(str(season.plaza)))
		AreaArt.paint_exits(c)
		campfire(c)
		Defense.raid_marker(c)
	for t in _seen(view):
		var p := Vector2(t.x, t.y)
		if t.get("ruined", false): structure(c, 1, p)
		elif t.k == "farm":
			structure(c, 3 if float(t.get("water", 0.0)) > 0.0 else 2, p)
			# Belum dicangkul: rumput menutupi tanah.
			if not t.get("soil", false): box(c, p, 40, 40, Color(0.36, 0.55, 0.22, 0.6))
			if t.get("crop", "") != "":
				var growth := float(t.get("growth", 0.0))
				structure(c, 6 if growth >= 1.0 else (5 if growth >= 0.4 else 4), p)
				if t.get("fertilized", false): c.draw_circle(p + Vector2(14, -14), 3, Color("e8d64a"))

# Menyusun lapisan benda berdiri tiap frame; urutan depan/belakang diatur y-sort.
static func build(w: Node2D) -> void:
	w.used = 0
	var main = w.get_parent()
	var view := visible_rect(w)
	var player: Vector2 = main.player.position
	var things: Array = Areas.things()
	for t in _seen(view):
		if t.get("ruined", false) or t.k == "farm": continue
		var p := Vector2(t.x, t.y)
		if Game.resources.has(t.k):
			var item = w.place_item(p.x, p.y + Solid.FOOT.get(t.k, Solid.DEFAULT).end.y - Solid.FEET,
				func(c): resource(c, t.k, p))
			_fade(item, t.k, p, player)
		elif Solid.is_wall(t.k):
			_wall(w, t, p, Solid.arms(t, things))
		elif t.k == "gate":
			_gate(w, t, p, _someone_near(w, p))
		else:
			var foot: Rect2 = Solid.FOOT.get(t.k, Solid.DEFAULT)
			var item = w.place_item(p.x, p.y + foot.end.y - Solid.FEET, func(c):
				if t.k == "archer_tower": structure(c, 0, p)
				elif has_art(t.k): Sprites.prop(c, t.k, p)
				if Game.buildings.has(t.k): Defense.damage_cracks(c, t, p))
			_fade(item, t.k, p, player)
			if t.k == "house":
				var walk: Vector2 = p + Vector2(sin(Game.s.t * 40 + p.x) * 34, 34)
				w.place_item(walk.x, walk.y, func(c):
					var m := Sprites.motion("home%d" % int(p.x * 7 + p.y), walk)
					Sprites.human(c, walk, m[0], m[1], Color("c9a070"), null, 1.3))
	var town: String = Areas.data().get("settlement", "")
	if town != "":
		var d: Dictionary = Game.settlements.list[town]
		for h in d.houses:
			var p := Vector2(h[0], h[1])
			_fade(w.place_item(p.x, p.y + 32 - Solid.FEET, func(c): TownArt.house(c, town, p)), "town", p, player)
		w.place_item(d.stall[0], d.stall[1] + 28 - Solid.FEET, func(c): TownArt.stall(c, town))
		if town == "kota":
			for x in [-140.0, 140.0]:
				w.place_item(x, -270 - Solid.FEET, func(c): TownArt.palace(c, town, x))
	if not Areas.away():
		var colors := {"farmer":Color("64c96b"), "woodcutter":Color("b9854c"), "miner":Color("aab4c0")}
		for i in Game.s.residents.size():
			var resident: Dictionary = Game.s.residents[i]
			var job := str(resident.get("profession", "farmer"))
			if job == "guard": continue
			var at: Vector2 = w.npcs.residents.get(i, Village.activity_target(resident, i, player))
			w.place_item(at.x, at.y, func(c):
				var m := Sprites.motion("res%d" % i, at)
				Sprites.human(c, at, m[0], m[1], colors.get(job, Color.WHITE), null, 1.5))
		for i in w.guards.indices():
			if w.guards.spots.has(i):
				var at: Vector2 = w.guards.spots[i]
				w.place_item(at.x, at.y, func(c): w.guards.draw_one(c, i))
	for id in Game.npcs.people:
		if w.npcs.here(id):
			var at: Vector2 = w.npcs.at(id)
			w.place_item(at.x, at.y, func(c): w.npcs.draw_one(c, id))
	for i in range(w.used, w.items.size()): w.items[i].visible = false
	w.ground.queue_redraw()
	w.overlay.queue_redraw()

# Bangunan/pohon yang menutupi pemain dibuat tembus pandang.
static func _fade(item: Node2D, k: String, p: Vector2, player: Vector2) -> void:
	if player.y >= item.position.y or k in ["rock", "coal", "copper", "iron", "mithril", "herb", "fiber"]: return
	var cover := Rect2(p + Vector2(-28, -40), Vector2(56, 66))
	if k == "tree": cover = Rect2(p + Vector2(-22, -36), Vector2(46, 56))
	elif k == "town": cover = Rect2(p + Vector2(-42, -48), Vector2(84, 76))
	if cover.intersects(Rect2(player + Vector2(-8, -20), Vector2(16, 34))): item.modulate.a = 0.45

static func _wall(w: Node2D, t: Dictionary, p: Vector2, mask: int) -> void:
	var half := Solid.wall_half(t.k)
	var front: float = p.y + half - Solid.FEET
	if mask & Solid.S == 0:
		w.place_item(p.x, front, func(c): Defense.wall_piece(c, t, p, mask, 0, 32))
		return
	# Lengan selatan diurutkan terpisah agar tidak menutupi pemain di sampingnya.
	var cut := int(20 + half / 2)
	w.place_item(p.x, front, func(c): Defense.wall_piece(c, t, p, mask, 0, cut))
	w.place_item(p.x, p.y + 24 - Solid.FEET, func(c): Defense.wall_piece(c, t, p, mask, cut, 32))

static func _gate(w: Node2D, t: Dictionary, p: Vector2, open: bool) -> void:
	if not Solid.vertical(t):
		w.place_item(p.x, p.y + 10 - Solid.FEET, func(c): Defense.gate_piece(c, t, p, open, 0, 40))
		return
	# Gerbang tegak: tiang utara dan selatan diurutkan sendiri-sendiri.
	w.place_item(p.x, p.y - 12 - Solid.FEET, func(c): Defense.gate_piece(c, t, p, open, 0, 21))
	w.place_item(p.x, p.y + 24 - Solid.FEET, func(c): Defense.gate_piece(c, t, p, open, 21, 40))

# Nama, bar HP, penanda konstruksi, pratinjau bangun, dan panah.
static func paint_overlay(c: Node2D) -> void:
	var w = c.get_parent()
	var main = w.get_parent()
	var view := visible_rect(w)
	var font := ThemeDB.fallback_font
	for t in _seen(view):
		var p := Vector2(t.x, t.y)
		if t.get("ruined", false):
			c.draw_string(font, p + Vector2(-30, -14), "PUING", HORIZONTAL_ALIGNMENT_CENTER, 60, 10, Color("ffb0a0"))
			continue
		if Game.buildings.has(t.k): Defense.damage_bar(c, t, p)
		if t.get("under_construction", false):
			c.draw_arc(p, 29, 0, TAU, 32, Color("ffd34e"), 3)
			c.draw_string(font, p + Vector2(-24, -34), "%ds" % ceili(float(t.get("construction_left", 0.0))), HORIZONTAL_ALIGNMENT_CENTER, 48, 12, Color.WHITE)
		elif Game.buildings.has(t.k) and int(t.get("level", 1)) > 1:
			c.draw_string(font, p + Vector2(-10, -25), "Lv%d" % int(t.level), HORIZONTAL_ALIGNMENT_CENTER, 30, 11, Color.WHITE)
	if not Areas.away():
		for i in Game.s.residents.size():
			var resident: Dictionary = Game.s.residents[i]
			if str(resident.get("profession", "farmer")) == "guard":
				if w.guards.spots.has(i): w.guards.draw_label(c, i)
				continue
			var at: Vector2 = Village.activity_target(resident, i, main.player.position)
			c.draw_string(font, at + Vector2(9, 2), str(resident.get("name", "Penduduk")), HORIZONTAL_ALIGNMENT_LEFT, 100, 10, Color.WHITE)
	for id in Game.npcs.people:
		if w.npcs.here(id): w.npcs.draw_label(c, id)
	var town: String = Areas.data().get("settlement", "")
	if town != "": TownArt.label(c, town)
	if Areas.away():
		AreaArt.fishing_line(c, main)
	elif w.selected_build_id() != "":
		var pl = main.player
		var id = w.selected_build_id()
		var f = BuildingSystem.snap(id, pl.position + pl.face * 56)
		if Game.buildings[id].has("attack"):
			c.draw_arc(f, float(Game.buildings[id].attack.range), 0, TAU, 64, Color(1, 1, 1, 0.3), 2)
		var tint = Color(0,1,0,0.4) if w.can_place(f) else Color(1,0,0,0.4)
		box(c, f, 48, 48, tint)
		c.draw_arc(f, 30, 0, TAU, 32, Color.WHITE, 2)
		var facing = Vector2.RIGHT.rotated(float(w.build_rotation) * PI / 2.0)
		c.draw_line(f, f + facing * 24.0, Color.WHITE, 4)
		c.draw_string(font, f + Vector2(-24,-34), "%d°" % (w.build_rotation * 90), HORIZONTAL_ALIGNMENT_CENTER, 48, 12, Color.WHITE)
	for sh in w.shots: c.draw_line(sh[0], sh[1], sh[3], 2)

# Bagian dunia yang tampak di layar, dengan tepi longgar untuk sprite besar.
static func visible_rect(w: Node2D) -> Rect2:
	var size: Vector2 = w.get_viewport_rect().size
	var center: Vector2 = w.get_parent().player.camera.get_screen_center_position()
	return Rect2(center - size / 2.0, size).grow(128.0)

static func _someone_near(w, p: Vector2) -> bool:
	if w.get_parent().player.position.distance_to(p) < 52: return true
	return w.guards.spots.values().any(func(at): return at.distance_to(p) < 40)
