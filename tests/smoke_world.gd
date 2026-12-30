extends Node
# Tes Tahap 14: wilayah, perpindahan, peta, memancing, bahan langka, boss, raid jarak jauh, migrasi v15.
const Save = preload("res://scripts/save.gd")
const Layout = preload("res://scripts/layout.gd")
const Areas = preload("res://scripts/areas/areas.gd")
const Travel = preload("res://scripts/areas/travel.gd")
const Crafting = preload("res://scripts/crafting/crafting.gd")
const Day = preload("res://scripts/time/day.gd")
const Raid = preload("res://scripts/defense/raid.gd")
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

func tap(p: Vector2) -> void:
	var e := InputEventScreenTouch.new()
	e.position = p
	e.pressed = true
	get_viewport().push_input(e, true)
	e = e.duplicate()
	e.pressed = false
	get_viewport().push_input(e, true)

func check_data() -> void:
	for id in Game.areas:
		var a: Dictionary = Game.areas[id]
		for e in a.exits:
			check(Game.areas.has(e.to) and Game.areas[e.to].exits.any(func(x): return x.to == id), "pintu dua arah %s-%s" % [id, e.to])
			var at := Vector2(e.arrive[0], e.arrive[1])
			check(Areas.data(e.to).exits.all(func(x): return not Areas.rect(x.rect).has_point(at)), "titik datang di luar pintu " + id + ">" + e.to)
			check(not Areas.terrain(at, 10, e.to), "titik datang bebas " + e.to)
			# Pintu harus terjangkau dalam batas gerak pemain.
			var limit := Vector2(a.half[0] - 20, a.half[1] - 20)
			check(Areas.rect(e.rect).intersects(Rect2(-limit, limit * 2)), "pintu terjangkau " + id + ">" + e.to)
		for row in a.get("spawns", []): check(Game.monsters.has(row.k), "monster " + row.k)
		for k in a.get("nodes", {}): check(Game.resources.has(k), "sumber " + k)
	for id in Game.fishing.fish: check(Game.items.has(id), "ikan " + id)
	for id in Game.shop.sell: check(Game.items.has(id), "toko " + id)
	for id in ["crystal_blade", "mithril_armor", "pearl_ring"]: check(Game.gear.has(id) and Game.recipes.has(id), "resep " + id)

func areas_and_travel() -> void:
	fresh()
	var village_things: int = Game.s.things.size()
	for id in ["forest", "lake", "mountain", "cave"]:
		check(Travel.go(main, id), "pindah " + id)
		await frames(3)
		check(Game.s.area == id and Game.s.visited.has(id), "area " + id)
		var nodes: Dictionary = Game.areas[id].nodes
		for k in nodes:
			var n := (Areas.things() + Areas.depleted()).filter(func(t): return t.k == k).size()
			check(n == int(nodes[k]), "jumlah %s di %s: %d" % [k, id, n])
		check(not main.world.blocked(main.player.position), "datang tidak terjebak " + id)
		check(not main.world.can_place(Vector2(100, 100), "house"), "tidak bisa membangun " + id)
		check(main.world.npcs.nearest(main.world.npcs.at(Game.npcs.people.keys()[0])) == "", "NPC tidak ada di " + id)
		main.act("build")
		check(not main.menu.visible, "BANGUN ditolak di " + id)
	check(Game.s.things.size() == village_things, "isi desa tidak berubah")

	# Berjalan ke pintu memindahkan wilayah, tanpa bolak-balik.
	Travel.go(main, "village")
	main.player.position = Vector2(0, 60)
	await frames()
	main.player.position = Vector2(-1170, 0)
	await frames(3)
	check(Game.s.area == "forest", "lewat pintu barat")
	await frames(3)
	check(Game.s.area == "forest", "tidak langsung balik")
	main.player.position = Vector2(970, 0)
	await frames(3)
	check(Game.s.area == "village" and main.player.position.x < -1000, "pulang lewat pintu timur")

	# Panen, respawn, dan bahan langka.
	Travel.go(main, "forest")
	var tree: Dictionary = Areas.things().filter(func(t): return t.k == "ancient_tree")[0]
	main.world.harvest(tree)
	check(Game.count("heartwood") == 0, "butuh kapak")
	Game.add("axe", 1)
	for i in 4: main.world.harvest(tree)
	check(Game.count("heartwood") == 4 and tree not in Areas.things() and Areas.depleted().filter(func(t): return t.k == "ancient_tree").size() == 1, "panen pohon purba")
	Travel.go(main, "village")
	main.world.respawn(700.0, main.player.position)
	check(Game.s.areas.forest.depleted.filter(func(t): return t.k == "ancient_tree").is_empty() and Game.s.areas.forest.things.has(tree) == false, "respawn saat pergi")
	check(Game.s.areas.forest.things.filter(func(t): return t.k == "ancient_tree").size() == 4, "pohon purba kembali")

	# Monster wilayah muncul jauh dari pemain.
	Travel.go(main, "forest")
	Game.s.spawn_timer = 0.0
	await frames(3)
	check(main.enemies.list.size() >= 1 and main.enemies.list[0].kind in ["wolf", "spider", "goblin"], "spawn hutan")

