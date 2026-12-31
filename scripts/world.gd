extends Node2D
const Sprites = preload("res://scripts/art/sprites.gd")
const Art = preload("res://scripts/world/art.gd")
const Areas = preload("res://scripts/areas/areas.gd")
const Gen = preload("res://scripts/world/gen.gd")
const BuildingSystem = preload("res://scripts/building_system.gd")
const Village = preload("res://scripts/village_system.gd")
const Towers = preload("res://scripts/defense/towers.gd")
const Guards = preload("res://scripts/defense/guards.gd")
const Npcs = preload("res://scripts/npc/npcs.gd")
const Solid = preload("res://scripts/world/solid.gd")
const DepthItem = preload("res://scripts/world/depth_item.gd")
const Trees = preload("res://scripts/world/trees.gd")
const KINDS = ["", "farm", "house", "tower", "wall", "workbench", "blacksmith", "chicken_coop", "cow_shed", "kitchen", "warehouse", "stone_wall", "gate", "archer_tower", "barracks"]
var build = ""
var build_rotation = 0
var shots = []
var guards = Guards.new()
var npcs = Npcs.new()
var ground = DepthItem.new()  # tanah dan benda rata, selalu di bawah
var overlay = DepthItem.new()  # nama, bar HP, pratinjau: selalu di atas
var items: Array = []  # pool lapisan benda berdiri
var used := 0

func _ready():
	y_sort_enabled = true
	ground.z_index = -1
	ground.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	overlay.z_index = 2
	ground.painter = Art.paint_ground
	overlay.painter = Art.paint_overlay
	add_child(ground)
	add_child(overlay)

# Dipakai Art: daftarkan benda berdiri dengan garis dasarnya (koordinat dunia).
func place_item(x: float, sort_y: float, painter: Callable) -> Node2D:
	if used == items.size():
		var made = DepthItem.new()
		made.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		items.append(made)
		add_child(made)
	var item = items[used]
	used += 1
	item.position = Vector2(x, sort_y)
	item.painter = painter
	item.modulate = Color.WHITE
	item.visible = true
	item.queue_redraw()
	return item

func pos(t): return Vector2(t.x, t.y)

# Barak Pekerja yang siap dipakai (selesai dibangun, bukan puing), hanya di Desa.
func barracks() -> Array:
	return Areas.things().filter(func(t): return t.k == "barracks" and not t.get("under_construction", false) and not t.get("ruined", false))

# Barak yang gambarnya kena ketukan pada titik dunia "at"; {} bila tidak ada.
func barracks_at(at: Vector2) -> Dictionary:
	for t in barracks():
		if Rect2(t.x - 32, t.y - 48, 64, 80).has_point(at): return t
	return {}

func nearest(p, reach):
	var best = null
	for t in Areas.things():
		var d = p.distance_to(pos(t))
		if d < reach:
			reach = d
			best = t
	return best

func is_solid(k) -> bool:
	return Game.resources[k].solid if Game.resources.has(k) else k != "farm"

func _solid(t) -> bool:
	return Solid.blocks(t)

func _palace(area: Rect2) -> bool:
	if Areas.data().get("settlement", "") != "kota": return false
	return Solid.PALACE.any(func(r): return r.intersects(area))

func blocked(p):
	if Areas.terrain(p) or Areas.wet_depth(p) > 0.0: return true
	var body := Solid.body(p)
	var things: Array = Areas.things()
	return _palace(body) or Areas.sign_hit(body) or things.any(func(t): return _solid(t) and Solid.hits(t, body, things))

# Boleh pindah bila tidak menabrak sesuatu yang belum ditempati. Pemain yang
# telanjur di dalam benda (save lama) bisa keluar tanpa menembus benda lain.
func can_move(from: Vector2, to: Vector2) -> bool:
	if Areas.terrain(to) and not Areas.terrain(from): return false
	# Kaki tidak boleh masuk air. Yang telanjur di tepi (save lama) boleh keluar, tidak makin dalam.
	var wet := Areas.wet_depth(to)
	if wet > 0.0 and wet > Areas.wet_depth(from): return false
	var here := Solid.body(from)
	var there := Solid.body(to)
	if _palace(there) and not _palace(here): return false
	if Areas.sign_hit(there) and not Areas.sign_hit(here): return false
	var things: Array = Areas.things()
	for t in things:
		if _solid(t) and Solid.hits(t, there, things) and not Solid.hits(t, here, things): return false
	return true

