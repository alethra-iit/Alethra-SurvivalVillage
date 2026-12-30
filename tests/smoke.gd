extends Node
const Save = preload("res://scripts/save.gd")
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

func tap(p):
	var e = InputEventScreenTouch.new()
	e.position = p
	e.pressed = true
	get_viewport().push_input(e, true)
	e = e.duplicate()
	e.pressed = false
	get_viewport().push_input(e, true)

func _ready():
	Save.dir = "user://smoke/"  # tidak menyentuh save pemain
	DirAccess.make_dir_recursive_absolute(Save.dir)
	Game.slot = 99
	var main = load("res://main.tscn").instantiate()
	add_child(main)
	await frames(5)
	main.menu.close()
	var panel = main.hud.get_parent().get_child(1)

	# Debug panel lewat sentuhan asli
	tap(panel.toggle_pos())
	check(panel.open, "tombol DBG")
	var wood = int(Game.s.inv.wood)
	tap(panel.rect(0).get_center())
	check(int(Game.s.inv.wood) == wood + 20, "+Bahan")
	Game.s.hp = 5
	panel.run("heal")
	check(Game.s.hp == Game.max_hp(), "Isi HP")
	panel.run("fps")

	# Tombol game
	Game.s.things.append(main.world.Gen.node("blacksmith", main.player.position + Vector2(50, 0), 150))
	var sword = Game.Gear.sword_level()
	main.act("craft")
	check(Game.Gear.sword_level() == sword + 1, "tempa pedang")
	Game.s.things.pop_back()
	for id in Layout.BTN:
		if id not in ["load", "pause"]: main.act(id)
		if main.menu.visible: main.menu.close()
	main.world.build = 0
	Game.slot = 99

	# Raid disimpan dan dimuat
	panel.run("night")
	await frames(3)
	var raiders = main.enemies.alive().filter(func(e): return e.raid)
	check(raiders.size() == 2 + int(Game.s.day), "raid muncul")
	raiders[0].hurt(7)
	var before = main.enemies.serialize()
	main.save_game()
	panel.run("clear")
	await frames(2)
	main.act("load")
	var after = main.enemies.serialize()
	check(after.size() == before.size(), "jumlah monster pulih")
	for i in min(after.size(), before.size()):
		check(after[i].k == before[i].k and after[i].raid == before[i].raid and is_equal_approx(after[i].hp, before[i].hp), "data monster %d" % i)
	await frames(3)
	check(main.enemies.alive().size() == before.size(), "raid tidak dobel")

	# Raid habis -> muat ulang tidak memunculkan lagi
	panel.run("clear")
	Game.s.spawn_timer = 99.0
	await frames(2)
	main.save_game()
	main.act("load")
	await frames(3)
	check(main.enemies.alive().is_empty(), "raid selesai tetap selesai")

	var day = int(Game.s.day)
	panel.run("morning")
	await frames(2)
	check(int(Game.s.day) == day + 1 and not Game.night(), "Ke Pagi")

	# Save v1 (format lama persis)
	put('{"pos":[10,20],"hp":50,"lvl":2,"xp":5,"sword":1,"day":3,"t":0.2,"inv":{"wood":4,"stone":5,"food":6,"leather":7},"things":[{"k":"house","x":100,"y":0,"hp":120,"g":-1}]}')
	main.act("load")
	check(main.player.position.distance_to(Vector2(10,20)) < 1, "posisi v1")
	await frames(2)
	check(int(Game.s.version) == Save.VERSION and int(Game.s.day) == 3 and int(Game.s.inv.leather) == 7 and Game.population() == 1, "migrasi v1")

	for bad in ["rusak{", "[1]", '{"version":99,"inv":{},"things":[]}']:
		put(bad)
		check(not Game.load_game() and int(Game.s.day) == 3, "tolak save: " + bad)
	DirAccess.remove_absolute(Save.path(99))

	# Tata letak: di dalam layar dan tidak tumpang tindih
	for view in [Vector2(960,540), Vector2(960,720), Vector2(1170,540), Vector2(1260,540), Vector2(960,900)]:
		for ins in [Vector4.ZERO, Vector4(80,20,80,30)]:
			var all = []
			for id in Layout.BTN:
				all.append([Layout.rect(id, view, ins), id])
			all.append([Layout.square(Layout.quick_pos(Layout.WEAPON_SLOT, view, ins), Layout.QUICK_R), "senjata"])
			for i in Layout.QUICK_N:
				all.append([Layout.square(Layout.quick_pos(i, view, ins), Layout.QUICK_R), "quick%d" % i])
			var d: Array = Layout.DEBUG_BTN
			all.append([Rect2(view.x - ins.z + d[0] - d[2] / 2.0, ins.y + d[1] - d[3] / 2.0, d[2], d[3]), "dbg"])
			all.append([Layout.square(Layout.stick_base(view, ins), 70), "stick"])
			var screen := Rect2(Vector2(ins.x, ins.y), view - Vector2(ins.x + ins.z, ins.y + ins.w)).grow(0.5)
			for i in all.size():
				var a: Rect2 = all[i][0]
				check(screen.encloses(a), "%s keluar layar %s" % [all[i][1], view])
				for j in range(i + 1, all.size()):
					check(not a.intersects(all[j][0]), "%s menimpa %s %s" % [all[i][1], all[j][1], view])
	check(Layout.insets(Rect2(100,0,2140,1080), Vector2(2340,1080), Vector2(1170,540)) == Vector4(50,0,50,0), "insets")

	print("SMOKE OK" if fails == 0 else "SMOKE GAGAL: %d" % fails)
	get_tree().quit(0 if fails == 0 else 1)
