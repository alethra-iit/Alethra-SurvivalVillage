extends Node
# Tes Tahap 11: data, jadwal, dialog, hubungan, misi, toko, koin, dan migrasi v12.
const Save = preload("res://scripts/save.gd")
const Quests = preload("res://scripts/quest/quests.gd")
const Relations = preload("res://scripts/npc/relations.gd")
const Npcs = preload("res://scripts/npc/npcs.gd")
const Shop = preload("res://scripts/shop/shop.gd")
const Layout = preload("res://scripts/layout.gd")
const Tracker = preload("res://scripts/quest/tracker.gd")
const Farming = preload("res://scripts/farming.gd")
var fails := 0
var main

func check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		print("GAGAL: " + what)

func frames(n := 2):
	for i in n: await get_tree().process_frame

func press(screen, key: String) -> void:
	check(screen.buttons.has(key), "tombol " + key)
	if screen.buttons.has(key): screen.buttons[key].pressed.emit()
	await frames()

func check_data() -> void:
	for id in Game.quests:
		var q = Game.quests[id]
		check(Game.npcs.people.has(q.giver) and Game.npcs.people.has(q.turn_in), id + ": npc")
		for r in q.requires: check(Game.quests.has(r), id + ": prasyarat")
		for k in q.reward.items: check(Game.items.has(k), id + ": hadiah " + k)
		for o in q.objectives:
			match o.type:
				"give", "have": check(Game.items.has(o.target), id + ": item")
				"build": check(o.target == "segment" or Game.buildings.has(o.target), id + ": bangunan")
				"talk": check(Game.npcs.people.has(o.target), id + ": bicara")
				"kill":
					var wild = (Game.spawns.west + Game.spawns.east).map(func(s): return s.k)
					check(o.target == "any" or o.target in wild, id + ": monster tidak muncul liar")
				_: check(o.type in ["recruit", "guard", "crop", "sell", "raid", "trade", "slain", "vlevel"], id + ": jenis target")
	for id in Game.npcs.people:
		var d = Game.npcs.people[id]
		check(Game.schedules.people.has(id) and d.greet.size() == Game.npcs.relations.levels.size(), id + ": jadwal/sapaan")
		for k in d.likes + d.friend_gift.keys(): check(Game.items.has(k), id + ": item " + k)
	var best = float(Game.shop.discount.max())
	for k in Game.shop.buy:
		check(Game.items.has(k), "toko beli " + k)
		if Game.shop.sell.has(k):
			check(int(Game.shop.sell[k]) < ceili(float(Game.shop.buy[k]) * (1.0 - best) - 0.001), "tidak bisa untung bolak-balik " + k)
	for k in Game.shop.sell: check(Game.items.has(k), "toko jual " + k)
	# Membeli semua bahan lalu menjual hasil racikan tidak boleh untung.
	for id in Game.recipes:
		var r = Game.recipes[id]
		if not r.has("out") or not Game.shop.sell.has(r.out) or not r.cost.keys().all(func(k): return Game.shop.buy.has(k)): continue
		var cost = 0.0
		for k in r.cost: cost += ceili(float(Game.shop.buy[k]) * (1.0 - best) - 0.001) * int(r.cost[k])
		check(int(r.n) * int(Game.shop.sell[r.out]) < cost, "arbitrase resep " + id)