func can_place(p, id := ""):
	if Areas.away() or maxf(absf(p.x), absf(p.y)) >= Village.build_half(): return false
	var segment = BuildingSystem.is_segment(id if id != "" else selected_build_id())
	for t in Game.s.things:
		# Sesama tembok/gerbang boleh berdampingan di kisi.
		var reach = 44.0 if segment and BuildingSystem.is_segment(t.k) else 52.0
		if p.distance_to(pos(t)) < reach: return false
	return true

func selected_build_id() -> String:
	if build is int:
		return KINDS[build] if build >= 0 and build < KINDS.size() else ""
	return str(build)

func rotate_build():
	if selected_build_id() == "": return
	build_rotation = (build_rotation + 1) % 4
	Game.msg = "Rotasi bangunan: %d°" % (build_rotation * 90)

# Mengembalikan jenis stasiun bila AKSI harus membuka layar crafting, selain itu "".
func interact(p, front) -> String:
	if selected_build_id() != "":
		BuildingSystem.place(self, front)
		return ""
	var t = nearest(p, 60)
	if t == null: return ""
	if t.get("ruined", false):
		get_parent().menu.open_building(t)
	elif Game.resources.has(t.k):
		harvest(t)
	elif t.k == "farm":
		if t.get("under_construction", false): Game.msg = "Ladang masih dibangun"
		else: get_parent().menu.open_farm(t)
	elif Game.buildings.has(t.k):
		var data = Game.buildings[t.k]
		if t.get("under_construction", false):
			Game.msg = "%s masih dibangun (%.0f detik)" % [data.name, float(t.get("construction_left", 0.0))]
		elif BuildingSystem.repair(t):
			pass
		elif data.get("station", false):
			return t.k
		elif t.k == "barracks":
			get_parent().menu.open_village(t)
		else:
			get_parent().menu.open_building(t)
	return ""

func harvest(t):
	var r = Game.resources[t.k]
	if r.has("need") and Game.count(r.need) <= 0:
		Game.msg = "Butuh %s (buat di Workbench)" % Game.items[r.need].name
		return
	var n = int(r.per_hit) + int(Game.Gear.bonus("gather"))
	if r.has("tool") and Game.count(r.tool) > 0: n += int(r.bonus)
	var added = Game.add(r.item, n)
	if added <= 0:
		Game.msg = "Gudang penuh; sumber daya belum diambil"
		return
	t.hp -= 1
	Game.msg = "+%d %s" % [added, Game.items[r.item].name]
	if t.hp <= 0:
		Areas.things().erase(t)
		Areas.depleted().append({"k":t.k, "x":t.x, "y":t.y, "left":float(r.respawn)})

# Muncul kembali bila waktunya habis dan tempatnya kosong. Berlaku di semua wilayah.
func respawn(delta, player_pos):
	var here := Areas.current()
	_respawn_list(Game.s.things, Game.s.depleted, delta, player_pos if here == Areas.HOME else Vector2.INF)
	for id in Game.s.areas:
		_respawn_list(Game.s.areas[id].things, Game.s.areas[id].depleted, delta, player_pos if here == id else Vector2.INF)

func _respawn_list(things: Array, waiting: Array, delta: float, player_pos: Vector2):
	for t in things:
		if t.k in Trees.KINDS and t.has("left"): Trees.grow(t, delta)
	for i in range(waiting.size() - 1, -1, -1):
		var d = waiting[i]
		d.left -= delta
		var p = pos(d)
		# Pohon sudah bisa ditebang sejak ukuran kecil; sumber daya lain setelah waktunya habis.
		var ready: bool = d.left <= 0 or (d.k in Trees.KINDS and Trees.stage(d) >= 1)
		if ready and p.distance_to(player_pos) > 60 and not things.any(func(t): return p.distance_to(pos(t)) < 40):
			things.append(Trees.sprouted(Gen.node(d.k, p, Game.resources[d.k].hp), d))
			waiting.remove_at(i)

# Ada stasiun jenis "kind" di dekat p?
func near_station(p, kind) -> bool:
	return not Areas.away() and Game.s.things.any(func(t): return t.k == kind and BuildingSystem.working(t) and p.distance_to(pos(t)) < 90)

func tick(delta, enemies):
	BuildingSystem.tick(delta)
	respawn(delta, get_parent().player.position)
	# Pertahanan hanya berhadapan dengan monster di desa.
	if not Areas.away():
		Towers.tick(delta, enemies, shots)
		guards.tick(delta, enemies)
		npcs.tick_residents(delta, get_parent().player.position)
	npcs.tick(delta)
	for sh in shots: sh[2] -= delta
	shots = shots.filter(func(sh): return sh[2] > 0)
	Art.build(self)
