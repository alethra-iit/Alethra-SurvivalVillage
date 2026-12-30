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
	var G = Game.Gear
	var spear = {"id":"spear", "lv":1}
	var bow = {"id":"bow", "lv":1}
	var shield = {"id":"iron_shield", "lv":1}
	for k in G.SLOTS: Game.s.equip[k] = null
	Game.s.gear = [spear, bow, shield]
	G.equip(shield, "main_hand")
	check(Game.s.equip.main_hand == null, "Tangan Utama hanya senjata")
	G.equip(spear, "main_hand")
	main.next_weapon()
	check(G.weapon_type() == "spear", "tanpa cadangan tidak berganti")
	G.equip(shield, "off_hand")
	main.next_weapon()
	check(G.weapon_type() == "spear" and Game.s.equip.off_hand == shield and main.menu.screen == "", "perisai tidak bisa ditukar")
	var atk = Game.atk()
	var def = G.bonus("def")
	G.equip(bow, "off_hand")
	check(Game.s.equip.off_hand == bow and Game.s.gear == [shield], "senjata masuk Tangan Kedua")
	check(Game.atk() == atk and G.bonus("def") < def, "bonus cadangan tidak dihitung")
	main.next_weapon()
	check(Game.s.equip.main_hand == bow and Game.s.equip.off_hand == spear, "tukar ke cadangan")
	main.next_weapon()
	check(Game.s.equip.main_hand == spear and Game.s.equip.off_hand == bow and Game.s.gear == [shield], "tukar kembali")
	if fails == 0: print("SMOKE ACTION OK")
	get_tree().quit(1 if fails else 0)
