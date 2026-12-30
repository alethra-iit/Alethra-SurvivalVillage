extends Node
# Tes ukuran pohon: campuran awal, hasil kayu per ukuran, tumbuh, dan muat ulang.
const Trees = preload("res://scripts/world/trees.gd")
const Save = preload("res://scripts/save.gd")
var fails := 0

func check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		print("GAGAL: " + what)

func _ready():
	var main = load("res://main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	Game.fresh(); main.reset(); main.menu.close()
	var count := [0, 0, 0, 0]
	for t in Game.s.things:
		if t.k == "tree": count[Trees.stage(t)] += 1
	for d in Game.s.depleted: count[Trees.stage(d)] += 1
	print("desa bibit/kecil/sedang/dewasa: ", count)
	check(count.min() > 0, "semua ukuran ada")
	for row in [[1, 1], [2, 2], [3, 3]]:
		Game.fresh(); main.reset(); main.menu.close()
		Game.s.depleted = []
		var t = main.world.Gen.node("tree", Vector2(500, 0), 3)
		if row[0] < 3:
			t.merge({"span":90.0, "left":90.0 * (3.0 - row[0] - 0.5) / 3.0})
			t.hp = Trees.hp_for("tree", row[0])
		Game.s.things = [t]
		var before := Game.count("wood")
		var hits := 0
		while t in Game.s.things and hits < 9:
			main.world.harvest(t); hits += 1
		check(hits == row[1], "jumlah tebasan ukuran %d: %d" % [row[0], hits])
		print("ukuran ", row[0], " kayu ", Game.count("wood") - before)
	var waiting: Dictionary = Game.s.depleted[0]
	main.player.position = Vector2.ZERO
	main.world.respawn(10, main.player.position)
	check(Game.s.things.is_empty(), "bibit belum bisa ditebang")
	main.world.respawn(25, main.player.position)
	check(Game.s.depleted.is_empty() and Trees.stage(Game.s.things[0]) == 1 and Game.s.things[0].hp == 1, "jadi kecil")
	var loaded: Dictionary = Save.migrate(JSON.parse_string(JSON.stringify(Game.s)), Game.s.duplicate(true))
	check(Trees.stage(loaded.things[0]) == 1, "ukuran tersimpan")
	main.world.respawn(30, main.player.position)
	check(Trees.stage(Game.s.things[0]) == 2 and Game.s.things[0].hp == 2, "jadi sedang")
	main.world.respawn(40, main.player.position)
	check(not Game.s.things[0].has("left") and Game.s.things[0].hp == 3, "jadi dewasa")
	Game.s.things = []
	Game.s.depleted = [waiting]
	waiting.left = 90.0
	main.world.respawn(500, main.player.position)
	check(Trees.stage(Game.s.things[0]) == 3 and Game.s.things[0].hp == 3, "lompatan waktu langsung dewasa")
	print("SMOKE TREES OK" if fails == 0 else "SMOKE TREES GAGAL")
	get_tree().quit(1 if fails else 0)
