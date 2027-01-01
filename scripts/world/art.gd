extends RefCounted
const Gapura = preload("res://scripts/world/gapura.gd")
const Ruins = preload("res://scripts/world/ruins.gd")
const Sprites = preload("res://scripts/art/sprites.gd")
# Gambar peta, sumber daya, dan bangunan.
const Defense = preload("res://scripts/defense/art.gd")
const BuildingSystem = preload("res://scripts/building_system.gd")
const Calendar = preload("res://scripts/time/calendar.gd")
const Areas = preload("res://scripts/areas/areas.gd")
const Ground = preload("res://scripts/world/ground.gd")
const AreaArt = preload("res://scripts/areas/art.gd")
const TownArt = preload("res://scripts/diplomacy/art.gd")
const Solid = preload("res://scripts/world/solid.gd")
const Village = preload("res://scripts/village_system.gd")
const Drops = preload("res://scripts/drops.gd")
const STRUCTURES = preload("res://assets/sprites/structures.png")

# Bangunan yang digambar lewat kode; sisanya memakai sprite di props.png.
const Lots = preload("res://scripts/world/lots.gd")
const Trees = preload("res://scripts/world/trees.gd")
const Palisade = preload("res://scripts/world/palisade.gd")
const Chest = preload("res://scripts/chest.gd")
const Decor = preload("res://scripts/world/decor.gd")
# Kotak tajuk (relatif posisi pohon) untuk tembus pandang: [kecil, sedang, dewasa].
const CROWN := [
	[Rect2(-20, -38, 40, 48), Rect2(-26, -62, 52, 70), Rect2(-36, -84, 72, 90)],   # rimbun
	[Rect2(-16, -34, 34, 46), Rect2(-22, -58, 46, 68), Rect2(-30, -96, 60, 106)],  # cemara
	[Rect2(-30, -32, 62, 40), Rect2(-46, -60, 94, 64), Rect2(-58, -86, 116, 84)],  # lebar
	[Rect2(-12, -46, 26, 48), Rect2(-20, -72, 42, 74), Rect2(-28, -96, 56, 102)],  # ramping
]
const CROWN_ANCIENT := [Rect2(-30, -50, 62, 54), Rect2(-50, -84, 102, 80), Rect2(-70, -118, 142, 116)]
const DRAWN = ["farm", "wall", "stone_wall", "gate", "archer_tower", "barracks"]

static func has_art(k: String) -> bool:
	return Chest.KINDS.has(k) or Decor.is_deco(k) or k == Gapura.ID or k in DRAWN or k in Sprites.CELLS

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

# stage: 0 bibit, 1 kecil, 2 sedang, 3 dewasa.
static func tree(w, k: String, p: Vector2, stage := 3):
	var season := str(Calendar.season().id)
	if k == "ancient_tree": Sprites.ancient_tree(w, p, stage, season)
	else: Sprites.tree(w, p, Trees.shape(p), stage, season)

