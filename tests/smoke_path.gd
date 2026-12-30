extends Node
# Pejalan kaki memutari tembok lewat gerbang, tidak menembusnya.
const Save = preload("res://scripts/save.gd")
const Solid = preload("res://scripts/world/solid.gd")
const Path = preload("res://scripts/world/path.gd")
var fails := 0
var main

func check(ok: bool, what: String):
	if not ok:
		fails += 1
		print("GAGAL: " + what)

func node(kind: String, at: Vector2):
	var t: Dictionary = main.world.Gen.node(kind, at, Game.buildings[kind].hp)
	t.merge({"level":1, "paid":{}, "rotation":0, "under_construction":false, "construction_left":0.0}, true)
	Game.s.things.append(t)

# Berjalan sampai 30 detik; mengembalikan posisi akhir dan memeriksa tiap langkah.
func walk(path, from: Vector2, goal: Vector2, what: String) -> Vector2:
	var at := from
	for i in 1800:
		at = path.step("uji", at, goal, 65.0 / 60.0)
		for t in Game.s.things:
			if Solid.blocks(t) and Solid.hits(t, Solid.body(at), Game.s.things):
				check(false, "%s menembus %s di %s" % [what, t.k, at])
				return at
	return at

func _ready():
	Save.dir = "user://smoke_path/"
	DirAccess.make_dir_recursive_absolute(Save.dir)
	main = load("res://main.tscn").instantiate()
	add_child(main)
	main.new_game(1)
	main.menu.close()
	main.set_process(false)
	Game.s.things = []
	for i in range(-5, 6):
		node("gate" if i == 4 else "wall", Vector2(i * 48, -250))
	var from := Vector2(0, -330)
	var goal := Vector2(0, -170)
	var path = Path.new()
	check(walk(path, from, goal, "lewat gerbang").distance_to(goal) < 2.0, "tidak sampai lewat gerbang")
	# Dikurung penuh: berhenti, tetap tidak menembus.
	Game.s.things = []
	for i in range(-2, 3):
		for p in [Vector2(i * 48, -96), Vector2(i * 48, 96)]: node("wall", p)
	for i in range(-1, 2):
		for p in [Vector2(-96, i * 48), Vector2(96, i * 48)]: node("wall", p)
	path.reset()
	var end := walk(path, Vector2.ZERO, Vector2(0, -250), "terkurung")
	check(absf(end.x) < 96 and absf(end.y) < 96, "keluar dari kurungan: %s" % end)
	print("SMOKE PATH OK" if fails == 0 else "SMOKE PATH GAGAL")
	get_tree().quit(1 if fails else 0)
