extends Node
# Pandai Besi dan Dapur besar (Tahap 3F): save lama, jarak bangun, AKSI dari depan, dan collision.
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
	Save.dir = "user://smoke_stations/"
	DirAccess.make_dir_recursive_absolute(Save.dir)
	main = load("res://main.tscn").instantiate()
	add_child(main)
	main.new_game(1)
	main.menu.close()
	main.set_process(false)
	var w = main.world

	# Save lama: stasiun kecil rapat dengan rumah, bengkel, ladang, tembok, dan pohon.
	Game.s.things = []
	var house := add("house", Vector2(-400, -200))
	var forge := add("blacksmith", Vector2(-340, -200))
	forge.level = 3
	forge.hp = 222.0
	add("kitchen", Vector2(-280, -200))
	add("workbench", Vector2(-340, -130))
	add("farm", Vector2(-230, -200))
	add("wall", Vector2(-336, -144))
	var far := add("kitchen", Vector2(500, 300))
	add("tree", Vector2(540, 300))
	main.player.position = Vector2(450, 312)
	Game.save_game()
	check(Game.load_game(), "save dimuat")
	var all: Array = Game.s.things.filter(func(t): return t.k in ["blacksmith", "kitchen"])
	check(all.size() == 3, "jumlah stasiun berubah")
	for t in all: check(bad(t) == 0, "%s masih tumpang tindih di %s,%s" % [t.k, t.x, t.y])
	check(Game.s.things.any(func(t): return t.k == "house" and t.x == -400.0 and t.y == -200.0), "rumah tidak boleh pindah")
	check(Game.s.things.any(func(t): return t.k == "blacksmith" and int(t.level) == 3 and float(t.hp) == 222.0), "level dan HP tetap")
	check(Game.s.things.any(func(t): return t.k == "kitchen" and t.x == 500.0 and t.y == 300.0), "dapur tanpa tabrakan tidak boleh pindah")
	var inside := Solid.body(Vector2(Game.s.pos[0], Game.s.pos[1]))
	check(not all.any(func(t): return Solid.hits(t, inside, [])), "pemain masih di dalam stasiun")
	check(Lots.tidy(Game.s) == 0, "penataan harus sekali saja")

	for kind in ["blacksmith", "kitchen"]:
		# AKSI: sepanjang muka depan; sisi kiri dan kanan padat.
		Game.s.things = []
		var t := add(kind, Vector2(-200, -150))
		var at := Vector2(t.x, t.y)
		for x in [-60.0, -30.0, 0.0, 30.0, 60.0]:
			var p := at + Vector2(x, 40)
			check(w.nearest(p, 60) == t and w.near_station(p, kind), "%s tidak terjangkau dari depan x=%s" % [kind, x])
			check(not Solid.hits(t, Solid.body(p), []), "depan %s harus bisa dipijak x=%s" % [kind, x])
		check(not w.near_station(at + Vector2(0, 150), kind), kind + ": terlalu jauh tidak boleh")
		check(w.blocked(at + Vector2(-70, -10)) and w.blocked(at + Vector2(70, -10)), "sisi %s padat" % kind)
		check(w.blocked(at + Vector2(-82, 14)) and w.blocked(at + Vector2(82, 14)), "perabot samping %s padat" % kind)
		main.player.position = at + Vector2(30, 40)
		main.act("use")
		check(main.menu.screen == "craft" and main.menu.crafting.tab == kind, "AKSI membuka resep " + kind)
		main.menu.close()

		# Pasang dari delapan arah: alas tidak menimpa pemain.
		for i in 8:
			var p := Vector2(-500, 300)
			var spot: Vector2 = BuildingSystem.target(kind, p, p + Vector2.from_angle(i * PI / 4) * 56)
			check(not Solid.hits({"k":kind, "x":spot.x, "y":spot.y}, Solid.body(p), []), "%s menimpa pemain, arah %d" % [kind, i])
		check(not w.can_place(Vector2(-60, -150), kind), kind + ": berdempetan ditolak")
		check(w.can_place(Vector2(30, -150), kind), kind + ": berjarak diterima")

		# Monster berhenti di tepi alas.
		var enemy = load("res://scripts/enemy.gd").new()
		check(enemy.obstacle(at + Vector2(75, 0)) == t, "sisi %s menghalangi" % kind)
		check(enemy.obstacle(at + Vector2(110, 0)) == null, "luar %s bebas" % kind)
		enemy.free()

		# Konstanta gambar di solid.gd harus memuat seluruh gambar (tanpa asap dan bayangan).
		var img: Image = load("res://assets/sprites/%s.png" % kind).get_image()
		var out := 0
		for y in img.get_height():
			for x in img.get_width():
				if img.get_pixel(x, y).a >= 0.9 and not Solid.BIG_ART[kind].has_point(Vector2(x - 48, y - 72) * 2): out += 1
		check(out == 0, "%s: %d piksel di luar kotak gambar" % [kind, out])

	# Tombol debug "Buat Stasiun": dua stasiun tidak saling menimpa.
	Game.s.things = []
	main.player.position = Vector2(300, 300)
	var panel = load("res://scripts/debug_panel.gd").new()
	panel.main = main
	panel.run("stations")
	check(Game.s.things.size() == 2 and bad(Game.s.things[0]) == 0, "stasiun debug bertumpuk")
	panel.free()

	print("SMOKE STATIONS OK" if fails == 0 else "SMOKE STATIONS GAGAL: %d" % fails)
	get_tree().quit(0 if fails == 0 else 1)
