class_name SettingsUI
extends Control
# Layar pengaturan. Untuk saat ini hanya cara kerja joystick.
signal closed
signal chosen(fixed: bool)
var buttons: Array[TouchButton] = []
const PANEL := Vector2(640, 340)

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shade := ColorRect.new()
	shade.color = Color(0.1, 0.07, 0.12, 0.6)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := Panel.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("8d5f36")
	style.border_color = Color("3f2718")
	style.set_border_width_all(6)
	style.set_corner_radius_all(8)
	panel.add_theme_stylebox_override("panel", style)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -PANEL.x / 2
	panel.offset_right = PANEL.x / 2
	panel.offset_top = -PANEL.y / 2
	panel.offset_bottom = PANEL.y / 2
	var label := Label.new()
	label.text = "Pengaturan\nPosisi joystick"
	label.position = Vector2(32, 20)
	label.add_theme_font_size_override("font_size", 32)
	panel.add_child(label)
	for b: Array in [["Tetap", 32, 130, 272], ["Mengikuti jempol", 336, 130, 272], ["Tutup", 184, 236, 272]]:
		var button := TouchButton.new()
		panel.add_child(button)
		button.text = b[0]
		button.position = Vector2(b[1], b[2])
		button.size = Vector2(b[3], 80)
		button.add_theme_font_size_override("font_size", 30)
		buttons.append(button)
	buttons[0].pressed.connect(pick.bind(true))
	buttons[1].pressed.connect(pick.bind(false))
	buttons[2].pressed.connect(close)
	hide()

func open(fixed: bool) -> void:
	mark(fixed)
	show()
	get_tree().quit_on_go_back = false # tombol kembali Android menutup pengaturan

# Pilihan aktif diberi tanda dan warna.
func mark(fixed: bool) -> void:
	for i in 2:
		var on := (i == 0) == fixed
		buttons[i].text = ("> %s <" if on else "%s") % ["Tetap", "Mengikuti jempol"][i]
		buttons[i].add_theme_color_override("font_color", Color("ffd23c") if on else Color("fff4d6"))

func pick(fixed: bool) -> void:
	mark(fixed)
	chosen.emit(fixed)

func close() -> void:
	if not visible:
		return
	for b in buttons:
		b.release()
	hide()
	get_tree().set_deferred("quit_on_go_back", true)
	closed.emit()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		close()
