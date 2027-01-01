extends VBoxContainer
const Style = preload("res://scripts/character/style.gd")
# Isi layar Tas: filter, urutan, grid kotak, rincian item, pakai, dan quick slot.
# Dibuat baru tiap dibuka; pilihan filter/urutan bertahan selama aplikasi berjalan.
const Items = preload("res://scripts/inventory/items.gd")
const Icon = preload("res://scripts/inventory/icon.gd")
const W = preload("res://scripts/menu/widgets.gd")
const Recipes = preload("res://scripts/crafting/screen.gd")
const COLS = 5
const CELL = 76
const MIN_CELLS = 20
const SLOT = 58

static var cat = ""
static var rare = ""
static var sort = 0

var main
var selected = ""
var selected_n := 0  # isi kotak yang dipilih (untuk hapus)
var confirm_trash := false
var show_recipes := false
var cells = []  # Button per kotak terisi, urut seperti tampilan
var buttons = {}  # nama aksi -> Button

func _ready():
	add_theme_constant_override("separation", 6)
	refresh()

func small(text, action: Callable, width, on := false) -> Button:
	var b = W.button(text, action)
	b.custom_minimum_size = Vector2(width, 46)
	b.add_theme_font_size_override("font_size", 16)
	Style.tab(b, on)
	return b

# Tombol aksi (bukan tab/filter): bingkai penuh, termasuk sisi bawah.
func action_button(text, action: Callable, width, frame := "btn_slate") -> Button:
	var b := small(text, action, width)
	Style.skin(b, frame)
	return b

func keep(key, b: Button) -> Button:
	buttons[key] = b
	return b

func refresh():
	for c in get_children():
		remove_child(c)
		c.queue_free()
	cells = []
	buttons = {}
	if show_recipes:
		var view = Recipes.new()
		view.main = main
		view.view_only = true
		view.back = func(): set_recipes(false)
		add_child(view)
		return
	var list = Items.stacks(cat, rare, sort)
	if not list.any(func(s): return s.id == selected):
		selected = "" if list.is_empty() else list[0].id
		selected_n = 0 if list.is_empty() else int(list[0].n)

	var top = HBoxContainer.new()
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(top)
	var cats = {"":"Semua"}.merged(Game.meta.categories)
	for k in cats:
		top.add_child(keep("cat_" + k, small(cats[k], func(): set_cat(k), 90, cat == k)))
	var rname = "Semua" if rare == "" else Game.meta.rarities[rare].name
	top.add_child(keep("rare", small("Rarity: " + rname, next_rare, 190, rare != "")))
	top.add_child(keep("sort", small("Urut: " + Items.SORTS[sort], next_sort, 150)))

	var body = HBoxContainer.new()
	body.add_theme_constant_override("separation", 12)
	body.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(body)
	var scroll = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(COLS * CELL + (COLS - 1) * 6 + 14, 4 * CELL + 3 * 6)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(scroll)
	var grid = GridContainer.new()
	grid.columns = COLS
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	scroll.add_child(grid)
	for s in list: grid.add_child(cell(s))
	for i in maxi(MIN_CELLS, ceili(list.size() / float(COLS)) * COLS) - list.size():
		var p = Panel.new()
		p.custom_minimum_size = Vector2(CELL, CELL)
		p.mouse_filter = Control.MOUSE_FILTER_PASS
		p.add_theme_stylebox_override("panel", Style.box("btn_item", 0))
		grid.add_child(p)
	body.add_child(detail(list))

	# Baris bawah: Tutup di tengah, quick slot 1-4 di pojok kanan.
	var bottom = HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 6)
	add_child(bottom)
	var left = Control.new()
	left.custom_minimum_size.x = 4 * SLOT + 3 * 6  # penyeimbang agar Tutup tetap di tengah
	bottom.add_child(left)
	var open_recipes := keep("recipes", action_button("Resep", func(): set_recipes(true), 130))
	left.add_child(open_recipes)
	var mid = CenterContainer.new()
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid.add_child(keep("close", action_button("Tutup", main.menu.close, 200, "btn_brown")))
	bottom.add_child(mid)
	for i in Items.QUICK_N: bottom.add_child(keep("quick%d" % i, slot_button(i)))

func set_recipes(on: bool):
	show_recipes = on
	refresh.call_deferred()

# Kotak quick slot: pilih item di grid, lalu tekan slot untuk menaruhnya.
func slot_button(i) -> Button:
	var id := str(Game.s.quick[i])
	var b := Button.new()
	b.custom_minimum_size = Vector2(SLOT, SLOT)
	b.focus_mode = Control.FOCUS_NONE
	var here: bool = selected != "" and id == selected
	var style := box(Color(1, 1, 1, 0.1), Color("ffd94a") if here else Color(1, 1, 1, 0.35), 3 if here else 2)
	for state in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(state, style)
	if Items.slottable(id):
		var icon = Icon.make(id, SLOT)
		icon.size = Vector2(SLOT, SLOT)
		b.add_child(icon)
	var n := Label.new()
	n.text = str(i + 1)
	n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	n.position = Vector2(5, 0)
	n.add_theme_font_size_override("font_size", 12)
	b.add_child(n)
	b.pressed.connect(func(): set_quick(i))
	return b

