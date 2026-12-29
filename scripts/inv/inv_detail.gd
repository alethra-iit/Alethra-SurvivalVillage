extends PanelContainer
# Panel detail item terpilih, tombol pakai/pindah/buang, dan pengaturan quick slot.
const Inventory = preload("res://scripts/inventory.gd")
const ItemDB = preload("res://scripts/item_db.gd")
const ItemIcon = preload("res://scripts/item_icon.gd")

signal use_requested
signal move_requested
signal drop_requested
signal quick_requested(q_idx)

var icon_view = Control.new()
var icon_id = ""
var title_lbl = Label.new()
var meta_lbl = Label.new()
var desc_lbl = Label.new()
var eff_lbl = Label.new()
var msg_lbl = Label.new()
var use_btn = Button.new()
var move_btn = Button.new()
var drop_btn = Button.new()
var quick_btns = []

func _make_box(border_col: Color) -> StyleBoxFlat:
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color("131a15")
	sb.border_color = border_col
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.set_content_margin_all(10)
	return sb

func _mk_btn(text: String, min_h: int = 42, fsize: int = 15) -> Button:
	var b = Button.new()
	b.text = text
	b.custom_minimum_size.y = min_h
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size", fsize)
	return b

func _init():
	add_theme_stylebox_override("panel", _make_box(Color("3b4a3e")))
	var root = VBoxContainer.new()
	root.add_theme_constant_override("separation", 7)
	add_child(root)

	var head = HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	root.add_child(head)

	icon_view.custom_minimum_size = Vector2(52, 52)
	icon_view.draw.connect(_draw_icon)
	head.add_child(icon_view)

	var head_txt = VBoxContainer.new()
	head_txt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head_txt.add_theme_constant_override("separation", 2)
	head.add_child(head_txt)

	title_lbl.add_theme_font_size_override("font_size", 19)
	title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	head_txt.add_child(title_lbl)

	meta_lbl.add_theme_font_size_override("font_size", 13)
	meta_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	head_txt.add_child(meta_lbl)

	desc_lbl.add_theme_font_size_override("font_size", 14)
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_lbl.custom_minimum_size.y = 48
	root.add_child(desc_lbl)

	eff_lbl.add_theme_font_size_override("font_size", 13)
	eff_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	eff_lbl.add_theme_color_override("font_color", Color("92e37d"))
	root.add_child(eff_lbl)

	msg_lbl.add_theme_font_size_override("font_size", 13)
	msg_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	msg_lbl.add_theme_color_override("font_color", Color("ffd859"))
	msg_lbl.custom_minimum_size.y = 20
	root.add_child(msg_lbl)

	var spacer = Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(spacer)

	use_btn = _mk_btn("Pakai", 42, 16)
	use_btn.pressed.connect(func(): use_requested.emit())
	root.add_child(use_btn)

	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	root.add_child(row)

	move_btn = _mk_btn("Pindah/Gabung", 40, 14)
	move_btn.pressed.connect(func(): move_requested.emit())
	row.add_child(move_btn)

	drop_btn = _mk_btn("Buang 1", 40, 14)
	drop_btn.pressed.connect(func(): drop_requested.emit())
	row.add_child(drop_btn)

	var qlbl = Label.new()
	qlbl.text = "Quick Slot (HUD):"
	qlbl.add_theme_font_size_override("font_size", 13)
	qlbl.add_theme_color_override("font_color", Color("cfd6d0"))
	root.add_child(qlbl)

	var qrow = HBoxContainer.new()
	qrow.add_theme_constant_override("separation", 5)
	root.add_child(qrow)

	for i in Inventory.QUICK_SLOTS:
		var qb = _mk_btn("Q%d" % (i + 1), 46, 12)
		qb.clip_text = true
		qb.pressed.connect(func(): quick_requested.emit(i))
		qrow.add_child(qb)
		quick_btns.append(qb)

func _draw_icon():
	icon_view.draw_rect(Rect2(Vector2.ZERO, icon_view.size), Color(0.08, 0.1, 0.09, 0.95))
	if icon_id != "":
		ItemIcon.draw_icon(icon_view, Rect2(Vector2(4, 4), icon_view.size - Vector2(8, 8)), icon_id)

func update_view(entry, inv: Dictionary, items: Dictionary, move_from: int, note: String):
	msg_lbl.text = note
	var has_item = entry is Dictionary
	if has_item:
		var id = str(entry.id)
		var qty = int(entry.qty)
		var def = ItemDB.def_of(items, id)
		var rc = ItemDB.rarity_color(str(def.rarity))
		icon_id = str(def.icon)
		add_theme_stylebox_override("panel", _make_box(rc))
		title_lbl.text = str(def.name)
		title_lbl.add_theme_color_override("font_color", rc.lightened(0.2))
		meta_lbl.text = "%s • %s • Stak %d/%d • Nilai %d" % [
			ItemDB.rarity_name(str(def.rarity)),
			ItemDB.category_name(str(def.category)),
			qty,
			int(def.stack),
			int(def.value)
		]
		desc_lbl.text = str(def.desc)
		var eff = ItemDB.effect_text(items, id)
		eff_lbl.text = ("Efek: " + eff) if eff != "" else "Tidak bisa dipakai langsung."
		eff_lbl.add_theme_color_override("font_color", Color("92e37d") if eff != "" else Color("98a39b"))
		use_btn.disabled = eff == ""
		use_btn.clip_text = true
		use_btn.text = "Buka Bungkusan" if ItemDB.def_of(items, id).use.has("loot") else "Pakai"
		drop_btn.disabled = false
	else:
		icon_id = ""
		add_theme_stylebox_override("panel", _make_box(Color("3b4a3e")))
		title_lbl.text = "Pilih Item"
		title_lbl.add_theme_color_override("font_color", Color.WHITE)
		meta_lbl.text = "%d/%d slot terisi" % [Inventory.used_slots(inv), inv.get("slots", []).size()]
		desc_lbl.text = "Ketuk kotak item untuk melihat detail, memakai, memindah/menggabung stak, atau memasang ke Quick Slot."
		eff_lbl.text = ""
		use_btn.disabled = true
		use_btn.text = "Pakai"
		drop_btn.disabled = true
	icon_view.queue_redraw()

	if move_from >= 0:
		move_btn.disabled = false
		move_btn.text = "Batal Pindah"
	else:
		move_btn.disabled = not has_item
		move_btn.text = "Pindah/Gabung"

	for i in Inventory.QUICK_SLOTS:
		var qb = quick_btns[i]
		var qid = str(inv.quick[i])
		var qtxt = "-"
		if qid != "":
			var qdef = ItemDB.def_of(items, qid)
			qtxt = "%s(%d)" % [str(qdef.name).left(4), Inventory.count(inv, qid)]
		qb.text = "Q%d
%s" % [i + 1, qtxt]
		var is_here = has_item and qid == str(entry.id)
		var sb = StyleBoxFlat.new()
		sb.bg_color = Color("3a5e2c") if is_here else Color("232e26")
		sb.border_color = Color("ffd859") if is_here else Color("4a5c4e")
		sb.set_border_width_all(2 if is_here else 1)
		sb.set_corner_radius_all(4)
		qb.add_theme_stylebox_override("normal", sb)
		qb.disabled = not has_item and qid == ""
