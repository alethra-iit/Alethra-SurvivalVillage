extends Node
# AKSI dan SERANG mengikuti slot yang disorot.
const Save = preload("res://scripts/save.gd")
const ContextAction = preload("res://scripts/context_action.gd")
var fails := 0
var main

func check(ok: bool, what: String):
	if not ok:
		fails += 1
		print("GAGAL: " + what)

func pick(id: String):
	Game.s.quick = [id, "", "", ""]
	main.selected_slot = 0

func _ready():
	Save.dir = "user://smoke_action/"
	DirAccess.make_dir_recursive_absolute(Save.dir)
	main = load("res://main.tscn").instantiate()
	add_child(main)
	main.new_game(1)
	main.menu.close()
	main.set_process(false)
	var at := Vector2(0, -250)
	main.player.position = at
	Game.s.things = []
	var plot: Dictionary = main.world.Gen.node("farm", at, 40)
	Game.s.things.append(plot)
	Game.add("hoe", 1)
	Game.add("carrot_seed", 1)

	pick("hoe")
	check(ContextAction.plan(main).get("item") == "hoe", "ikon cangkul")
	main.act("use")
	check(plot.soil, "AKSI mencangkul")
	pick("carrot_seed")
	main.act("use")
	check(plot.crop == "carrot", "AKSI menanam")
	check(ContextAction.plan(main).get("cell") == ContextAction.WATER, "ikon siram")
	main.act("use")
	check(plot.water > 0, "AKSI menyiram")
	plot.growth = 1.0
	main.act("use")
	check(plot.crop == "" and Game.count("carrot") > 0, "AKSI memanen")

	Game.s.things = [main.world.Gen.node("tree", at, 3)]
	Game.add("axe", 1)
	pick("axe")
	var wood := Game.count("wood")
	check(ContextAction.plan(main).get("item") == "axe", "ikon kapak")
	main.act("use")
	check(Game.count("wood") > wood, "AKSI menebang")

	Game.add("food", 1)
	pick("food")
	Game.s.hp = 10
	main.act("use")
	check(Game.s.hp > 10, "AKSI makan")
	main.use_quick(0)
	check(main.selected_item() == "", "tekan lagi melepas slot")
	var Crafting = load("res://scripts/crafting/crafting.gd")
	Game.s.things = []
	check("sword" in Crafting.ids("workbench") and "sword" in Crafting.ids("blacksmith"), "pedang baru di kedua resep")
	Game.s.inv.wood = 50
	Game.s.inv.stone = 50
	check(Crafting.craft("sword", true, "workbench"), "tempa pedang dari Resep")
	check("sword" not in Crafting.ids("workbench") and "sword" in Crafting.ids("blacksmith"), "tingkatkan hanya di Pandai Besi")
	Game.s.equip.main_hand = null
	Game.s.gear = [{"id":"spear", "lv":1}, {"id":"bow", "lv":1}]
	main.next_weapon()
	check(Game.Gear.weapon_type() == "spear", "slot senjata memasang tombak")
	main.next_weapon()
	main.next_weapon()
	check(Game.Gear.weapon_type() == "spear" and Game.s.gear.size() == 1, "slot senjata berputar")
	if fails == 0: print("SMOKE ACTION OK")
	get_tree().quit(1 if fails else 0)
