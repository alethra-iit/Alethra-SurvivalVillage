extends Node
# Gapura: gerbang lebar (bukaan 96 px) yang bisa dibangun dan dipindah.
const Save = preload("res://scripts/save.gd")
const Solid = preload("res://scripts/world/solid.gd")
const Gapura = preload("res://scripts/world/gapura.gd")
const B = preload("res://scripts/building_system.gd")
var fails := 0

func check(ok: bool, what: String):
	if not ok:
		fails += 1
		print("GAGAL: " + what)

func _ready():
	Save.dir = "user://smoke_gate/"
	DirAccess.make_dir_recursive_absolute(Save.dir)
	var main = load("res://main.tscn").instantiate()
	add_child(main)
	main.new_game(1)
	main.menu.close()
	main.set_process(false)
	var world = main.world
	check(Game.s.things.filter(func(t): return t.k == "gapura").size() == 4, "desa baru tanpa 4 gapura")
	var old: Dictionary = Game.s.duplicate(true)
	old.version = 20
	old.things = old.things.filter(func(t): return t.k != "gapura")
	var now: Dictionary = Save.migrate(old, Game.s.duplicate(true))
	check(now.things.filter(func(t): return t.k == "gapura").size() == 4, "save lama tanpa gapura")

	for rot in [0, 1]:
		Game.s.things = []
		Game.s.depleted = []
		Game.s.inv.merge({"wood":99,"stone":99}, true)
		B.begin_build(world, "gapura")
		world.build_rotation = rot
		var c := Vector2(96, -144)
		check(B.place(world, c), "gagal dibangun rot %d" % rot)
		B.tick(60.0)
		var t: Dictionary = Game.s.things[0]
		var along := Gapura.axis(t)
		var through := Vector2(along.y, along.x)
		for off in [-36.0, 0.0, 36.0]:
			var p: Vector2 = c + along * off - Vector2(0, 9)
			check(world.can_move(p - through * 30, p + through * 30), "bukaan tertutup rot %d di %s" % [rot, off])
		check(world.blocked(c + along * 60 - Vector2(0, 9)), "pilar tidak padat")
		check(not world.can_place(c + along * 48, "wall"), "tembok menimpa pilar")
		check(world.can_place(c + along * 96, "wall"), "tembok tidak bisa menempel")
		var wall := {"k":"wall", "x":c.x + along.x * 96, "y":c.y + along.y * 96, "rotation":rot, "hp":200}
		check(Solid.arms(wall, [t, wall]) & (Solid.N if rot == 1 else Solid.W), "tembok tidak tersambung")
		check(world.start_move(t) and world.finish_move(Vector2(-96, 144)), "gagal dipindah")
		B.damage(t, 9999.0)
		check(world.Art.Ruins.cell(t, Game.s.things) >= 0, "tanpa puing")
		world.Art.build(world)
	print("SMOKE GATE OK" if fails == 0 else "SMOKE GATE GAGAL %d" % fails)
	get_tree().quit(0 if fails == 0 else 1)
