extends Node
# Tes Tahap 15: desa lain, kota, pasar, reputasi, diplomasi, misi antardesa, migrasi v16.
const Save = preload("res://scripts/save.gd")
const Areas = preload("res://scripts/areas/areas.gd")
const Travel = preload("res://scripts/areas/travel.gd")
const Day = preload("res://scripts/time/day.gd")
const Raid = preload("res://scripts/defense/raid.gd")
const Npcs = preload("res://scripts/npc/npcs.gd")
const Quests = preload("res://scripts/quest/quests.gd")
const Tracker = preload("res://scripts/quest/tracker.gd")
const Diplomacy = preload("res://scripts/diplomacy/diplomacy.gd")
const Market = preload("res://scripts/diplomacy/market.gd")
const TOWNS = ["tirta", "karang", "kota"]
var fails := 0
var main

func check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		print("GAGAL: " + what)

func frames(n := 2):
	for i in n: await get_tree().process_frame

func fresh() -> void:
	Game.fresh()
	main.reset()
	main.menu.close()
	Game.s.spawn_timer = 999.0
	Game.s.t = 0.2

# Headless memakai ukuran jendela 0 sehingga tinggi teks membengkak; ukur hanya bila ada layar.
func check_fit(what: String) -> void:
	if DisplayServer.get_name() == "headless": return
	var h: float = main.menu.box.get_combined_minimum_size().y
	check(h <= 540, "%s muat %s" % [what, h])

func goto_npc(id: String) -> void:
	Travel.go(main, Npcs.area_of(id))
	Game.s.t = 0.2
	main.world.npcs.reset()
	main.player.position = main.world.npcs.at(id) + Vector2(0, 30)
	await frames()

func talk(id: String) -> void:
	await goto_npc(id)
	main.act("use")
	await frames()
	check(main.menu.screen == "npc" and main.menu.dialog.id == id, "dialog " + id)

func press(screen, key: String) -> void:
	check(screen.buttons.has(key), "tombol ada: " + key)
	if screen.buttons.has(key):
		check(not screen.buttons[key].disabled, "tombol aktif: " + key)
		screen.buttons[key].pressed.emit()
	await frames()

func check_data() -> void:
	check(Game.settlements.list.keys() == TOWNS, "tiga permukiman")
	var best := 0.0
	for row in Game.settlements.settings.levels: best = maxf(best, float(row.price))
	best += float(Game.settlements.settings.pact_price)
	var swing := float(Game.settlements.settings.fluctuation)
	for town in TOWNS:
		var d: Dictionary = Game.settlements.list[town]
		check(Game.areas[town].settlement == town, "wilayah " + town)
		for role in ["leader", "trader"]:
			check(Game.npcs.people.has(d[role]) and Npcs.area_of(d[role]) == town, "npc " + town + " " + role)
		for item in d.sells.keys() + d.buys.keys() + d.supply.keys():
			check(Game.items.has(item), "item " + item)
		for item in d.sells:
			check(not d.buys.has(item), "tidak beli dan jual di pasar yang sama: " + item)
			# Beli termurah di sini tidak boleh lebih murah dari harga jual tak terbatas di desa.
			if Game.shop.sell.has(item):
				var cheapest := ceili(float(d.sells[item][0]) * (1.0 - swing) * (1.0 - best) - 0.001)
				check(cheapest >= int(Game.shop.sell[item]), "arbitrase ke toko desa: %s %s" % [town, item])
	for id in Game.quests:
		var q: Dictionary = Game.quests[id]
		for town in q.reward.get("rep", {}).keys() + q.get("need_rep", {}).keys():
			check(town in TOWNS, id + ": permukiman")
		for other in q.get("excludes", []): check(Game.quests.has(other), id + ": excludes")