static func resource(w, k: String, p: Vector2, stage := 3):
	if k in Trees.KINDS:
		tree(w, k, p, stage)
	elif k == "bush":
		Sprites.bush(w, p, str(Calendar.season().id))
	else:
		if k in ["moonflower", "crystal"]: w.draw_circle(p, 24, Color(0.6, 0.85, 1.0, 0.2))
		Sprites.nature(w, k, p)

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
		var grass := Color(str(season.ground))
		var plaza := Color(str(season.plaza))
		Ground.base(c, Areas.half(), grass, view, plaza)
		Ground.scatter(c, view, grass, season.id == "dingin", plaza)
		Ground.roads(c, view, grass, plaza)
		AreaArt.paint_exits(c)
		campfire(c)
		Defense.raid_marker(c)
	for t in _seen(view):
		var p := Vector2(t.x, t.y)
		if t.get("ruined", false): Ruins.paint(c, t, Areas.things())
		elif t.k == "farm":
			structure(c, 3 if float(t.get("water", 0.0)) > 0.0 else 2, p)
			# Belum dicangkul: rumput menutupi tanah.
			if not t.get("soil", false): box(c, p, 40, 40, Color(Color(str(Calendar.season().plaza)), 0.7))
			if t.get("crop", "") != "":
				var growth := float(t.get("growth", 0.0))
				Sprites.crop(c, str(t.crop), 2 if growth >= 1.0 else (1 if growth >= 0.4 else 0), p)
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
				func(c): resource(c, t.k, p, Trees.stage(t) if t.k in Trees.KINDS else 3))
			if t.k in Trees.KINDS: _fade_tree(item, t, p, player)
			else: _fade(item, t.k, p, player)
		elif Solid.is_wall(t.k):
			_wall(w, t, p, Solid.arms(t, things), _wall_links(t, things), player)
		elif t.k == Gapura.ID:
			_gapura(w, t, p, _someone_near(w, p, 96.0), player)
		elif t.k == "gate":
			_gate(w, t, p, _someone_near(w, p))
		else:
			var foot: Rect2 = Solid.FOOT.get(t.k, Solid.DEFAULT)
			var item = w.place_item(p.x, p.y + foot.end.y - Solid.FEET, func(c):
				if Chest.KINDS.has(t.k): Chest.paint(c, p, is_same(t, Chest.opened), Color.WHITE, t.k)
				elif Decor.is_deco(t.k): Decor.paint(c, Decor.piece(t.k, p))
				elif has_art(t.k): Sprites.prop(c, t.k, p)
				if Game.buildings.has(t.k): Defense.damage_cracks(c, t, p))
			if not Decor.is_deco(t.k): _fade(item, t.k, p, player)
			elif player.y < item.position.y: _fade_cover(item, Decor.art(t.k, p), player)
			if t.k == "house":
				var walk: Vector2 = p + Vector2(sin(Game.s.t * 40 + p.x) * 34, 34)
				w.place_item(walk.x, walk.y, func(c):
					var m := Sprites.walk("home%d" % int(p.x * 7 + p.y), walk)
					Sprites.villager(c, walk, m[0], m[1], Color("c9a070"), int(p.x + p.y), 0.9))
	_palisade(w, view, player)
	for d in Drops.here():
		if view.has_point(Vector2(d.x, d.y)):
			w.place_item(d.x, d.y, func(c): Drops.paint(c, d))
	# Bibit (dan pohon yang belum bisa muncul karena tempatnya terisi). Tidak padat.
	for d in Areas.depleted():
		var p := Vector2(d.x, d.y)
		if d.k not in Trees.KINDS or not view.has_point(p): continue
		if things.any(func(t): return p.distance_to(Vector2(t.x, t.y)) < 40) or Lots.covered(p, things): continue
		var stage := Trees.stage(d)
		w.place_item(p.x, p.y + Solid.FOOT[d.k].end.y - Solid.FEET, func(c): tree(c, d.k, p, stage))
	# Tebing ikut urutan depan/belakang; tembus pandang bila pemain di baliknya.
	for wall in Areas.data().get("walls", []):
		var p := Vector2(wall[0], wall[1])
		var r := float(wall[2])
		if not view.grow(r).has_point(p): continue
		var rock: Node2D = w.place_item(p.x, p.y, func(c): Areas.Cliffs.paint(c, wall, Areas.indoor()))
		if player.y < p.y and Rect2(p.x - r, p.y - r - 70, r * 2, r + 70).has_point(player): rock.modulate.a = 0.55
	for s in Areas.signs():
		var at: Vector2 = s.at
		var words: String = s.text
		var board: Node2D = w.place_item(at.x, at.y + 26 - Solid.FEET, func(c): AreaArt.sign_board(c, at, words))
		if player.y < board.position.y: _fade_cover(board, Rect2(at + Vector2(-90, -46), Vector2(180, 72)), player)
	var town: String = Areas.data().get("settlement", "")
	if town != "":
		var d: Dictionary = Game.settlements.list[town]
		for h in d.houses:
			var p := Vector2(h[0], h[1])
			_fade(w.place_item(p.x, p.y + Solid.town_foot(town).end.y - Solid.FEET, func(c): TownArt.house(c, town, p)),
					"town_big" if Solid.TOWN_HOUSE.has(town) else "town", p, player)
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
				var m := Sprites.walk("res%d" % i, at)
				Sprites.villager(c, at, m[0], m[1], colors.get(job, Color.WHITE), i))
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
	if k == "house": cover = Rect2(p + Vector2(-74, -128), Vector2(146, 118))
	elif k == "barracks": cover = Rect2(p + Vector2(-84, -112), Vector2(168, 102))
	elif k == "warehouse": cover = Rect2(p + Vector2(-88, -122), Vector2(180, 114))
	elif k == "workbench": cover = Rect2(p + Vector2(-84, -112), Vector2(172, 104))
	elif k == "blacksmith": cover = Rect2(p + Vector2(-86, -134), Vector2(174, 124))
	elif k == "kitchen": cover = Rect2(p + Vector2(-86, -120), Vector2(174, 112))
	elif k == "chicken_coop": cover = Rect2(p + Vector2(-76, -124), Vector2(154, 114))
	elif k == "cow_shed": cover = Rect2(p + Vector2(-88, -120), Vector2(172, 110))
	elif k == "tower": cover = Rect2(p + Vector2(-46, -180), Vector2(92, 170))
	elif k == "archer_tower": cover = Rect2(p + Vector2(-50, -198), Vector2(104, 188))
	elif k == "town_big": cover = Rect2(p + Vector2(-80, -124), Vector2(162, 114))
	elif k == "bush": cover = Rect2(p + Vector2(-26, -24), Vector2(52, 42))
	elif k == "town": cover = Rect2(p + Vector2(-42, -48), Vector2(84, 76))
	_fade_cover(item, cover, player)

