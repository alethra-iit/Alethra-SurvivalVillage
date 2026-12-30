extends Node
# Tahap 18: regresi bug tampilan/logika, hemat daya, dan lisensi.
const Save = preload("res://scripts/save.gd")
const Sprites = preload("res://scripts/art/sprites.gd")
const Areas = preload("res://scripts/areas/areas.gd")
const Travel = preload("res://scripts/areas/travel.gd")
const Art = preload("res://scripts/world/art.gd")
const Settings = preload("res://scripts/settings.gd")
var fails := 0
var main

func check(ok: bool, what: String):
	if not ok:
		fails += 1
		print("GAGAL: " + what)

func frames(n: int):
	for i in n: await get_tree().process_frame

func node(kind: String, at: Vector2) -> Dictionary:
	var t: Dictionary = main.world.Gen.node(kind, at, Game.buildings[kind].hp)
	t.merge({"level":1, "paid":{}, "rotation":0, "under_construction":false, "construction_left":0.0}, true)
	Game.s.things.append(t)
	return t

func _ready():
	Save.dir = "user://smoke_stage18/"
	DirAccess.make_dir_recursive_absolute(Save.dir)
	DirAccess.remove_absolute(Save.dir + "settings.cfg")
	main = load("res://main.tscn").instantiate()
	add_child(main)
	main.new_game(1)
	main.menu.close()
	Game.s.things = []
	await frames(2)
	textures()
	buildings_drawn()
	await kill_effects()
	await remote_manage()
	await repair()
	await power()
	await licenses_and_tools()
	print("SMOKE STAGE18 OK" if fails == 0 else "SMOKE STAGE18 GAGAL: %d" % fails)
	get_tree().quit(0 if fails == 0 else 1)

# Tekstur monster harus tetap hidup setelah dipakai, kalau tidak tampil sebagai kotak putih.
func textures():
	for kind in Game.monsters:
		var held = weakref(Sprites.monster_texture(kind))
		check(held.get_ref() != null, "tekstur %s dilepas" % kind)

# Setiap bangunan harus punya gambar.
func buildings_drawn():
	for id in Game.buildings:
		check(Art.has_art(id), "bangunan tanpa gambar: " + id)

# Serangan jarak dekat membunuh monster sebelum audio sempat melihatnya.
func kill_effects():
	var e = main.enemies.spawn("slime", main.player.position + Vector2(300, 0), false)
	await frames(3)
	main.fx.clear()
	e.hurt(9999)
	await frames(1)
	var colored: bool = main.fx.list.any(func(f): return f.kind == "spark" and f.color == Color("66cc55"))
	check(colored, "efek mati monster tidak muncul")

# Bangunan desa tidak boleh dikelola dari wilayah lain.
func remote_manage():
	node("workbench", Vector2(0, 100))
	Travel.go(main, "forest")
	main.player.position = Vector2(0, 80)
	main.menu.open_crafting("workbench")
	check(main.menu.crafting.buttons.manage.disabled, "kelola bangunan desa dari hutan")
	main.menu.close()
	Travel.go(main, "village")
	main.player.position = Vector2(0, 80)
	main.menu.open_crafting("workbench")
	check(not main.menu.crafting.buttons.manage.disabled, "kelola bangunan di desa")
	main.menu.close()
	await frames(1)

func repair():
	Game.s.inv.wood = 100
	var farm := node("farm", Vector2(200, 100))
	farm.hp = 10.0
	main.menu.open_farm(farm)
	var b: Button = main.menu.farm_screen.buttons.get("repair") if "buttons" in main.menu.farm_screen else null
	check(b != null, "ladang rusak tidak bisa diperbaiki")
	if b != null:
		b.pressed.emit()
		await frames(2)
		check(float(farm.hp) > 10.0 and int(Game.s.inv.wood) < 100, "perbaikan ladang")
	main.menu.close()
	# Skill perbaikan berlaku juga dari layar Kelola.
	var house := node("house", Vector2(-200, 100))
	house.hp = 10.0
	Game.s.stats.vit = 0
	for id in Game.skills.nodes:
		if Game.skills.nodes[id].get("per", {}).has("repair"): Game.s.skills[id] = 1
	var bonus: float = Game.Gear.bonus("repair")
	check(bonus > 0.0, "tidak ada skill perbaikan untuk diuji")
	main.menu.open_building(house)
	for c in main.menu.building_screen.get_children():
		if c is Button and c.text == "Perbaiki bangunan": c.pressed.emit()
	await frames(2)
	check(is_equal_approx(float(house.hp), 10.0 + float(Game.recipes.repair.hp) * (1.0 + bonus)), "bonus perbaikan di layar Kelola: %s" % house.hp)
	main.menu.close()

func power():
	main.menu.open_pause()
	check(Settings.target_fps() == Settings.MENU_FPS, "FPS menu")
	main.menu.close()
	check(Settings.target_fps() == 60, "FPS main bawaan")
	Settings.next_fps()
	Settings.fps = 60
	Settings.load_file()
	check(Settings.fps == 30 and Settings.target_fps() == 30, "batas 30 FPS tersimpan")
	Settings.next_fps()
	main.audio._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(main.audio.background, "musik tidak dijeda di latar belakang")
	main.audio._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	check(not main.audio.background, "musik tidak lanjut")
	await frames(1)

func licenses_and_tools():
	var L = load("res://scripts/menu/licenses.gd")
	var pages: Array = L.pages()
	var all := "".join(pages)
	check(pages.size() > 5 and "FreeType" in all and "LISENSI OFL-1.1" in all, "halaman lisensi")
	main.menu.open_pause()
	main.menu.Pages.credits(main.menu)
	main.menu.buttons["Lisensi pihak ketiga"].pressed.emit()
	check(main.menu.screen == "licenses" and main.menu.buttons["Sebelumnya"].disabled, "buka lisensi")
	main.menu.buttons["Berikutnya"].pressed.emit()
	check(not main.menu.buttons["Sebelumnya"].disabled, "halaman lisensi berikutnya")
	main.menu.go_back()
	check(main.menu.screen == "credits", "kembali dari lisensi")
	main.menu.close()
	var panel = main.hud.get_parent().get_child(1)
	panel.page = 9
	for a in panel.actions().duplicate():
		panel.page = 9
		panel.run(a[0])
		await frames(2)
		main.menu.close()
	Settings.fps = 60
	Settings.save_file()
