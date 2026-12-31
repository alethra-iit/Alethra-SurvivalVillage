extends Node
# Rumah besar (Tahap 3A): save lama, jarak bangun, pintu, pemasangan, dan serangan.
const Save = preload("res://scripts/save.gd")
const Solid = preload("res://scripts/world/solid.gd")
const Lots = preload("res://scripts/world/lots.gd")
const Sleep = preload("res://scripts/time/sleep.gd")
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

func bad_pairs() -> int:
	var n := 0
	for h in Game.s.things:
		if h.k != "house": continue
		if Lots.campfire_clash(Vector2(h.x, h.y)): n += 1
		for o in Game.s.things:
			if not is_same(h, o) and Lots.clash(Vector2(h.x, h.y), o): n += 1
	return n

func _ready():
	Save.dir = "user://smoke_house/"
	DirAccess.make_dir_recursive_absolute(Save.dir)
	main = load("res://main.tscn").instantiate()
	add_child(main)
	main.new_game(1)
	main.menu.close()
	main.set_process(false)

	# Save lama: rumah berjejer rapat, di dekat api unggun, dan menimpa pohon.
	Game.s.things = []
	for x in [300.0, 360.0, 420.0]: add("house", Vector2(x, 200))
	add("house", Vector2(20, 40))
	add("workbench", Vector2(300, 140))
	var lone := add("house", Vector2(-600, -300))
	add("tree", Vector2(-590, -310))
	var before: int = Game.s.things.size()
	Game.save_game()
	check(Game.load_game(), "save dimuat")
	check(bad_pairs() == 0, "masih tumpang tindih: %d" % bad_pairs())
	check(Game.population() == 5, "jumlah rumah berubah")
	var trees: int = Game.s.depleted.filter(func(d): return d.x == -590.0 and d.y == -310.0).size()
	check(trees == 1 and Game.s.things.size() == before - 1, "pohon di bawah rumah disisihkan")
	check(Game.s.things.any(func(t): return t.k == "house" and t.x == -600.0 and t.y == -300.0), "rumah tanpa tabrakan tidak boleh pindah")
	check(Lots.tidy(Game.s) == 0, "penataan harus sekali saja")

	# Jarak bangun.
	Game.s.things = []
	var h := add("house", Vector2(-150, -150))
	check(not main.world.can_place(Vector2(-30, -150), "house"), "rumah berdempetan ditolak")
	check(main.world.can_place(Vector2(30, -150), "house"), "rumah berjarak diterima")
	check(not main.world.can_place(Vector2(-150, -220), "workbench"), "workbench tidak boleh di bawah atap")
	check(main.world.can_place(Vector2(-150, 30), "workbench"), "workbench di depan rumah")
	check(not main.world.can_place(Vector2(0, 60), "house"), "rumah tidak boleh menutup api unggun")

	# Pintu: AKSI dan TIDUR dari depan pintu.
	var door := Vector2(-150, -150) + Solid.HOUSE_DOOR
	check(main.world.nearest(door, 60) == h and Sleep.spot(door) == "house", "pintu")
	check(not Solid.hits(h, Solid.body(door), Game.s.things), "depan pintu harus bisa dipijak")

	# Pasang dari empat arah: alas tidak menimpa pemain.
	for face in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]:
		var p := Vector2(-500, 300)
		var at: Vector2 = BuildingSystem.target("house", p, p + face * 56)
		var t := {"k":"house", "x":at.x, "y":at.y}
		check(not Solid.hits(t, Solid.body(p), []), "rumah menimpa pemain, arah %s" % face)

	# Monster berhenti di tepi alas, bukan masuk ke tengah rumah.
	var enemy = load("res://scripts/enemy.gd").new()
	check(enemy.obstacle(Vector2(-88, -160)) == h, "sisi rumah menghalangi")
	check(enemy.obstacle(Vector2(-60, -160)) == null, "luar rumah bebas")
	enemy.free()

	print("SMOKE HOUSE OK" if fails == 0 else "SMOKE HOUSE GAGAL: %d" % fails)
	get_tree().quit(0 if fails == 0 else 1)
