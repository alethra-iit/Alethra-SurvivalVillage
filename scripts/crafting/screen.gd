extends VBoxContainer
const Style = preload("res://scripts/character/style.gd")
# Layar resep. Bisa dilihat di mana saja; membuat hanya di dekat stasiunnya.
const Crafting = preload("res://scripts/crafting/crafting.gd")
const Gear = preload("res://scripts/character/gear.gd")
const Icon = preload("res://scripts/inventory/icon.gd")
const W = preload("res://scripts/menu/widgets.gd")
const Areas = preload("res://scripts/areas/areas.gd")

static var tab = "workbench"

var main
var buttons = {}
var view_only := false  # dipakai dari TAS: hanya melihat resep
var back := Callable()

func _ready():
	add_theme_constant_override("separation", 6)
	refresh()

func btn(key, text, action: Callable, width) -> Button:
	var b = W.button(text, action)
	b.custom_minimum_size = Vector2(width, 46)
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	b.add_theme_font_size_override("font_size", 15)
	buttons[key] = b
	return b

func line(text, width, size = 15, color = Color.WHITE) -> Label:
	var l = W.label(text, size, width)
	l.add_theme_color_override("font_color", color)
	return l

func refresh():
	for c in get_children():
		remove_child(c)
		c.queue_free()
	buttons = {}
	var top = HBoxContainer.new()
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(top)
	for k in Game.buildings:
		if not Game.buildings[k].get("station", false): continue
		var b = btn("tab_" + k, Game.buildings[k].name, func():
			tab = k
			refresh.call_deferred(), 200)
		Style.tab(b, tab == k)
		top.add_child(b)
	var near = view_only or main.world.near_station(main.player.position, tab)
	var note = "Dibuat di %s: dekati bangunannya lalu tekan AKSI." % Game.buildings[tab].name if view_only else Game.msg
	if note == "" and not near:
		note = "Bangun %s (tombol BANGUN) lalu berdiri di dekatnya." % Game.buildings[tab].name
	if note == "": note = "Angka bahan: punya/butuh"
	add_child(line(note, 800, 14, Color("ffd94a")))
	var scroll = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(800, 260 if view_only else 310)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var list = VBoxContainer.new()
	scroll.add_child(list)
	for id in Crafting.ids(tab): list.add_child(row(id, near))
	if view_only:
		var ret = btn("close", "Kembali ke Tas", back, 220)
		ret.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		add_child(ret)
		return
	var nearby_buildings = [] if Areas.away() else Game.s.things.filter(func(t): return t.k == tab and main.player.position.distance_to(main.world.pos(t)) < 90)
	var manage_action = func():
		if not nearby_buildings.is_empty(): main.menu.open_building(nearby_buildings[0])
	var manage = btn("manage", "Kelola Bangunan", manage_action, 200)
	manage.disabled = nearby_buildings.is_empty()
	# Bersebelahan: bila ditumpuk, bingkai menu lebih tinggi dari layar 540.
	var bottom := HBoxContainer.new()
	bottom.alignment = BoxContainer.ALIGNMENT_CENTER
	bottom.add_theme_constant_override("separation", 12)
	add_child(bottom)
	bottom.add_child(manage)
	bottom.add_child(btn("close", "Tutup", main.menu.close, 200))

func row(id, near) -> HBoxContainer:
	var r = Game.recipes[id]
	var h = HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	var name_text
	var info
	if Crafting.is_gear(id):
		var pic := TextureRect.new()
		pic.texture = Icon.gear_texture(id)
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.custom_minimum_size = Vector2(44, 44)
		h.add_child(pic)
		name_text = Game.gear[id].name
		var next := Gear.level_of(id) + 1
		info = Gear.summary({"id":id, "lv":next})
		if next > 1: name_text = "%s +%d" % [name_text, next]
	else:
		h.add_child(Icon.make(r.out, 44))
		var item = Game.items[r.out]
		name_text = "%s x%d" % [item.name, r.n]
		info = "%s (punya %d)" % [item.desc, Game.count(r.out)]
	var tone := Color(Game.meta.rarities[Game.gear[id].rarity].col) if Crafting.is_gear(id) else Color.WHITE
	h.add_child(line(name_text, 160, 15, tone))
	var need = Crafting.cost(id)
	var cost = ", ".join(need.keys().map(func(k): return "%s %d/%d" % [Game.items[k].name, Game.count(k), need[k]]))
	h.add_child(line("%s\n%s" % [info, cost], 380, 13))
	var why = Crafting.problem(id, near, tab)
	if view_only:
		# Tanpa tombol buat; cukup tunjukkan apa yang masih kurang.
		h.add_child(line("Bahan cukup" if why == "" else why, 170, 13, Color("7dff8c") if why == "" else Color("ffb0a0")))
		return h
	var verb = "Tingkatkan" if Crafting.is_gear(id) and Gear.level_of(id) > 0 else "Buat"
	var b = btn("make_" + id, verb if why == "" else why, func():
		Crafting.craft(id, main.world.near_station(main.player.position, tab), tab)
		main.hud.queue_redraw()
		refresh.call_deferred(), 170)
	b.disabled = why != ""
	h.add_child(b)
	return h
