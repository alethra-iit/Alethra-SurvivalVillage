extends BaseButton
# Satu kotak item di grid inventory sentuh.
const ItemDB = preload("res://scripts/item_db.gd")
const ItemIcon = preload("res://scripts/item_icon.gd")

var slot_idx = -1
var item_id = ""
var icon_id = ""
var qty = 0
var cap = 20
var rarity = "common"
var quick_num = -1
var is_selected = false
var is_move_source = false

func _init():
	custom_minimum_size = Vector2(68, 68)
	focus_mode = Control.FOCUS_NONE
	mouse_filter = Control.MOUSE_FILTER_PASS
	size_flags_horizontal = Control.SIZE_EXPAND_FILL

func set_slot(idx: int, entry, items: Dictionary, q_num: int, sel: bool, move_src: bool):
	slot_idx = idx
	quick_num = q_num
	is_selected = sel
	is_move_source = move_src
	if entry is Dictionary:
		item_id = str(entry.get("id", ""))
		var def = ItemDB.def_of(items, item_id)
		icon_id = str(def.icon)
		rarity = str(def.rarity)
		cap = int(def.stack)
		qty = int(entry.get("qty", 0))
	else:
		item_id = ""
		icon_id = ""
		rarity = "common"
		cap = 1
		qty = 0
	queue_redraw()

func _draw():
	var r = Rect2(Vector2.ZERO, size)
	var bg = Color(0.11, 0.14, 0.12, 0.92)
	var border = Color(0.28, 0.34, 0.3, 0.9)
	var bw = 2.0
	if item_id != "":
		var rc = ItemDB.rarity_color(rarity)
		bg = rc.darkened(0.76)
		bg.a = 0.95
		border = rc
	if is_selected:
		border = Color("ffd859")
		bw = 3.0
	if is_move_source:
		border = Color("5cf0e8")
		bg = bg.lightened(0.12)
		bw = 3.0
	draw_rect(r, bg)
	draw_rect(r.grow(-bw * 0.5), border, false, bw)
	if item_id == "":
		return
	var icon_rect = Rect2(Vector2(size.x * 0.14, size.y * 0.1), Vector2(size.x * 0.72, size.y * 0.68))
	ItemIcon.draw_icon(self, icon_rect, icon_id)
	# Titik rarity kecil di kiri atas
	draw_circle(Vector2(10, 10), 4.0, ItemDB.rarity_color(rarity))
	var font = ThemeDB.fallback_font
	if quick_num >= 0:
		draw_rect(Rect2(size.x - 24, 3, 21, 15), Color(0, 0, 0, 0.75))
		draw_string(font, Vector2(size.x - 24, 15), "Q%d" % (quick_num + 1), HORIZONTAL_ALIGNMENT_CENTER, 21, 11, Color("ffd859"))
	var q_col = Color("ffd859") if qty >= cap else Color.WHITE
	draw_rect(Rect2(size.x - 32, size.y - 20, 29, 17), Color(0, 0, 0, 0.65))
	draw_string(font, Vector2(size.x - 32, size.y - 6), str(qty), HORIZONTAL_ALIGNMENT_CENTER, 29, 13, q_col)