func saving() -> void:
	fresh()
	Travel.go(main, "lake")
	main.player.position = Vector2(100, -450)
	Game.slot = 99
	check(main.save_game(), "simpan di danau")
	Travel.go(main, "village")
	check(main.load_slot(99), "muat")
	check(Game.s.area == "lake" and main.player.position.distance_to(Vector2(100, -450)) < 1, "muat di wilayah")
	check(main.player.camera.limit_right == 900, "batas kamera")

	# Save v14 (tanpa wilayah).
	var old: Dictionary = Game.base_state()
	old.version = 14
	old.pos = [123, 45]
	for k in ["area", "areas", "visited", "boss"]: old.erase(k)
	for k in ["crystal", "rod", "fish_carp"]: old.inv.erase(k)
	old.inv.wood = 77
	Save.write(99, old)
	check(main.load_slot(99), "muat v14")
	check(int(Game.s.version) == Save.VERSION and Game.s.area == "village" and Game.count("rod") == 0 and Game.count("wood") == 77, "migrasi v14")

	var bad: Dictionary = Game.base_state()
	bad.area = "bulan"
	bad.areas = {"bulan":1, "forest":{"things":[{"k":"zzz"}], "depleted":[]}}
	bad.boss = "x"
	var clean := Save.migrate(JSON.parse_string(JSON.stringify(bad)), Game.base_state())
	check(clean.area == "village" and clean.areas.forest.things.is_empty() and not clean.areas.has("bulan") and clean.boss.ready_day == 1, "data rusak")
	DirAccess.remove_absolute(Save.path(99))

func fishing() -> void:
	fresh()
	var panel = main.hud.get_parent().get_child(1)
	panel.run("w_shore")
	await frames()
	main.act("use")
	check(main.fishing.state == "" and "Joran" in Game.msg, "butuh joran")
	Game.add("rod", 1)
	main.act("use")
	check(main.fishing.state == "wait", "lempar")
	main.act("use")
	check(main.fishing.state == "", "tarik terlalu cepat batal")
	main.act("use")
	main.fishing.fish = "pearl"
	main.fishing.pulls = 3
	for i in 3:
		main.fishing.bite()
		main.act("use")
	check(Game.count("pearl") == 1 and main.fishing.state == "", "tiga tarikan dapat mutiara")
	main.act("use")
	main.fishing.bite()
	await get_tree().create_timer(1.6).timeout
	check(main.fishing.state == "", "terlambat")
	main.act("use")
	main.player.position += Vector2(0, -20)
	await frames()
	check(main.fishing.state == "", "batal karena bergerak")
	Game.s.t = 0.2
	for i in 100: check(main.Fishing.pick(i / 100.0) != "fish_moon", "ikan bulan tidak siang")
	Game.s.t = 0.9
	check(range(100).any(func(i): return main.Fishing.pick(i / 100.0) == "fish_moon"), "ikan bulan malam")

