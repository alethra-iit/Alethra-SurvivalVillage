extends VBoxContainer
# Layar Buat Karakter (setelah memilih slot Game Baru). Diperbarui di tempat,
# tidak dibangun ulang, agar kolom nama tidak kehilangan fokus.
const W = preload("res://scripts/menu/widgets.gd")
const Hero = preload("res://scripts/character/hero.gd")
const Doll = preload("res://scripts/character/doll.gd")
const Style = preload("res://scripts/character/style.gd")
const Sprites = preload("res://scripts/art/sprites.gd")

var main
var slot := 1
var look := Hero.blank()
var name_edit := LineEdit.new()
var style_label: Label
var doll := Doll.new()
var walker := Control.new()  # sprite seperti di dunia, berjalan dan berputar
var swatches := {}  # bagian -> [Button]
var time := 0.0

func _ready():
	add_theme_constant_override("separation", 10)
	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 14)
	add_child(body)
	preview(Style.panel(body, "panel_steel", Vector2(284, 340), 12))
	var v := Style.panel(body, "panel_gold", Vector2(560, 340), 14)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 7)
	name_row(line(v, "Nama"))
	style_row(line(v, "Gaya"))
	for part in Hero.ROWS: color_row(line(v, Hero.ROWS[part]), part)
	var bottom := HBoxContainer.new()
	bottom.alignment = BoxContainer.ALIGNMENT_CENTER
	bottom.add_theme_constant_override("separation", 14)
	add_child(bottom)
	button(bottom, "Kembali", main.menu.go_back, 180)
	button(bottom, "Acak", randomize_look, 180)
	Style.skin(button(bottom, "Mulai Petualangan", start, 300), "btn_brown")
	update()

func button(parent: Node, text: String, action: Callable, width: float, key := "") -> Button:
	var b := W.button(text, func():
		name_edit.release_focus()  # tutup keyboard layar
		action.call())
	b.custom_minimum_size = Vector2(width, 48)
	main.menu.buttons[text if key == "" else key] = b
	parent.add_child(b)
	return b

func line(parent: Node, title: String) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	parent.add_child(h)
	var l := W.label(title, 17, 80)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	l.add_theme_color_override("font_color", Style.GOLD)
	h.add_child(l)
	return h

func preview(v: VBoxContainer) -> void:
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(256, 232)
	v.add_child(holder)
	doll.position = Vector2(0, -10)
	holder.add_child(doll)
	walker.custom_minimum_size = Vector2(256, 80)
	walker.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	walker.draw.connect(func():
		# Menghadap depan dulu, lalu berputar searah jarum jam.
		var dir := (2 + int(time / 1.2)) % 8
		Sprites.hero(walker, Vector2(128, 40), dir, int(time / 0.085) % Sprites.HUMAN_FRAMES, look, 1.0, 2.6))
	v.add_child(walker)

func name_row(h: HBoxContainer) -> void:
	name_edit.placeholder_text = Hero.DEFAULT_NAME
	name_edit.max_length = Hero.NAME_MAX
	name_edit.custom_minimum_size = Vector2(264, 46)
	name_edit.add_theme_font_size_override("font_size", 19)
	name_edit.text_changed.connect(func(t): look.name = t.strip_edges())
	name_edit.text_submitted.connect(func(_t): name_edit.release_focus())
	h.add_child(name_edit)
	button(h, "Nama acak", func():
		look.name = Hero.NAMES.pick_random()
		name_edit.text = look.name, 150)

func style_row(h: HBoxContainer) -> void:
	var step := func(by: int):
		look.style = wrapi(look.style + by, 0, Hero.STYLES.size())
		update()
	button(h, "<", step.bind(-1), 60, "Gaya <")
	style_label = W.label("", 19, 190)
	style_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	h.add_child(style_label)
	button(h, ">", step.bind(1), 60, "Gaya >")

func color_row(h: HBoxContainer, part: String) -> void:
	swatches[part] = []
	for i in Hero.COLORS[part].size():
		var b := button(h, "", func():
			look[part] = i
			update(), 46, "%s %d" % [Hero.ROWS[part], i + 1])
		b.custom_minimum_size = Vector2(46, 42)
		swatches[part].append(b)

func update() -> void:
	style_label.text = Hero.STYLES[look.style]
	for part in swatches:
		for i in swatches[part].size():
			var box := StyleBoxFlat.new()
			box.bg_color = Color(Hero.COLORS[part][i])
			box.set_corner_radius_all(6)
			box.set_border_width_all(4 if look[part] == i else 2)
			box.border_color = Color("fff3b0") if look[part] == i else Color(0, 0, 0, 0.6)
			for state in ["normal", "hover", "pressed"]: swatches[part][i].add_theme_stylebox_override(state, box)
	doll.look = look

func randomize_look() -> void:
	look = Hero.random(look.name)
	update()

func start() -> void:
	main.new_game(slot, look)
	main.menu.close()

func _process(delta):
	time += delta
	walker.queue_redraw()
