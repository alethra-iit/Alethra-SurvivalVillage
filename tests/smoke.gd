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
	var wood = Game.count("wood")
	tap(panel.rect(0).get_center())
	check(Game.count("wood") == wood + 20, "+Bahan")
	Game.s.hp = 5
	panel.run("heal")
	check(Game.s.hp == Game.max_hp(), "Isi HP")
	panel.run("fps")

	# Tombol game
	tap(main.hud.at("craft"))
	check(Game.s.equipment.main_hand == "sword_1", "TEMPA")
	for id in Layout.BTN:
		if id not in ["load", "pause"]: main.act(id)
		if main.menu.visible: main.menu.close()
		if main.inv_ui.visible: main.inv_ui.close()
		if main.char_ui.visible: main.char_ui.close()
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
	check(int(Game.s.version) == Save.VERSION and int(Game.s.day) == 3 and Game.s.equipment.main_hand == "sword_1" and not Game.s.has("sword") and int(Game.s.stat_points) == 3 and Game.count("leather") == 7 and Game.count("wood") == 4 and Game.count("stone") == 5 and Game.count("food") == 6 and Game.population() == 1, "migrasi v1->v5")

	for bad in ["rusak{", "[1]", '{"version":99,"inv":{},"things":[]}', '{"version":4,"things":[],"inventory":{"slots":"bad"}}', '{"version":5,"things":[],"inventory":{"slots":[],"quick":["","","",""]}}']:
		put(bad)
		check(not Game.load_game() and int(Game.s.day) == 3, "tolak save: " + bad)
	DirAccess.remove_absolute(Save.path(99))

	# Tata letak: di dalam layar dan tidak tumpang tindih
	for view in [Vector2(960,540), Vector2(960,720), Vector2(1170,540), Vector2(1260,540), Vector2(960,900)]:
		for ins in [Vector4.ZERO, Vector4(80,20,80,30)]:
			var safe = Rect2(Vector2(ins.x, ins.y), view - Vector2(ins.x + ins.z, ins.y + ins.w)).grow(0.5)
			var all = []
			for id in Layout.BTN:
				all.append([Layout.pos(id, view, ins), Layout.BTN[id][3] + 4, id])
			all.append([Vector2(view.x - ins.z - 320, ins.y + 40), 34, "dbg"])
			all.append([Layout.stick_base(view, ins), 70, "stick"])
			for i in all.size():
				var a = all[i]
				var r = a[1] - 4
				check(safe.encloses(Rect2(a[0] - Vector2(r, r), Vector2(r, r) * 2)), "%s keluar layar %s" % [a[2], view])
				for j in range(i + 1, all.size()):
					check(a[0].distance_to(all[j][0]) >= a[1] + all[j][1] - 4, "%s menimpa %s %s" % [a[2], all[j][2], view])
			for q in Layout.QUICK_COUNT:
				var qr = Layout.quick_rect(q, view, ins)
				check(safe.encloses(qr), "quick %d keluar layar %s" % [q, view])
				for a in all:
					var rad = a[1] - 4
					var closest = Vector2(clampf(a[0].x, qr.position.x, qr.end.x), clampf(a[0].y, qr.position.y, qr.end.y))
					check(a[0].distance_to(closest) >= rad - 0.5, "quick %d menimpa %s %s" % [q, a[2], view])
	check(Layout.insets(Rect2(100,0,2140,1080), Vector2(2340,1080), Vector2(1170,540)) == Vector4(50,0,50,0), "insets")

	print("SMOKE OK" if fails == 0 else "SMOKE GAGAL: %d" % fails)
	get_tree().quit(0 if fails == 0 else 1)
