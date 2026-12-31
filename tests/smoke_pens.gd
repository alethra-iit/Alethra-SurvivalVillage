extends Node
# Kandang besar (Tahap 3D): save lama, jarak bangun, AKSI dari depan, dan collision.
const Save = preload("res://scripts/save.gd")
const Solid = preload("res://scripts/world/solid.gd")
const Lots = preload("res://scripts/world/lots.gd")
const BuildingSystem = preload("res://scripts/building_system.gd")
const PENS := ["chicken_coop", "cow_shed"]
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

func clashes() -> int:
	var n := 0
	for t in Game.s.things:
		if not Lots.big(t.k): continue
		var at := Vector2(t.x, t.y)
		if Lots.campfire_clash(at, t.k): n += 1
		for o in Game.s.things:
			if not is_same(t, o) and Lots.clash(at, o, t.k): n += 1
	return n

func _ready():
	Save.dir = "user://smoke_pens/"
	DirAccess.make_dir_recursive_absolute(Save.dir)
	main = load("res://main.tscn").instantiate()
	add_child(main)
	main.new_game(1)
	main.menu.close()
	main.set_process(false)
	var w = main.world

	# Save lama: kandang rapat (jarak tombol debug lama), dekat rumah, ladang, dan pohon.
	Game.s.things = []
	var house := add("house", Vector2(-400, -200))
	var coop := add("chicken_coop", Vector2(-330, -200))
	var shed := add("cow_shed", Vector2(-260, -200))
	coop.level = 3
	coop.hp = 111.0
	add("farm", Vector2(-200, -200))
	add("tree", Vector2(-260, -160))
	var far := add("cow_shed", Vector2(500, 300))
	main.player.position = Vector2(-262, -196)
	var count: int = Game.s.things.filter(func(t): return Game.buildings.has(t.k)).size()
	Game.save_game()
	check(Game.load_game(), "save dimuat")
	check(Game.s.things.filter(func(t): return Game.buildings.has(t.k)).size() == count, "jumlah bangunan berubah")
	check(clashes() == 0, "masih tumpang tindih")
	check(Game.s.things.any(func(t): return t.k == "house" and t.x == -400.0 and t.y == -200.0), "rumah tidak boleh pindah")
	check(Game.s.things.any(func(t): return t.k == "chicken_coop" and int(t.level) == 3 and float(t.hp) == 111.0), "level dan HP tetap")
	check(Game.s.things.any(func(t): return t.k == "cow_shed" and t.x == 500.0 and t.y == 300.0), "kandang tanpa tabrakan tidak boleh pindah")
	var inside := Solid.body(Vector2(Game.s.pos[0], Game.s.pos[1]))
	check(not Game.s.things.any(func(t): return t.k in PENS and Solid.hits(t, inside, [])), "pemain masih di dalam kandang")
	check(Lots.tidy(Game.s) == 0, "penataan harus sekali saja")

	for kind in PENS:
		Game.s.things = []
		var t := add(kind, Vector2(-200, -150))
		var at := Vector2(t.x, t.y)
		var door: Vector2 = Solid.DOORS[kind]
		for x in [-46.0, 0.0, 46.0]:
			var p := at + door + Vector2(x, 0)
			check(w.nearest(p, 60) == t, "%s tidak terjangkau dari depan x=%s" % [kind, x])
			check(not Solid.hits(t, Solid.body(p), []), "%s: depan harus bisa dipijak x=%s" % [kind, x])
		check(w.nearest(at + Vector2(0, 150), 60) == null, "%s: terlalu jauh tidak boleh" % kind)
		check(w.blocked(at + Vector2(-60, -10)) and w.blocked(at + Vector2(60, -10)), "%s: sisi harus padat" % kind)
		main.player.position = at + door
		main.act("use")
		check(main.menu.screen != "", "%s: AKSI membuka layar" % kind)
		main.menu.close()

		for face in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]:
			var p := Vector2(-500, 300)
			var spot: Vector2 = BuildingSystem.target(kind, p, p + face * 56)
			check(not Solid.hits({"k":kind, "x":spot.x, "y":spot.y}, Solid.body(p), []), "%s menimpa pemain, arah %s" % [kind, face])
		check(not w.can_place(at + Vector2(140, 0), kind), "%s: berdempetan ditolak" % kind)
		check(w.can_place(at + Vector2(220, 0), kind), "%s: berjarak diterima" % kind)

		var enemy = load("res://scripts/enemy.gd").new()
		check(enemy.obstacle(at + Vector2(66, 0)) == t, "%s: sisi menghalangi monster" % kind)
		check(enemy.obstacle(at + Vector2(110, 0)) == null, "%s: luar kandang bebas" % kind)
		enemy.free()

		# Konstanta gambar di solid.gd harus memuat seluruh gambar (tanpa bayangan lembut).
		var img: Image = load("res://assets/sprites/%s.png" % ("coop" if kind == "chicken_coop" else kind)).get_image()
		var out := 0
		for y in img.get_height():
			for x in img.get_width():
				if img.get_pixel(x, y).a >= 0.9 and not Solid.BIG_ART[kind].has_point(Vector2(x - 48, y - 72) * 2): out += 1
		check(out == 0, "%s: %d piksel di luar luas gambar" % [kind, out])

	print("SMOKE PENS OK" if fails == 0 else "SMOKE PENS GAGAL: %d" % fails)
	get_tree().quit(0 if fails == 0 else 1)