func check_layout() -> void:
	var ids = Layout.BTN.keys()
	for view in [Vector2(960, 540), Vector2(1200, 540)]:
		for i in ids.size():
			for j in range(i + 1, ids.size()):
				if not (ids[i] in ["quests", "sleep"] or ids[j] in ["quests", "sleep"]): continue
				check(not Layout.rect(ids[i], view, Vector4.ZERO).intersects(Layout.rect(ids[j], view, Vector4.ZERO)), "tombol bertumpuk %s/%s" % [ids[i], ids[j]])

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	Save.dir = "user://smoke_quest/"
	DirAccess.make_dir_recursive_absolute(Save.dir)
	for f in DirAccess.get_files_at(Save.dir): DirAccess.remove_absolute(Save.dir + f)
	main = load("res://main.tscn").instantiate()
	add_child(main)
	await frames()
	main.menu.close()
	main.set_process(false)
	Game.fresh()
	main.reset()
	check_data()
	check_layout()

	# Jadwal
	Game.s.t = 0.1
	main.world.npcs.reset()
	var morning = main.world.npcs.at("elder")
	Game.s.t = 0.55
	main.world.npcs.tick(0.5)
	check(main.world.npcs.at("elder") != morning, "NPC berjalan")
	for i in 40: main.world.npcs.tick(0.5)
	check(main.world.npcs.at("elder") == Npcs.target("elder") and Npcs.phase() == 2, "tiba sesuai jadwal")
	Game.s.raid = {"phase":"active"}
	check(Npcs.target("captain") == Vector2(0, -90), "berlindung saat raid")
	Game.s.raid = {"phase":"none"}
	Game.s.t = 0.1
	main.world.npcs.reset()

	# Bicara lewat tombol dan AKSI; M1
	main.player.position = Vector2(-900, -600)
	check(not Layout.BTN.has("talk") and not main.talk(), "tidak ada NPC")
	main.player.position = main.world.npcs.at("elder") + Vector2(0, 30)
	Game.s.things = []
	Game.s.things = [{"k":"workbench", "x":main.player.position.x + 50, "y":main.player.position.y}]
	check(main.talk_first(), "NPC lebih dekat dari bangunan")
	Game.s.things[0].x = main.player.position.x + 5
	check(not main.talk_first(), "bangunan lebih dekat dari NPC")
	Game.s.things = []
	check(Quests.next_main() == "m1" and Quests.marker("elder") == "!", "misi pertama tersedia")
	check(not Tracker.info().is_empty(), "pelacak menunjuk tetua")
	main.act("use")
	check(main.menu.screen == "npc", "AKSI membuka dialog")
	check(Relations.points("elder") == 3, "relasi obrolan")
	await press(main.menu.dialog, "q_m1")
	await press(main.menu.dialog, "accept")
	check(Quests.is_active("m1") and Game.s.tracked == "m1", "m1 diterima")
	await press(main.menu.dialog, "topic0")
	main.menu.close()
	for id in ["blacksmith", "merchant", "farmer", "captain"]:
		main.menu.open_npc(id)
		await frames()
		main.menu.close()
	check(Quests.is_ready("m1") and Quests.marker("elder") == "?", "m1 siap")
	var coins = int(Game.s.coins)
	main.menu.open_npc("elder")
	await frames()
	check(Relations.points("elder") == 3, "obrolan sekali sehari")
	await press(main.menu.dialog, "q_m1")
	await press(main.menu.dialog, "turn_in")
	main.menu.close()
	check(Quests.finished("m1") and int(Game.s.coins) == coins + 30, "hadiah m1")
	check(not Quests.turn_in("m1") and not Quests.accept("m1"), "tidak dobel")

	# M2: serahkan bahan
	check(Quests.accept("m2"), "m2 diterima")
	Game.s.inv.wood = 4
	check(not Quests.turn_in("m2") and Game.count("wood") == 4, "bahan kurang tidak dipotong")
	Game.s.inv.wood = 12
	Game.s.inv.stone = 5
	check(Quests.turn_in("m2") and Game.count("wood") == 2 and Game.count("stone") == 0, "bahan diserahkan")

	# M3-M6 lewat bangunan, penduduk, monster, raid
	check(Quests.accept("m3"), "m3")
	var bench = main.world.Gen.node("workbench", Vector2(300, 300), 80)
	bench.under_construction = true
	Game.s.things.append(bench)
	check(not Quests.is_ready("m3"), "konstruksi belum dihitung")
	bench.under_construction = false
	check(Quests.turn_in("m3"), "m3 selesai")
	check(Quests.accept("m4"), "m4")
	Game.s.things.append(main.world.Gen.node("house", Vector2(-300, 300), 120))
	Game.add("food", 10, true)
	Game.add("wood", 10, true)
	preload("res://scripts/village_system.gd").recruit()
	check(Quests.turn_in("m4"), "m4 selesai")
	check(Quests.accept("m5"), "m5")
	for i in 5: main.enemies.spawn("slime", Vector2(800, 0), false).hurt(1000)
	for i in 3: Game.s.things.append(main.world.Gen.node("wall", Vector2(96 + 48 * i, 288), 200))
	check(Quests.turn_in("m5"), "m5 selesai")
	check(Quests.accept("m6"), "m6")
	Game.s.t = Game.NIGHT + 0.01
	preload("res://scripts/defense/raid.gd").tick(0.1, main.enemies)
	preload("res://scripts/defense/raid.gd").finish(main.enemies, "mundur")
	check(not Quests.is_ready("m6"), "raid mundur tidak dihitung")
	Game.s.raid_day = 0
	preload("res://scripts/defense/raid.gd").start(main.enemies)
	preload("res://scripts/defense/raid.gd").finish(main.enemies, "menang")
	check(Quests.turn_in("m6"), "m6 selesai")
	check(Quests.next_main() == "m7", "cerita berlanjut ke m7")
	Game.s.t = 0.1

	# Misi panen dan misi harian
	check(Quests.accept("s_harvest"), "panen diterima")
	var plot = main.world.Gen.node("farm", Vector2(0, 300), 40)
	plot.merge({"soil":true,"crop":"carrot","growth":1.0}, true)
	Game.s.things.append(plot)
	check(Farming.harvest(plot) and Quests.turn_in("s_harvest"), "panen dihitung")
	check(Quests.accept("s_slime"), "slime")
	main.enemies.spawn("wolf", Vector2(800, 0), false).hurt(1000)
	check(Quests.value("s_slime", 0) == 0, "monster lain tidak dihitung")
	for i in 4: main.enemies.spawn("slime", Vector2(800, 0), false).hurt(1000)
	check(Quests.turn_in("s_slime") and not Quests.is_available("s_slime"), "harian sekali sehari")
	Game.s.day += 1
	check(Quests.accept("s_slime") and Quests.value("s_slime", 0) == 0, "harian muncul lagi")

	# Hadiah dan hubungan
	Game.s.npcs.erase("farmer")
	Game.add("bread", 3, true)
	var bread = Game.count("bread")
	check(Relations.gift("farmer", "bread") and Game.count("bread") == bread - 1, "hadiah diterima")
	check(not Relations.gift("farmer", "bread"), "hadiah sekali sehari")
	var seeds = Game.count("corn_seed")
	Relations.add("farmer", 40)
	Relations.add("farmer", 1)
	check(Relations.level("farmer") == 2 and Game.count("corn_seed") == seeds + 5, "hadiah teman sekali")

	# Toko
	Game.s.npcs.erase("merchant")
	Game.s.coins = 100
	check(Quests.accept("s_trade"), "dagang")
	var food = Game.count("food")
	check(Shop.buy("food", 5) and Game.count("food") == food + 5 and int(Game.s.coins) == 70, "beli")
	Game.s.inv.milk = 3
	check(Shop.sell("milk", 5) and Game.count("milk") == 0 and int(Game.s.coins) == 91, "jual sebatas milik")
	check(Quests.is_ready("s_trade"), "target dagang")
	Game.s.coins = 1
	check(not Shop.buy("potion"), "koin kurang")
	Game.s.coins = 500
	Game.s.inv.wood = Game.storage_capacity()
	check(not Shop.buy("food") and int(Game.s.coins) == 500, "gudang penuh tidak memotong koin")
	Game.s.inv.wood = 10
	Game.s.t = Game.NIGHT + 0.01
	check(not Shop.buy("food") and not Shop.sell("wood"), "tutup malam")
	Game.s.t = 0.1
	var price = Shop.buy_price("potion")
	Relations.add("merchant", 80)
	check(Shop.buy_price("potion") < price, "potongan harga")

	# Layar
	# Sentuhan asli pada tombol AKSI.
	main.player.position = main.world.npcs.at("farmer") + Vector2(0, 30)
	var touch = InputEventScreenTouch.new()
	touch.position = main.hud.at("use")
	touch.pressed = true
	get_viewport().push_input(touch, true)
	await frames()
	check(main.menu.screen == "npc" and main.menu.dialog.id == "farmer", "sentuh AKSI")
	main.menu.close()
	main.menu.open_shop()
	await frames()
	var before = Game.count("food")
	await press(main.menu.shop_screen, "food_1")
	check(Game.count("food") == before + 1, "tombol beli")
	await press(main.menu.shop_screen, "tab_sell")
	await press(main.menu.shop_screen, "wood_5")
	main.menu.close()
	main.act("quests")
	await frames()
	check(main.menu.screen == "quests", "tombol MISI")
	await press(main.menu.quest_screen, "close")
	check(not get_tree().paused, "game lanjut")

	# Simpan/muat
	var snapshot = [int(Game.s.coins), Relations.points("merchant"), Quests.value("s_trade", 0), str(Game.s.tracked)]
	Game.slot = 1
	main.save_game()
	Game.fresh()
	check(main.load_slot(1), "muat")
	check([int(Game.s.coins), Relations.points("merchant"), Quests.value("s_trade", 0), str(Game.s.tracked)] == snapshot, "cerita tersimpan")
	check(Quests.finished("m6") and Quests.is_active("s_slime"), "status misi tersimpan")

	# Migrasi v11 dan data rusak
	var old = JSON.parse_string(JSON.stringify({"version":11,"inv":{"wood":9},"day":7,"village_level":3,
		"things":[{"k":"workbench","x":1,"y":2,"hp":80,"g":-1}]}))
	var d = Save.migrate(old, Game.base_state())
	check(int(d.version) == Save.VERSION and int(d.coins) == 20 and d.quests.is_empty() and d.npcs.is_empty(), "migrasi v11")
	check(int(d.inv.wood) == 9 and int(d.day) == 7 and d.village_level == 3 and d.things.filter(func(t): return t.k != "chest" and not t.k.begins_with("deco_") and t.k != "gapura").size() == 1, "data v11 utuh")
	d = Save.migrate({"version":12,"inv":{},"things":[],"coins":"x","npcs":{"hantu":{}},"quests":{"m1":{"st":"active"},"zz":{},"m2":5}}, Game.base_state())
	check(int(d.coins) == 20 and d.npcs.is_empty() and d.quests.keys() == ["m1"] and d.quests.m1.p.size() == 4, "data rusak dibersihkan")

	# Panel debug
	var panel = main.hud.get_parent().get_child(1)
	Game.fresh()
	main.reset()
	for a in preload("res://scripts/quest/debug_quest.gd").ACTIONS:
		if a[0] not in ["q_old11", "q_reset", "q_back"]:
			panel.run(a[0])
			if main.menu.visible: main.menu.close()
	for i in 6: panel.run("q_next")
	check(Quests.finished("m6"), "debug melompati misi utama")
	panel.run("q_old11")
	check(Save.info(2, Game.base_state()).status == "ok", "debug save v11")
	await frames()

	print("SMOKE QUEST OK" if fails == 0 else "SMOKE QUEST GAGAL: %d" % fails)
	get_tree().quit(0 if fails == 0 else 1)
