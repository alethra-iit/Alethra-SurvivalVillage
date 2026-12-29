extends Node
const Save = preload("res://scripts/save.gd")
var fails := 0
func check(ok: bool, what: String) -> void:
	if not ok: fails += 1; print("GAGAL: " + what)
func frames(n: int) -> void:
	for i in n: await get_tree().process_frame
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Save.dir = "user://smoke_stage6/"; DirAccess.make_dir_recursive_absolute(Save.dir)
	var main = load("res://main.tscn").instantiate(); add_child(main); await frames(5); main.menu.close()
	check(Game.resources.has("iron_vein") and Game.resources.has("herb_plant"), "data resource tersedia")
	check(Game.items.has("wooden_axe") and Game.items.has("stone_pickaxe"), "data tool tersedia")
	check(Game.recipes.has("arrow") and Game.recipes.has("hunter_bow"), "resep panah dan busur tersedia")
	check(Game.buildings.has("workbench") and Game.buildings.has("blacksmith"), "data bangunan crafting tersedia")
	# Secukupnya saja, agar tas masih punya slot kosong untuk hasil craft
	Game.add("wood", 40); Game.add("stone", 20); Game.add("fiber", 20); Game.add("iron_ore", 10); Game.add("coal", 5); Game.add("leather", 5)
	Game.s.things.append({"k":"workbench","x":30,"y":30,"hp":90,"g":-1.0})
	check(Game.craft_recipe("wooden_axe"), "craft kapak di workbench")
	check(Game.craft_recipe("stone_pickaxe"), "craft beliung di workbench")
	check(Game.craft_recipe("arrow") and Game.count("arrow") >= 5, "craft panah")
	check(Game.craft_recipe("hunter_bow") and Game.count("arrow") >= 17, "craft bow memberi panah awal")
	check(not Game.craft_recipe("iron_sword"), "pedang besi tidak bisa dibuat tanpa blacksmith")
	Game.s.things.append({"k":"blacksmith","x":50,"y":50,"hp":140,"g":-1.0})
	check(Game.craft_recipe("iron_sword"), "craft pedang di blacksmith")
	var node = {"k":"tree","x":20,"y":20,"hp":0,"g":-1.0,"respawn":2.0}; Game.s.things.append(node)
	main.world.tick(2.1, [])
	check(float(node.hp) == 3.0, "resource muncul kembali setelah timer")
	main.crafting_ui.open(); check(main.crafting_ui.visible, "layar crafting dapat dibuka"); main.crafting_ui.close()
	var legacy = Game.base_state(); legacy.version = 6; legacy.bag = [{"id":"hunter_bow","qty":1}]
	var migrated = Save.migrate(legacy, Game.base_state(), Game.items)
	check(int(migrated.version) == 9, "migrasi save v6 ke v9")
	var ammo_count = 0
	for entry in migrated.bag:
		if str(entry.get("id", "")) == "arrow": ammo_count += int(entry.qty)
	check(ammo_count == 12, "pemilik bow di save lama menerima 12 panah")
	print("SMOKE STAGE6 OK" if fails == 0 else "SMOKE STAGE6 GAGAL: %d" % fails)
	get_tree().quit(0 if fails == 0 else 1)
