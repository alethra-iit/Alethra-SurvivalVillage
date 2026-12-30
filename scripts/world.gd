extends Node2D
const Art = preload("res://scripts/world/art.gd")
const Gen = preload("res://scripts/world/gen.gd")
const BuildingSystem = preload("res://scripts/building_system.gd")
const Village = preload("res://scripts/village_system.gd")
const KINDS = ["", "farm", "house", "tower", "wall", "workbench", "blacksmith", "chicken_coop", "cow_shed", "kitchen", "warehouse"]
var build = ""
var build_rotation = 0
var shots = []

func pos(t): return Vector2(t.x, t.y)

func nearest(p, reach):
	var best = null
	for t in Game.s.things:
		var d = p.distance_to(pos(t))
		if d < reach:
			reach = d
			best = t
	return best

func is_solid(k) -> bool:
	return Game.resources[k].solid if Game.resources.has(k) else k != "farm"

func blocked(p):
	for t in Game.s.things:
		if p.distance_to(pos(t)) < 24 and is_solid(t.k): return true
	return false

func can_place(p):
	return p.length() < 420 and nearest(p, 52) == null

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
	if Game.resources.has(t.k):
		harvest(t)
	elif t.k == "farm":
		if t.get("under_construction", false): Game.msg = "Ladang masih dibangun"
		else: get_parent().menu.open_farm(t)
	elif Game.buildings.has(t.k):
		var data = Game.buildings[t.k]
		if t.get("under_construction", false):
			Game.msg = "%s masih dibangun (%.0f detik)" % [data.name, float(t.get("construction_left", 0.0))]
		elif float(t.hp) < float(data.hp) * int(t.get("level", 1)) and Game.pay(Game.recipes.repair.cost):
			t.hp = minf(float(data.hp) * int(t.get("level", 1)), float(t.hp) + float(Game.recipes.repair.hp))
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
	var n = int(r.per_hit)
	if r.has("tool") and Game.count(r.tool) > 0: n += int(r.bonus)
	var added = Game.add(r.item, n)
	if added <= 0:
		Game.msg = "Gudang penuh; sumber daya belum diambil"
		return
	t.hp -= 1
	Game.msg = "+%d %s" % [added, Game.items[r.item].name]
	if t.hp <= 0:
		Game.s.things.erase(t)
		Game.s.depleted.append({"k":t.k, "x":t.x, "y":t.y, "left":float(r.respawn)})

# Muncul kembali bila waktunya habis dan tempatnya kosong.
func respawn(delta, player_pos):
	for i in range(Game.s.depleted.size() - 1, -1, -1):
		var d = Game.s.depleted[i]
		d.left -= delta
		var p = pos(d)
		if d.left <= 0 and p.distance_to(player_pos) > 60 and nearest(p, 40) == null:
			Game.s.things.append(Gen.node(d.k, p, Game.resources[d.k].hp))
			Game.s.depleted.remove_at(i)

# Ada stasiun jenis "kind" di dekat p?
func near_station(p, kind) -> bool:
	return Game.s.things.any(func(t): return t.k == kind and not t.get("under_construction", false) and p.distance_to(pos(t)) < 90)

func tick(delta, enemies):
	BuildingSystem.tick(delta)
	respawn(delta, get_parent().player.position)
	for t in Game.s.things:
		
		if t.k == "tower":
			t.cd = t.get("cd", 0.0) - delta
			if t.cd <= 0:
				for e in enemies:
					if e.position.distance_to(pos(t)) < 220:
						e.hurt(8)
						shots.append([pos(t), e.position, 0.15])
						t.cd = 1.0
						break
	for sh in shots: sh[2] -= delta
	shots = shots.filter(func(sh): return sh[2] > 0)
	queue_redraw()

func _draw():
	Art.paint(self)
	_draw_residents()

func _draw_residents():
	var player_pos: Vector2 = get_parent().player.position
	var colors = {"farmer":Color("64c96b"),"woodcutter":Color("b9854c"),"miner":Color("aab4c0"),"guard":Color("e65a5a")}
	for i in Game.s.residents.size():
		var resident: Dictionary = Game.s.residents[i]
		var at: Vector2 = Village.activity_target(resident, i, player_pos)
		draw_line(at + Vector2(-9, 0), at + Vector2(9, 0), Color("28221c"), 3.0)
		draw_circle(at + Vector2(0, -8), 5.0, Color("e9bd8c"))
		draw_rect(Rect2(at + Vector2(-5, -3), Vector2(10, 13)), colors.get(str(resident.get("profession", "farmer")), Color.WHITE))
		draw_string(ThemeDB.fallback_font, at + Vector2(9, 2), str(resident.get("name", "Penduduk")), HORIZONTAL_ALIGNMENT_LEFT, 100, 10, Color.WHITE)
