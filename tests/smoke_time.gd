extends Node
# Tes Tahap 13: jam, kalender, musim, cuaca, jadwal NPC, tidur, UI, dan migrasi v14.
const Save = preload("res://scripts/save.gd")
const Layout = preload("res://scripts/layout.gd")
const Calendar = preload("res://scripts/time/calendar.gd")
const Weather = preload("res://scripts/time/weather.gd")
const Day = preload("res://scripts/time/day.gd")
const Sleep = preload("res://scripts/time/sleep.gd")
const SkyFx = preload("res://scripts/time/sky.gd")
const Npcs = preload("res://scripts/npc/npcs.gd")
const Farming = preload("res://scripts/farming.gd")
const Village = preload("res://scripts/village_system.gd")
const Raid = preload("res://scripts/defense/raid.gd")
var fails := 0
var main

func check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		print("GAGAL: " + what)

func frames(n := 2):
	for i in n: await get_tree().process_frame

func press(start: String) -> void:
	for text in main.menu.buttons:
		if text.begins_with(start):
			main.menu.buttons[text].pressed.emit()
			await frames()
			return
	check(false, "tombol tidak ada: %s (layar %s)" % [start, main.menu.screen])

func fresh() -> void:
	Game.fresh()
	main.reset()
	Game.s.things = []
	main.menu.close()

func plot(crop: String) -> Dictionary:
	var p = main.world.Gen.node("farm", Vector2(300, 300), 40)
	p.merge({"soil":true,"crop":crop,"growth":0.0,"water":0.0}, true)
	Game.s.things.append(p)
	return p

func check_data() -> void:
	for season in Game.calendar.seasons:
		for k in season.weather: check(Game.weather.has(k), "cuaca musim " + k)
	for k in Game.weather:
		for row in Game.weather[k].spawn_weight: check(Game.monsters.has(row), "monster cuaca " + row)
	for id in Game.crops:
		for season in Game.calendar.seasons:
			check(float(Game.crops[id].season[season.id]) > 0.0, id + " tetap bisa tumbuh di " + season.id)
	for id in Game.npcs.people:
		var d = Game.schedules.people[id]
		var last := -1.0
		for row in d.routine:
			var since := fposmod(float(row.from) - 6.0, 24.0)
			check(since > last, id + ": urutan jadwal")
			last = since
		check(d.has("wet") and d.has("market") and Game.npcs.weather_say.has(id), id + ": jadwal cuaca/pasar")

func check_calendar() -> void:
	check(Calendar.clock() == "07.50", "jam awal " + Calendar.clock())
	for h in [6.0, 12.0, 17.9, 18.5, 23.0, 2.0, 5.5]:
		check(absf(Calendar.hour_at(Calendar.t_at(h)) - h) < 0.01, "konversi jam %s" % h)
	check(is_equal_approx(Calendar.hour_at(Game.NIGHT), 18.0), "malam mulai 18.00")
	check(Calendar.date_text() == "Senin, 1 Musim Semi, Tahun 1", Calendar.date_text())
	check(Calendar.season(8).id == "panas" and Calendar.season(15).id == "gugur" and Calendar.season(22).id == "dingin", "urutan musim")
	check(Calendar.season(29).id == "semi" and Calendar.year(29) == 2 and Calendar.day_of_season(14) == 7, "tahun berikut")
	Game.s.day = 40
	Game.s.cal_start = 40
	check(Calendar.season().id == "semi" and Calendar.day_of_season() == 1, "awal kalender save lama")

func check_weather() -> void:
	for day in [1, 8, 15, 22]:
		var allowed: Dictionary = Calendar.season(day).weather
		for roll in [0.0, 0.3, 0.6, 0.999]:
			check(allowed.has(Weather.pick(day, roll)), "cuaca sesuai musim")
	fresh()
	Game.s.forecast = "hujan"
	Day.next()
	check(Game.s.weather == "hujan" and Game.s.day == 2 and Calendar.season().weather.has(Game.s.forecast), "cuaca ganti tiap hari")
	# Hujan menyiram; cerah menguras; terik lebih cepat.
	fresh()
	var p = plot("carrot")
	Game.s.weather = "hujan"
	Farming.tick(10.0)
	check(p.water == Farming.water_time() and p.growth > 0.0, "hujan menyiram")
	check(is_equal_approx(p.growth, 10.0 * 1.3 * 1.1 / 75.0), "faktor tumbuh %s" % p.growth)
	Game.s.weather = "cerah"
	Farming.tick(10.0)
	check(is_equal_approx(p.water, 80.0), "air berkurang")
	Game.s.weather = "terik"
	Farming.tick(10.0)
	check(is_equal_approx(p.water, 62.0), "terik menguras")
	# Musim dingin memperlambat, salju tidak menyiram.
	Game.s.cal_start = -20
	check(Calendar.season().id == "dingin", "dingin")
	p.growth = 0.0
	p.water = 0.0
	Game.s.weather = "salju"
	Farming.tick(5.0)
	check(p.growth == 0.0 and p.water == 0.0 and Weather.crop_factor("carrot") < 0.6, "salju tidak menyiram")
	# Monster.
	fresh()
	var e = main.enemies.spawn("wolf", Vector2(800, 0), false)
	var see: float = e.sight()
	var speed: float = e.speed()
	var atk: float = e.attack_power()
	Game.s.weather = "kabut"
	check(e.sight() < see, "kabut memendekkan penglihatan")
	Game.s.weather = "badai"
	check(e.speed() > speed and e.attack_power() > atk, "badai menguatkan")
	Game.s.weather = "hujan"
	var west: Array = Weather.spawn_table(Game.spawns.west)
	check(west[0].weight == 21.0 and Game.spawns.west[0].weight == 7, "bobot spawn tanpa mengubah data")
	main.enemies.clear()

