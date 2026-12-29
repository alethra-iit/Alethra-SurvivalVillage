extends Node
# Tes Tahap 3: data item, stack, kategori, rarity, sortir, filter, quick slot, pakai item, migrasi v3->v4.
const Save = preload("res://scripts/save.gd")
const Inventory = preload("res://scripts/inventory.gd")
const ItemDB = preload("res://scripts/item_db.gd")
var fails = 0

func check(ok, what):
	if not ok:
		fails += 1
		print("GAGAL: " + what)

func frames(n):
	for i in n: await get_tree().process_frame

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	Save.dir = "user://smoke_inv/"
	DirAccess.make_dir_recursive_absolute(Save.dir)
	for f in DirAccess.get_files_at(Save.dir): DirAccess.remove_absolute(Save.dir + f)

	var main = load("res://main.tscn").instantiate()
	main.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(main)
	await frames(5)
	main.menu.close()

	# Data item terisi dan punya kategori/rarity/deskripsi/stack valid
	var cats = {}
	var rars = {}
	for id in Game.items:
		var d = ItemDB.def_of(Game.items, id)
		check(d.name != "" and d.desc != "" and d.stack >= 1, "metadata item " + id)
		cats[d.category] = true
		rars[d.rarity] = true
	check(cats.has("equipment") and cats.has("material") and cats.has("consumable") and cats.has("misc"), "semua kategori terisi")
	check(rars.has("common") and rars.has("uncommon") and rars.has("rare") and rars.has("epic"), "semua rarity terisi")

	# Stack split & merge
	Game.s.inventory = Inventory.empty(Inventory.BASE_SLOTS)
	check(Game.add("wood", 45) == 45, "tambah 45 kayu")
	check(Inventory.used_slots(Game.s.inventory) == 3 and Game.count("wood") == 45, "pecah 3 stak kayu (20,20,5)")
	check(int(Game.s.inventory.slots[0].qty) == 20 and int(Game.s.inventory.slots[2].qty) == 5, "ukuran stak kayu")
	Game.s.inventory.slots[5] = {"id": "wood", "qty": 10}
	var mmsg = Inventory.swap_or_merge(Game.s.inventory, Game.items, 5, 2)
	check(mmsg == "Stak digabung" and int(Game.s.inventory.slots[2].qty) == 15 and Game.s.inventory.slots[5] == null, "gabung stak")
	# Overflow tas penuh
	var panel = main.hud.get_parent().get_child(1)
	panel.run("fill_bag")
	check(Inventory.free_slots(Game.s.inventory) == 0, "isi tas penuh")
	check(Game.add("amber", 6) == 0, "item ditolak saat tas penuh")

	# Filter & Sortir
	panel.run("clear_bag")
	panel.run("test_items")
	Game.add("wood", 10)
	Game.add("food", 3)
	var cons_idx = Inventory.view_indices(Game.s.inventory, Game.items, "consumable")
	check(cons_idx.size() >= 4, "filter konsumsi")
	for idx in cons_idx:
		check(ItemDB.def_of(Game.items, Game.s.inventory.slots[idx].id).category == "consumable", "isi filter konsumsi")
	Inventory.sort_inv(Game.s.inventory, Game.items, "rarity")
	var first_id = str(Game.s.inventory.slots[0].id)
	check(ItemDB.def_of(Game.items, first_id).rarity == "epic", "sortir rarity epic dulu")
	Inventory.sort_inv(Game.s.inventory, Game.items, "name")
	var names = []
	for e in Game.s.inventory.slots:
		if e is Dictionary: names.append(str(ItemDB.def_of(Game.items, e.id).name).to_lower())
	var sorted_names = names.duplicate()
	sorted_names.sort()
	check(names == sorted_names, "sortir nama urut")
	Inventory.sort_inv(Game.s.inventory, Game.items, "qty")
	check(int(Game.s.inventory.slots[0].qty) >= int(Game.s.inventory.slots[1].qty), "sortir jumlah")

	# Pakai item: food, berry, tonic, potion, bundle, manual
	Game.s.hp = 20
	main.player.stamina = 10
	check(main.use_item("food") and int(Game.s.hp) == 50, "pakai makanan +30 HP")
	check(main.use_item("berry") and int(Game.s.hp) == 62 and int(main.player.stamina) == 30, "pakai buah liar HP+stamina")
	check(main.use_item("tonic") and int(main.player.stamina) == 100, "pakai tonik stamina penuh")
	Game.s.hp = Game.max_hp()
	check(not main.use_item("potion"), "ramuan HP ditolak saat HP penuh")
	var w_before = Game.count("wood")
	var s_before = Game.count("stone")
	var f_before = Game.count("food")
	check(main.use_item("bundle") and Game.count("wood") == w_before + 6 and Game.count("stone") == s_before + 4 and Game.count("food") == f_before + 2, "buka bungkusan bekal")
	var xp_before = int(Game.s.xp) + int(Game.s.lvl) * 50
	check(main.use_item("manual") and (int(Game.s.xp) + int(Game.s.lvl) * 50) > xp_before, "pakai catatan latih +XP")

	# Quick slot HUD & toggle
	check(Inventory.toggle_quick(Game.s.inventory, 1, "berry").begins_with("Dipasang"), "pasang Q2")
	check(Inventory.quick_index_of(Game.s.inventory, "berry") == 1, "index Q2")
	check(Inventory.toggle_quick(Game.s.inventory, 2, "berry").begins_with("Dipasang"), "pindah ke Q3 tanpa duplikat")
	check(Inventory.quick_index_of(Game.s.inventory, "berry") == 2 and Game.s.inventory.quick[1] == "", "Q2 kosong setelah pindah")
	var b_cnt = Game.count("berry")
	Game.s.hp = 40
	main.use_quick(2)
	check(Game.count("berry") == b_cnt - 1, "use_quick pakai berry")

	# Buka UI Inventory lewat tombol TAS & navigasi
	main.act("bag")
	await frames(2)
	check(main.inv_ui.visible and get_tree().paused, "UI tas terbuka dan jeda")
	main.inv_ui.set_filter("material")
	main.inv_ui.cycle_sort()
	main.inv_ui.selected = 0
	main.inv_ui._on_move()
	check(main.inv_ui.cat_filter == "all" and main.inv_ui.move_from == 0, "mode pindah kembali ke Semua")
	main.menu.go_back()
	check(main.inv_ui.visible and main.inv_ui.move_from == -1, "Kembali batalkan mode pindah dulu")
	main.menu.go_back()
	check(not main.inv_ui.visible and not get_tree().paused, "Kembali tutup tas")

	# Migrasi save v3 dengan jumlah besar (overflow > 24 slot) tanpa kehilangan satu pun unit
	var huge = {"version": 3, "pos": [5, 10], "hp": 80, "lvl": 2, "xp": 10, "sword": 1, "day": 4, "t": 0.3,
		"inv": {"wood": 320, "stone": 215, "food": 100, "leather": 45},
		"things": [], "enemies": [], "raid_day": 0, "spawn_timer": 1.0, "saved_at": 1700000000}
	Save.write(1, huge)
	Game.slot = 1
	check(Game.load_game(), "muat save v3 jumlah besar")
	check(int(Game.s.version) == Save.VERSION and not Game.s.has("inv"), "v3 dimigrasi ke v5 tanpa kunci inv")
	check(Game.count("wood") == 320 and Game.count("stone") == 215 and Game.count("food") == 100 and Game.count("leather") == 45, "jumlah v3 utuh 100%")
	check(Game.s.inventory.slots.size() > Inventory.BASE_SLOTS and Game.s.inventory.slots.size() % Inventory.COLS == 0, "kapasitas tas otomatis melebar")

	# Buat save v3 dari panel debug (slot kosong)
	DirAccess.remove_absolute(Save.path(2))
	panel.run("old3")
	var raw3 = JSON.parse_string(FileAccess.get_file_as_string(Save.path(2)))
	check(int(raw3.version) == 3 and not raw3.has("inventory") and int(raw3.inv.wood) == 45, "alat debug save v3")
	check(main.load_slot(2) and Game.count("wood") == 45 and Game.count("stone") == 30 and Game.count("food") == 25 and Game.count("leather") == 18, "muat save v3 debug utuh")

	for file in DirAccess.get_files_at(Save.dir): DirAccess.remove_absolute(Save.dir + file)
	print("SMOKE INV OK" if fails == 0 else "SMOKE INV GAGAL: %d" % fails)
	get_tree().quit(0 if fails == 0 else 1)
