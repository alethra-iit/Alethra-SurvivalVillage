extends CanvasLayer
const ItemDB = preload("res://scripts/item_db.gd"); const Inventory = preload("res://scripts/inventory.gd"); const Layout = preload("res://scripts/layout.gd")
const SlotCell = preload("res://scripts/inv/slot_cell.gd"); const DetailPanel = preload("res://scripts/inv/detail_panel.gd"); const QuickBar = preload("res://scripts/inv/quick_bar.gd")
var main; var current_filter: String = "all"; var sort_mode: String = "category"; var selected_slot: int = -1; var move_from: int = -1; var status_text: String = ""
var shade = ColorRect.new(); var margin = MarginContainer.new(); var title_lbl = Label.new(); var sort_btn = Button.new(); var close_btn = Button.new()
var filter_btns = {}; var move_hint_lbl = Label.new(); var grid = GridContainer.new(); var empty_lbl = Label.new(); var detail = DetailPanel.new(); var quick_bar = QuickBar.new(); var grid_cells = []
func _ready() -> void:
	layer = 9; process_mode = Node.PROCESS_MODE_ALWAYS; visible = false
	shade.set_anchors_preset(Control.PRESET_FULL_RECT); shade.color = Color(0, 0, 0, 0.72); add_child(shade)
	margin.set_anchors_preset(Control.PRESET_FULL_RECT); shade.add_child(margin)
	var panel = PanelContainer.new(); var psb = StyleBoxFlat.new(); psb.bg_color = Color("162119"); psb.border_color = Color("46614d"); psb.set_border_width_all(2); psb.set_corner_radius_all(8); psb.set_content_margin_all(12)
	panel.add_theme_stylebox_override("panel", psb); margin.add_child(panel)
	var root = VBoxContainer.new(); root.add_theme_constant_override("separation", 6); panel.add_child(root)
	_build_header(root); _build_filters(root); _build_body(root)
	quick_bar.slot_tapped.connect(_on_quick_bar_tap); root.add_child(quick_bar)
func _build_header(root: VBoxContainer) -> void:
	var hdr = HBoxContainer.new(); hdr.add_theme_constant_override("separation", 8); root.add_child(hdr)
	title_lbl.add_theme_font_size_override("font_size", 22); title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL; hdr.add_child(title_lbl)
	sort_btn.focus_mode = Control.FOCUS_NONE; sort_btn.custom_minimum_size = Vector2(180, 40); sort_btn.add_theme_font_size_override("font_size", 15); sort_btn.pressed.connect(cycle_sort); hdr.add_child(sort_btn)
	close_btn.text = "Tutup"; close_btn.focus_mode = Control.FOCUS_NONE; close_btn.custom_minimum_size = Vector2(100, 40); close_btn.add_theme_font_size_override("font_size", 15); close_btn.pressed.connect(close); hdr.add_child(close_btn)
func _build_filters(root: VBoxContainer) -> void:
	var frow = HBoxContainer.new(); frow.add_theme_constant_override("separation", 6); root.add_child(frow)
	for cat in ItemDB.CATEGORIES:
		var cid: String = cat[0]; var b = Button.new(); b.text = cat[1]; b.focus_mode = Control.FOCUS_NONE; b.custom_minimum_size = Vector2(96, 36); b.add_theme_font_size_override("font_size", 14)
		b.pressed.connect(set_filter.bind(cid)); filter_btns[cid] = b; frow.add_child(b)
	move_hint_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL; move_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; move_hint_lbl.add_theme_font_size_override("font_size", 13); move_hint_lbl.add_theme_color_override("font_color", Color("ffe066")); frow.add_child(move_hint_lbl)
func _build_body(root: VBoxContainer) -> void:
	var body = HBoxContainer.new(); body.size_flags_vertical = Control.SIZE_EXPAND_FILL; body.add_theme_constant_override("separation", 12); root.add_child(body)
	var left_col = VBoxContainer.new(); left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL; body.add_child(left_col)
	var scroll = ScrollContainer.new(); scroll.custom_minimum_size = Vector2(416, 270); scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL; scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; left_col.add_child(scroll)
	grid.columns = Inventory.COLS; grid.add_theme_constant_override("h_separation", 6); grid.add_theme_constant_override("v_separation", 6); scroll.add_child(grid)
	empty_lbl.text = "Tidak ada item pada kategori ini."; empty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; empty_lbl.add_theme_font_size_override("font_size", 14); left_col.add_child(empty_lbl)
	detail.use_requested.connect(_on_use); detail.split_requested.connect(_on_split); detail.move_toggled.connect(_on_move_toggle); detail.quick_toggled.connect(_on_quick_toggle); body.add_child(detail)
func _apply_insets() -> void:
	var v = get_viewport().get_visible_rect().size; var ins = Layout.current_insets(v)
	margin.add_theme_constant_override("margin_left", int(ins.x) + 14); margin.add_theme_constant_override("margin_top", int(ins.y) + 10)
	margin.add_theme_constant_override("margin_right", int(ins.z) + 14); margin.add_theme_constant_override("margin_bottom", int(ins.w) + 10)
