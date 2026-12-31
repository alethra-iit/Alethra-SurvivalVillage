extends Node
# Bengkel besar (Tahap 3C): save lama, jarak bangun, AKSI dari depan, dan collision.
const Save = preload("res://scripts/save.gd")
const Solid = preload("res://scripts/world/solid.gd")
const Lots = preload("res://scripts/world/lots.gd")
const BuildingSystem = preload("res://scripts/building_system.gd")
var fails := 0
var main

func check(ok: bool, what: String):
	if not ok:
		fails += 1
		print("GAGAL: " + what)

func add(kind: String, at: Vector2) -> Dictionary:
	var hp = Game.buildings[kind].hp if Game.buildings.has(kind) else Game.resources[kind].hp
	var t: Dictionary = main.world.Gen.node(kind, at, hp)
	t.merge({"level":1, "paid":{}, "rotation":0, "under_construction":false, "construction_left":0.0}, true)
	Game.s.things.append(t)
	return t

func bad(t: Dictionary) -> int:
	var at := Vector2(t.x, t.y)
	var n := 1 if Lots.campfire_clash(at, t.k) else 0
	for o in Game.s.things:
		if not is_same(t, o) and Lots.clash(at, o, t.k): n += 1
	return n

func _ready():
	Save.dir = "user://smoke_workshop/"
	DirAccess.make_dir_recursive_absolute(Save.dir)
	main = load("res://main.tscn").instantiate()
	add_child(main)
	main.new_game(1)
	main.menu.close()
	main.set_process(false)
	var w = main.world

	# Save lama: meja kerja rapat dengan rumah, ladang, dan pohon; pemain berdiri di sampingnya.
	Game.s.things = []
	var house := add("house", Vector2(-400, -200))
	var bench := add("workbench", Vector2(-340, -200))
	bench.level = 3
	bench.hp = 111.0
	var other := add("workbench", Vector2(500, 300))
	add("farm", Vector2(-290, -200))
	add("tree", Vector2(530, 300))
	main.player.position = Vector2(455, 312)
	Game.save_game()
	check(Game.load_game(), "save dimuat")
	var all: Array = Game.s.things.filter(func(t): return t.k == "workbench")
	check(all.size() == 2, "jumlah bengkel berubah")
	for t in all: check(bad(t) == 0, "bengkel masih tumpang tindih di %s,%s" % [t.x, t.y])
	check(Game.s.things.any(func(t): return t.k == "house" and t.x == -400.0 and t.y == -200.0), "rumah tidak boleh pindah")
	check(Game.s.things.any(func(t): return t.k == "workbench" and int(t.level) == 3 and float(t.hp) == 111.0), "level dan HP tetap")
	check(Game.s.things.any(func(t): return t.k == "workbench" and t.x == 500.0 and t.y == 300.0), "bengkel tanpa tabrakan tidak boleh pindah")
	var inside := Solid.body(Vector2(Game.s.pos[0], Game.s.pos[1]))
	check(not all.any(func(t): return Solid.hits(t, inside, [])), "pemain masih di dalam bengkel")
	check(Lots.tidy(Game.s) == 0, "penataan harus sekali saja")

	# AKSI dan stasiun: sepanjang muka depan, dari pintu sampai meja kerja.
	Game.s.things = []
	var t := add("workbench", Vector2(-200, -150))
	var at := Vector2(t.x, t.y)
	for x in [-52.0, 0.0, 40.0, 70.0]:
		var p := at + Vector2(x, 34)
		check(w.nearest(p, 60) == t and w.near_station(p, "workbench"), "tidak terjangkau dari depan x=%s" % x)
		check(not Solid.hits(t, Solid.body(p), []), "depan bengkel harus bisa dipijak x=%s" % x)
	check(not w.near_station(at + Vector2(0, 140), "workbench"), "terlalu jauh tidak boleh")
	check(w.blocked(at + Vector2(-70, -10)) and w.blocked(at + Vector2(70, -10)), "sisi bengkel padat")
	main.player.position = at + Vector2(40, 34)
	main.act("use")
	check(main.menu.screen == "craft" and main.menu.crafting.tab == "workbench", "AKSI membuka resep")
	main.menu.close()

	# Pasang dari empat arah: alas tidak menimpa pemain.
	for face in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]:
		var p := Vector2(-500, 300)
		var spot: Vector2 = BuildingSystem.target("workbench", p, p + face * 56)
		check(not Solid.hits({"k":"workbench", "x":spot.x, "y":spot.y}, Solid.body(p), []), "menimpa pemain, arah %s" % face)
	check(not w.can_place(Vector2(-60, -150), "workbench"), "berdempetan ditolak")
	check(w.can_place(Vector2(30, -150), "workbench"), "berjarak diterima")

	# Monster berhenti di tepi alas.
	var enemy = load("res://scripts/enemy.gd").new()
	check(enemy.obstacle(at + Vector2(75, 0)) == t, "sisi bengkel menghalangi")
	check(enemy.obstacle(at + Vector2(110, 0)) == null, "luar bengkel bebas")
	enemy.free()

	# Konstanta gambar di solid.gd harus memuat seluruh gambar (tanpa bayangan lembut).
	var img: Image = load("res://assets/sprites/workshop.png").get_image()
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a < 0.9: continue
			if not Solid.WORKSHOP_ART.has_point(Vector2(x - 48, y - 72) * 2):
				check(false, "piksel di luar WORKSHOP_ART: %d,%d" % [x, y])
				break

	print("SMOKE WORKSHOP OK" if fails == 0 else "SMOKE WORKSHOP GAGAL: %d" % fails)
	get_tree().quit(0 if fails == 0 else 1)
