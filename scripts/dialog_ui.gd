class_name DialogUI
extends Control
# Kotak dialog di bawah layar. Tombol utama muncul di halaman terakhir.
signal closed
signal accepted
var header := Label.new()
var body := Label.new()
var main_button := TouchButton.new()
var other := TouchButton.new()
var pages: Array = []
var action := ""
var page := 0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var panel := Panel.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("8d5f36")
	style.border_color = Color("3f2718")
	style.set_border_width_all(6)
	style.set_corner_radius_all(8)
	panel.add_theme_stylebox_override("panel", style)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)
	panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	panel.offset_left = -480
	panel.offset_right = 480
	panel.offset_top = -296
	panel.offset_bottom = -24
	for l: Array in [[header, 20, 60, 32, Color("ffd27a")], [body, 78, 160, 30, Color("fff4d6")]]:
		var label: Label = l[0]
		panel.add_child(label)
		label.position = Vector2(32, l[1])
		label.size = Vector2(896, l[2] - l[1] if l[1] == 20 else 90)
		label.add_theme_font_size_override("font_size", l[3])
		label.add_theme_color_override("font_color", l[4])
		label.add_theme_constant_override("outline_size", 8)
		label.add_theme_color_override("font_outline_color", Color("4a3040"))
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for b: Array in [[other, 520], [main_button, 736]]:
		var button: TouchButton = b[0]
		panel.add_child(button)
		button.position = Vector2(b[1], 180)
		button.size = Vector2(192, 72)
		button.add_theme_font_size_override("font_size", 30)
	main_button.pressed.connect(forward)
	other.pressed.connect(close)
	hide()

func open(title: String, talk: Dictionary) -> void:
	header.text = title
	pages = talk.pages
	action = talk.action
	page = 0
	show()
	get_tree().quit_on_go_back = false # tombol kembali Android menutup dialog
	refresh()

func refresh() -> void:
	body.text = pages[page]
	var last := page == pages.size() - 1
	main_button.text = (action if action != "" else "Tutup") if last else "Lanjut"
	other.text = "Nanti"
	other.visible = not last or action != ""

func forward() -> void:
	if not visible:
		return
	if page < pages.size() - 1:
		page += 1
		refresh()
		return
	var run := action != ""
	close()
	if run:
		accepted.emit()

func close() -> void:
	if not visible:
		return
	main_button.release()
	other.release()
	hide()
	get_tree().set_deferred("quit_on_go_back", true)
	closed.emit()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		close()