static func _fade_tree(item: Node2D, t: Dictionary, p: Vector2, player: Vector2) -> void:
	if player.y >= item.position.y: return
	var i := clampi(Trees.stage(t), 1, 3) - 1
	var cover: Rect2 = CROWN_ANCIENT[i] if t.k == "ancient_tree" else CROWN[Trees.shape(p)][i]
	_fade_cover(item, Rect2(cover.position + p, cover.size), player)

static func _fade_cover(item: Node2D, cover: Rect2, player: Vector2) -> void:
	if cover.intersects(Rect2(player + Vector2(-8, -20), Vector2(16, 34))): item.modulate.a = 0.45

# Arah yang benar-benar tersambung ke tembok/gerbang tetangga.
static func _wall_links(t: Dictionary, things: Array) -> int:
	var out := 0
	for o in things:
		if o.get("ruined", false) or not Game.buildings.get(o.k, {}).get("segment", false): continue
		var diff := Vector2(o.x, o.y) - Vector2(t.x, t.y)
		for bit in Solid.DIRS:
			if diff.distance_to(Solid.DIRS[bit]) <= 4.0: out |= bit
	return out

static func _wall(w: Node2D, t: Dictionary, p: Vector2, mask: int, links: int, player: Vector2) -> void:
	# Ujung tegak tanpa tetangga memakai sel khusus (mask +16 utara, +32 selatan).
	var cell := mask
	if mask & Solid.N and not links & Solid.N: cell += 16
	if mask & Solid.S and not links & Solid.S: cell += 32
	if t.get("mirror", false): cell += 64  # gerigi cermin (pengapit gerbang desa sebelah kiri)
	var half := Solid.wall_half(t.k)
	var front: float = p.y + half - Solid.FEET
	if mask & Solid.S == 0:
		var item: Node2D = w.place_item(p.x, front, func(c):
			Defense.wall_piece(c, t, p, cell, 0, 32)
			if t.k == "stone_wall": Defense.stone_ends(c, p, mask, links, t.get("mirror", false)))
		# Tembok setinggi pemain: deret mendatar jadi tembus pandang bila pemain di baliknya.
		if mask & (Solid.E | Solid.W) and player.y < p.y:
			_fade_cover(item, Rect2(p + Vector2(-24, -38), Vector2(48, 44)), player)
		return
	# Lengan selatan diurutkan terpisah agar tidak menutupi pemain di sampingnya.
	var cut := int(20 + half / 2)
	w.place_item(p.x, front, func(c): Defense.wall_piece(c, t, p, cell, 0, cut))
	w.place_item(p.x, p.y + 24 - Solid.FEET, func(c): Defense.wall_piece(c, t, p, cell, cut, 32))

