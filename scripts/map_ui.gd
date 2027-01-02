class_name MapUI
extends Control
# Peta dunia (hanya untuk melihat): gambar dari data/map.png, nama wilayah, posisi pemain.
signal closed
const LABELS := [["Hutan Monster", Vector2(-135, -68)], ["Kota Dwarf", Vector2(-28, -70)], ["Kota Manusia", Vector2(64, -59)],
	["Kerajaan", Vector2(140, -54)], ["Hutan Elf", Vector2(-135, -10)], ["Desa Utama", Vector2(0, -8)], ["Desa Lain", Vector2(77, -8)],
	["Hutan", Vector2(152, -2)], ["Pantai", Vector2(-135, 40)], ["Air Terjun", Vector2(-4, 68)], ["Hutan Gelap", Vector2(120, 70)]]
const MAP := preload("res://data/map.png")
var here := Vector2.ZERO

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	hide()

func open(at: Vector2) -> void:
	here = at
	show()
	queue_redraw()
	get_tree().quit_on_go_back = false

func close() -> void:
	if not visible:
		return
	hide()
	get_tree().set_deferred("quit_on_go_back", true)
	closed.emit()

func _gui_input(e: InputEvent) -> void:
	if e is InputEventScreenTouch and not e.pressed:
		close()
		accept_event()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		close()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.1, 0.07, 0.12, 0.85))
	var k := minf((size.x - 60.0) / MAP.get_width(), (size.y - 90.0) / MAP.get_height())
	var box := Rect2((size - MAP.get_size() * k) / 2.0, MAP.get_size() * k)
	draw_texture_rect(MAP, box, false)
	var font := get_theme_default_font()
	var spot := func(p: Vector2) -> Vector2:
		return box.position + (p - Vector2(WorldData.x0, WorldData.z0)) / Vector2(WorldData.nx, WorldData.nz) * box.size
	for l: Array in LABELS:
		var at: Vector2 = spot.call(l[1])
		var w := font.get_string_size(l[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
		draw_string_outline(font, at - Vector2(w / 2.0, 0), l[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, 8, Color("4a3040"))
		draw_string(font, at - Vector2(w / 2.0, 0), l[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("fff4d6"))
	var me: Vector2 = spot.call(here)
	draw_circle(me, 9.0, Color("4a3040"))
	draw_circle(me, 6.0, Color("ffd23c"))
	draw_string(font, Vector2(box.position.x, box.end.y + 30), "Titik kuning = posisimu. Ketuk untuk menutup.", HORIZONTAL_ALIGNMENT_CENTER, box.size.x, 20)
