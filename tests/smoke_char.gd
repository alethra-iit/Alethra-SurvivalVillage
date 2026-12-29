extends Node
# Tes Tahap 4: equipment 9 slot, 6 atribut, statistik turunan, perbandingan, tempa pedang bertingkat, migrasi v4/v3->v5.
const Save = preload("res://scripts/save.gd")
const Inventory = preload("res://scripts/inventory.gd")
const Equipment = preload("res://scripts/equipment.gd")
const Stats = preload("res://scripts/stats.gd")
const InvCompare = preload("res://scripts/inv/inv_compare.gd")
const Layout = preload("res://scripts/layout.gd")
var fails = 0

func check(ok, what):
	if not ok:
		fails += 1
		print("GAGAL: " + what)

func frames(n):
	for i in n: await get_tree().process_frame

func put(text):
	var f = FileAccess.open(Save.path(Game.slot), FileAccess.WRITE)
	f.store_string(text)
	f.close()

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	Save.dir = "user://smoke_char/"
	DirAccess.make_dir_recursive_absolute(Save.dir)
	for f in DirAccess.get_files_at(Save.dir): DirAccess.remove_absolute(Save.dir + f)

	var main = load("res://main.tscn").instantiate()
	main.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(main)
	await frames(5)
	main.menu.close()
	var panel = main.hud.get_parent().get_child(1)

	# 1. Statistik dasar lvl 1 tanpa gear sama dengan Tahap 3
	Game.fresh()
	main.reset()
	var st0 = Game.stats()
	check(int(st0.max_hp) == 100 and int(st0.atk) == 12 and int(st0.def) == 0, "stat dasar lvl1 cocok")
	check(is_equal_approx(float(st0.max_stamina), 100.0) and is_equal_approx(float(st0.walk_spd), 130.0), "stamina & speed dasar cocok")
	check(int(Game.s.stat_points) == 0, "poin awal 0")

	# 2. Naik level memberi 3 poin atribut; semua 6 atribut mengubah stat turunan
	Game.gain(50)
	check(int(Game.s.lvl) == 2 and int(Game.s.stat_points) == 3, "naik level +3 poin")
	Game.s.stat_points = 6
	var before_atk = int(Game.stats().atk)
	var before_hp = int(Game.stats().max_hp)
	var before_spd = float(Game.stats().walk_spd)
	var before_sta = float(Game.stats().max_stamina)
	var before_cd = float(Game.stats().swing_cd)
	var before_drop = float(Game.stats().drop_mult)
	for k in Stats.KEYS:
		check(Game.spend_stat(k, main.player), "spend_stat " + k)
	var st1 = Game.stats()
	check(int(Game.s.stat_points) == 0, "poin habis setelah 6 spend")
	check(int(st1.atk) > before_atk, "STR naikkan ATK")
	check(int(st1.max_hp) > before_hp, "VIT naikkan Max HP")
	check(float(st1.walk_spd) > before_spd, "AGI naikkan speed")
	check(float(st1.max_stamina) > before_sta, "END naikkan stamina")
	check(float(st1.swing_cd) < before_cd, "DEX percepat ayunan")
	check(float(st1.drop_mult) > before_drop, "LUK naikkan drop")
	check(not Game.spend_stat("str", main.player), "tolak spend saat poin 0")

	# 3. Tempa pedang bertingkat (auto-equip T1, T2 ke tas, tolak duplikat)
	check(Game.craft_sword(), "tempa sword_1")
	check(Game.s.equipment.main_hand == "sword_1", "sword_1 auto-equip")
	Game.add("wood", 10); Game.add("stone", 16); Game.add("iron_ore", 8); Game.add("amber", 2)
	check(Game.craft_sword(), "tempa sword_2 ke tas")
	check(Game.s.equipment.main_hand == "sword_1" and Game.count("sword_2") == 1, "sword_2 masuk tas")
	check(Game.craft_sword(), "tempa sword_3 tidak duplikat T2")
	check(Game.count("sword_3") == 1, "sword_3 ada di tas")

	# 4. Pasang, tukar, lepas, tolak slot salah, dan perbandingan
	panel.run("gear_set")
	var h_idx = -1
	for i in Game.s.inventory.slots.size():
		var e = Game.s.inventory.slots[i]
		if e is Dictionary and str(e.id) == "helm_iron":
			h_idx = i
			break
	check(h_idx >= 0, "helm_iron ada di tas")
	check(not Game.equip_item(h_idx, "feet"), "tolak pasang helm di feet")
	check(Game.equip_item(h_idx, "head") and Game.s.equipment.head == "helm_iron", "pasang helm_iron di head")
	var s2_idx = -1
	for i in Game.s.inventory.slots.size():
		var e = Game.s.inventory.slots[i]
		if e is Dictionary and str(e.id) == "sword_2":
			s2_idx = i
			break
	check(Game.equip_item(s2_idx, "main_hand") and Game.s.equipment.main_hand == "sword_2" and Game.count("sword_1") == 1, "tukar sword_1 -> sword_2")
	var cmp = Equipment.compare(Game.items, "sword_3", "sword_2")
	var found_atk = false
	for r in cmp:
		if r.key == "atk" and float(r.diff) > 0:
			found_atk = true
	check(found_atk, "perbandingan sword_3 > sword_2")
	check(InvCompare.lines(Game.s, Game.items, "sword_3", "main_hand").size() >= 2, "baris perbandingan terbentuk")

	# 5. 3 slot aksesori independen
	for rid in ["ring_power", "ring_vital", "ring_wind"]:
		var idx = -1
		for i in Game.s.inventory.slots.size():
			var e = Game.s.inventory.slots[i]
			if e is Dictionary and str(e.id) == rid:
				idx = i
				break
		check(Game.equip_item(idx, ""), "pasang aksesori " + rid)
	check(Game.s.equipment.acc_1 == "ring_power" and Game.s.equipment.acc_2 == "ring_vital" and Game.s.equipment.acc_3 == "ring_wind", "3 slot aksesori terisi")
	check(Game.unequip_slot("acc_2") and Game.s.equipment.acc_2 == "" and Game.count("ring_vital") == 1, "lepas acc_2")

	# 6. Buka layar Karakter & pindah ke Tas lewat Kembali
	main.act("char")
	await frames(2)
	check(main.char_ui.visible and get_tree().paused, "layar Karakter buka & jeda")
	main.menu.go_back()
	await frames(2)
	check(not main.char_ui.visible and not get_tree().paused, "Kembali tutup Karakter")
	var view = Vector2(960, 540)
	for ins in [Vector4.ZERO, Vector4(80, 20, 80, 30)]:
		check(Layout.pos("bag", view, ins).distance_to(Layout.pos("char", view, ins)) >= Layout.BTN["bag"][3] + Layout.BTN["char"][3] + 4.0, "KAR & TAS tidak tabrakan")

	# 7. Save/load v5 menjaga equipment, attrs, dan stat_points
	var snap_eq = Game.s.equipment.duplicate()
	var snap_at = Game.s.attrs.duplicate()
	var snap_pt = int(Game.s.stat_points)
	Game.slot = 1
	main.save_game()
	Game.fresh()
	check(main.load_slot(1) and int(Game.s.version) == 5, "save/load v5")
	check(Game.s.equipment == snap_eq and Game.s.attrs == snap_at and int(Game.s.stat_points) == snap_pt, "equipment/attrs/poin utuh v5")

	# 8. Migrasi v4 -> v5 (panel debug old4)
	if FileAccess.file_exists(Save.path(2)): DirAccess.remove_absolute(Save.path(2))
	panel.run("old4")
	var raw4 = JSON.parse_string(FileAccess.get_file_as_string(Save.path(2)))
	check(int(raw4.version) == 4 and not raw4.has("equipment") and int(raw4.sword) == 3, "alat debug save v4")
	check(main.load_slot(2) and int(Game.s.version) == 5 and Game.s.equipment.main_hand == "sword_3" and not Game.s.has("sword") and int(Game.s.stat_points) == 9, "migrasi v4->v5")

	# 9. Migrasi v3 -> v5 dengan sword 9 (clamp ke sword_5)
	Game.slot = 3
	put('{"version":3,"pos":[0,0],"hp":80,"lvl":2,"xp":0,"sword":9,"day":2,"t":0.1,"inv":{"wood":12},"things":[],"enemies":[],"raid_day":0,"spawn_timer":1,"saved_at":2000}')
	check(Game.load_game() and Game.s.equipment.main_hand == "sword_5" and Game.count("wood") == 12 and int(Game.s.stat_points) == 3, "migrasi v3 clamp sword & inv utuh")

	# 10. Save v5 rusak ditolak
	put('{"version":5,"pos":[0,0],"hp":100,"lvl":1,"xp":0,"day":1,"t":0.1,"inventory":{"slots":[],"quick":["","","",""]},"things":[]}')
	check(not Game.load_game(), "save v5 tanpa equipment/attrs ditolak")

	for file in DirAccess.get_files_at(Save.dir): DirAccess.remove_absolute(Save.dir + file)
	print("SMOKE CHAR OK" if fails == 0 else "SMOKE CHAR GAGAL: %d" % fails)
	get_tree().quit(0 if fails == 0 else 1)
