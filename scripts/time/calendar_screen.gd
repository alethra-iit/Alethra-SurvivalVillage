extends VBoxContainer
# Layar Kalender: tanggal, musim, cuaca hari ini dan besok, serta Hari Pasar.
const W = preload("res://scripts/menu/widgets.gd")
const Calendar = preload("res://scripts/time/calendar.gd")
const Weather = preload("res://scripts/time/weather.gd")

var main
var buttons := {}

func _ready():
	add_theme_constant_override("separation", 6)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(800, 370)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 8)
	scroll.add_child(list)
	var season := Calendar.season()
	var now := Weather.data()
	var next: Dictionary = Game.weather[str(Game.s.forecast)]
	_line(list, "%s · %s (%s)" % [Calendar.date_text(), Calendar.clock(), Calendar.part()], 19, Color("ffd94a"))
	_line(list, "Musim %s — hari %d/%d. %s" % [season.name, Calendar.day_of_season(), Calendar.length(), season.desc])
	_line(list, "Hari ini: %s. %s" % [now.name, now.desc])
	_line(list, "Prakiraan besok: %s. %s" % [next.name, next.desc])
	_line(list, market_text())
	var crops := []
	for id in Game.crops:
		crops.append("%s x%.2f" % [Game.crops[id].name, Weather.crop_factor(id)])
	_line(list, "Kecepatan tumbuh sekarang: " + ", ".join(crops))
	_line(list, "Tidur: sejak sore, dekati Rumah (pulih penuh) atau api unggun desa (pulih setengah).", 14)
	var close = W.button("Tutup", main.menu.close)
	close.custom_minimum_size = Vector2(200, 44)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	buttons["close"] = close
	add_child(close)

static func market_text() -> String:
	var m: Dictionary = Game.schedules.market
	var count: int = Game.calendar.weekdays.size()
	var left := posmod(int(m.weekday) - Calendar.weekday_index(), count)
	var when := "hari ini" if left == 0 else "%d hari lagi" % left
	return "Hari Pasar (%s %02d.00-%02d.00): %s. Warga berkumpul di api unggun." % [
		Game.calendar.weekdays[int(m.weekday)], int(m.from), int(m.to), when]

func _line(list: VBoxContainer, text: String, size := 15, color := Color.WHITE) -> void:
	var l = W.label(text, size, 780)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_PASS
	list.add_child(l)
