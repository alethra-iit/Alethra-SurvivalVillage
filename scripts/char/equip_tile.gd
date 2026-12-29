extends BaseButton
# Satu kotak slot perlengkapan (9 slot) dengan label slot, ikon, dan bingkai rarity.
const ItemDB = preload("res://scripts/item_db.gd")
const ItemIcon = preload("res://scripts/item_icon.gd")

var slot_key = ""
var slot_label = ""
var item_id = ""
var items_db = {}
var is_selected = false

func _init():
	custom_minimum_size = Vector2(64, 58)
	focus_mode = Control.FOCUS_NONE
	mouse_filter = Control.MOUSE_FILTER_PASS

func setup(sk: String, label_txt: String, id: String, db: Dictionary, sel: bool):
	slot_key = sk
	slot_label = label_txt
	item_id = id
	items_db = db
	is_selected = sel
	queue_redraw()

func _draw():
	var r = Rect2(Vector2.ZERO, size)
	var has_item = item_id != ""
	var bg = Color("17201a")
	var border = Color("55695c")
	var bw = 1.5
	if has_item:
		var def = ItemDB.def_of(items_db, item_id)
		var rc = ItemDB.rarity_color(str(def.rarity))
		bg = rc.darkened(0.76)
		bg.a = 0.95
		border = rc
		bw = 2.0
	if is_selected:
		border = Color("ffd859")
		bw = 3.0
	draw_rect(r, bg)
	draw_rect(r.grow(-bw * 0.5), border, false, bw)
	var font = ThemeDB.fallback_font
	draw_string(font, Vector2(2, 12), slot_label, HORIZONTAL_ALIGNMENT_CENTER, size.x - 4, 10, Color("c8d4cb"))
	if has_item:
		var icon_id = str(ItemDB.def_of(items_db, item_id).icon)
		ItemIcon.draw_icon(self, Rect2(Vector2(13, 14), Vector2(size.x - 26, size.y - 18)), icon_id)
	else:
		draw_string(font, Vector2(0, size.y * 0.68), "+", HORIZONTAL_ALIGNMENT_CENTER, size.x, 17, Color(1, 1, 1, 0.28))
