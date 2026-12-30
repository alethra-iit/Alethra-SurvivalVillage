extends Node2D
const Art = preload("res://scripts/world/art.gd")
const Areas = preload("res://scripts/areas/areas.gd")
const Gen = preload("res://scripts/world/gen.gd")
const BuildingSystem = preload("res://scripts/building_system.gd")
const Village = preload("res://scripts/village_system.gd")
const Towers = preload("res://scripts/defense/towers.gd")
const Guards = preload("res://scripts/defense/guards.gd")
const Npcs = preload("res://scripts/npc/npcs.gd")
const KINDS = ["", "farm", "house", "tower", "wall", "workbench", "blacksmith", "chicken_coop", "cow_shed", "kitchen", "warehouse", "stone_wall", "gate", "archer_tower"]
var build = ""
var build_rotation = 0
var shots = []
var guards = Guards.new()
var npcs = Npcs.new()

func pos(t): return Vector2(t.x, t.y)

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

func blocked(p):
	if Areas.terrain(p): return true
	for t in Areas.things():
		if p.distance_to(pos(t)) < 24 and is_solid(t.k) and not t.get("ruined", false) \
				and not Game.buildings.get(t.k, {}).get("passable", false): return true
	return false

func can_place(p, id := ""):
	if Areas.away() or p.length() >= 420: return false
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
		elif float(t.hp) < float(data.hp) * int(t.get("level", 1)) and Game.pay(Game.recipes.repair.cost):
			t.hp = minf(float(data.hp) * int(t.get("level", 1)), float(t.hp) + float(Game.recipes.repair.hp) * (1.0 + Game.Gear.bonus("repair")))
			Game.msg = "%s diperbaiki" % data.name
		elif data.get("station", false):
			return t.k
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
	for i in range(waiting.size() - 1, -1, -1):
		var d = waiting[i]
		d.left -= delta
		var p = pos(d)
		if d.left <= 0 and p.distance_to(player_pos) > 60 and not things.any(func(t): return p.distance_to(pos(t)) < 40):
			things.append(Gen.node(d.k, p, Game.resources[d.k].hp))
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
	npcs.tick(delta)
	for sh in shots: sh[2] -= delta
	shots = shots.filter(func(sh): return sh[2] > 0)
	queue_redraw()

func _draw():
	Art.paint(self)
	if Areas.away(): return
	_draw_residents()
	guards.draw(self)
	npcs.draw(self)

# Penjaga digambar oleh defense/guards.gd.
func _draw_residents():
	var player_pos: Vector2 = get_parent().player.position
	var colors = {"farmer":Color("64c96b"),"woodcutter":Color("b9854c"),"miner":Color("aab4c0")}
	for i in Game.s.residents.size():
		var resident: Dictionary = Game.s.residents[i]
		if str(resident.get("profession", "farmer")) == "guard": continue
		var at: Vector2 = Village.activity_target(resident, i, player_pos)
		draw_line(at + Vector2(-9, 0), at + Vector2(9, 0), Color("28221c"), 3.0)
		draw_circle(at + Vector2(0, -8), 5.0, Color("e9bd8c"))
		draw_rect(Rect2(at + Vector2(-5, -3), Vector2(10, 13)), colors.get(str(resident.get("profession", "farmer")), Color.WHITE))
		draw_string(ThemeDB.fallback_font, at + Vector2(9, 2), str(resident.get("name", "Penduduk")), HORIZONTAL_ALIGNMENT_LEFT, 100, 10, Color.WHITE)
