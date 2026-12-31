extends CanvasLayer
# Menu utama, jeda, dan konfirmasi. Tetap berjalan saat game dijeda.
const W = preload("res://scripts/menu/widgets.gd")
const Settings = preload("res://scripts/settings.gd")
const Slots = preload("res://scripts/menu/slots.gd")
const Pages = preload("res://scripts/menu/pages.gd")
const Bag = preload("res://scripts/inventory/screen.gd")
const Character = preload("res://scripts/character/screen.gd")
const Creator = preload("res://scripts/character/creator.gd")
const CraftScreen = preload("res://scripts/crafting/screen.gd")
const Chest = preload("res://scripts/chest.gd")
const ChestScreen = preload("res://scripts/chest_screen.gd")
const WorldArt = preload("res://scripts/world/art.gd")
const FarmScreen = preload("res://scripts/farm_screen.gd")
const BuildingScreen = preload("res://scripts/building_screen.gd")
const BuildPicker = preload("res://scripts/build_picker.gd")
const VillageScreen = preload("res://scripts/village_screen.gd")
const DialogScreen = preload("res://scripts/npc/dialog_screen.gd")
const QuestScreen = preload("res://scripts/quest/screen.gd")
const CalendarScreen = preload("res://scripts/time/calendar_screen.gd")
const SleepScreen = preload("res://scripts/time/sleep_screen.gd")
const ShopScreen = preload("res://scripts/shop/screen.gd")
const MarketScreen = preload("res://scripts/diplomacy/market_screen.gd")
const DiplomacyScreen = preload("res://scripts/diplomacy/diplomacy_screen.gd")
const JournalScreen = preload("res://scripts/story/journal_screen.gd")
const WorldMapScreen = preload("res://scripts/map/world_map_screen.gd")

var main
var screen = ""
var from_pause = false  # asal layar Pengaturan / slot
var back_action = Callable()
var shade = ColorRect.new()
var box = VBoxContainer.new()
var frame = PanelContainer.new()  # bingkai emas di sekeliling isi menu
var buttons = {}  # label -> Button pada layar saat ini
var bag  # isi layar Tas, hanya valid saat screen == "bag"
var character  # isi layar Karakter, hanya valid saat screen == "char"
var crafting  # isi layar Resep, hanya valid saat screen == "craft"
var farm_screen
var building_screen
var chest_screen
var village_screen
var dialog  # dialog NPC, daftar misi, dan toko
var quest_screen
var shop_screen
var skill_screen
var calendar_screen
var map_screen
var build_picker
var market_screen
var diplo_screen
var journal_screen
var creator  # layar Buat Karakter, hanya valid saat screen == "creator"

func _ready():
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.theme = Character.Style.theme()
	add_child(shade)
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.add_child(center)
	box.add_theme_constant_override("separation", 8)
	center.add_child(frame)
	frame.add_child(box)

# Ganti isi layar. opaque: latar penuh (menu utama), selain itu game terlihat samar.
func show_screen(id, title, back: Callable, opaque = not from_pause):
	if id != "chest": _shut_chest()
	screen = id
	back_action = back
	buttons = {}
	for c in box.get_children():
		box.remove_child(c)
		c.queue_free()
	shade.color = Character.Style.BG if opaque else Color(Character.Style.BG, 0.8)
	# Menu utama, Karakter, dan popup bangunan tidak memakai bingkai luar.
	var framed: bool = not id in ["main", "char", "buildings"]
	var edge: StyleBox = StyleBoxEmpty.new()
	if framed:
		edge = Character.Style.box("panel_gold", 16)
		edge.content_margin_top = 4
		edge.content_margin_bottom = 6
	frame.add_theme_stylebox_override("panel", edge)
	box.add_child(W.label(title, 32 if id == "main" else 26))
	box.get_child(0).add_theme_color_override("font_color", Character.Style.GOLD)
	visible = true
	main.hud.release()
	get_tree().paused = true
	Settings.set_in_menu(true)

func add(text, action: Callable) -> Button:
	var b = W.button(text, action)
	buttons[text] = b
	box.add_child(b)
	return b

func close():
	_shut_chest()
	screen = ""
	visible = false
	get_tree().paused = false
	Settings.set_in_menu(false)

