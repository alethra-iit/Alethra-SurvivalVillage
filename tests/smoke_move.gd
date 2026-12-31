extends Node
# Pindah bangunan: pilih, batal, pasang di tempat baru, dan larangan saat raid.
const ContextAction = preload("res://scripts/context_action.gd")
var fails := 0
var main

func check(ok: bool, what: String):
	if not ok:
		fails += 1
		print("GAGAL: " + what)

func add(kind: String, at: Vector2) -> Dictionary:
	var t: Dictionary = main.world.Gen.node(kind, at, Game.buildings[kind].hp)
	t.merge({"level":2, "paid":{}, "rotation":0, "under_construction":false, "construction_left":0.0}, true)
	Game.s.things.append(t)
	return t

func _ready():
	load("res://scripts/save.gd").dir = "user://smoke_move/"
	DirAccess.make_dir_recursive_absolute("user://smoke_move/")
	main = load("res://main.tscn").instantiate()
	add_child(main)
	main.new_game(1)
	main.menu.close()
	main.set_process(false)
	var w = main.world
	Game.s.things = []
	var house := add("house", Vector2(-150, -150))
	var bench := add("workbench", Vector2(150, -150))
	var wood: int = Game.count("wood")

	# Pilih dari sisi kiri rumah, lewat tombol AKSI yang sebenarnya.
	main.player.position = Vector2(-240, -160)
	check(w.begin_pick() and w.building_mode(), "mode pilih")
	ContextAction.plan(main).run.call()
	check(is_same(w.moving, house) and not w.picking and w.selected_build_id() == "house", "rumah terpilih")
	check(house.x == -150.0, "belum boleh berpindah")

	# Batal: tidak ada yang berubah.
	w.build = ""
	check(w.moving.is_empty() and house.x == -150.0 and not w.building_mode(), "batal")

	# Geser sedikit (menimpa tempat lama sendiri) boleh; menimpa bangunan lain tidak.
	w.start_move(house)
	check(not w.finish_move(Vector2(120, -150)) and not w.moving.is_empty(), "tidak boleh menimpa workbench")
	check(w.finish_move(Vector2(-130, -140)), "geser sedikit")
	check(house.x == -130.0 and house.y == -140.0 and int(house.level) == 2, "posisi dan level")
	check(Game.s.things.size() == 2 and Game.count("wood") == wood and not w.building_mode(), "gratis, tanpa salinan")

	# Lewat AKSI dengan titik di depan pemain.
	w.start_move(bench)
	main.player.position = Vector2(100, 100)
	main.player.face = Vector2.RIGHT
	ContextAction.plan(main).run.call()
	check(bench.x == 192.0 and bench.y == 100.0, "pasang lewat AKSI: %s,%s" % [bench.x, bench.y])

	# Rotasi ikut tersimpan.
	w.start_move(bench)
	w.rotate_build()
	check(w.finish_move(Vector2(150, 120)) and int(bench.rotation) == 1, "rotasi")

	# Mulai bangun baru membatalkan pindah: tidak boleh memindah bangunan lama.
	w.start_move(house)
	load("res://scripts/building_system.gd").begin_build(w, "workbench")
	check(w.moving.is_empty(), "bangun baru membatalkan pindah")
	w.build = ""

	# Raid: tidak bisa memulai, dan yang sedang berjalan batal.
	w.start_move(house)
	Game.s.raid = {"phase":"active"}
	check(not w.finish_move(Vector2(0, 200)) and house.x == -130.0 and not w.building_mode(), "raid membatalkan")
	check(not w.begin_pick() and not w.start_move(house), "raid menolak")
	Game.s.raid = {"phase":"none"}

	# Posisi baru tersimpan di save.
	Game.save_game()
	check(Game.load_game() and Game.s.things.any(func(t): return t.k == "house" and t.x == -130.0), "tersimpan")

	print("SMOKE MOVE OK" if fails == 0 else "SMOKE MOVE GAGAL: %d" % fails)
	get_tree().quit(0 if fails == 0 else 1)
