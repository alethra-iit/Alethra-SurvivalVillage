extends Node
# Tes Tahap 6: sumber daya, respawn, alat, stasiun, resep, panah, migrasi v6 -> v10.
const Save = preload("res://scripts/save.gd")
const Gear = preload("res://scripts/character/gear.gd")
const Crafting = preload("res://scripts/crafting/crafting.gd")
const Gen = preload("res://scripts/world/gen.gd")
const BuildingSystem = preload("res://scripts/building_system.gd")
var fails = 0
var main
var menu
var p

func check(ok, what):
	if not ok:
		fails += 1
		print("GAGAL: " + what)

func frames(n):
	for i in n: await get_tree().process_frame

func wipe():
	for f in DirAccess.get_files_at(Save.dir): DirAccess.remove_absolute(Save.dir + f)

func click(key):
	await frames(2)
	var b = menu.crafting.buttons.get(key)
	if b == null:
		check(false, "tombol tidak ada: " + key)
		return
	for down in [true, false]:
		var e = InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = b.get_global_rect().get_center()
		e.pressed = down
		get_viewport().push_input(e, true)
	await frames(2)

func kinds(k): return Game.s.things.filter(func(t): return t.k == k)

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	Save.dir = "user://smoke/"
	DirAccess.make_dir_recursive_absolute(Save.dir)
	wipe()
	for id in Game.recipes:
		var r = Game.recipes[id]
		for k in r.get("cost", {}): check(Game.items.has(k), "bahan resep " + id)
		if r.has("station"): check(Game.buildings.has(r.station) and (Game.gear.has(id) or Game.items.has(r.out)), "resep " + id)
	for k in Game.resources: check(Game.items.has(Game.resources[k].item), "sumber " + k)

	main = load("res://main.tscn").instantiate()
	main.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(main)
	menu = main.menu
	await frames(5)
	Game.slot = 1
	main.new_game(1)
	menu.close()
	main.set_process(false)
	p = main.player
	for k in ["bush", "herb", "coal", "copper", "iron"]:
		check(kinds(k).size() == Game.resources[k].count, "jumlah %s: %d" % [k, kinds(k).size()])

	# Alat
	var iron = kinds("iron")[0]
	p.position = Vector2(iron.x, iron.y)
	main.act("use")
	check(Game.count("iron") == 0 and iron.hp == 4 and "Beliung" in Game.msg, "butuh beliung")
	Game.add("pickaxe", 1)
	main.act("use")
	check(Game.count("iron") == 1, "tambang besi")
	mature()
	var tree = kinds("tree")[0]
	p.position = Vector2(tree.x, tree.y)
	var wood = Game.count("wood")
	main.act("use")
	check(Game.count("wood") == wood + 2, "tebang tanpa kapak")
	Game.add("axe", 1)
	main.act("use")
	check(Game.count("wood") == wood + 6, "tebang dengan kapak")

	# Habis lalu muncul kembali
	var at = Vector2(tree.x, tree.y)
	main.act("use")
	check(tree not in Game.s.things and Game.s.depleted.size() == 1, "pohon habis")
	main.world.respawn(200, at)
	check(Game.s.depleted.size() == 1, "tidak muncul menimpa pemain")
	main.world.respawn(1, Vector2.ZERO)
	check(Game.s.depleted.is_empty() and main.world.nearest(at, 5).k == "tree", "muncul kembali")

	# Stasiun: bangun, AKSI membuka resep
	Game.s.things = []
	Game.s.inv.wood = 200
	Game.s.inv.stone = 200
	p.position = Vector2(200, 0)  # menjauh dari api unggun: bengkel besar tidak boleh menutupnya
	p.face = Vector2.RIGHT
	main.world.build = main.world.KINDS.find("workbench")
	main.act("use")
	check(kinds("workbench").size() == 1 and kinds("workbench")[0].under_construction, "mulai bangun workbench")
	BuildingSystem.tick(100.0)
	main.act("use")
	check(menu.screen == "craft" and get_tree().paused and menu.crafting.tab == "workbench", "AKSI membuka resep")
	var view = get_viewport().get_visible_rect()
	await frames(3)
	check(view.encloses(menu.crafting.get_global_rect()), "muat di layar %s" % menu.crafting.get_global_rect())
	Game.s.inv.fiber = 10
	menu.crafting.refresh()
	var w = Game.count("wood")
	await click("make_arrows")
	check(Game.count("arrow") == 10 and Game.count("wood") == w - 2 and Game.count("fiber") == 8, "buat panah")
	await click("make_pickaxe")
	check(menu.crafting.buttons.make_pickaxe.disabled and menu.crafting.buttons.make_pickaxe.text == "Sudah punya", "alat sekali")
	await click("tab_blacksmith")
	check(menu.crafting.buttons.make_iron_armor.disabled, "jauh dari pandai besi")
	await click("close")
	check(menu.screen == "", "tutup")
	check(not Crafting.craft("copper_helm", false), "tanpa stasiun ditolak")

	Game.s.inv.merge({"copper":8, "coal":3}, true)
	# Di samping bengkel: stasiun besar tidak bisa saling menimpa.
	Game.s.things.append(Gen.node("blacksmith", p.position + Vector2(-100, 0), 150))
	check(Crafting.craft("copper_helm", main.world.near_station(p.position, "blacksmith")), "tempa tembaga")
	check(Gear.find("copper_helm") != null and Game.count("copper") == 0 and Game.s.equip.head.id == "copper_helm", "helm dipasang")

	# Stasiun rusak diperbaiki dulu; monster bisa menyerangnya
	var bench = kinds("workbench")[0]
	bench.hp = 10
	main.act("use")
	check(bench.hp == 50 and menu.screen == "", "perbaiki stasiun")
	menu.close()
	var e = main.enemies.spawn("goblin", Vector2(bench.x + 40, bench.y), true)
	e.walk(Vector2.ZERO, 20.0, main.world, true)
	check(bench.hp < 50, "monster menyerang stasiun")
	main.enemies.clear()

	# Panah dipakai busur
	Game.s.gear.append({"id":"bow", "lv":1})
	Gear.equip(Gear.find("bow"), "main_hand")
	Game.s.inv.arrow = 1
	p.swing = 0.0
	main.act("attack")
	main.combat.tick(0.2, main.enemies)
	check(Game.count("arrow") == 0 and main.combat.arrows.size() == 1, "tembak")
	p.swing = 0.0
	main.act("attack")
	check(main.combat.arrows.size() == 1 and "habis" in Game.msg and p.swing <= 0, "panah habis")

	# Resep dilihat dari Tas, tanpa tombol buat
	menu.open_bag()
	menu.bag.set_recipes(true)
	await frames(2)
	check(menu.screen == "bag" and menu.bag.show_recipes, "resep di Tas")
	menu.go_back()

	# Simpan/muat depleted
	Game.s.depleted = [{"k":"iron", "x":700.0, "y":0.0, "left":99.0}]
	main.save_game()
	Game.s.depleted = []
	main.load_slot(1)
	check(Game.s.depleted.size() == 1 and Game.s.depleted[0].left == 99, "muat depleted")

	# Migrasi v6: panah awal, sumber daya baru, pohon yang sudah habis muncul lagi
	wipe()
	Game.fresh()
	main.reset()
	mature()
	Game.s.things.remove_at(0)
	Game.s.things.append({"k":"house", "x":100.0, "y":0.0, "hp":120, "g":-1})
	var panel = main.hud.get_parent().get_child(1)
	panel.run("old6")
	var raw = JSON.parse_string(FileAccess.get_file_as_string(Save.path(1)))
	check(int(raw.version) == 6 and not raw.has("depleted") and not raw.inv.has("arrow"), "bentuk v6")
	check(main.load_slot(1) and int(Game.s.version) == Save.VERSION, "muat v6")
	check(Game.count("arrow") == 50 and Game.count("wood") == 137 and Gear.weapon_type() == "bow", "panah awal")
	check(Game.s.depleted.size() == 1 and kinds("house").size() == 1 and kinds("iron").size() == 8, "sumber daya v6")
	main.save_game()
	main.load_slot(1)
	check(Game.count("arrow") == 50 and kinds("iron").size() == 8, "tidak dobel")
	var old = Save.migrate({"inv":{}, "things":[], "version":6, "gear":[{"id":"bow","lv":1}]}, Game.base_state())
	check(int(old.inv.arrow) == 50, "busur di tas dapat panah")
	old = Save.migrate({"inv":{}, "things":[]}, Game.base_state())
	check(int(old.inv.arrow) == 0, "tanpa busur tanpa panah")

	for a in ["mats", "stations", "regrow", "all"]: panel.run(a)
	check(Game.count("iron") >= 50 and kinds("blacksmith").size() == 1 and Game.count("axe") == 1, "alat debug")

	wipe()
	print("SMOKE CRAFT OK" if fails == 0 else "SMOKE CRAFT GAGAL: %d" % fails)
	get_tree().quit(0 if fails == 0 else 1)

# Tes ini memeriksa pohon dewasa; campuran ukuran diuji di smoke_trees.
func mature() -> void:
	for d in Game.s.depleted:
		Game.s.things.append(main.world.Gen.node(d.k, Vector2(d.x, d.y), 3))
	Game.s.depleted = []
	for t in Game.s.things:
		if t.k == "tree":
			t.erase("left")
			t.erase("span")
			t.hp = 3
