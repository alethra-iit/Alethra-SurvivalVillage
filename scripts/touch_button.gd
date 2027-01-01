class_name TouchButton
extends Button
# Button bawaan hanya menanggapi jari pertama. Tombol ini tetap bisa ditekan
# saat jari lain sedang memegang joystick.
var finger := -1

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE

# Dipakai saat tombol disembunyikan ketika mungkin masih ditekan.
func release() -> void:
	finger = -1
	modulate = Color.WHITE

func _input(e: InputEvent) -> void:
	if not e is InputEventScreenTouch:
		return
	if e.pressed and not disabled and is_visible_in_tree() and get_global_rect().has_point(e.position):
		finger = e.index
		modulate = Color(1.4, 1.3, 1.1)
		pressed.emit()
	elif not e.pressed and e.index == finger:
		finger = -1
		modulate = Color.WHITE