func travel() -> void:
	fresh()
	for pair in [["lake", "tirta"], ["mountain", "karang"], ["forest", "kota"]]:
		Travel.go(main, pair[0])
		var exit: Dictionary = Game.areas[pair[0]].exits.filter(func(e): return e.to == pair[1])[0]
		# Berjalan ke pintu.
		main.player.position = Vector2.ZERO if pair[0] != "lake" else Vector2(0, -400)
		await frames()
		main.player.position = Areas.rect(exit.rect).get_center()
		await frames(3)
		check(Game.s.area == pair[1], "jalan kaki ke " + pair[1])
		check(not main.world.blocked(main.player.position), "datang tidak terjebak " + pair[1])
		check(not main.world.can_place(Vector2(100, 100), "house"), "tidak bisa membangun " + pair[1])
		for npc in Game.npcs.people:
			if Npcs.area_of(npc) != pair[1]: continue
			for t in [0.02, 0.3, 0.8]:
				Game.s.t = t
				check(not Areas.terrain(Npcs.target(npc)), "posisi warga bebas rumah %s %s" % [npc, t])
		Game.s.t = 0.2
		await frames(10)
		check(main.enemies.list.is_empty(), "tanpa monster liar di " + pair[1])
		check(Areas.way_home() != Vector2.ZERO, "panah pulang dari " + pair[1])
		var back: Dictionary = Game.areas[pair[1]].exits[0]
		main.player.position = Areas.rect(back.rect).get_center()
		await frames(3)
		check(Game.s.area == pair[0], "kembali dari " + pair[1])
		# Titik datang tidak tertutup sumber daya.
		check(not main.world.blocked(main.player.position), "kembali tidak terjebak " + pair[0])
	Travel.go(main, "tirta")
	check(Areas.way_to("karang") != Vector2.ZERO, "rute antar desa")
	check(main.world.npcs.nearest(main.world.npcs.at("elder")) != "elder", "tetua tidak ada di Tirta")

func market() -> void:
	fresh()
	Game.s.coins = 1000
	await talk("tirta_trade")
	await press(main.menu.dialog, "market")
	check(main.menu.screen == "market" and get_tree().paused, "layar pasar")
	check(main.menu.box.get_combined_minimum_size().y <= 540, "pasar muat di layar")
	var price := Market.buy_price("tirta", "fiber")
	await press(main.menu.market_screen, "fiber_5")
	check(Game.count("fiber") == 5 and int(Game.s.coins) == 1000 - price * 5, "beli")
	check(Market.stock_left("tirta", "fiber") == 25, "stok berkurang")
	check(not Market.buy("tirta", "fiber", 26), "stok habis ditolak")
	Game.add("iron", 20, true)
	await press(main.menu.market_screen, "tab_sell")
	var coins := int(Game.s.coins)
	var each := Market.sell_price("tirta", "iron")
	await press(main.menu.market_screen, "iron_5")
	check(int(Game.s.coins) == coins + each * 5 and Game.count("iron") == 15, "jual")
	Market.sell("tirta", "iron", 99)
	check(Game.count("iron") == 12 and Market.demand_left("tirta", "iron") == 0, "permintaan terbatas")
	check(Diplomacy.rep("tirta") > 0 and Diplomacy.rep("tirta") <= 3, "reputasi dagang terbatas")
	main.menu.go_back()
	check(not main.menu.visible, "tombol kembali menutup pasar")
	check(Market.sell_price("tirta", "iron") != 0 and Game.count("iron") == 12, "harga")
	var prices := {}
	for day in range(1, 30):
		Game.s.day = day
		prices[Market.sell_price("tirta", "iron")] = true
		check(Market.factor("tirta", "iron") == Market.factor("tirta", "iron"), "harga tetap dalam sehari")
	check(prices.size() > 1, "harga berubah antar hari")
	check(Market.demand_left("tirta", "iron") == 8, "permintaan pulih besok")
	Diplomacy.change_rep("tirta", -100)
	check(Diplomacy.hostile("tirta") and not Market.is_open("tirta") and not Market.buy("tirta", "fiber", 1), "dimusuhi")
	Game.s.t = 0.8
	check(not Market.is_open("karang"), "pasar tutup malam")