func check_schedule() -> void:
	fresh()
	Game.s.t = Calendar.t_at(10.0)
	check(Npcs.activity("merchant") == "Berdagang" and not Npcs.asleep("merchant"), "pagi berdagang")
	check(Npcs.asleep("captain") == false and Npcs.activity("captain") == "Melatih diri", "kapten bangun")
	Game.s.t = Calendar.t_at(6.5)
	check(Npcs.asleep("captain"), "kapten tidur pagi")
	Game.s.t = Calendar.t_at(23.0)
	check(Npcs.asleep("elder") and Npcs.asleep("farmer") and not Npcs.asleep("captain"), "malam tidur")
	check(Npcs.target("elder") == Vector2(-110, -90), "tidur di rumah")
	Game.s.t = Calendar.t_at(3.0)
	check(Npcs.activity("captain") == "Jaga malam", "kapten jaga dini hari")
	Game.s.t = Calendar.t_at(10.0)
	Game.s.weather = "hujan"
	check(Npcs.activity("farmer").begins_with("Berteduh"), "berteduh saat hujan")
	main.menu.open_npc("farmer")
	await frames()
	check(main.menu.dialog.say == Game.npcs.weather_say.farmer, "obrolan cuaca")
	main.menu.close()
	Game.s.weather = "cerah"
	Game.s.day = 7
	Game.s.t = Calendar.t_at(15.0)
	check(Calendar.weekday() == "Minggu" and Npcs.market_on() and Npcs.activity("elder") == "Membuka Hari Pasar", "hari pasar")
	Game.s.raid = {"phase":"active"}
	check(Npcs.activity("elder") == "Bersiaga menghadapi raid" and not Npcs.asleep("elder"), "raid mengalahkan jadwal")
	Game.s.raid = {"phase":"none"}
	# Warga pulang ke rumah saat malam.
	Game.s.things = [main.world.Gen.node("house", Vector2(200, 100), 120)]
	var r = {"name":"A", "profession":"farmer"}
	Game.s.t = Calendar.t_at(10.0)
	check(Village.activity_target(r, 0, Vector2.ZERO).distance_to(Vector2(200, 100)) > 100, "siang di luar")
	Game.s.t = Calendar.t_at(22.0)
	check(Village.activity_target(r, 0, Vector2.ZERO).distance_to(Vector2(200, 100)) < 60, "malam di rumah")

func check_sleep() -> void:
	fresh()
	main.player.position = Vector2(0, 40)
	Game.s.t = Calendar.t_at(9.0)
	check(not main.hud.shown("sleep"), "TIDUR tersembunyi pagi")
	main.act("sleep")
	check(not main.menu.visible and Game.msg == "Belum waktunya tidur", "ditolak pagi")
	Game.s.t = Calendar.t_at(17.0)
	check(main.hud.shown("sleep"), "TIDUR muncul sore")
	main.player.position = Vector2(600, 600)
	check(not main.hud.shown("sleep"), "jauh dari tempat tidur")
	main.player.position = Vector2(0, 40)
	# Raid belum terjadi: hanya melompat sampai malam, lalu raid tetap datang.
	var day := int(Game.s.day)
	main.act("sleep")
	await press("Tidur sampai raid")
	check(Game.night() and int(Game.s.day) == day and not main.menu.visible, "terbangun malam")
	await frames(3)
	check(Raid.active(), "raid tidak terlewati")
	check(not Sleep.sleep(main) and Game.msg == "Tidak bisa tidur saat raid", "tidak tidur saat raid")
	Raid.finish(main.enemies, "menang")
	# Monster dekat menghalangi.
	main.enemies.clear()
	main.enemies.spawn("slime", main.player.position + Vector2(100, 0), false)
	check(Sleep.problem(main) == "Ada monster di dekatmu", "monster dekat")
	main.enemies.clear()
	# Tidur penuh di api unggun.
	var p = plot("wheat")
	p.water = 90.0
	var site = main.world.Gen.node("house", Vector2(400, 400), 120)
	site.merge({"under_construction":true, "construction_left":5.0, "level":1}, true)
	Game.s.things.append(site)
	Game.s.hp = 10
	Game.s.mp = 0.0
	main.player.stamina = 0.0
	Game.s.forecast = "mendung"
	main.act("sleep")
	await press("Tidur sampai pagi")
	check(main.menu.screen == "morning" and int(Game.s.day) == day + 1 and Game.s.t == 0.0, "bangun pagi")
	check(Game.s.weather == "mendung", "cuaca sesuai prakiraan")
	check(p.growth > 0.5 and not site.under_construction, "tanaman dan konstruksi ikut berjalan %s" % p.growth)
	check(is_equal_approx(Game.s.hp, 10 + Game.max_hp() * 0.5) and main.player.stamina == Game.max_stamina(), "pulih setengah")
	await press("Bangun")
	# Tidur di rumah memulihkan penuh.
	Game.s.raid_day = int(Game.s.day)
	Game.s.t = Calendar.t_at(21.0)
	main.player.position = Vector2(400, 440)
	Game.s.hp = 10
	check(Sleep.spot(main.player.position) == "house" and Sleep.sleep(main) and Game.s.hp == Game.max_hp(), "rumah pulih penuh")

