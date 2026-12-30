extends Node
# Tes Tahap 3: data item, stack, filter, urutan, pakai, quick slot, migrasi v3 -> v4.
const Save = preload("res://scripts/save.gd")
const Items = preload("res://scripts/inventory/items.gd")
const Bag = preload("res://scripts/inventory/screen.gd")
var fails = 0
var main
var menu

func check(ok, what):
	if not ok:
		fails += 1
		print("GAGAL: " + what)

func frames(n):
	for i in n: await get_tree().process_frame

func touch(p):
	for down in [true, false]:
		var e = InputEventScreenTouch.new()
		e.position = p
		e.pressed = down
		get_viewport().push_input(e, true)

# Klik lewat input asli pada tombol di layar Tas.
func click(b: Control):
	await frames(2)
	for down in [true, false]:
		var e = InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = b.get_global_rect().get_center()
		e.pressed = down
		get_viewport().push_input(e, true)
	await frames(2)

func total(list, id):
	return list.filter(func(s): return s.id == id).reduce(func(a, s): return a + s.n, 0)

func wipe():
	for f in DirAccess.get_files_at(Save.dir): DirAccess.remove_absolute(Save.dir + f)

func loot():
	for i in 3:
		for d in main.Drops.here():
			main.player.position = Vector2(d.x, d.y)
			main.Drops.tick(main, 1.0)

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	Save.dir = "user://smoke/"
	DirAccess.make_dir_recursive_absolute(Save.dir)
	wipe()

	# Data konsisten
	for id in Game.items:
		var d = Game.items[id]
		for key in ["name", "cat", "rarity", "stack", "icon", "col", "desc"]:
			check(d.has(key), "%s tanpa %s" % [id, key])
		check(Game.meta.categories.has(d.cat) and Game.meta.rarities.has(d.rarity) and d.stack > 0, "meta " + id)
	for m in Game.monsters:
		check(Game.loot.has(m) and Game.loot[m].all(func(r): return Game.items.has(r.id)), "loot " + m)
	for b in Game.buildings.values():
		for k in b.cost: check(Game.items.has(k), "biaya bangunan " + k)

	main = load("res://main.tscn").instantiate()
	main.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(main)
	menu = main.menu
	await frames(5)
	Game.slot = 1
	main.new_game(1)
	menu.close()

	# Stack tidak menghilangkan jumlah
	Game.s.inv.wood = 250
	var list = Items.stacks()
	check(total(list, "wood") == 250 and list.filter(func(s): return s.id == "wood").size() == 3, "stack 99+99+52")
	check(total(list, "stone") == 8 and total(list, "food") == 3, "bahan awal")

	# Filter dan urutan
	Game.add("potion", 2)
	check(Items.stacks("konsumsi").all(func(s): return Game.items[s.id].cat == "konsumsi"), "filter kategori")
	check(Items.stacks("", "langka").size() == 1, "filter rarity")
	check(Items.stacks("bahan", "langka").is_empty(), "filter gabungan kosong")
	check(Items.stacks("", "", 2)[0].id == "potion", "urut rarity")
	check(Items.stacks("", "", 3)[0].id == "wood", "urut jumlah")
	check(Items.stacks("", "", 1)[0].id == "stone", "urut nama")
	check(Items.stacks("", "", 0)[0].id == "wood", "urut jenis")

	# Pakai item
	var p = main.player
	Game.s.hp = Game.max_hp()
	check(not Items.use("food", p) and Items.count("food") == 3, "HP penuh tidak memboroskan")
	Game.s.hp = 10
	check(Items.use("food", p) and Game.s.hp == 40 and Items.count("food") == 2, "makan")
	Game.s.hp = Game.max_hp() - 5
	Items.use("potion", p)
	check(Game.s.hp == Game.max_hp(), "HP tidak melewati maksimum")
	Game.add("tonic", 1)
	p.stamina = 0.0
	check(Items.use("tonic", p) and p.stamina == 100.0, "tonik")
	check(not Items.use("tonic", p) and Game.msg.ends_with("habis"), "item habis")
	check(not Items.use("wood", p) and Items.count("wood") == 250, "bahan tidak bisa dipakai")
	Game.s.hp = 10
	main.act("eat")
	check(Game.s.hp == 40, "aksi makan (tombol F) tetap jalan")

	# Quick slot lewat sentuhan
	Game.s.hp = 10
	Game.s.inv.food = 2
	await frames(2)
	touch(main.hud.quick_at(0))
	check(Game.s.hp == 10 and main.selected_slot == 0, "sentuh quick slot menyorot")
	main.act("use")
	check(Game.s.hp == 40 and Items.count("food") == 1, "AKSI makan dari slot")
	check(main.hud.finger < 0, "quick slot tidak jadi joystick")
	touch(main.hud.quick_at(2))
	check(menu.screen == "" and not get_tree().paused and main.selected_slot == 2, "slot kosong hanya disorot")
	touch(main.hud.quick_at(2))
	check(main.selected_slot == -1, "tekan lagi melepas sorotan")

	# Layar Tas: tombol TAS, filter, urutan, pilih, pakai, pasang quick
	Bag.cat = ""
	Bag.rare = ""
	Bag.sort = 0
	Game.add("meat", 2)
	Game.s.hp = 10
	touch(main.hud.at("bag"))
	await frames(2)
	var bag = menu.bag
	check(menu.screen == "bag" and bag.cells.size() == Items.stacks().size(), "tombol TAS dan isi grid")
	var view = get_viewport().get_visible_rect()
	for n in [bag, bag.buttons.close, bag.buttons.sort, bag.buttons.cat_]:
		check(view.encloses(n.get_global_rect()), "Tas muat di layar %s %s" % [n.get_global_rect(), view])
	await click(bag.buttons.cat_konsumsi)
	check(bag.cells.all(func(c): return Game.items[c.get_meta("id")].cat == "konsumsi"), "tombol filter")
	await click(bag.cells.filter(func(c): return c.get_meta("id") == "meat")[0])
	check(bag.selected == "meat", "pilih kotak")
	await click(bag.buttons.quick1)
	check(Game.s.quick == ["food", "meat", "", ""], "pasang quick 2")
	await click(bag.buttons.quick0)
	check(Game.s.quick == ["meat", "", "", ""], "pindah quick")
	await click(bag.buttons.quick0)
	check(Game.s.quick == ["", "", "", ""], "lepas quick")
	await click(bag.buttons.quick3)
	await click(bag.buttons.use)
	check(Game.s.hp == 60 and Items.count("meat") == 1, "tombol Pakai")
	await click(bag.buttons.rare)
	await click(bag.buttons.sort)
	check(Bag.rare == "biasa" and Bag.sort == 1, "tombol rarity dan urut")
	Game.s.inv.food = 0
	Bag.rare = "biasa"
	bag.refresh()
	check(bag.cells.is_empty() and bag.selected == "" and not bag.buttons.has("use"), "filter tanpa hasil")
	main.to_background()
	check(menu.screen == "bag" and Save.read(1, Game.base_state()).quick == ["", "", "", "meat"], "minimize saat Tas: tersimpan")
	await click(bag.buttons.close)
	check(menu.screen == "" and not get_tree().paused, "Tutup")

	# Quick slot tersimpan dan dimuat
	main.save_game()
	Game.s.quick = ["", "", "", ""]
	check(main.load_slot(1) and Game.s.quick == ["", "", "", "meat"], "muat quick slot")

	# Jatuhan monster
	var chance = Game.loot.wolf[1].chance
	Game.loot.wolf[1].chance = 1.0
	var meat = Items.count("meat")
	var leather = Items.count("leather")
	main.enemies.spawn("wolf", Vector2(900, 0), false).hurt(999)
	loot()
	check(Items.count("meat") == meat + 1 and Items.count("leather") == leather + 1, "jatuhan")
	Game.loot.wolf[1].chance = chance

	# Migrasi v3 (dibuat alat debug): jumlah sama persis
	wipe()
	var panel = main.hud.get_parent().get_child(1)
	panel.run("old3")
	var raw = JSON.parse_string(FileAccess.get_file_as_string(Save.path(1)))
	check(int(raw.version) == 3 and not raw.has("quick"), "bentuk save v3")
	check(main.load_slot(1) and int(Game.s.version) == Save.VERSION, "muat v3")
	for pair in [["wood", 137], ["stone", 64], ["food", 23], ["leather", 11], ["meat", 0], ["potion", 0], ["tonic", 0]]:
		check(Items.count(pair[0]) == pair[1] and total(Items.stacks(), pair[0]) == pair[1], "jumlah " + pair[0])
	check(Game.s.quick == ["food", "", "", ""], "quick bawaan")
	main.save_game()
	main.load_slot(1)
	check(Items.count("wood") == 137, "simpan ulang")

	# Migrasi v1 dengan jumlah besar, dan quick rusak
	var d = Save.migrate({"inv":{"wood":100000.0}, "things":[]}, Game.base_state())
	check(int(d.inv.wood) == 100000 and d.quick.size() == 4, "v1 jumlah besar")
	d = Save.migrate({"version":4, "inv":{}, "things":[], "quick":"x"}, Game.base_state())
	check(d.quick == ["food", "", "", ""], "quick rusak diperbaiki")

	for a in ["all", "stack", "weak"]: panel.run(a)
	check(Game.s.hp == 10 and p.stamina == 0.0 and Items.count("potion") == 3, "alat debug")

	wipe()
	print("SMOKE INVENTORY OK" if fails == 0 else "SMOKE INVENTORY GAGAL: %d" % fails)
	get_tree().quit(0 if fails == 0 else 1)
