class_name BuildMenu
extends Control
# Popup Bangun: tab Building, Alat, Hiasan; bahan tampil di bawah daftar.
signal place_wanted(id: String)
signal closed
const TABS := ["Building", "Alat", "Hiasan"]
const CRAFT := { # alat: nama item -> bahan
	"kapak": {"kayu": 5, "batu": 3}, "sekop": {"kayu": 4, "batu": 2}, "beliung": {"kayu": 5, "batu": 4},
	"palu": {"kayu": 4, "batu": 3}, "cangkul": {"kayu": 4, "batu": 2}, "penyiram": {"kayu": 3, "batu": 4},
	"pedang": {"kayu": 6, "batu": 8},
}
var panel := Panel.new()
var info := RichTextLabel.new()
var action: TouchButton
var tab := 0
var selected := ""
var note := ""
var tabs: Array[TouchButton] = []
var items := {} # id -> tombol, hanya tab aktif

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var shade := ColorRect.new()
	shade.color = Color(0.1, 0.07, 0.12, 0.55)
	add_child(shade)
	shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("5c3a24")
	style.border_color = Color("dcae6a")
	style.set_border_width_all(4)
	style.set_corner_radius_all(10)
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)
	panel.set_anchors_and_offsets_preset(PRESET_CENTER, PRESET_MODE_MINSIZE)
	panel.offset_left = -430
	panel.offset_right = 430
	panel.offset_top = -300
	panel.offset_bottom = 300
	for i in TABS.size():
		tabs.append(button(TABS[i], Rect2(20 + i * 210, 16, 200, 64), show_tab.bind(i)))
	# Tombol X, warnanya sama dengan di layar tas.
	var x := button("X", Rect2(764, 18, 76, 60), func(): closed.emit())
	var red := StyleBoxFlat.new()
	red.bg_color = Color("b8502f")
	red.border_color = Color("3f2718")
	red.set_border_width_all(4)
	for state: String in ["normal", "hover", "pressed"]:
		x.add_theme_stylebox_override(state, red)
	x.add_theme_font_size_override("font_size", 30)
	x.add_theme_color_override("font_color", Color("fff4d6"))
	x.add_theme_color_override("font_outline_color", Color("4a3040"))
	x.add_theme_constant_override("outline_size", 8)
	panel.add_child(info)
	info.position = Vector2(20, 420)
	info.size = Vector2(580, 160)
	info.bbcode_enabled = true
	info.mouse_filter = MOUSE_FILTER_IGNORE
	info.add_theme_font_size_override("normal_font_size", 28)
	action = button("", Rect2(620, 520, 220, 56), use)
	hide()

# Ditunda satu frame agar sentuhan yang sama tidak mengenai tombol yang baru muncul.
func button(text: String, r: Rect2, what: Callable) -> TouchButton:
	var b := TouchButton.new()
	panel.add_child(b)
	b.text = text
	b.position = r.position
	b.size = r.size
	b.add_theme_font_size_override("font_size", 28)
	b.pressed.connect(what, CONNECT_DEFERRED)
	return b

func open() -> void:
	note = ""
	show()
	show_tab(tab)

func list() -> Array:
	if tab == 1:
		return CRAFT.keys()
	return BuildMode.TYPES.keys().filter(func(k): return BuildMode.is_decor(k) == (tab == 2) and not BuildMode.TYPES[k].get("hidden", false))

func show_tab(i: int) -> void:
	tab = i
	for n in tabs.size():
		tabs[n].self_modulate = Color("ffd27a") if n == i else Color.WHITE
	for b: TouchButton in items.values():
		panel.remove_child(b)
		b.queue_free()
	items = {}
	var ids := list()
	for n in ids.size():
		var id: String = ids[n]
		var b := button(title(id), Rect2(20 + (n % 5) * 166, 98 + (n / 5) * 158, 156, 148), select.bind(id))
		b.add_theme_font_size_override("font_size", 18)
		b.texture_filter = TEXTURE_FILTER_NEAREST
		b.clip_text = true
		b.expand_icon = true
		b.icon = Art.get_tex(id if tab == 1 else BuildMode.TYPES[id].art)
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		items[id] = b
	select(ids[0])

func title(id: String) -> String:
	return Bag.NAMES[id] if tab == 1 else BuildMode.TYPES[id].name

func cost() -> Dictionary:
	return CRAFT[selected] if tab == 1 else BuildMode.TYPES[selected].cost

func select(id: String) -> void:
	if not items.has(id):
		return
	if id != selected:
		note = ""
	selected = id
	refresh()

func problem() -> String:
	var need := cost()
	if not need.keys().all(func(k): return State.bag.total(k) >= need[k]):
		return "Bahan kurang"
	if tab == 1 and State.bag.free_slot() < 0:
		return "Tas penuh"
	return ""

# Objek yang bahannya belum cukup tampil redup; yang dipilih tetap keemasan.
func tint() -> void:
	for id: String in items:
		var need: Dictionary = CRAFT[id] if tab == 1 else BuildMode.TYPES[id].cost
		var color := Color("ffd27a") if id == selected else Color.WHITE
		if not need.keys().all(func(k): return State.bag.total(k) >= need[k]):
			color *= Color(0.5, 0.5, 0.5, 0.75)
		items[id].self_modulate = color

func refresh() -> void:
	tint()
	var need := cost()
	var parts: Array = need.keys().map(func(k): return "[color=%s]%s %d/%d[/color]" % ["#9dff9d" if State.bag.total(k) >= need[k] else "#ff9a8a", Bag.NAMES[k], State.bag.total(k), need[k]])
	var why := problem()
	var owned := "  (punya %d)" % State.bag.total(selected) if tab == 1 else ""
	var text := "%s%s\nBahan: %s\n%s" % [title(selected), owned, "   ".join(parts), note if note != "" else why]
	if info.text != text:
		info.text = text
	action.text = "Buat" if tab == 1 else "Pasang"
	action.disabled = why != ""

func use() -> void:
	if not visible or problem() != "":
		return
	if tab != 1:
		place_wanted.emit(selected)
		return
	for k: String in cost():
		State.bag.take(k, cost()[k])
	State.bag.keep(selected, State.bag.add(selected))
	State.save()
	note = "%s masuk ke tas" % Bag.NAMES[selected]
	refresh()