func diplomacy() -> void:
	fresh()
	Game.s.coins = 2000
	await talk("karang_lead")
	await press(main.menu.dialog, "diplo")
	var screen = main.menu.diplo_screen
	check(main.menu.screen == "diplo", "layar diplomasi")
	check(screen.buttons.pact.disabled and screen.buttons.ally.disabled, "syarat belum terpenuhi")
	await press(screen, "gift")
	check(Diplomacy.rep("karang") == 5 and int(Game.s.coins) == 1950 and screen.buttons.gift.disabled, "upeti sekali sehari")
	Diplomacy.change_rep("karang", 60)
	screen.refresh()
	check_fit("diplomasi")
	await press(screen, "pact")
	check(Diplomacy.pact_active("karang"), "pakta")
	check(screen.buttons.ally.disabled, "aliansi butuh village level")
	Game.s.village_level = 2
	screen.refresh()
	await press(screen, "ally")
	check(Diplomacy.ally_active("karang") and Diplomacy.rep("tirta") == -15, "aliansi menyinggung saingan")
	check_fit("diplomasi dengan batal")
	main.menu.close()
	check(Market.stock_left("karang", "iron") == 12, "stok pakta")
	var iron := Game.count("iron")
	Day.next()
	check(Game.count("iron") == iron + 2, "kiriman sekutu")
	check(is_equal_approx(Diplomacy.raid_mult(), 0.93), "sekutu melemahkan raid")
	Travel.go(main, "village")
	Raid.start(main.enemies)
	check(not main.enemies.raiders().is_empty(), "raid jalan")
	Raid.finish(main.enemies, "batal")
	Diplomacy.change_rep("karang", -30)
	check(not Diplomacy.ally_active("karang") and Diplomacy.raid_mult() == 1.0, "aliansi ditangguhkan")
	await talk("karang_lead")
	await press(main.menu.dialog, "diplo")
	var before := Diplomacy.rep("karang")
	await press(main.menu.diplo_screen, "cancel")
	check(Diplomacy.has_ally("karang"), "butuh konfirmasi")
	await press(main.menu.diplo_screen, "cancel")
	check(not Diplomacy.has_ally("karang") and not Diplomacy.has_pact("karang") and Diplomacy.rep("karang") == before - 20, "batal")
	main.menu.close()

func quests() -> void:
	fresh()
	check(not Quests.is_available("r_letters"), "surat menunggu misi pertama")
	Game.s.quests.m1 = {"st":"done", "p":[1, 1, 1, 1], "day":1, "times":1}
	await talk("elder")
	await press(main.menu.dialog, "q_r_letters")
	await press(main.menu.dialog, "accept")
	main.menu.close()
	Game.s.tracked = "r_letters"
	check(Tracker.info().npc == "tirta_lead", "pelacak menunjuk desa lain")
	await talk("tirta_lead")
	main.menu.close()
	check(Tracker.info().npc == "karang_lead", "pelacak pindah target")
	main.hud.queue_redraw()
	await frames()
	await talk("karang_lead")
	main.menu.close()
	check(Quests.is_ready("r_letters"), "surat selesai")
	await talk("elder")
	await press(main.menu.dialog, "q_r_letters")
	await press(main.menu.dialog, "turn_in")
	check(Diplomacy.rep("tirta") == 8 and Diplomacy.rep("karang") == 8, "hadiah reputasi")
	main.menu.close()
	# Kiriman antar desa: diambil di Tirta, diserahkan di Karang.
	await talk("tirta_trade")
	await press(main.menu.dialog, "q_r_fish_run")
	await press(main.menu.dialog, "accept")
	main.menu.close()
	Game.add("fish_carp", 3, true)
	await talk("karang_trade")
	await press(main.menu.dialog, "q_r_fish_run")
	await press(main.menu.dialog, "turn_in")
	check(Quests.finished("r_fish_run") and Game.count("fish_carp") == 0, "kiriman ikan")
	main.menu.close()
	check(Quests.accept("r_market_run"), "misi dagang")
	Game.add("food", 20, true)
	Game.s.t = 0.2
	Market.sell("karang", "food", 10)
	check(Quests.is_ready("r_market_run"), "target dagang")
	# Memihak: hanya salah satu.
	check(Quests.is_available("r_side_water") and Quests.is_available("r_side_mine"), "dua pihak")
	Quests.accept("r_side_water")
	check(not Quests.is_available("r_side_mine") and not Quests.accept("r_side_mine"), "pilih satu pihak")
	check(not Quests.is_available("r_peace"), "damai butuh reputasi")
	for town in ["tirta", "karang"]: Diplomacy.change_rep(town, 40)
	check(Quests.accept("r_peace"), "misi damai")
	Game.add("wood", 20, true)
	Game.add("stone", 20, true)
	Quests.event("talk", "tirta_lead")
	Quests.event("talk", "karang_lead")
	check(Quests.turn_in("r_peace") and Game.s.diplo.peace, "damai")
	check(Diplomacy.offended("tirta") == "", "tidak ada yang tersinggung setelah damai")
	main.act("quests")
	await frames()
	check(main.menu.screen == "quests", "daftar misi")
	main.menu.close()

