extends Node
# Hiasan sebagai bangunan: ada di game baru, bisa dibangun, dipindah, dibongkar, dan
# ditambahkan sekali ke save lama.
const Save = preload("res://scripts/save.gd")
const Decor = preload("res://scripts/world/decor.gd")
const B = preload("res://scripts/building_system.gd")
var fails := 0

func check(ok: bool, what: String):
	if not ok:
		fails += 1
		print("GAGAL: " + what)

func decos() -> Array:
	return Game.s.things.filter(func(t): return Decor.is_deco(t.k))

func _ready():
	Save.dir = "user://smoke_market/"
	DirAccess.make_dir_recursive_absolute(Save.dir)
	var main = load("res://main.tscn").instantiate()
	add_child(main)
	main.new_game(1)
	main.menu.close()
	main.set_process(false)
	var world = main.world
	check(decos().size() > 0, "desa baru tanpa hiasan")
	for k in Decor.KINDS: check(Game.buildings.has("deco_" + k), "data %s hilang" % k)

	var old: Dictionary = Game.s.duplicate(true)
	old.version = 19
	old.things = old.things.filter(func(t): return not Decor.is_deco(t.k))
	var moved: Dictionary = Save.migrate(old, Game.s.duplicate(true))
	check(moved.things.filter(func(t): return Decor.is_deco(t.k)).size() == decos().size(), "save lama tidak mendapat hiasan")

	Game.s.things = []
	Game.s.depleted = []
	Game.s.inv.merge({"wood":99,"stone":99,"food":99,"fiber":99}, true)
	for k in Decor.KINDS:
		var id: String = "deco_" + k
		Game.s.things = []
		B.begin_build(world, id)
		check(B.place(world, Vector2(100, 100)), id + " gagal dibangun")
		B.tick(60.0)
		var t: Dictionary = Game.s.things[0]
		check(B.working(t), id + " tidak selesai")
		check(world.start_move(t), id + " tidak bisa dipilih")
		check(world.finish_move(Vector2(-100, 100)) and t.x == -100.0, id + " gagal dipindah")
		check(world.blocked(Vector2(-100, 91)), id + " tidak padat")
		B.damage(t, 9999.0)
		check(world.Art.Ruins.cell(t, Game.s.things) == world.Art.Ruins.CELLS.find(id), id + " tanpa puing sendiri")
		check(B.demolish(t) and Game.s.things.is_empty(), id + " gagal dibongkar")
	world.Art.build(world)
	print("SMOKE MARKET OK" if fails == 0 else "SMOKE MARKET GAGAL %d" % fails)
	get_tree().quit(0 if fails == 0 else 1)
