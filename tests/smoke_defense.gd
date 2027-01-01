extends Node
# Tes Tahap 10: peringatan, gelombang, kesulitan, menara, penjaga, kerusakan, hadiah, migrasi.
const Save = preload("res://scripts/save.gd")
const Raid = preload("res://scripts/defense/raid.gd")
const Towers = preload("res://scripts/defense/towers.gd")
const BuildingSystem = preload("res://scripts/building_system.gd")
const Village = preload("res://scripts/village_system.gd")
var fails = 0
var main

func check(ok: bool, what: String):
	if not ok:
		fails += 1
		print("GAGAL: " + what)

func step(seconds: float, dt := 0.05):
	for i in int(seconds / dt): main._process(dt)

func add(kind: String, at: Vector2) -> Dictionary:
	var t = main.world.Gen.node(kind, at, Game.buildings[kind].hp)
	t.merge({"level":1,"paid":{},"rotation":0,"under_construction":false,"construction_left":0.0}, true)
	Game.s.things.append(t)
	return t

func clean():
	Game.fresh()
	main.reset()
	Game.s.things = []
	Game.s.spawn_timer = 100000.0

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	Save.dir = "user://smoke_defense/"
	DirAccess.make_dir_recursive_absolute(Save.dir)
	for f in DirAccess.get_files_at(Save.dir): DirAccess.remove_absolute(Save.dir + f)
	main = load("res://main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	main.menu.close()
	main.set_process(false)

	# Kesulitan naik mengikuti village level dan dibatasi
	var before = 0
	for level in range(1, 31):
		var p = Raid.plan(level)
		var power = p.waves * p.per_wave * p.hp * p.atk
		check(power >= before, "kesulitan tidak turun di level %d" % level)
		check(p.waves <= 4 and p.per_wave <= 7 and p.hp <= 2.5 and p.atk <= 1.8, "batas level %d" % level)
		before = power
	check(Raid.plan(1).waves == 1 and Raid.plan(1).per_wave == 3, "level 1: 3 monster")
	clean()
	Game.s.day = 40
	Game.s.t = Game.NIGHT + 0.01
	step(0.1)
	check(main.enemies.raiders().size() == 3, "hari tidak menambah kesulitan")

	# Peringatan sebelum malam
	clean()
	Game.s.village_level = 4
	Game.s.t = float(Game.raids.warn_at) - 0.01
	step(0.5)
	check(Raid.phase() == "none", "belum ada peringatan")
	step(2.0)
	check(Raid.phase() == "warning" and main.enemies.raiders().is_empty(), "peringatan tanpa monster")
	var dir = float(Game.s.raid.dir)
	main.save_game()
	check(main.load_slot(Game.slot), "muat saat peringatan")
	check(Raid.phase() == "warning" and is_equal_approx(float(Game.s.raid.dir), dir), "arah peringatan tersimpan")
	check(int(Game.s.village_level) == 4, "village level bertahan setelah dimuat")

	# Gelombang
	Game.s.t = Game.NIGHT + 0.001
	step(0.1)
	check(Raid.active() and int(Game.s.raid.wave) == 1 and int(Game.s.raid.waves) == 3, "gelombang 1 dari 3")
	var first = main.enemies.raiders()
	check(first.size() == 4, "isi gelombang")
	check(first[0].max_hp > float(first[0].d.hp) and first[0].atk_mult > 1.0, "monster raid diperkuat")
	check(absf(angle_difference(first[0].position.angle(), dir)) < 0.5, "datang dari arah peringatan")
	Game.s.hp = 100000
	step(float(Game.raids.wave_gap) + 0.2)
	check(int(Game.s.raid.wave) == 2, "gelombang 2 datang")

	# Simpan/muat di tengah raid
	var count = main.enemies.raiders().size()
	var sample = main.enemies.raiders()[0].max_hp
	main.save_game()
	main.load_slot(Game.slot)
	check(Raid.active() and int(Game.s.raid.wave) == 2 and main.enemies.raiders().size() == count, "raid dimuat")
	check(is_equal_approx(main.enemies.raiders()[0].max_hp, sample), "kekuatan monster dimuat")

	# Malam diperpanjang, lalu kemenangan memberi hadiah
	var day = int(Game.s.day)
	Game.s.t = 0.9999
	step(0.2)
	check(int(Game.s.day) == day and Raid.active(), "pagi tertunda selama raid")
	var wood = Game.count("wood")
	var vxp = int(Game.s.village_xp)
	for w in 3:
		for e in main.enemies.raiders(): e.hurt(100000)
		step(float(Game.raids.clear_gap) + 0.2)
	check(Raid.phase() == "none" and Game.s.raid.get("won", false), "raid menang")
	check(Game.count("wood") > wood and int(Game.s.village_xp) != vxp, "hadiah diberikan")
	wood = Game.count("wood")
	step(1.0)
	check(Game.count("wood") >= wood and main.enemies.raiders().is_empty() and int(Game.s.day) == day + 1, "pagi setelah raid, tidak dobel")

	# Batas waktu: monster mundur tanpa hadiah
	clean()
	Game.s.t = Game.NIGHT + 0.01
	step(0.1)
	wood = Game.count("wood")
	Game.s.raid.elapsed = float(Game.raids.time_limit)
	step(0.1)
	check(Raid.phase() == "none" and not Game.s.raid.get("won", true), "mundur")
	check(main.enemies.raiders().is_empty() and Game.count("wood") == wood, "tanpa hadiah")

	# Pingsan saat raid: raid berakhir, kayu hanya hilang sekali
	clean()
	Game.s.t = Game.NIGHT + 0.01
	step(0.1)
	Game.s.inv.wood = 100
	Game.s.hp = 0
	step(0.1)
	check(Raid.phase() == "none" and main.enemies.raiders().is_empty(), "pingsan mengakhiri raid")
	step(2.0)
	check(Game.count("wood") == 75 and Raid.phase() == "none", "kayu hilang sekali saja")

	# Menara pemanah
	clean()
	var tower = add("archer_tower", Vector2.ZERO)
	var far = main.enemies.spawn("orc", Vector2(260, 0), false)
	Towers.tick(0.1, main.enemies.alive(), main.world.shots)
	check(far.hp == far.max_hp - 14, "panah menara kena")
	tower.level = 3
	tower.cd = 0.0
	Towers.tick(0.1, main.enemies.alive(), main.world.shots)
	check(far.hp == far.max_hp - 14 - 24, "menara Lv3 lebih kuat")
	tower.ruined = true
	tower.cd = 0.0
	var hp = far.hp
	Towers.tick(0.1, main.enemies.alive(), main.world.shots)
	check(far.hp == hp, "puing tidak menembak")
	main.enemies.clear()

	# Penjaga bertarung, bisa terluka, pulih saat pagi
	clean()
	add("house", Vector2(-200, -200))
	Game.add("food", 50, true)
	Village.recruit()
	Village.assign(Game.s.residents[0], "guard")
	var slime = main.enemies.spawn("slime", Vector2(150, 0), false)
	main.player.position = Vector2(-900, -600)
	step(8.0)
	check(not slime.active, "penjaga membunuh slime")
	var guard = Game.s.residents[0]
	for i in 6: main.enemies.spawn("orc", main.world.guards.spots[0], false)
	step(8.0)
	check(guard.get("down", false), "penjaga bisa terluka")
	main.enemies.clear()
	Village.daily_update()
	check(not guard.get("down", false), "penjaga pulih pagi")

	# Tembok dan gerbang
	clean()
	var at = BuildingSystem.snap("stone_wall", Vector2(101, 5))
	check(at == Vector2(96, 0), "tembok menempel kisi")
	add("stone_wall", at)
	check(main.world.can_place(Vector2(96, 48), "gate"), "segmen boleh berdampingan")
	check(not main.world.can_place(Vector2(96, 48), "house"), "rumah tetap butuh jarak")
	var gate = add("gate", Vector2(96, 48))
	check(not main.world.blocked(Vector2(96, 48)) and main.world.blocked(Vector2(96, 0)), "pemain lewat gerbang, bukan tembok")
	var goblin = main.enemies.spawn("goblin", Vector2(180, 48), true)
	main.player.position = Vector2(-900, -600)
	step(6.0)
	check(goblin.position.x > 110 and float(gate.hp) < 350, "monster tertahan dan merusak gerbang")
	# Pohon yang lebih dekat tidak membuat monster menembus tembok
	Game.s.things.append(main.world.Gen.node("tree", Vector2(120, 0), 3))
	check(goblin.obstacle(Vector2(118, 0)) != null, "tembok tetap menghalangi di dekat pohon")
	main.enemies.clear()

	# Raider mengincar bangunan, hancur jadi puing, lalu dibangun ulang
	clean()
	var house = add("house", Vector2(100, 100))
	house.hp = 5
	Game.s.raid_day = int(Game.s.day)
	goblin = main.enemies.spawn("goblin", Vector2(220, 220), true)
	main.player.position = Vector2(-900, -600)
	step(6.0)
	check(house.get("ruined", false) and house in Game.s.things, "rumah jadi puing")
	check(Village.housing_capacity() == 0 and Game.population() == 0, "puing tidak berfungsi")
	check(not main.world.blocked(Vector2(100, 100)), "puing bisa dilewati")
	main.enemies.clear()
	main.save_game()
	main.load_slot(Game.slot)
	house = Game.s.things[0]
	check(house.get("ruined", false), "puing tersimpan")
	Game.s.inv.wood = 0
	check(not BuildingSystem.rebuild(house), "butuh bahan")
	Game.add("wood", 50, true)
	Game.add("stone", 50, true)
	main.world.interact(Vector2(100, 100), Vector2(100, 100))
	check(main.menu.screen == "building", "AKSI di puing membuka layar")
	main.menu.close()
	check(BuildingSystem.rebuild(house) and house.under_construction and float(house.hp) == 120.0, "bangun ulang")
	check(Game.count("wood") == 44 and Game.count("stone") == 56, "biaya setengah")

	# Migrasi save Tahap 9
	var old = JSON.parse_string(JSON.stringify({"version":10,"inv":{"wood":7},"village_level":3,"village_xp":40,"raid_day":2,
		"residents":[{"id":1,"name":"Ari","profession":"guard","happiness":80}],
		"enemies":[{"k":"goblin","x":0,"y":0,"hp":10,"raid":true,"cd":0,"hx":0,"hy":0}],
		"things":[{"k":"wall","x":1,"y":2,"hp":150,"g":-1,"level":1}]}))
	var d = Save.migrate(old, Game.base_state())
	check(int(d.version) == Save.VERSION and d.village_level == 3 and d.village_xp == 40, "migrasi v10: desa utuh")
	check(d.residents.size() == 1 and d.raid.phase == "none" and int(d.inv.wood) == 7 and d.things.filter(func(t): return t.k != "chest" and not t.k.begins_with("deco_") and t.k != "gapura").size() == 1, "migrasi v10: data utuh")

	print("SMOKE DEFENSE OK" if fails == 0 else "SMOKE DEFENSE GAGAL: %d" % fails)
	get_tree().quit(0 if fails == 0 else 1)
