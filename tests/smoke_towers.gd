extends Node
# Menara besar (Tahap 3E): save lama, benteng, AKSI, collision, kedalaman, dan penjaga.
const Save = preload("res://scripts/save.gd")
const Solid = preload("res://scripts/world/solid.gd")
const Lots = preload("res://scripts/world/lots.gd")
const BuildingSystem = preload("res://scripts/building_system.gd")
const Towers = preload("res://scripts/defense/towers.gd")
const Guards = preload("res://scripts/defense/guards.gd")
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

func _ready():
	Save.dir = "user://smoke_towers/"
	DirAccess.make_dir_recursive_absolute(Save.dir)
	main = load("res://main.tscn").instantiate()
	add_child(main)
	main.new_game(1)
	main.menu.close()
	main.set_process(false)
	var w = main.world

	# Save lama: menara di dalam benteng tidak boleh pindah.
	Game.s.things = []
	var keep := add("archer_tower", Vector2(240, 240))
	for o in [Vector2(-48, -48), Vector2(48, -48), Vector2(-48, 48), Vector2(48, 48), Vector2(-96, 0), Vector2(96, 0)]:
		add("stone_wall", Vector2(240, 240) + o)
	# Menara rapat dengan rumah dan ladang: digeser; pemain di dalam alas dikeluarkan.
	add("house", Vector2(-300, -100))
	var near := add("tower", Vector2(-230, -100))
	near.level = 3
	near.hp = 90.0
	add("farm", Vector2(-180, -100))
	add("tree", Vector2(-230, -60))
	main.player.position = Vector2(-228, -96)
	var count: int = Game.s.things.filter(func(t): return Game.buildings.has(t.k)).size()
	Game.save_game()
	check(Game.load_game(), "save dimuat")
	check(Game.s.things.filter(func(t): return Game.buildings.has(t.k)).size() == count, "jumlah bangunan berubah")
	check(Game.s.things.any(func(t): return t.k == "archer_tower" and t.x == 240.0 and t.y == 240.0), "menara dalam benteng tidak boleh pindah")
	for t in Game.s.things:
		if not Lots.big(t.k): continue
		for o in Game.s.things:
			if not is_same(t, o): check(not Lots.clash(Vector2(t.x, t.y), o, t.k), "%s masih menimpa %s" % [t.k, o.k])
	check(Game.s.things.any(func(t): return t.k == "tower" and int(t.level) == 3 and float(t.hp) == 90.0), "level dan HP tetap")
	var inside := Solid.body(Vector2(Game.s.pos[0], Game.s.pos[1]))
	check(not Game.s.things.any(func(t): return t.k in Solid.TOWERS and Solid.hits(t, inside, [])), "pemain masih di dalam menara")
	check(Lots.tidy(Game.s) == 0, "penataan harus sekali saja")

	for kind in Solid.TOWERS:
		Game.s.things = []
		var t := add(kind, Vector2(-200, -150))
		var at := Vector2(t.x, t.y)
		for x in [-30.0, 0.0, 30.0]:
			var p := at + Vector2(x, 34)
			check(w.nearest(p, 60) == t, "%s tidak terjangkau dari depan x=%s" % [kind, x])
			check(not Solid.hits(t, Solid.body(p), []), "%s: depan harus bisa dipijak x=%s" % [kind, x])
		check(w.blocked(at + Vector2(-32, -10)) and w.blocked(at + Vector2(32, -10)), "%s: sisi harus padat" % kind)
		main.player.position = at + Vector2(0, 34)
		main.act("use")
		check(main.menu.screen != "", "%s: AKSI membuka layar" % kind)
		main.menu.close()

		for face in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]:
			var p := Vector2(-500, 300)
			var spot: Vector2 = BuildingSystem.target(kind, p, p + face * 56)
			check(not Solid.hits({"k":kind, "x":spot.x, "y":spot.y}, Solid.body(p), []), "%s menimpa pemain, arah %s" % [kind, face])
		check(not w.can_place(at + Vector2(90, 0), kind), "%s: berdempetan ditolak" % kind)
		check(w.can_place(at + Vector2(130, 0), kind), "%s: berjarak diterima" % kind)
		check(w.can_place(Vector2(-96, -144), "wall"), "%s: tembok di samping boleh" % kind)

		# Tembakan keluar dari puncak; jangkauan tetap dihitung dari alas.
		main.enemies.clear()
		main.world.shots.clear()
		main.enemies.spawn("orc", at + Vector2(200, 0), false)
		t.cd = 0.0
		Towers.tick(0.1, main.enemies.alive(), main.world.shots)
		check(main.world.shots.size() == 1 and main.world.shots[0][0] == at + Solid.SHOT[kind], "%s: titik tembak" % kind)
		main.enemies.clear()

		# Pos penjaga di luar alas, dari menara di mana pun.
		for where in [Vector2(-200, -150), Vector2(200, 150), Vector2(0, -250), Vector2(0, 250)]:
			t.x = where.x
			t.y = where.y
			for order in 3:
				var post := Guards.post_of(order, [where])
				check(not Solid.hits(t, Solid.body(post), []), "%s: penjaga di dalam alas %s" % [kind, where])
		t.x = at.x
		t.y = at.y

		var img: Image = load("res://assets/sprites/%s.png" % ("tower" if kind == "tower" else "tower_archer")).get_image()
		var out := 0
		for y in img.get_height():
			for x in img.get_width():
				if img.get_pixel(x, y).a >= 0.9 and not Solid.BIG_ART[kind].has_point(Vector2(x - 48, y - 104) * 2): out += 1
		check(out == 0, "%s: %d piksel di luar luas gambar" % [kind, out])

	print("SMOKE TOWERS OK" if fails == 0 else "SMOKE TOWERS GAGAL: %d" % fails)
	get_tree().quit(0 if fails == 0 else 1)
