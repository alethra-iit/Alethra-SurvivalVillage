extends Node
const Save = preload("res://scripts/save.gd"); const ItemDB = preload("res://scripts/item_db.gd"); const Inventory = preload("res://scripts/inventory.gd")
var fails = 0
func check(ok, what):
	if not ok: fails += 1; print("GAGAL: " + what)
func frames(n):
	for i in n: await get_tree().process_frame
func total_map(bag: Array) -> Dictionary:
	var m = {}
	for s in bag:
		var id = Inventory.slot_id(s)
		if id != "": m[id] = int(m.get(id, 0)) + Inventory.slot_qty(s)
	return m
func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS; Save.dir = "user://smoke_inv/"; DirAccess.make_dir_recursive_absolute(Save.dir)
	for f in DirAccess.get_files_at(Save.dir): DirAccess.remove_absolute(Save.dir + f)
	check(ItemDB.validate(Game.items).is_empty(), "items.json valid")
	var main = load("res://main.tscn").instantiate(); main.process_mode = Node.PROCESS_MODE_PAUSABLE; add_child(main); await frames(4); main.menu.close()
	var panel = main.hud.get_parent().get_child(1); var ui = main.inv_ui
	panel.run("items"); check(Game.count("wood") == 35 and Game.count("food") == 23 and Game.count("leather") == 20, "+Bahan total")
	var wi = Inventory.find_first(Game.s.bag, "wood"); var sp = Inventory.split_stack(Game.s.bag, wi)
	check(sp >= 0 and Game.count("wood") == 35, "bagi stack"); check(Inventory.swap_or_merge(Game.s.bag, Game.items, sp, wi) == "merged" and Game.count("wood") == 35, "gabung stack")
	panel.run("inv_pack"); var before_totals = total_map(Game.s.bag)
	for mode in ["category", "rarity", "name", "qty"]:
		Inventory.compact_and_sort(Game.s.bag, Game.items, mode); check(total_map(Game.s.bag) == before_totals, "sortir %s" % mode)
	main.act("inv"); await frames(2); check(ui.visible and get_tree().paused, "TAS buka")
	main.menu.go_back(); check(not ui.visible and not main.menu.visible and not get_tree().paused, "Back tutup TAS")
	Game.slot = 1; var snap_totals = total_map(Game.s.bag); check(main.save_game(), "simpan v5")
	panel.run("inv_clear"); check(main.load_slot(1) and total_map(Game.s.bag) == snap_totals, "round-trip v5")
	var giant = '{"version":3,"pos":[0,60],"hp":100,"lvl":2,"xp":0,"sword":1,"day":7,"t":0.2,"saved_at":1000,"inv":{"wood":500,"stone":400,"food":250,"leather":100},"things":[]}'
	var gf = FileAccess.open(Save.path(3), FileAccess.WRITE); gf.store_string(giant); gf.close()
	check(main.load_slot(3) and Game.count("wood") == 500 and Game.count("stone") == 400 and Game.count("food") == 250 and Game.count("leather") == 100 and Game.s.bag.size() > Inventory.SLOTS and str(Game.s.equipment.main_hand.get("id", "")) == "iron_sword", "migrasi raksasa + pedang lama")
	for file in DirAccess.get_files_at(Save.dir): DirAccess.remove_absolute(Save.dir + file)
	print("SMOKE INV OK" if fails == 0 else "SMOKE INV GAGAL: %d" % fails)
	get_tree().quit(0 if fails == 0 else 1)
