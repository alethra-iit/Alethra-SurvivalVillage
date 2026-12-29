extends Node
const Save = preload("res://scripts/save.gd")
const BuildingSystem = preload("res://scripts/building_system.gd")
var fails := 0
func check(ok: bool, what: String) -> void:
	if not ok: fails += 1; print("GAGAL: " + what)
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Save.dir = "user://smoke_stage8/"; DirAccess.make_dir_recursive_absolute(Save.dir)
	var main = load("res://main.tscn").instantiate(); add_child(main)
	for i in 5: await get_tree().process_frame
	main.menu.close()
	check(Game.buildings.has("warehouse"), "data gudang tersedia")
	var pending := {"k":"wall","x":200.0,"y":200.0,"hp":0.0,"level":1,"constructing":true,"build_left":0.1}
	Game.s.things.append(pending); main.world.tick(0.2, [])
	check(not bool(pending.constructing) and float(pending.hp) > 0.0, "timer konstruksi menyelesaikan bangunan")
	Game.s.things.erase(pending)
	Game.add("wood", 100); Game.add("stone", 100)
	var before := Game.s.bag.size()
	var warehouse := {"k":"warehouse","x":100.0,"y":100.0,"hp":160.0,"level":1,"constructing":false,"build_left":0.0}
	Game.s.things.append(warehouse); Game.ensure_inventory_capacity()
	check(Game.s.bag.size() == before + 12, "gudang menambah 12 slot")
	check(BuildingSystem.upgrade(warehouse) and int(warehouse.level) == 2, "upgrade bangunan berhasil")
	var old_count := Game.count("wood")
	check(BuildingSystem.demolish(warehouse), "bongkar gudang berhasil")
	check(Game.count("wood") >= old_count, "bongkar mengembalikan sebagian bahan")
	var legacy := Game.base_state(); legacy.version = 8; legacy.things = [{"k":"house","x":1,"y":2,"hp":100}]
	var migrated := Save.migrate(legacy, Game.base_state(), Game.items)
	check(int(migrated.version) == 9 and int(migrated.things[0].level) == 1 and not migrated.things[0].constructing, "migrasi save v8 ke v9")
	var oversized := Game.base_state(); oversized.version = 8
	oversized.bag = [{"id":"wood","qty":999}]
	var kept := Save.migrate(oversized, Game.base_state(), Game.items)
	check(inventory_count(kept.bag, "wood") == 999, "item lama di atas kapasitas tetap tersimpan")
	print("SMOKE STAGE8 OK" if fails == 0 else "SMOKE STAGE8 GAGAL: %d" % fails)
	get_tree().quit(0 if fails == 0 else 1)
func inventory_count(bag: Array, id: String) -> int:
	var total := 0
	for entry in bag:
		if str(entry.get("id", "")) == id: total += int(entry.get("qty", 0))
	return total
