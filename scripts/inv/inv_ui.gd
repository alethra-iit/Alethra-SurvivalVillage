extends CanvasLayer
# Layar inventory grid sentuh (stack, kategori, deskripsi, rarity, sortir, filter, banding, quick slot, pakai/pasang).
const Inventory = preload("res://scripts/inventory.gd")
const ItemDB = preload("res://scripts/item_db.gd")
const Layout = preload("res://scripts/layout.gd")
const SlotTile = preload("res://scripts/inv/slot_tile.gd")
const InvDetail = preload("res://scripts/inv/inv_detail.gd")

var main
var margin = MarginContainer.new()
var title_lbl = Label.new()
var sort_btn = Button.new()
var filter_btns = {}
var grid = GridContainer.new()
var detail = InvDetail.new()
var cat_filter = "all"
var sort_mode = "slot"
var selected = -1
var move_from = -1
var note = ""

func _ready():
	layer = 9
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	var shade = ColorRect.new()
	shade.color = Color(0.05, 0.08, 0.06, 0.86)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(shade)

	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.add_child(margin)

	var root = VBoxContainer.new()
	root.add_theme_constant_override("separation", 6)
	margin.add_child(root)

	var top = HBoxContainer.new()
	top.add_theme_constant_override("separation", 5)
	root.add_child(top)

	title_lbl.add_theme_font_size_override("font_size", 18)
	title_lbl.custom_minimum_size.x = 88
	title_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	top.add_child(title_lbl)

	for cat in ItemDB.CATEGORIES:
		var fb = Button.new()
		fb.text = ItemDB.category_short(cat)
		fb.custom_minimum_size = Vector2(0, 38)
		fb.focus_mode = Control.FOCUS_NONE
		fb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fb.add_theme_font_size_override("font_size", 12)
		fb.pressed.connect(func(): set_filter(cat))
		top.add_child(fb)
		filter_btns[cat] = fb

	sort_btn.custom_minimum_size = Vector2(118, 38)
	sort_btn.focus_mode = Control.FOCUS_NONE
	sort_btn.add_theme_font_size_override("font_size", 12)
	sort_btn.pressed.connect(cycle_sort)
	top.add_child(sort_btn)

	var char_btn = Button.new()
	char_btn.text = "Karakter"
	char_btn.custom_minimum_size = Vector2(74, 38)
	char_btn.focus_mode = Control.FOCUS_NONE
	char_btn.add_theme_font_size_override("font_size", 12)
	char_btn.pressed.connect(func():
		close(false)
		main.char_ui.open())
	top.add_child(char_btn)

	var close_btn = Button.new()
	close_btn.text = "Tutup"
	close_btn.custom_minimum_size = Vector2(64, 38)
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.add_theme_font_size_override("font_size", 12)
	close_btn.pressed.connect(close)
	top.add_child(close_btn)

	var body = HBoxContainer.new()
	body.add_theme_constant_override("separation", 10)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(body)

	var scroll = ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_stretch_ratio = 1.4
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(scroll)

	grid.columns = Inventory.COLS
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	scroll.add_child(grid)

	detail.custom_minimum_size.x = 270
	detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail.size_flags_vertical = Control.SIZE_EXPAND_FILL
	detail.size_flags_stretch_ratio = 1.0
	detail.use_requested.connect(_on_use)
	detail.equip_requested.connect(_on_equip)
	detail.acc_changed.connect(_on_acc_changed)
	detail.move_requested.connect(_on_move)
	detail.drop_requested.connect(_on_drop)
	detail.quick_requested.connect(_on_quick)
	body.add_child(detail)

	get_viewport().size_changed.connect(_apply_insets)
	_apply_insets()

func _apply_insets():
	var view = get_viewport().get_visible_rect().size
	var ins = Layout.current_insets(view)
	margin.add_theme_constant_override("margin_left", int(ins.x) + 10)
	margin.add_theme_constant_override("margin_top", int(ins.y) + 10)
	margin.add_theme_constant_override("margin_right", int(ins.z) + 10)
	margin.add_theme_constant_override("margin_bottom", int(ins.w) + 10)

func open(initial_note: String = ""):
	if main.menu.visible:
		return
	if main.char_ui and main.char_ui.visible:
		main.char_ui.close(false)
	_apply_insets()
	note = initial_note
	move_from = -1
	visible = true
	main.hud.release()
	get_tree().paused = true
	refresh()

func close(resume: bool = true):
	if not visible:
		return
	visible = false
	move_from = -1
	if resume:
		get_tree().paused = false
	main.hud.queue_redraw()