func open() -> void:
	if main.menu.visible: return
	_apply_insets(); move_from = -1; status_text = ""; visible = true; main.hud.release(); get_tree().paused = true; refresh()
func close() -> void:
	if not visible: return
	move_from = -1; visible = false; get_tree().paused = false; main.hud.queue_redraw()
func toggle() -> void:
	if visible: close()
	else: open()
func set_filter(cat: String) -> void: current_filter = cat; move_from = -1; status_text = ""; refresh()
func cycle_sort() -> void:
	sort_mode = Inventory.next_sort(sort_mode); Inventory.compact_and_sort(Game.s.bag, Game.items, sort_mode)
	move_from = -1; selected_slot = -1; status_text = "Diurutkan: " + Inventory.sort_label(sort_mode); refresh()
func _on_cell_tap(idx: int) -> void:
	if move_from >= 0:
		if move_from == idx: move_from = -1; status_text = "Pindah dibatalkan"
		else:
			var res = Inventory.swap_or_merge(Game.s.bag, Game.items, move_from, idx)
			status_text = "Tumpukan digabung" if res == "merged" else "Slot ditukar"; selected_slot = idx; move_from = -1
	else: selected_slot = idx; status_text = ""
	refresh()
func _on_use(idx: int) -> void:
	if idx < 0 or idx >= Game.s.bag.size(): return
	var id = Inventory.slot_id(Game.s.bag[idx])
	if id == "": return
	Game.use_item(id, idx, main.player); status_text = Game.msg; refresh(); main.hud.queue_redraw()
func _on_split(idx: int) -> void:
	var dest = Inventory.split_stack(Game.s.bag, idx)
	status_text = ("Tumpukan dibagi ke slot %d" % (dest + 1)) if dest >= 0 else "Tidak bisa dibagi (tas penuh)"; refresh()
func _on_move_toggle(idx: int) -> void:
	if move_from == idx: move_from = -1; status_text = "Pindah dibatalkan"
	elif idx >= 0 and not Inventory.slot_empty(Game.s.bag[idx]): move_from = idx; status_text = "Ketuk slot tujuan"
	refresh()
func _on_quick_toggle(q_idx: int, id: String) -> void:
	if id == "" or not ItemDB.is_usable(Game.items, id): return
	if str(Game.s.quick[q_idx]) == id: Inventory.clear_quick(Game.s.quick, q_idx); status_text = "Q%d dikosongkan" % (q_idx + 1)
	else: Inventory.assign_quick(Game.s.quick, q_idx, id); status_text = "Q%d = %s" % [q_idx + 1, ItemDB.name_of(Game.items, id)]
	refresh(); main.hud.queue_redraw()
func _on_quick_bar_tap(q_idx: int) -> void:
	var id = str(Game.s.quick[q_idx])
	if id == "": status_text = "Q%d kosong: pilih konsumsi lalu ketuk Q%d" % [q_idx + 1, q_idx + 1]; refresh(); return
	var found = Inventory.find_first(Game.s.bag, id)
	if found < 0: status_text = "Stok %s habis" % ItemDB.name_of(Game.items, id)
	else: current_filter = "all"; selected_slot = found; move_from = -1; status_text = ""
	refresh()
func refresh() -> void:
	var bag = Game.s.bag; var quick = Game.s.quick
	if selected_slot >= bag.size() or (selected_slot >= 0 and Inventory.slot_empty(bag[selected_slot])): selected_slot = -1
	if selected_slot >= 0 and current_filter != "all" and ItemDB.category_of(Game.items, Inventory.slot_id(bag[selected_slot])) != current_filter: selected_slot = -1
	if move_from >= bag.size() or (move_from >= 0 and Inventory.slot_empty(bag[move_from])): move_from = -1
	title_lbl.text = "TAS (%d/%d)" % [Inventory.used_slots(bag), Game.inventory_capacity()]; sort_btn.text = "Sortir: " + Inventory.sort_label(sort_mode)
	for cid in filter_btns: filter_btns[cid].modulate = Color("ffe066") if cid == current_filter else Color.WHITE
	move_hint_lbl.text = "Mode Pindah: ketuk slot tujuan" if move_from >= 0 else status_text
	for c in grid.get_children(): grid.remove_child(c); c.queue_free()
	grid_cells = []
	var indices = Inventory.filtered_indices(bag, Game.items, current_filter); empty_lbl.visible = indices.is_empty()
	for idx in indices:
		var cell = SlotCell.new(); var id = Inventory.slot_id(bag[idx])
		var qnum = Inventory.quick_index_of(quick, id) + 1 if id != "" else 0
		cell.setup(idx, id, Inventory.slot_qty(bag[idx]), qnum, idx == selected_slot, idx == move_from, Game.items)
		cell.pressed.connect(_on_cell_tap.bind(idx)); grid.add_child(cell); grid_cells.append(cell)
	if selected_slot >= 0: detail.show_item(selected_slot, bag, quick, Game.items, move_from == selected_slot)
	else: detail.show_empty()
	quick_bar.refresh(bag, quick, Game.items)
func _unhandled_key_input(e: InputEvent) -> void:
	if visible and e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_I: get_viewport().set_input_as_handled(); close()
