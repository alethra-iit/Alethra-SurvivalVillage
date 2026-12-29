extends HBoxContainer
signal slot_tapped(q_idx: int)
const ItemDB = preload("res://scripts/item_db.gd"); const Inventory = preload("res://scripts/inventory.gd"); const ItemIcon = preload("res://scripts/inv/item_icon.gd")
var btns = []; var icons = []; var _quick = []; var _db = {}
func _init() -> void:
	add_theme_constant_override("separation", 8)
	var lbl = Label.new(); lbl.text = "Slot Cepat:"; lbl.add_theme_font_size_override("font_size", 14); add_child(lbl)
	var qsb = StyleBoxFlat.new(); qsb.bg_color = Color("233127"); qsb.border_color = Color("3c5241"); qsb.set_border_width_all(1); qsb.set_corner_radius_all(4); qsb.content_margin_left = 40; qsb.content_margin_right = 6
	var qsb_h = qsb.duplicate(); qsb_h.bg_color = Color("2f4234")
	for i in Inventory.QUICK_SLOTS:
		var qb = Button.new(); qb.focus_mode = Control.FOCUS_NONE; qb.custom_minimum_size = Vector2(148, 44); qb.size_flags_horizontal = Control.SIZE_EXPAND_FILL; qb.alignment = HORIZONTAL_ALIGNMENT_LEFT
		qb.add_theme_stylebox_override("normal", qsb); qb.add_theme_stylebox_override("hover", qsb_h); qb.add_theme_stylebox_override("pressed", qsb_h); qb.add_theme_font_size_override("font_size", 13)
		qb.pressed.connect(_emit_tap.bind(i))
		var ic = Control.new(); ic.size = Vector2(28, 28); ic.custom_minimum_size = Vector2(28, 28); ic.position = Vector2(7, 8); ic.mouse_filter = Control.MOUSE_FILTER_IGNORE; ic.draw.connect(_draw_icon.bind(i, ic))
		qb.add_child(ic); icons.append(ic); btns.append(qb); add_child(qb)
func _emit_tap(q_idx: int) -> void: slot_tapped.emit(q_idx)
func _draw_icon(q_idx: int, ci: Control) -> void:
	if q_idx >= _quick.size() or _db.is_empty(): return
	var id = str(_quick[q_idx])
	if id == "": return
	ci.draw_rect(Rect2(Vector2.ZERO, ci.size), ItemDB.rarity_color(_db, id), false, 1.5)
	ItemIcon.draw(ci, ci.size * 0.5, 9.0, ItemDB.icon_of(_db, id), ItemDB.color_of(_db, id))
func refresh(bag: Array, quick: Array, db: Dictionary) -> void:
	_quick = quick; _db = db
	for i in Inventory.QUICK_SLOTS:
		var id = str(quick[i])
		btns[i].text = ("Q%d: kosong" % (i + 1)) if id == "" else ("Q%d: %s (%d)" % [i + 1, ItemDB.name_of(db, id), Inventory.count(bag, id)])
		icons[i].queue_redraw()