# Pagar hiasan memakai gambar dan urutan kedalaman yang sama dengan tembok kayu.
static func _palisade(w: Node2D, view: Rect2, player: Vector2) -> void:
	for f in Palisade.standing():
		var p: Vector2 = f.at
		if not view.has_point(p): continue
		var t := {"k":"stone_wall" if f.stone else "wall", "x":p.x, "y":p.y, "level":1}
		t["hp"] = BuildingSystem.max_hp(t)
		t["mirror"] = f.stone and not f.vertical and p.x < 0.0
		var mask := Solid.N | Solid.S if f.vertical else Solid.E | Solid.W
		var links := mask
		if f.vertical and f.start: links &= ~Solid.N
		if f.vertical and f.finish: links &= ~Solid.S
		_wall(w, t, p, mask, links, player)

static func _gapura(w: Node2D, t: Dictionary, p: Vector2, open: bool, player: Vector2) -> void:
	var down := Gapura.axis(t) == Vector2.DOWN
	for i in 2:
		var at: Vector2 = p + Gapura.axis(t) * (Gapura.POST if i == 1 else -Gapura.POST)
		var item: Node2D = w.place_item(at.x, at.y + 12 - Solid.FEET, func(c):
			if down: Gapura.short_post(c, at)
			else: Defense.village_gate(c, at, 0)
			if open: Defense.village_gate(c, at, 3 if down else 1 + i))
		if player.y < at.y: _fade_cover(item, Rect2(at + Vector2(-20, -94), Vector2(40, 104)), player)
	if not open:
		w.place_item(p.x, p.y + (-50 if down else 9) - Solid.FEET, func(c): Gapura.door(c, t))

static func _gate(w: Node2D, t: Dictionary, p: Vector2, open: bool) -> void:
	if not Solid.vertical(t):
		w.place_item(p.x, p.y + 10 - Solid.FEET, func(c): Defense.gate_piece(c, t, p, open, 0, 40))
		return
	# Gerbang tegak: tiang utara dan selatan diurutkan sendiri-sendiri.
	w.place_item(p.x, p.y - 12 - Solid.FEET, func(c): Defense.gate_piece(c, t, p, open, 0, 21))
	w.place_item(p.x, p.y + 24 - Solid.FEET, func(c): Defense.gate_piece(c, t, p, open, 21, 40))

# Pratinjau tembok/gerbang: gambar samar + alas sesuai collision, seperti rumah.
static func _segment_preview(c: Node2D, w, id: String, p: Vector2, tint: Color) -> void:
	var t := {"k":id, "x":p.x, "y":p.y, "level":1, "rotation":w.build_rotation}
	t["hp"] = BuildingSystem.max_hp(t)
	var things: Array = Game.s.things.filter(func(o): return not is_same(o, w.moving))
	var ghost := Color(1, 1, 1, 0.55)
	if id == Gapura.ID:
		Gapura.door(c, t, ghost)
		for s in [-1.0, 1.0]:
			if Gapura.axis(t) == Vector2.DOWN: Gapura.short_post(c, p + Vector2(0, s * Gapura.POST), ghost)
			else: Defense.village_gate(c, p + Vector2(s * Gapura.POST, 0), 0)
	elif id == "gate":
		Defense.gate_piece(c, t, p, false, 0, 40, ghost)
	else:
		var cell := Solid.arms(t, things)
		var links := _wall_links(t, things)
		if cell & Solid.N and not links & Solid.N: cell += 16
		if cell & Solid.S and not links & Solid.S: cell += 32
		Defense.wall_piece(c, t, p, cell, 0, 32, ghost)
	for r in Solid.rects(t, things):
		var area := Rect2(r.position + p, r.size)
		c.draw_rect(area, tint)
		c.draw_rect(area, Color.WHITE, false, 1)

# Ikon palu kecil penanda konstruksi; "at" = tengah ikon.
static func _hammer(c: Node2D, at: Vector2) -> void:
	c.draw_line(at + Vector2(-4, 6), at + Vector2(2, -2), Color("20140a"), 4)
	c.draw_line(at + Vector2(-4, 6), at + Vector2(2, -2), Color("b07a43"), 2)
	c.draw_set_transform(at + Vector2(2, -2), PI / 4.0)
	c.draw_rect(Rect2(-6, -4, 12, 7), Color("20140a"))
	c.draw_rect(Rect2(-5, -3, 10, 5), Color("c9ccd4"))
	c.draw_set_transform(Vector2.ZERO)