func check_ui() -> void:
	fresh()
	main.act("calendar")
	await frames()
	check(main.menu.screen == "calendar" and get_tree().paused, "layar kalender")
	check(main.menu.box.get_combined_minimum_size().y <= 540, "kalender muat di layar")
	main.menu.go_back()
	check(not main.menu.visible, "kembali")
	var panel = main.hud.get_parent().get_child(1)
	panel.open = true
	panel.page = 4
	for i in panel.actions().size():
		check(panel.rect(i).end.y <= 540, "tombol debug di layar")
		var id: String = panel.actions()[i][0]
		if id in ["t_back", "t_old13"]: continue
		panel.run(id)
		main.menu.close()
	panel.page = 0
	check(panel.rect(panel.actions().size() - 1).end.y <= 540, "halaman umum muat")
	for t in [0.0, 0.3, 0.6, 0.66, 0.9]:
		Game.s.t = t
		Game.s.weather = "cerah"
		check((SkyFx.tint() == Color.WHITE) == (t == 0.3), "warna langit %s" % t)
	for w in Game.weather:
		Game.s.weather = w
		main.sky.queue_redraw()
		main.world.queue_redraw()
		main.hud.queue_redraw()
		await frames()

func check_save() -> void:
	var old = {"version":13, "inv":{}, "things":[], "day":23, "t":0.3, "skills":{"c_power":1}, "skill_points":2, "coins":55}
	var d = Save.migrate(old.duplicate(true), Game.base_state())
	check(int(d.version) == Save.VERSION and d.cal_start == 23 and d.weather == "cerah" and d.forecast == "cerah", "migrasi v13")
	check(int(d.coins) == 55 and int(d.skill_points) == 2 and d.skills.c_power == 1, "data v13 utuh")
	d = Save.migrate({"version":14, "inv":{}, "things":[], "cal_start":"x", "weather":"api", "forecast":5}, Game.base_state())
	check(d.cal_start == 1 and d.weather == "cerah" and d.forecast == "cerah", "data rusak dibersihkan")
	fresh()
	Game.s.weather = "badai"
	Game.s.forecast = "kabut"
	Game.s.cal_start = -5
	Game.slot = 1
	main.save_game()
	Game.fresh()
	check(main.load_slot(1) and Game.s.weather == "badai" and Game.s.forecast == "kabut" and int(Game.s.cal_start) == -5, "simpan/muat")
	DirAccess.remove_absolute(Save.path(1))
	var panel = main.hud.get_parent().get_child(1)
	panel.run("t_old13")
	var raw = JSON.parse_string(FileAccess.get_file_as_string(Save.path(1)))
	check(int(raw.version) == 13 and not raw.has("weather") and raw.has("skills"), "buat save v13")

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	Save.dir = "user://smoke_time/"
	DirAccess.make_dir_recursive_absolute(Save.dir)
	for f in DirAccess.get_files_at(Save.dir): DirAccess.remove_absolute(Save.dir + f)
	main = load("res://main.tscn").instantiate()
	main.process_mode = Node.PROCESS_MODE_PAUSABLE  # seperti di game asli
	add_child(main)
	await frames()
	main.menu.close()
	main.set_process(false)
	fresh()
	check_data()
	check_calendar()
	check_weather()
	await check_schedule()
	main.set_process(true)
	await check_sleep()
	main.set_process(false)
	await check_ui()
	check_save()
	print("SMOKE TIME OK" if fails == 0 else "SMOKE TIME GAGAL: %d" % fails)
	get_tree().quit(0 if fails == 0 else 1)
