extends RefCounted
# Konfirmasi tidur dan ringkasan pagi. "m" adalah node menu.
const W = preload("res://scripts/menu/widgets.gd")
const Sleep = preload("res://scripts/time/sleep.gd")
const Calendar = preload("res://scripts/time/calendar.gd")
const Weather = preload("res://scripts/time/weather.gd")

static func open(m) -> void:
	# Bila tidak bisa tidur, cukup beri alasan di HUD tanpa membuka layar.
	var why := Sleep.problem(m.main)
	if why != "":
		Game.msg = why
		return
	m.from_pause = false
	var house := Sleep.spot(m.main.player.position) == "house"
	var text := "Tidur di Rumah: HP, tenaga, dan MP pulih penuh." if house \
		else "Tidur di api unggun: tenaga penuh, HP dan MP pulih setengah."
	var label := "Tidur sampai pagi"
	if Sleep.raid_pending():
		text = "Raid malam ini belum terjadi.\nKamu akan terbangun saat monster datang."
		label = "Tidur sampai raid"
	m.ask("Tidur?", text, label, func(): confirm(m), m.close, false)

static func confirm(m) -> void:
	var wake := Sleep.raid_pending()
	if not Sleep.sleep(m.main) or wake:
		m.close()
		m.main.hud.queue_redraw()
		return
	var note: String = Game.msg
	m.show_screen("morning", "Selamat pagi", m.close, false)
	m.box.add_child(W.label("%s\nCuaca: %s. %s\n%s" % [Calendar.date_text(), Weather.data().name, Weather.data().desc, note], 17, 700))
	m.add("Bangun", m.close)