func go_back():
	if move_from >= 0:
		move_from = -1
		note = "Pemindahan dibatalkan"
		refresh()
	else:
		close()

func set_filter(cat: String):
	cat_filter = cat
	move_from = -1
	note = ""
	refresh()

func cycle_sort():
	var i = Inventory.SORTS.find(sort_mode)
	sort_mode = Inventory.SORTS[(i + 1) % Inventory.SORTS.size()]
	Inventory.sort_inv(Game.s.inventory, Game.items, sort_mode)
	move_from = -1
	selected = -1
	note = "Diurutkan: " + str(Inventory.SORT_NAMES[sort_mode])
	refresh()

func _on_tile(idx: int):
	if move_from >= 0:
		if idx == move_from:
			move_from = -1
			note = "Pemindahan dibatalkan"
		else:
			note = Inventory.swap_or_merge(Game.s.inventory, Game.items, move_from, idx)
			selected = idx
			move_from = -1
	else:
		selected = idx
		note = ""
	refresh()

func _on_use():
	if selected < 0 or selected >= Game.s.inventory.slots.size():
		return
	var e = Game.s.inventory.slots[selected]
	if not e is Dictionary:
		return
	main.use_item(str(e.id), selected)
	note = Game.msg
	refresh()

func _on_equip(target_slot: String):
	if selected < 0 or selected >= Game.s.inventory.slots.size():
		return
	var e = Game.s.inventory.slots[selected]
	if not e is Dictionary:
		return
	var need = ItemDB.equip_slot(Game.items, str(e.id))
	var dest = target_slot if need == "accessory" else need
	Game.equip_item(selected, dest)
	note = Game.msg
	refresh()

func _on_acc_changed(_sk: String):
	refresh()

func _on_move():
	if move_from >= 0:
		move_from = -1
		note = "Pemindahan dibatalkan"
		refresh()
		return
	if selected < 0 or selected >= Game.s.inventory.slots.size():
		return
	if not Game.s.inventory.slots[selected] is Dictionary:
		return
	cat_filter = "all"
	move_from = selected
	note = "Ketuk slot tujuan untuk pindah atau gabung stak"
	refresh()

func _on_drop():
	if selected < 0 or selected >= Game.s.inventory.slots.size():
		return
	var e = Game.s.inventory.slots[selected]
	if not e is Dictionary:
		return
	var label = ItemDB.def_of(Game.items, str(e.id)).name
	if Inventory.remove_at(Game.s.inventory, selected, 1):
		note = "Dibuang 1 %s" % label
		Game.msg = note
	refresh()

func _on_quick(q_idx: int):
	var entry = Game.s.inventory.slots[selected] if selected >= 0 and selected < Game.s.inventory.slots.size() else null
	if entry is Dictionary:
		note = Inventory.toggle_quick(Game.s.inventory, q_idx, str(entry.id))
	else:
		Game.s.inventory.quick[q_idx] = ""
		note = "Quick Slot %d dikosongkan" % (q_idx + 1)
	refresh()

func refresh():
	var inv = Game.s.inventory
	title_lbl.text = "TAS %d/%d" % [Inventory.used_slots(inv), inv.slots.size()]
	sort_btn.text = "Sortir: " + str(Inventory.SORT_NAMES[sort_mode])
	for cat in filter_btns:
		var fb = filter_btns[cat]
		var sb = StyleBoxFlat.new()
		sb.bg_color = Color("3a6e3e") if cat == cat_filter else Color("222c24")
		sb.border_color = Color("ffd859") if cat == cat_filter else Color("45574a")
		sb.set_border_width_all(2 if cat == cat_filter else 1)
		sb.set_corner_radius_all(4)
		fb.add_theme_stylebox_override("normal", sb)

	for c in grid.get_children():
		grid.remove_child(c)
		c.queue_free()

	var indices = Inventory.view_indices(inv, Game.items, cat_filter)
	for idx in indices:
		var e = inv.slots[idx]
		var qn = -1
		if e is Dictionary:
			qn = Inventory.quick_index_of(inv, str(e.id))
		var tile = SlotTile.new()
		tile.set_slot(idx, e, Game.items, qn, idx == selected, idx == move_from)
		tile.pressed.connect(func(): _on_tile(idx))
		grid.add_child(tile)

	var sel_entry = inv.slots[selected] if selected >= 0 and selected < inv.slots.size() else null
	detail.update_view(sel_entry, Game.s, Game.items, move_from, note, selected)
	main.hud.queue_redraw()

func _unhandled_key_input(e):
	if not visible:
		return
	if e.pressed and not e.echo and e.keycode == KEY_I:
		get_viewport().set_input_as_handled()
		close()
