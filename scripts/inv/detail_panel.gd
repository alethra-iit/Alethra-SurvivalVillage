extends PanelContainer
signal use_requested(slot_idx: int); signal split_requested(slot_idx: int); signal move_toggled(slot_idx: int); signal quick_toggled(q_idx: int, item_id: String)
const ItemDB = preload("res://scripts/item_db.gd"); const Inventory = preload("res://scripts/inventory.gd"); const ItemIcon = preload("res://scripts/inv/item_icon.gd"); const Equipment = preload("res://scripts/equipment.gd")
var current_slot: int = -1; var current_id: String = ""
var icon_box = Control.new(); var name_lbl = Label.new(); var meta_lbl = Label.new(); var stack_lbl = Label.new()
var desc_lbl = Label.new(); var effect_lbl = Label.new(); var use_btn = Button.new(); var split_btn = Button.new(); var move_btn = Button.new()
var quick_lbl = Label.new(); var quick_btns = []; var _icon_name = ""; var _icon_col = Color.WHITE; var _icon_border = Color("445648")
func _init() -> void:
	custom_minimum_size = Vector2(316, 270)
	var sb = StyleBoxFlat.new(); sb.bg_color = Color("19241c"); sb.border_color = Color("3c5241"); sb.set_border_width_all(2); sb.set_corner_radius_all(6); sb.set_content_margin_all(10)
	add_theme_stylebox_override("panel", sb)
	var root = VBoxContainer.new(); root.add_theme_constant_override("separation", 6); add_child(root)
	var head = HBoxContainer.new(); head.add_theme_constant_override("separation", 10); root.add_child(head)
	icon_box.custom_minimum_size = Vector2(52, 52); icon_box.draw.connect(_draw_icon); head.add_child(icon_box)
	var info = VBoxContainer.new(); info.size_flags_horizontal = Control.SIZE_EXPAND_FILL; head.add_child(info)
	name_lbl.add_theme_font_size_override("font_size", 18); info.add_child(name_lbl)
	meta_lbl.add_theme_font_size_override("font_size", 12); info.add_child(meta_lbl)
	stack_lbl.add_theme_font_size_override("font_size", 12); stack_lbl.add_theme_color_override("font_color", Color("d0dcd2")); info.add_child(stack_lbl)
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; desc_lbl.custom_minimum_size = Vector2(0, 56); desc_lbl.add_theme_font_size_override("font_size", 13); root.add_child(desc_lbl)
	effect_lbl.add_theme_font_size_override("font_size", 13); root.add_child(effect_lbl)
	var spacer = Control.new(); spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL; root.add_child(spacer)
	var actions = HBoxContainer.new(); actions.add_theme_constant_override("separation", 6); root.add_child(actions)
	for cfg in [[use_btn, "Pakai"], [split_btn, "Bagi"], [move_btn, "Pindah"]]:
		var b: Button = cfg[0]; b.text = cfg[1]; b.focus_mode = Control.FOCUS_NONE; b.custom_minimum_size = Vector2(0, 40); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.add_theme_font_size_override("font_size", 14); actions.add_child(b)
	use_btn.pressed.connect(func(): use_requested.emit(current_slot))
	split_btn.pressed.connect(func(): split_requested.emit(current_slot))
	move_btn.pressed.connect(func(): move_toggled.emit(current_slot))
	quick_lbl.add_theme_font_size_override("font_size", 12); root.add_child(quick_lbl)
	var qrow = HBoxContainer.new(); qrow.add_theme_constant_override("separation", 6); root.add_child(qrow)
	for i in Inventory.QUICK_SLOTS:
		var qb = Button.new(); qb.text = "Q%d" % (i + 1); qb.focus_mode = Control.FOCUS_NONE; qb.custom_minimum_size = Vector2(0, 38); qb.size_flags_horizontal = Control.SIZE_EXPAND_FILL; qb.add_theme_font_size_override("font_size", 14)
		qb.pressed.connect(_emit_quick.bind(i)); quick_btns.append(qb); qrow.add_child(qb)
func _emit_quick(q_idx: int) -> void: quick_toggled.emit(q_idx, current_id)
func _draw_icon() -> void:
	var r = Rect2(Vector2.ZERO, icon_box.size)
	icon_box.draw_rect(r, Color("263429")); icon_box.draw_rect(r.grow(-1.0), _icon_border, false, 2.5)
	if _icon_name != "": ItemIcon.draw(icon_box, icon_box.size * 0.5, 16.0, _icon_name, _icon_col)
func show_empty() -> void:
	current_slot = -1; current_id = ""; _icon_name = ""; _icon_border = Color("445648"); icon_box.queue_redraw()
	name_lbl.text = "Pilih item"; meta_lbl.text = ""; stack_lbl.text = ""; effect_lbl.text = ""
	desc_lbl.text = "Ketuk salah satu kotak di kiri untuk melihat deskripsi, memakai, membagi, atau memindahkan item."
	use_btn.disabled = true; split_btn.disabled = true; move_btn.disabled = true; move_btn.text = "Pindah"; quick_lbl.text = "Quick Slot:"
	for i in quick_btns.size(): quick_btns[i].text = "Q%d" % (i + 1); quick_btns[i].disabled = true
func show_item(slot_idx: int, bag: Array, quick: Array, db: Dictionary, is_moving: bool) -> void:
	if slot_idx < 0 or slot_idx >= bag.size() or Inventory.slot_empty(bag[slot_idx]): show_empty(); return
	current_slot = slot_idx; current_id = Inventory.slot_id(bag[slot_idx])
	var qty = Inventory.slot_qty(bag[slot_idx]); var cap = ItemDB.max_stack(db, current_id); var total = Inventory.count(bag, current_id)
	var rar = ItemDB.rarity_of(db, current_id); var cat = ItemDB.category_of(db, current_id); var rcol = ItemDB.rarity_color(db, current_id)
	_icon_name = ItemDB.icon_of(db, current_id); _icon_col = ItemDB.color_of(db, current_id); _icon_border = rcol; icon_box.queue_redraw()
	name_lbl.text = Equipment.item_name(bag[slot_idx], db)
	meta_lbl.text = "%s  •  %s" % [ItemDB.rarity_label(rar), ItemDB.category_label(cat)]; meta_lbl.add_theme_color_override("font_color", rcol)
	stack_lbl.text = "Tumpukan: %d/%d  (Total: %d)" % [qty, cap, total]; desc_lbl.text = ItemDB.desc_of(db, current_id)
	var eff = ItemDB.effect_text(db, current_id)
	if eff != "":
		effect_lbl.text = "Efek: " + eff
	elif ItemDB.category_of(db, current_id) == "equipment":
		effect_lbl.text = "Pasang melalui layar Character."
	else:
		effect_lbl.text = "Tidak dipakai langsung"
	var usable = ItemDB.is_usable(db, current_id)
	use_btn.disabled = not usable; split_btn.disabled = qty < 2 or Inventory.used_slots(bag) >= Game.inventory_capacity()
	move_btn.disabled = false; move_btn.text = "Batal" if is_moving else "Pindah"
	quick_lbl.text = "Quick Slot (ketuk ulang untuk lepas):" if usable else "Quick Slot (khusus item konsumsi):"
	for i in quick_btns.size():
		var active = str(quick[i]) == current_id
		quick_btns[i].text = "[Q%d]" % (i + 1) if active else "Q%d" % (i + 1); quick_btns[i].disabled = not usable
