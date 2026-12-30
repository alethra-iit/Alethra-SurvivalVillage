extends Node
const Save = preload("res://scripts/save.gd")
const Farming = preload("res://scripts/farming.gd")
var fails = 0
func check(ok, what):
	if not ok:
		fails += 1
		print("GAGAL: " + what)

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	Save.dir = "user://smoke_farming/"
	DirAccess.make_dir_recursive_absolute(Save.dir)
	var main = load("res://main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	main.menu.close()
	main.set_process(false)
	Game.fresh()
	main.reset()
	Game.s.things = []
	Game.add("hoe", 1)
	Game.add("carrot_seed", 2)
	Game.add("fertilizer", 1)
	check(Game.crops.size() >= 5, "minimal lima tanaman")
	var plot = main.world.Gen.node("farm", Vector2.ZERO, 40)
	Game.s.things.append(plot)
	main.menu.open_farm(plot)
	check(main.menu.screen == "farm" and main.menu.farm_screen != null, "layar ladang dibuka")
	main.menu.close()
	check(Farming.till(plot), "cangkul")
	check(Farming.plant(plot, "carrot"), "tanam")
	check(Game.count("carrot_seed") == 1, "benih berkurang")
	check(Farming.water(plot), "siram")
	Farming.tick(80.0)
	check(float(plot.growth) > 0.9, "pertumbuhan saat disiram")
	check(Farming.fertilize(plot), "pupuk")
	Farming.tick(20.0)
	check(Farming.harvest(plot), "panen")
	check(Game.count("carrot") == 5, "hasil unggul dengan pupuk")
	check(not Farming.harvest(plot), "tidak panen dua kali")
	Game.s.things.append(main.world.Gen.node("chicken_coop", Vector2(50,0), 90))
	Game.s.things.append(main.world.Gen.node("cow_shed", Vector2(100,0), 140))
	Farming.daily_produce()
	check(Game.count("egg") == 2 and Game.count("milk") == 1, "hasil kandang harian")
	Game.s.inv.merge({"carrot":2,"potato":1,"milk":1}, true)
	var Crafting = load("res://scripts/crafting/crafting.gd")
	check(Crafting.craft("stew", true), "memasak sup")
	check(Game.count("stew") == 1 and Game.count("carrot") == 0, "bahan masakan terpakai")
	var migrated = Save.migrate({"version":7,"inv":{"wood":7},"things":[{"k":"farm","x":0,"y":0,"hp":40,"g":0.4}]}, Game.base_state())
	check(int(migrated.version) == Save.VERSION and migrated.things[0].get("soil", false) == false, "migrasi v7 ke v10")
	print("SMOKE FARMING OK" if fails == 0 else "SMOKE FARMING GAGAL: %d" % fails)
	get_tree().quit(0 if fails == 0 else 1)