func open_main():
	from_pause = false
	Pages.main_menu(self)

func open_pause():
	from_pause = true
	Pages.pause_menu(self)

# Game dijeda selama Tas terbuka.
func open_bag():
	from_pause = false
	show_screen("bag", "TAS", close, false)
	shade.color = Character.Style.BG
	Game.msg = ""  # pesan lama dari HUD tidak relevan di sini
	bag = Bag.new()
	bag.main = main
	box.add_child(bag)

# Layar Buat Karakter: muncul setelah memilih slot Game Baru.
func open_creator(slot: int):
	from_pause = false
	show_screen("creator", "BUAT KARAKTER", func(): Slots.open(self, "new"), true)
	creator = Creator.new()
	creator.main = main
	creator.slot = slot
	box.add_child(creator)

# Game dijeda selama layar Karakter terbuka.
func open_character():
	from_pause = false
	var who: String = Game.s.hero.name
	show_screen("char", "KARAKTER" if who == "" else who.to_upper(), close, false)
	shade.color = Character.Style.BG
	Game.msg = ""
	character = Character.new()
	character.main = main
	box.add_child(character)

# Layar resep; "station" memilih tab awal.
func open_crafting(station = ""):
	from_pause = false
	if station != "": CraftScreen.tab = station
	show_screen("craft", "RESEP", close, false)
	shade.color = Character.Style.BG
	Game.msg = ""
	crafting = CraftScreen.new()
	crafting.main = main
	box.add_child(crafting)

# Layar pengelolaan satu petak ladang.
func open_farm(plot: Dictionary):
	from_pause = false
	show_screen("farm", "LADANG", close, false)
	shade.color = Character.Style.BG
	Game.msg = ""
	farm_screen = FarmScreen.new()
	farm_screen.main = main
	farm_screen.plot = plot
	box.add_child(farm_screen)

func open_build_menu():
	Game.msg = ""
	from_pause = false
	show_screen("buildings", "", close, false)
	for c in box.get_children():  # popup punya judul sendiri
		box.remove_child(c)
		c.queue_free()
	shade.color = Color(0, 0, 0, 0.35)
	build_picker = BuildPicker.new()
	build_picker.main = main
	box.add_child(build_picker)

func open_village(barracks: Dictionary = {}):
	Game.msg = ""
	from_pause = false
	show_screen("village", "VILLAGE MANAGEMENT", close, false)
	shade.color = Character.Style.BG
	village_screen = VillageScreen.new()
	village_screen.main = main
	village_screen.barracks = barracks
	box.add_child(village_screen)

# Tutup peti terbuka dulu di dunia, lalu popup muncul sesaat kemudian.
func open_chest(thing: Dictionary):
	Game.msg = ""
	from_pause = false
	Chest.opened = thing
	show_screen("chest", "", close, false)
	shade.color = Color(0, 0, 0, 0.45)
	frame.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	box.get_child(0).hide()
	WorldArt.build(main.world)
	chest_screen = ChestScreen.new()
	chest_screen.main = main
	chest_screen.chest = thing
	chest_screen.modulate.a = 0.0
	box.add_child(chest_screen)
	var shown = chest_screen
	get_tree().create_timer(0.25).timeout.connect(func():
		if is_instance_valid(shown): shown.modulate.a = 1.0)

# Dari Tas: Tas di kiri, peti (yang terdekat dulu) di kanan.
func open_transfer(item := "", index := 0):
	var chests: Array = Game.s.things.filter(func(t):
		return Chest.KINDS.has(t.k) and not t.get("ruined", false) and not t.get("under_construction", false))
	if chests.is_empty():
		Game.msg = "Belum ada peti. Bangun dulu di menu Bangun."
		open_bag()
		return
	var from: Vector2 = main.player.position
	chests.sort_custom(func(a, b): return from.distance_squared_to(Vector2(a.x, a.y)) < from.distance_squared_to(Vector2(b.x, b.y)))
	Game.msg = ""
	show_screen("transfer", "", close, false)
	shade.color = Character.Style.BG
	frame.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	box.get_child(0).hide()
	chest_screen = ChestScreen.new()
	chest_screen.main = main
	chest_screen.chest = chests[index % chests.size()]
	chest_screen.from_bag = item
	chest_screen.via_bag = true
	chest_screen.index = index % chests.size()
	chest_screen.total = chests.size()
	box.add_child(chest_screen)

