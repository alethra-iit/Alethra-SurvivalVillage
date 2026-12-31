extends PanelContainer
# Popup peti: 4x4 atau 6x6, pindahkan ke tas, simpan dari tas, urutkan.
const Chest = preload("res://scripts/chest.gd")
const Items = preload("res://scripts/inventory/items.gd")
const Icon = preload("res://scripts/inventory/icon.gd")
const W = preload("res://scripts/menu/widgets.gd")
const WOOD := Color("5a3318")
const DARK := Color("2a170c")
const GOLD := Color("e0a93a")

var main
var chest: Dictionary
var selected: Array = []  # indeks kotak peti yang ditandai
var picked: Array = []  # indeks kotak Tas yang ditandai
var from_bag := ""  # item Tas terpilih
var sort_mode := 0
var via_bag := false  # dibuka dari layar Tas
var index := 0
var total := 1
var buttons := {}

func _ready():
	add_theme_stylebox_override("panel", box(WOOD, GOLD, 5, 12))
	refresh()

func box(fill: Color, edge: Color, width := 2, margin := 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = edge
	s.set_border_width_all(width)
	s.set_corner_radius_all(8)
	s.set_content_margin_all(margin)
	s.shadow_color = DARK
	s.shadow_size = 3 if width > 3 else 0
	return s

func button(key: String, text: String, action: Callable, width := 120) -> Button:
	var b := W.button(text, action)
	b.custom_minimum_size = Vector2(width, 42)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.add_theme_font_size_override("font_size", 15)
	for state in ["normal", "hover", "disabled"]: b.add_theme_stylebox_override(state, box(Color("7a4a22"), GOLD))
	b.add_theme_stylebox_override("pressed", box(DARK, GOLD))
	buttons[key] = b
	return b

func cell(id: String, n: int, on: bool, action: Callable, size_px: int) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(size_px, size_px)
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	var style := box(Color("8a6220") if on else DARK, Color.WHITE if on else (Color("8a6a3a") if id == "" else Color(Items.rarity(id).col)), 4 if on else 2)
	for state in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(state, style)
	if id == "": return b
	var icon = Icon.make(id, size_px)
	icon.size = Vector2(size_px, size_px)
	b.add_child(icon)
	var label := Label.new()
	label.text = str(n)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.position = Vector2(6, size_px - 24)
	label.add_theme_constant_override("outline_size", 5)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	b.add_child(label)
	b.pressed.connect(action)
	return b

func grid(parent: Node, columns: int) -> GridContainer:
	var g := GridContainer.new()
	g.columns = columns
	g.add_theme_constant_override("h_separation", 5)
	g.add_theme_constant_override("v_separation", 5)
	parent.add_child(g)
	return g

func refresh():
	for c in get_children():
		remove_child(c)
		c.queue_free()
	buttons = {}
	var list := Chest.store(chest)
	var spec: Dictionary = Chest.KINDS[chest.k]
	var size := int(spec.cell)
	var v := VBoxContainer.new()
	add_child(v)
	var head := HBoxContainer.new()
	v.add_child(head)
	var art := Control.new()
	art.custom_minimum_size = Vector2(100, 66)
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art.draw.connect(func(): Chest.paint(art, Vector2(50, 62), true, Color.WHITE, chest.k))
	head.add_child(art)
	var title := W.label("%s %d/%d" % [Game.buildings[chest.k].name, list.size(), spec.slots], 22, 0)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	head.add_child(button("sort", "Urut: " + Items.SORTS[sort_mode], func():
		Chest.sort(chest, sort_mode)
		Game.msg = "Diurutkan: " + Items.SORTS[sort_mode]
		sort_mode = (sort_mode + 1) % Items.SORTS.size()
		selected.clear()
		redraw(), 150))
	if via_bag:
		if total > 1:
			head.add_child(button("next", "Peti %d/%d >" % [index + 1, total], func(): 
				var keep := picked.duplicate()
				main.menu.open_transfer("", index + 1)
				main.menu.chest_screen.picked = keep
				main.menu.chest_screen.redraw(), 100))
		head.add_child(button("back", "Kembali", main.menu.open_bag, 90))
	else:
		head.add_child(button("manage", "Kelola", func(): main.menu.open_building(chest), 90))
	var x := button("close", "", main.menu.close, 42)  # persegi dengan ikon X
	x.draw.connect(func():
		for d in [Vector2(8, 8), Vector2(8, -8)]:
			x.draw_line(x.size / 2 - d, x.size / 2 + d, Color.WHITE, 4))
	head.add_child(x)

	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 18)
	v.add_child(body)

	# Kiri: Tas.
	var left := VBoxContainer.new()
	body.add_child(left)
	left.add_child(W.label("Tas", 17, 0))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(5 * size + 34, 5 * (size + 5) - 5)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left.add_child(scroll)
	var bag := grid(scroll, 5)
	var stacks := Items.stacks()
	if from_bag != "":  # dari menu Tas: semua kotak item itu langsung ditandai
		for i in stacks.size():
			if stacks[i].id == from_bag: picked.append(i)
		from_bag = ""
	picked = picked.filter(func(i): return i < stacks.size())
	for i in maxi(25, ceili(stacks.size() / 5.0) * 5):
		var id: String = stacks[i].id if i < stacks.size() else ""
		var b := cell(id, int(stacks[i].n) if id != "" else 0, i in picked, func():
			toggle(picked, i), size)
		if id != "" and not buttons.has("bag_" + id): buttons["bag_" + id] = b
		bag.add_child(b)
	var put := button("put", "Simpan ke peti%s  >" % count_text(picked), func():
		Chest.deposit_many(chest, picked.map(func(i): return stacks[i]))
		picked.clear()
		redraw(), 5 * size + 20)
	put.disabled = picked.is_empty()
	var gap_left := Control.new()  # tombol menempel di bawah, jadi sejajar
	gap_left.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_child(gap_left)
	left.add_child(put)

	# Kanan: peti.
	var right := VBoxContainer.new()
	body.add_child(right)
	right.add_child(W.label(str(Game.buildings[chest.k].name), 17, 0))
	var slots := grid(right, spec.cols)
	for i in int(spec.slots):
		var full := i < list.size()
		var b := cell(list[i].id if full else "", int(list[i].n) if full else 0, i in selected, func():
			toggle(selected, i), size)
		buttons["slot%d" % i] = b
		slots.add_child(b)
	var take := button("take", "<  Pindahkan ke tas%s" % count_text(selected), func():
		Chest.take_many(chest, selected)
		selected.clear()
		redraw(), int(spec.cols) * size)
	take.disabled = selected.is_empty()
	var gap_right := Control.new()  # tombol menempel di bawah, jadi sejajar
	gap_right.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(gap_right)
	right.add_child(take)
	v.add_child(W.label(Game.msg, 13, 0))

# Ketuk sekali menandai, ketuk lagi membatalkan.
func toggle(list: Array, i: int) -> void:
	if i in list: list.erase(i)
	else: list.append(i)
	redraw()

func count_text(list: Array) -> String:
	return "" if list.is_empty() else " (%d)" % list.size()

func redraw():
	main.hud.queue_redraw()
	refresh.call_deferred()
