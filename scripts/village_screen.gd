extends VBoxContainer
# Layar manajemen penduduk dan perkembangan desa.
const W = preload("res://scripts/menu/widgets.gd")
const Village = preload("res://scripts/village_system.gd")
const Raid = preload("res://scripts/defense/raid.gd")
var main
var barracks: Dictionary = {}  # barak yang membuka layar ini

func _ready():
	add_theme_constant_override("separation", 7)
	refresh()

func line(value: String, width := 820, size := 15) -> Label:
	return W.label(value, size, width)

func button(value: String, action: Callable, width := 230) -> Button:
	var b = W.button(value, action)
	b.custom_minimum_size = Vector2(width, 40)
	b.add_theme_font_size_override("font_size", 14)
	return b

func refresh():
	for c in get_children():
		remove_child(c)
		c.queue_free()
	var cap = Village.housing_capacity()
	add_child(line("VILLAGE LEVEL %d  ·  XP %d/%d" % [Game.s.village_level, Game.s.village_xp, int(Game.s.village_level) * 100], 820, 19))
	add_child(line("Penduduk %d/%d  ·  Makanan %d  ·  Kebutuhan harian %d" % [Game.s.residents.size(), cap, Game.count("food"), Game.s.residents.size()], 820, 15))
	var raid = Raid.plan(int(Game.s.village_level))
	add_child(line("Raid malam: kesulitan Lv %d · %d gelombang x %d monster · HP x%.2f, serangan x%.2f" % [
		raid.level, raid.waves, raid.per_wave, raid.hp, raid.atk], 820, 14))
	var recruit_action = func():
		Village.recruit()
		refresh.call_deferred()
	var recruit_button = button("Rekrut penduduk (5 makanan, 3 kayu)", recruit_action, 420)
	recruit_button.disabled = Game.s.residents.size() >= cap
	add_child(recruit_button)
	var scroll = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(820, 215)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var list = VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	var professions = ["farmer","woodcutter","miner","guard"]
	for resident in Game.s.residents:
		var row = VBoxContainer.new()
		row.add_theme_constant_override("separation", 3)
		row.add_child(line("%s  ·  %s  ·  Happiness %d%%" % [resident.name, Game.villagers.professions[resident.profession].name, int(resident.happiness)], 790, 15))
		var choices = HBoxContainer.new()
		for profession in professions:
			var id = profession
			var assign_action = func():
				Village.assign(resident, id)
				refresh.call_deferred()
			var b = button(str(Game.villagers.professions[id].name), assign_action, 175)
			b.disabled = resident.profession == id
			choices.add_child(b)
		row.add_child(choices)
		list.add_child(row)
	add_child(line("Profesi menghasilkan sumber daya setiap hari. Penjaga bertarung di gerbang/menara (6 aktif) dan mengurangi damage ke pemain 10% per orang (maks 40%).", 820, 13))
	if not barracks.is_empty():
		var manage = button("Kelola barak (upgrade / bongkar)", func(): main.menu.open_building(barracks), 320)
		manage.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		add_child(manage)
	var close = button("Kembali", func(): main.menu.close(), 180)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	add_child(close)