func saving() -> void:
	fresh()
	Travel.go(main, "karang")
	main.player.position = Vector2(100, 100)
	Diplomacy.change_rep("karang", 33)
	Game.s.diplo.pact.karang = true
	Game.s.diplo.peace = true
	Market.record("karang").bought["coal"] = 4
	Game.slot = 99
	check(main.save_game(), "simpan di Karang")
	Travel.go(main, "village")
	Game.s.diplo = Diplomacy.blank()
	check(main.load_slot(99), "muat")
	check(Game.s.area == "karang" and Diplomacy.rep("karang") == 33 and Diplomacy.has_pact("karang") and Game.s.diplo.peace, "diplomasi tersimpan")
	check(int(Market.record("karang").bought.coal) == 4, "stok harian tersimpan")

	# Save v15: tanpa diplomasi, ada pohon tepat di pintu baru.
	fresh()
	Travel.go(main, "forest")
	var old: Dictionary = Game.s.duplicate(true)
	old.version = 15
	old.erase("diplo")
	old.coins = 321
	old.areas.forest.things[0].x = 0
	old.areas.forest.things[0].y = 660
	old.areas.forest.depleted.append({"k":"rock", "x":0, "y":600, "left":50.0})
	var count: int = old.areas.forest.things.size()
	Save.write(99, old)
	check(main.load_slot(99), "muat v15")
	check(int(Game.s.version) == Save.VERSION and int(Game.s.coins) == 321 and Diplomacy.rep("tirta") == 0, "migrasi v15")
	check(Game.s.areas.forest.things.size() == count, "jumlah sumber daya tetap")
	for t in Game.s.areas.forest.things + Game.s.areas.forest.depleted:
		check(not Areas.near_passage(Vector2(t.x, t.y), 130.0, "forest"), "pintu baru bersih %s" % t.k)

	var bad: Dictionary = Game.base_state()
	bad.diplo = {"rep":{"tirta":999, "bulan":3}, "pact":"x", "market":{"karang":{"day":"a", "sold":{"zzz":1}}}}
	var clean := Save.migrate(JSON.parse_string(JSON.stringify(bad)), Game.base_state())
	check(clean.diplo.rep == {"tirta":100} and clean.diplo.pact.is_empty() and clean.diplo.market.karang.sold.is_empty(), "data rusak")
	DirAccess.remove_absolute(Save.path(99))

func debug_and_map() -> void:
	fresh()
	var panel = main.hud.get_parent().get_child(1)
	panel.page = 6
	panel.open = true
	for i in panel.actions().size():
		check(panel.rect(i).end.y <= 540, "tombol debug muat")
		var id: String = panel.actions()[i][0]
		if id in ["a_back", "a_old15"]: continue
		panel.run(id)
		await frames()
		main.menu.close()
	panel.page = 0
	check(panel.rect(panel.actions().size() - 1).end.y <= 540, "halaman umum muat")
	panel.run("all")
	check(panel.page == 0, "tombol umum berawalan a tetap jalan")
	panel.run("diplopage")
	check(panel.page == 6, "halaman antardesa")
	panel.open = false

	# Buat Save v15 dari permukiman pada slot kosong.
	for n in range(1, 4): DirAccess.remove_absolute(Save.path(n))
	panel.run("a_tirta")
	panel.make_old_save(15)
	var raw = JSON.parse_string(FileAccess.get_file_as_string(Save.path(1)))
	check(int(raw.version) == 15 and raw.area == "village" and not raw.has("diplo"), "debug save v15")
	check(main.load_slot(1), "muat debug v15")

	main.act("map")
	await frames()
	var view: Vector2 = main.hud.get_viewport_rect().size
	var rects := []
	for id in Game.areas:
		var b: Button = main.menu.map_screen.buttons[id]
		var r := b.get_global_rect()
		check(Rect2(Vector2.ZERO, view).encloses(r), "peta di layar " + id)
		for other in rects: check(not r.intersects(other), "tombol peta bertumpuk " + id)
		rects.append(r)
	main.menu.map_screen.buttons.kota.pressed.emit()
	check("Reputasi" in main.menu.map_screen.info.text, "reputasi di peta")
	main.menu.close()
	for id in Game.areas:
		Travel.go(main, id)
		await frames(5)

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	Save.dir = "user://smoke_diplo/"
	DirAccess.make_dir_recursive_absolute(Save.dir)
	for f in DirAccess.get_files_at(Save.dir): DirAccess.remove_absolute(Save.dir + f)
	Game.slot = 99
	main = load("res://main.tscn").instantiate()
	add_child(main)
	main.process_mode = Node.PROCESS_MODE_PAUSABLE
	await frames(5)
	main.menu.close()
	check_data()
	await travel()
	await market()
	await diplomacy()
	await quests()
	await saving()
	await debug_and_map()
	print("SMOKE DIPLO OK" if fails == 0 else "SMOKE DIPLO GAGAL: %d" % fails)
	get_tree().quit(0 if fails == 0 else 1)