# Nama, bar HP, penanda konstruksi, pratinjau bangun, dan panah.
static func paint_overlay(c: Node2D) -> void:
	var w = c.get_parent()
	var main = w.get_parent()
	var view := visible_rect(w)
	var font := ThemeDB.fallback_font
	for t in _seen(view):
		var p := Vector2(t.x, t.y)
		if t.get("ruined", false):
			c.draw_string(font, p + Vector2(-30, -44 if Lots.big(t.k) else -14), "PUING", HORIZONTAL_ALIGNMENT_CENTER, 60, 10, Color("ffb0a0"))
			continue
		# Darah bangunan hanya tampil bila pemain di dekatnya atau sedang diserang.
		if Game.buildings.has(t.k) and (main.player.position.distance_to(p) < 100.0 or BuildingSystem.under_attack(t)): Defense.damage_bar(c, t, p)
		# Tulisan bangunan besar diletakkan di atas atapnya.
		var top := Vector2(0, (-184 if t.k == "archer_tower" else -160) if t.k in Solid.TOWERS else (-112 if Lots.big(t.k) else 0))
		if t.get("under_construction", false):
			var left := "%ds" % ceili(float(t.get("construction_left", 0.0)))
			c.draw_string(font, p + top + Vector2(-24, -34), left, HORIZONTAL_ALIGNMENT_CENTER, 48, 12, Color.WHITE)
			_hammer(c, p + top + Vector2(font.get_string_size(left, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x / 2.0 + 9.0, -38))
		elif Game.buildings.has(t.k) and int(t.get("level", 1)) > 1:
			c.draw_string(font, p + top + Vector2(-10, -25), "Lv%d" % int(t.level), HORIZONTAL_ALIGNMENT_CENTER, 30, 11, Color.WHITE)
	if not Areas.away():
		for i in Game.s.residents.size():
			var resident: Dictionary = Game.s.residents[i]
			if str(resident.get("profession", "farmer")) == "guard":
				if w.guards.spots.has(i): w.guards.draw_label(c, i)
				continue
			var at: Vector2 = w.npcs.residents.get(i, Village.activity_target(resident, i, main.player.position))
			c.draw_string(font, at + Vector2(-50, -28), str(resident.get("name", "Penduduk")), HORIZONTAL_ALIGNMENT_CENTER, 100, 10, Color.WHITE)
	for id in Game.npcs.people:
		if w.npcs.here(id): w.npcs.draw_label(c, id)
	# Bingkai kuning: bangunan yang akan atau sedang dipindah.
	if w.picking or not w.moving.is_empty():
		var chosen: Dictionary = w.movable(main.player.position) if w.picking else w.moving
		if not chosen.is_empty():
			for r in Solid.rects(chosen, Game.s.things):
				c.draw_rect(Rect2(r.position + Vector2(chosen.x, chosen.y), r.size).grow(3), Color("ffd34e"), false, 3)
	if Areas.away():
		AreaArt.fishing_line(c, main)
	elif w.selected_build_id() != "":
		var pl = main.player
		var id = w.selected_build_id()
		var f = BuildingSystem.snap(id, BuildingSystem.target(id, pl.position, pl.position + pl.face * 56))
		if Game.buildings[id].has("attack"):
			c.draw_arc(f, float(Game.buildings[id].attack.range), 0, TAU, 64, Color(1, 1, 1, 0.3), 2)
		var tint = Color(0,1,0,0.4) if w.can_place(f) else Color(1,0,0,0.4)
		if Lots.big(id):
			Sprites.prop(c, id, f, Color(1, 1, 1, 0.55))
			c.draw_rect(Lots.lot(f, id), tint)
			c.draw_rect(Lots.lot(f, id), Color.WHITE, false, 2)
		elif Solid.is_wall(id) or id == "gate" or id == Gapura.ID:
			_segment_preview(c, w, id, f, tint)
		elif Decor.is_deco(id):
			Decor.paint(c, Decor.piece(id, f))
			c.draw_rect(Lots.ground({"k":id, "x":f.x, "y":f.y}), tint)
		else:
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
	return Rect2(center - size / 2.0, size).grow(224.0)  # menara menjulang 208 px

static func _someone_near(w, p: Vector2, reach := 52.0) -> bool:
	if w.get_parent().player.position.distance_to(p) < reach: return true
	return w.guards.spots.values().any(func(at): return at.distance_to(p) < reach - 12.0)
