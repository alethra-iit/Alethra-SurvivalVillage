extends Node
# Tahap 3G: pemeriksaan collision, titik interaksi, dan penempatan semua bangunan.
const Save = preload("res://scripts/save.gd")
const Solid = preload("res://scripts/world/solid.gd")
const BuildingSystem = preload("res://scripts/building_system.gd")
const Lots = preload("res://scripts/world/lots.gd")
const Areas = preload("res://scripts/areas/areas.gd")
const Ground = preload("res://scripts/world/ground.gd")
var fails := 0
var main

func check(ok: bool, what: String):
	if not ok:
		fails += 1
		print("GAGAL: " + what)

func add(kind: String, at: Vector2) -> Dictionary:
	var t: Dictionary = main.world.Gen.node(kind, at, Game.buildings[kind].hp)
	t.merge({"level":1, "paid":{}, "rotation":0, "under_construction":false, "construction_left":0.0}, true)
	Game.s.things.append(t)
	return t

func _ready():
	Save.dir = "user://smoke_placement/"
	DirAccess.make_dir_recursive_absolute(Save.dir)
	main = load("res://main.tscn").instantiate()
	add_child(main)
	main.new_game(1)
	main.menu.close()
	main.set_process(false)
	var w = main.world

	# AKSI dari sepanjang muka depan semua bangunan besar.
	for kind in Solid.BIG_ART:
		Game.s.things = []
		var t := add(kind, Vector2(-200, -150))
		var half := 40.0 if kind in Solid.TOWERS else 68.0
		var y: float = Solid.FOOT[kind].end.y + 6.0
		for x in [-half, 0.0, half]:
			var p: Vector2 = Vector2(t.x + x, t.y + y)
			check(w.nearest(p, 60) == t and not Solid.hits(t, Solid.body(p), Game.s.things), "AKSI depan %s x=%s" % [kind, x])
		check(w.nearest(Vector2(t.x, t.y + 160), 60) == null, kind + ": AKSI dari jauh")

	# Dua bangunan besar serapat yang diizinkan tetap bisa dilewati di antaranya.
	for a in Solid.BIG_ART:
		for b in Solid.BIG_ART:
			Game.s.things = []
			var left := add(a, Vector2(-300, -150))
			var dx := 60.0
			while not w.can_place(Vector2(-300 + dx, -150), b): dx += 1.0
			var right := add(b, Vector2(-300 + dx, -150))
			var edge_l := -INF
			var edge_r := INF
			for r in Solid.rects(left, Game.s.things): edge_l = maxf(edge_l, left.x + r.end.x)
			for r in Solid.rects(right, Game.s.things): edge_r = minf(edge_r, right.x + r.position.x)
			check(edge_r - edge_l >= 16.0, "celah %s | %s hanya %s" % [a, b, edge_r - edge_l])

	# Save lama: pemain yang tersimpan di kotak samping yang baru dikeluarkan.
	for kind in Solid.SIDE_EXTRA:
		for f in Solid.SIDE_EXTRA[kind]:
			Game.s.things = []
			var t := add(kind, Vector2(-200, -150))
			Game.s.pos = [t.x + f.get_center().x, t.y + f.get_center().y - 9.0]
			Lots.tidy(Game.s)
			check(not Solid.hits(t, Solid.body(Vector2(Game.s.pos[0], Game.s.pos[1])), Game.s.things), "pemain masih di perabot " + kind)

	# Bangunan kecil dan tembok tidak di api unggun.
	Game.s.things = []
	for kind in ["farm", "warehouse", "wall", "gate", "stone_wall"]:
		check(not w.can_place(Vector2.ZERO, kind), kind + " di atas api unggun")

	# Gudang besar: ladang tidak tertutup atap, pasang tidak menimpa pemain, AKSI membuka Kelola.
	add("warehouse", Vector2(-200, -150))
	check(not w.can_place(Vector2(-200, -205), "farm"), "ladang tertutup atap gudang")
	check(not w.can_place(Vector2(-140, -150), "warehouse"), "gudang berhimpit")
	for i in 8:
		var p := Vector2(-500, 300)
		var spot: Vector2 = BuildingSystem.target("warehouse", p, p + Vector2.from_angle(i * PI / 4) * 56)
		check(not Solid.hits({"k":"warehouse", "x":spot.x, "y":spot.y}, Solid.body(p), []), "gudang menimpa pemain, arah %d" % i)
	main.player.position = Vector2(-170, -110)
	main.act("use")
	check(main.menu.screen == "building", "AKSI membuka layar gudang: " + str(main.menu.screen))
	main.menu.close()

	# Gambar gudang tidak keluar dari kotaknya.
	var img: Image = load("res://assets/sprites/warehouse.png").get_image()
	var out := 0
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a >= 0.9 and not Solid.WAREHOUSE_ART.has_point(Vector2(x - 48, y - 72) * 2): out += 1
	check(out == 0, "gudang: %d piksel di luar kotak gambar" % out)

	# Save lama: gudang kecil yang rapat digeser; level, HP, dan kapasitas tetap.
	Game.s.things = []
	add("house", Vector2(-400, -200))
	var big := add("warehouse", Vector2(-340, -200))
	big.level = 3
	big.hp = 333.0
	add("warehouse", Vector2(-288, -200))
	add("farm", Vector2(-340, -148))
	var tree: Dictionary = w.Gen.node("tree", Vector2(540, 300), Game.resources.tree.hp)
	Game.s.things.append(tree)
	add("warehouse", Vector2(500, 300))
	var room: int = Game.storage_capacity()
	main.player.position = Vector2(548, 320)
	Game.save_game()
	check(Game.load_game(), "save dimuat")
	var houses: Array = Game.s.things.filter(func(t): return t.k == "warehouse")
	check(houses.size() == 3 and Game.storage_capacity() == room, "jumlah atau kapasitas gudang berubah")
	for t in houses:
		var at := Vector2(t.x, t.y)
		check(not Lots.campfire_clash(at, t.k) and not Game.s.things.any(func(o): return not is_same(o, t) and Lots.clash(at, o, t.k)), "gudang masih tumpang tindih di %s,%s" % [t.x, t.y])
	check(houses.any(func(t): return int(t.level) == 3 and float(t.hp) == 333.0), "level dan HP tetap")
	check(houses.any(func(t): return t.x == 500.0 and t.y == 300.0), "gudang tanpa tabrakan tidak boleh pindah")
	var stand := Solid.body(Vector2(Game.s.pos[0], Game.s.pos[1]))
	check(not houses.any(func(t): return Solid.hits(t, stand, [])), "pemain masih di dalam gudang")
	check(Lots.tidy(Game.s) == 0, "penataan harus sekali saja")

	# Lapak: meja padat, pedagang tidak terjepit, bisa diajak bicara dari depan.
	for town in ["tirta", "karang", "kota"]:
		Game.s.area = town
		Areas.ensure(town)
		var d: Dictionary = Game.settlements.list[town]
		var at := Vector2(d.stall[0], d.stall[1])
		check(w.blocked(at + Vector2(0, 12)), town + ": meja lapak harus padat")
		check(w.can_move(at + Vector2(0, 30), at + Vector2(0, 26)) and not w.can_move(at + Vector2(0, 24), at + Vector2(0, 20)), town + ": menembus meja")
		var npc: Dictionary = Game.schedules.people[d.trader]
		for row in npc.routine + [npc.wet, npc.market]:
			check(not w.blocked(Vector2(row.x, row.y)), "%s: pedagang di dalam benda (%s)" % [town, row.act])
		check((at + Vector2(0, 30)).distance_to(at) < float(Game.npcs.talk_range), town + ": bicara dari depan")

	# Papan penunjuk tidak menutup jalan.
	for id in Game.areas:
		Game.s.area = id
		Areas.ensure(id)
		for e in Areas.data().exits:
			var road: Dictionary = Ground._shape(Ground.road_points(e), hash(id + str(e.to)), id == "kota")
			for s in Areas.signs():
				for x in range(-72, 73, 8):
					for y in [14, 20, 26]:
						check(not Ground._near(road, s.at + Vector2(x, y), 0.0), "%s: %s di jalan ke %s" % [id, s.text, e.to])

	print("SMOKE PLACEMENT OK" if fails == 0 else "SMOKE PLACEMENT GAGAL: %d" % fails)
	get_tree().quit(0 if fails == 0 else 1)
