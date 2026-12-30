extends RefCounted
# Halaman "Waktu & Cuaca" di panel debug.
const Calendar = preload("res://scripts/time/calendar.gd")
const Day = preload("res://scripts/time/day.gd")
const Sleep = preload("res://scripts/time/sleep.gd")
const Defense = preload("res://scripts/defense/debug_defense.gd")
const ACTIONS = [["t_back","< Kembali"],["t_hour","+1 Jam"],["t_morning","Jam 07.00"],["t_evening","Jam 17.00"],["t_safe","Malam Aman"],
	["t_w_cerah","Cerah"],["t_w_mendung","Mendung"],["t_w_hujan","Hujan"],["t_w_badai","Badai"],["t_w_terik","Terik"],
	["t_w_kabut","Kabut"],["t_w_salju","Salju"],["t_day","+1 Hari"],["t_season","Musim Berikut"],["t_market","Hari Pasar"],
	["t_camp","Ke Api Unggun"],["t_sleep","Tidur Kini"],["t_old13","Buat Save v13"]]

static func set_hour(main, hour: float) -> void:
	Game.s.t = Calendar.t_at(hour)
	main.world.npcs.reset()
	Game.msg = "Jam " + Calendar.clock()

static func run(panel, id: String) -> void:
	var main = panel.main
	if id.begins_with("t_w_"):
		Game.s.weather = id.trim_prefix("t_w_")
		main.world.npcs.reset()
		Game.msg = "Cuaca: " + Game.weather[Game.s.weather].name
		return
	match id:
		"t_back": panel.page = 0
		"t_hour":
			# Melewati 06.00 ikut mengganti hari.
			var t := Calendar.t_at(Calendar.hour() + 1.0)
			if t < float(Game.s.t):
				Defense.abort(main)
				Day.next()
			Game.s.t = t
			main.world.npcs.reset()
		"t_morning":
			Defense.abort(main)
			set_hour(main, 7.0)
		"t_evening":
			Defense.abort(main)
			Game.s.raid_day = 0
			set_hour(main, 17.0)
		"t_safe":
			# Malam dengan raid hari ini dianggap selesai, untuk menguji tidur.
			Defense.abort(main)
			main.enemies.clear()
			set_hour(main, 20.0)
		"t_day":
			Defense.abort(main)
			Day.next()
			main.world.npcs.reset()
		"t_season":
			Game.s.cal_start = int(Game.s.cal_start) - (Calendar.length() - Calendar.day_of_season() + 1)
			Game.msg = "Musim " + Calendar.season().name
		"t_market":
			Defense.abort(main)
			Game.s.cal_start = int(Game.s.cal_start) - posmod(int(Game.schedules.market.weekday) - Calendar.weekday_index(), 7)
			Game.s.weather = "cerah"
			set_hour(main, float(Game.schedules.market.from))
		"t_camp":
			main.player.position = Sleep.campfire() + Vector2(0, 40)
		"t_sleep":
			panel.open = false
			main.enemies.clear()
			main.player.position = Sleep.campfire() + Vector2(0, 40)
			if float(Game.s.t) < float(Game.calendar.sleep_from): set_hour(main, 20.0)
			main.menu.open_sleep()
		"t_old13": panel.make_old_save(13)
