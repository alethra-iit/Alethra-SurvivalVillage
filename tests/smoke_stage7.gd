extends Node
const Save = preload("res://scripts/save.gd")
const Farming = preload("res://scripts/farming.gd")
var fails := 0
func check(ok: bool, what: String) -> void:
	if not ok: fails += 1; print("GAGAL: " + what)
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Save.dir = "user://smoke_stage7/"; DirAccess.make_dir_recursive_absolute(Save.dir)
	var main = load("res://main.tscn").instantiate(); add_child(main)
	for i in 5: await get_tree().process_frame
	main.menu.close()
	check(Game.farming_data().crops.size() >= 5, "lima jenis tanaman tersedia di data")
	check(Game.items.has("hoe") and Game.items.has("fertilizer") and Game.items.has("wheat_seed"), "cangkul, pupuk, dan benih tersedia")
	check(Game.buildings.has("chicken_coop") and Game.buildings.has("cow_barn"), "data kandang ayam dan sapi tersedia")
	Game.add("hoe", 1); Game.add("wheat_seed", 3); Game.add("fertilizer", 3)
	Game.s.equipment.main_hand = {"id":"hoe","qty":1}
	var plot = {"k":"farm","x":30.0,"y":30.0,"hp":40.0,"g":-1.0}
	Game.s.things.append(plot)
	Farming.interact(plot)
	check(bool(plot.tilled), "cangkul mengolah tanah")
	check(Farming.plant(plot, "wheat") and Game.count("wheat_seed") == 2, "benih ditanam dan stok berkurang")
	plot.watered = true; Farming.new_day()
	check(float(plot.growth) == 1.0 and not bool(plot.watered), "siram memajukan pertumbuhan satu hari")
	check(Farming.fertilize(plot), "pupuk dapat diterapkan")
	plot.watered = true; Farming.new_day(); plot.watered = true; Farming.new_day()
	check(float(plot.growth) >= 2.0, "tanaman tumbuh setelah disiram pada hari-hari berikutnya")
	var before = Game.count("wheat"); Farming.harvest(plot)
	check(Game.count("wheat") > before and str(plot.crop) == "", "panen menghasilkan gandum berkualitas")
	var egg_before = Game.count("egg"); var milk_before = Game.count("milk")
	Game.s.things.append({"k":"chicken_coop","x":70,"y":70,"hp":90})
	Game.s.things.append({"k":"cow_barn","x":90,"y":70,"hp":120})
	Farming.new_day()
	check(Game.count("egg") == egg_before + 2 and Game.count("milk") == milk_before + 1, "kandang menghasilkan telur dan susu harian")
	Game.add("carrot", 1); Game.add("potato", 1); Game.add("tomato", 1)
	check(Game.craft_recipe("vegetable_stew") and Game.count("vegetable_stew") == 1, "masak sup sayur sederhana")
	Game.add("egg", 2); check(Game.craft_recipe("omelette"), "masak telur dadar")
	Game.slot = 1; main.pack(); check(main.save_game(), "save tahap 7 tersimpan")
	var raw = JSON.parse_string(FileAccess.get_file_as_string(Save.path(1)))
	check(int(raw.version) == 9, "save memakai versi 9")
	var old = Game.base_state(); old.version = 7; old.things = [{"k":"farm","x":0,"y":0,"hp":40,"g":0.3}]
	var migrated = Save.migrate(old, Game.base_state(), Game.items)
	check(int(migrated.version) == 9 and migrated.things[0].has("tilled") and migrated.things[0].has("crop"), "migrasi save v7 menambah field ladang")
	print("SMOKE STAGE7 OK" if fails == 0 else "SMOKE STAGE7 GAGAL: %d" % fails)
	get_tree().quit(0 if fails == 0 else 1)
