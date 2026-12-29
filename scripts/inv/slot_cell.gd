extends Button
const ItemDB = preload("res://scripts/item_db.gd")
const ItemIcon = preload("res://scripts/inv/item_icon.gd")
var slot_idx: int = -1; var item_id: String = ""; var qty: int = 0; var quick_num: int = 0
var selected: bool = false; var moving: bool = false; var db: Dictionary = {}
func _init() -> void:
	flat = true; focus_mode = Control.FOCUS_NONE; mouse_filter = Control.MOUSE_FILTER_PASS; custom_minimum_size = Vector2(62, 62)
	var empty = StyleBoxEmpty.new()
	for s in ["normal", "hover", "pressed", "disabled", "focus"]: add_theme_stylebox_override(s, empty)
	resized.connect(queue_redraw)
func setup(idx: int, id: String, count: int, q_num: int, is_sel: bool, is_mov: bool, items_db: Dictionary) -> void:
	slot_idx = idx; item_id = id; qty = count; quick_num = q_num; selected = is_sel; moving = is_mov; db = items_db; queue_redraw()
func _draw() -> void:
	var r = Rect2(Vector2.ZERO, size)
	var bg = Color("1f2a22") if item_id == "" else Color("2b3b2f")
	if selected: bg = Color("3a523e")
	if moving: bg = Color("5a4b1f")
	draw_rect(r, bg)
	var border = Color("445648"); var bw = 1.5
	if item_id != "" and not db.is_empty(): border = ItemDB.rarity_color(db, item_id); bw = 2.5
	if selected: border = Color("ffe066"); bw = 3.0
	if moving: border = Color("ff9f43"); bw = 3.0
	draw_rect(r.grow(-1.0), border, false, bw)
	if item_id == "" or db.is_empty(): return
	ItemIcon.draw(self, size * 0.5 + Vector2(0, -3), minf(size.x, size.y) * 0.27, ItemDB.icon_of(db, item_id), ItemDB.color_of(db, item_id))
	var font = ThemeDB.fallback_font
	if quick_num > 0:
		draw_rect(Rect2(3, 3, 20, 15), Color(0, 0, 0, 0.72))
		draw_string(font, Vector2(4, 15), "Q%d" % quick_num, HORIZONTAL_ALIGNMENT_LEFT, 20, 11, Color("ffe066"))
	draw_rect(Rect2(size.x - 28, size.y - 19, 25, 16), Color(0, 0, 0, 0.7))
	draw_string(font, Vector2(size.x - 28, size.y - 6), str(qty), HORIZONTAL_ALIGNMENT_RIGHT, 23, 13, Color.WHITE)