func boss() -> void:
	fresh()
	var panel = main.hud.get_parent().get_child(1)
	panel.run("w_boss")
	Game.s.spawn_timer = 999.0
	await frames(3)
	var b = main.enemies.boss()
	check(b != null and b.d.has("boss"), "boss muncul")
	if b == null: return
	# Hantaman mengenai pemain yang diam.
	b.slam_at = main.player.position
	b.slam_t = 0.001
	var hp := float(Game.s.hp)
	await frames(3)
	check(float(Game.s.hp) < hp, "hantaman boss")
	b.hurt(b.max_hp * 0.6)
	await frames(3)
	check(main.enemies.list.filter(func(e): return e.kind == "bat").size() >= 3, "mengamuk memanggil")
	var saved = main.enemies.serialize()
	main.enemies.restore(saved)
	await frames()
	check(main.enemies.boss() != null and main.enemies.boss().summoned and main.enemies.list.filter(func(e): return e.d.has("boss")).size() == 1, "boss dipulihkan")
	# Gudang penuh tidak menghilangkan jatuhan boss.
	Game.s.inv.wood = Game.storage_capacity()
	var coins := int(Game.s.coins)
	main.enemies.boss().hurt(99999)
	loot()
	await frames(3)
	check(Game.count("crystal_heart") == 1 and int(Game.s.coins) == coins + 100 and int(Game.s.boss.kills) == 1, "hadiah boss")
	check(main.enemies.boss() == null, "boss tidak langsung muncul lagi")
	Game.s.day = int(Game.s.boss.ready_day)
	await frames(3)
	check(main.enemies.boss() != null, "boss muncul lagi")

	Game.s.hp = 0
	await frames(3)
	check(Game.s.area == "village" and Game.s.hp == Game.max_hp(), "pingsan dibawa pulang")

func away_raid() -> void:
	fresh()
	var h = main.world.Gen.node("house", Vector2(100, 100), 120)
	Game.s.things.append(h)
	Travel.go(main, "forest")
	Game.s.t = float(Game.raids.warn_at) + 0.01
	await frames()
	check(Raid.phase() == "warning", "peringatan saat pergi")
	Game.s.t = Game.NIGHT + 0.01
	await frames()
	check(Raid.phase() == "warning" and main.enemies.raiders().is_empty(), "raid menunggu")
	Day.next()
	check(Raid.phase() == "none" and float(h.hp) < 120.0, "raid ditinggal merusak bangunan")

	# Pulang saat malam: raid mulai, lalu tidak bisa kabur.
	fresh()
	Travel.go(main, "forest")
	Game.s.t = Game.NIGHT + 0.01
	await frames()
	Travel.go(main, "village")
	await frames(3)
	check(Raid.active(), "raid mulai saat pulang")
	check(not Travel.go(main, "forest") and Game.s.area == "village", "tidak bisa kabur")

func ui() -> void:
	fresh()
	var view: Vector2 = main.hud.get_viewport_rect().size
	tap(Layout.map_rect(view, Vector4.ZERO).get_center())
	await frames()
	check(main.menu.screen == "map", "minimap membuka peta")
	if main.menu.screen == "map":
		main.menu.map_screen.buttons["cave"].pressed.emit()
		check("Golem" in main.menu.map_screen.info.text, "info boss di peta")
		await frames()
		var screen := Rect2(Vector2.ZERO, view)
		for b in main.menu.map_screen.buttons.values(): check(screen.encloses(b.get_global_rect()), "tombol peta di layar " + b.text)
		main.menu.map_screen.buttons["close"].pressed.emit()
	check(not main.menu.visible, "tutup peta")
	for size in [Vector2(960,540), Vector2(960,720), Vector2(1170,540), Vector2(1260,540), Vector2(960,900)]:
		for ins in [Vector4.ZERO, Vector4(80,20,80,30)]:
			var box := Layout.map_rect(size, ins)
			for id in Layout.BTN:
				check(not box.intersects(Layout.rect(id, size, ins)), "minimap menimpa %s %s" % [id, size])
	# Debug: tiap tombol halaman Dunia jalan.
	var panel = main.hud.get_parent().get_child(1)
	Game.slot = 99
	for a in panel.DebugWorld.ACTIONS:
		if a[0] == "w_old14": continue
		panel.run(a[0])
		await frames()
		main.menu.close()
	for id in ["forest", "lake", "cave", "mountain", "village"]:
		Travel.go(main, id)
		await frames(5)

func loot():
	for i in 3:
		for d in main.Drops.here():
			main.player.position = Vector2(d.x, d.y)
			main.Drops.tick(main, 1.0)

func _ready():
	Save.dir = "user://smoke_world/"
	DirAccess.make_dir_recursive_absolute(Save.dir)
	Game.slot = 99
	main = load("res://main.tscn").instantiate()
	add_child(main)
	await frames(5)
	main.menu.close()
	check_data()
	await areas_and_travel()
	await saving()
	await fishing()
	await boss()
	await away_raid()
	await ui()
	print("SMOKE WORLD OK" if fails == 0 else "SMOKE WORLD GAGAL: %d" % fails)
	get_tree().quit(0 if fails == 0 else 1)
