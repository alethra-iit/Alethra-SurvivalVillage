extends RefCounted
# Gaya layar Karakter sesuai referensi/acuan_menu_karakter.png (aset: tools/make_char_ui.py).
const GOLD := Color("e8cc8a")
const PATCH := {"panel_gold":20, "panel_steel":18, "tab_on":14, "tab_off":14, "btn_brown":12, "btn_slate":12, "btn_item":10}

static func box(name: String, pad := 8.0, tint := Color.WHITE) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = load("res://assets/ui/%s.png" % name)
	s.set_texture_margin_all(PATCH[name])
	s.set_content_margin_all(pad)
	s.modulate_color = tint
	return s

static func skin(b: Button, name: String) -> void:
	b.add_theme_stylebox_override("normal", box(name, 6))
	b.add_theme_stylebox_override("hover", box(name, 6))
	b.add_theme_stylebox_override("pressed", box(name, 6, Color(1.3, 1.3, 1.3)))
	b.add_theme_stylebox_override("disabled", box(name, 6, Color(0.65, 0.65, 0.65)))

static func panel(parent: Node, name: String, size: Vector2, pad := 14.0) -> VBoxContainer:
	var p := PanelContainer.new()
	p.custom_minimum_size = size
	p.add_theme_stylebox_override("panel", box(name, pad))
	parent.add_child(p)
	var v := VBoxContainer.new()
	p.add_child(v)
	return v

const BG := Color("12161c")

# Tema semua menu, mengikuti tab Perlengkapan. Override per kontrol tetap menang.
static func theme() -> Theme:
	var t := Theme.new()
	t.set_stylebox("normal", "Button", box("btn_slate", 6))
	t.set_stylebox("hover", "Button", box("btn_slate", 6))
	t.set_stylebox("pressed", "Button", box("btn_slate", 6, Color(1.3, 1.3, 1.3)))
	t.set_stylebox("disabled", "Button", box("btn_slate", 6, Color(0.65, 0.65, 0.65)))
	t.set_stylebox("panel", "PanelContainer", box("panel_steel", 10))
	return t

static func tab(b: Button, on: bool) -> void:
	skin(b, "tab_on" if on else "tab_off")
	if on: b.add_theme_color_override("font_color", GOLD)