func box(fill, edge, width) -> StyleBoxFlat:
	var s = StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = edge
	s.set_border_width_all(width)
	s.set_corner_radius_all(6)
	return s

func cell(s) -> Button:
	var b = Button.new()
	b.custom_minimum_size = Vector2(CELL, CELL)
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_filter = Control.MOUSE_FILTER_PASS  # agar grid bisa digeser dengan jari
	var edge = Color(Items.rarity(s.id).col)
	var on = s.id == selected
	var style = box(Color(1, 1, 1, 0.22 if on else 0.1), Color.WHITE if on else edge, 4 if on else 2)
	for state in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(state, style)
	var icon = Icon.make(s.id, CELL)
	icon.size = Vector2(CELL, CELL)
	b.add_child(icon)
	var n = Label.new()
	n.text = str(s.n)
	n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	n.position = Vector2(0, CELL - 24)
	n.size = Vector2(CELL - 6, 22)
	n.add_theme_constant_override("outline_size", 5)
	n.add_theme_color_override("font_outline_color", Color.BLACK)
	b.add_child(n)
	b.pressed.connect(func():
		selected = s.id
		selected_n = s.n
		confirm_trash = false
		refresh.call_deferred())
	b.set_meta("id", s.id)
	b.set_meta("n", s.n)
	cells.append(b)
	return b

func line(text, size = 15, color = Color.WHITE) -> Label:
	var l = W.label(text, size, 340)
	l.add_theme_color_override("font_color", color)
	return l

func detail(list) -> VBoxContainer:
	var v = VBoxContainer.new()
	v.custom_minimum_size.x = 340
	v.add_theme_constant_override("separation", 4)
	v.add_child(line("HP %d/%d   Tenaga %d" % [Game.s.hp, Game.max_hp(), main.player.stamina], 14))
	if selected == "":
		var empty = "Tas kosong." if Items.stacks().is_empty() else "Tidak ada item untuk filter ini."
		v.add_child(line(empty, 18))
		return v
	var d = Game.items[selected]
	var r = Items.rarity(selected)
	var icon = Icon.make(selected, 56)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(icon)
	v.add_child(line(d.name, 21, Color(r.col)))
	v.add_child(line("%s - %s - total %d (maks %d per kotak)" % [Game.meta.categories[d.cat], r.name, Items.count(selected), d.stack], 13))
	v.add_child(line(d.desc, 14))
	if Items.usable(selected):
		v.add_child(keep("use", action_button("Pakai (%s)" % Items.effect_text(selected), use_selected, 340)))
	var row := HBoxContainer.new()
	v.add_child(row)
	row.add_child(keep("move", action_button("Pindah ke peti", func(): main.menu.open_transfer(selected), 280)))
	var trash := keep("trash", action_button("", ask_trash, 54))
	trash.draw.connect(func():
		var c := Color("ff7a66")
		trash.draw_rect(Rect2(17, 17, 20, 4), c)
		trash.draw_rect(Rect2(23, 13, 8, 4), c)
		trash.draw_rect(Rect2(19, 23, 16, 17), c, false, 2)
		for x in [24, 30]: trash.draw_line(Vector2(x, 26), Vector2(x, 36), c, 2))
	row.add_child(trash)
	if confirm_trash:
		v.add_child(keep("trash_yes", action_button("Ya, hapus %d %s" % [trash_n(), d.name], do_trash, 340)))
	v.add_child(line(Game.msg, 13, Color("ffd94a")))
	return v

func trash_n() -> int:
	return mini(selected_n, Items.count(selected))

func ask_trash():
	confirm_trash = not confirm_trash
	refresh.call_deferred()

func do_trash():
	var n := trash_n()
	Game.add(selected, -n)
	Game.msg = "%d %s dihapus" % [n, Game.items[selected].name]
	confirm_trash = false
	main.hud.queue_redraw()
	refresh.call_deferred()

func set_cat(k):
	cat = k
	refresh.call_deferred()

func next_rare():
	var all = [""] + Game.meta.rarities.keys()
	rare = all[(all.find(rare) + 1) % all.size()]
	refresh.call_deferred()

func next_sort():
	sort = (sort + 1) % Items.SORTS.size()
	refresh.call_deferred()

func use_selected():
	Items.use(selected, main.player)
	main.hud.queue_redraw()
	refresh.call_deferred()

func set_quick(i):
	if selected == "": Game.msg = "Pilih item dulu, lalu tekan slot"
	elif not Items.slottable(selected): Game.msg = "%s tidak bisa ditaruh di slot" % Game.items[selected].name
	else:
		Items.toggle_quick(i, selected)
		Game.msg = "%s %s slot %d" % [Game.items[selected].name, "ditaruh di" if Game.s.quick[i] == selected else "dilepas dari", i + 1]
	main.hud.queue_redraw()
	refresh.call_deferred()