func _shut_chest():
	if Chest.opened == null: return
	Chest.opened = null
	WorldArt.build(main.world)

func open_building(thing: Dictionary):
	Game.msg = ""
	from_pause = false
	show_screen("building", "KELOLA BANGUNAN", close, false)
	shade.color = Character.Style.BG
	building_screen = BuildingScreen.new()
	building_screen.main = main
	building_screen.building = thing
	box.add_child(building_screen)

# Game dijeda selama dialog, daftar misi, dan toko terbuka.
func _panel(id: String, title: String, content: Control):
	from_pause = false
	show_screen(id, title, close, false)
	shade.color = Character.Style.BG
	content.main = main
	box.add_child(content)
	return content

func open_npc(id: String):
	Game.msg = ""
	var content = DialogScreen.new()
	content.id = id
	dialog = content
	_panel("npc", str(Game.npcs.people[id].role).to_upper(), content)

func open_quests():
	Game.msg = ""
	quest_screen = _panel("quests", "MISI", QuestScreen.new())

func open_shop():
	Game.msg = ""
	shop_screen = _panel("shop", "TOKO BU RATNA", ShopScreen.new())

func open_market(id: String):
	Game.msg = ""
	var content = MarketScreen.new()
	content.id = id
	market_screen = _panel("market", "PASAR " + str(Game.settlements.list[id].name).to_upper(), content)

func open_diplomacy(id: String):
	Game.msg = ""
	var content = DiplomacyScreen.new()
	content.id = id
	diplo_screen = _panel("diplo", "DIPLOMASI " + str(Game.settlements.list[id].name).to_upper(), content)

# Jurnal cerita; setelah tamat juga menampilkan epilog.
func open_journal():
	Game.msg = ""
	journal_screen = _panel("journal", "JURNAL CERITA", JournalScreen.new())

# Skill kini tab di layar Karakter.
func open_skills():
	Character.tab = "skill"
	open_character()

func open_calendar():
	Game.msg = ""
	calendar_screen = _panel("calendar", "KALENDER", CalendarScreen.new())

func open_map():
	Game.msg = ""
	map_screen = _panel("map", "PETA DUNIA", WorldMapScreen.new())

func open_sleep():
	SleepScreen.open(self)

# Halaman pemanggil (utama atau jeda).
func home():
	if from_pause: open_pause()
	else: open_main()

func ask(title, text, yes_label, yes: Callable, no: Callable, opaque):
	show_screen("confirm", title, no, opaque)
	box.add_child(W.label(text))
	add(yes_label, yes)
	add("Batal", no)

func ask_overwrite(n, yes: Callable, no: Callable, extra = "Isi lama akan hilang."):
	# Dari tombol SIMPAN di HUD, menu belum terbuka.
	if not visible: from_pause = true
	ask("Timpa slot %d?" % n, "%s
%s" % [Slots.describe(n), extra], "Ya, timpa", yes, no, not from_pause)

func quit_to_main():
	var leave = func():
		Game.active = 0
		open_main()
	if main.autosave(): leave.call()
	else: ask("Gagal menyimpan", "Kembali ke menu utama tanpa menyimpan?", "Ya, keluar", leave, open_pause, false)

# Tombol Kembali Android atau Esc.
func go_back():
	if not visible: open_pause()
	elif back_action.is_valid(): back_action.call()

func _notification(what):
	if what == NOTIFICATION_WM_GO_BACK_REQUEST: go_back()

func _unhandled_key_input(e):
	if e.pressed and not e.echo and e.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		go_back()
	elif e.pressed and not e.echo and (e.keycode == KEY_I and screen == "bag" or e.keycode == KEY_H and screen == "char" or e.keycode == KEY_R and (screen == "craft" or screen == "bag" and bag.show_recipes) or e.keycode == KEY_Q and screen == "quests" or e.keycode == KEY_L and screen == "char" and Character.tab == "skill" or e.keycode == KEY_N and screen == "calendar" or e.keycode == KEY_G and screen == "map"):
		get_viewport().set_input_as_handled()
		close()
