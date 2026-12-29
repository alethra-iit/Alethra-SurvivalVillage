extends CanvasLayer
# Layar Karakter: 9 slot perlengkapan, pratinjau hero, 6 atribut + tombol '+', dan ganti/bandingkan item.
const ItemDB = preload("res://scripts/item_db.gd")
const Equipment = preload("res://scripts/equipment.gd")
const Stats = preload("res://scripts/stats.gd")
const InvCompare = preload("res://scripts/inv/inv_compare.gd")
const Layout = preload("res://scripts/layout.gd")
const PlayerScript = preload("res://scripts/player.gd")
const EquipTile = preload("res://scripts/char/equip_tile.gd")

const LEFT_COL = ["head", "body", "legs", "feet"]
const RIGHT_COL = ["main_hand", "off_hand", "acc_1", "acc_2", "acc_3"]

var main
var margin = MarginContainer.new()
var pts_lbl = Label.new()
var hero_box: Control
var eq_tiles = {}
var stat_rows = {}
var derived_lbl = Label.new()
var detail_title = Label.new()
var detail_meta = Label.new()
var detail_msg = Label.new()
var unequip_btn = Button.new()
var cand_list = VBoxContainer.new()
var selected_slot = "main_hand"
var note = ""

class HeroPreview extends Control:
	func _init():
		custom_minimum_size = Vector2(88, 128)
	func _draw():
		var r = Rect2(Vector2.ZERO, size)
		draw_rect(r, Color("141d17"))
		draw_rect(r.grow(-1), Color("3c4f42"), false, 1.5)
		var ctr = Vector2(size.x * 0.5, size.y * 0.55)
		draw_circle(ctr + Vector2(0, 22), 22, Color(0, 0, 0, 0.28))
		PlayerScript.draw_hero(self, ctr, 1.65, Game.s.equipment, Vector2.DOWN, 0.0, false, false, false)

func _mk_btn(txt: String, w: int, h: int, fs: int) -> Button:
	var b = Button.new()
	b.text = txt
	b.custom_minimum_size = Vector2(w, h)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", fs)
	return b

func _panel_box(bg: Color, border: Color) -> StyleBoxFlat:
	var sb = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.set_content_margin_all(7)
	return sb

func _ready():
	layer = 9
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	var shade = ColorRect.new()
	shade.color = Color(0.05, 0.08, 0.06, 0.88)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(shade)

	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.add_child(margin)

	var root = VBoxContainer.new()
	root.add_theme_constant_override("separation", 6)
	margin.add_child(root)

	var top = HBoxContainer.new()
	top.add_theme_constant_override("separation", 6)
	root.add_child(top)
	var title = Label.new()
	title.text = "KARAKTER"
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", Color("f5efe0"))
	top.add_child(title)
	pts_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pts_lbl.add_theme_font_size_override("font_size", 14)
	top.add_child(pts_lbl)
	var bag_btn = _mk_btn("Buka Tas", 84, 38, 13)
	bag_btn.pressed.connect(func():
		close(false)
		main.inv_ui.open())
	top.add_child(bag_btn)
	var close_btn = _mk_btn("Tutup", 68, 38, 13)
	close_btn.pressed.connect(close)
	top.add_child(close_btn)

	var body = HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 8)
	root.add_child(body)

	# Kiri: 9 slot perlengkapan + pratinjau hero
	var equip_panel = PanelContainer.new()
	equip_panel.add_theme_stylebox_override("panel", _panel_box(Color("111913"), Color("3c5142")))
	body.add_child(equip_panel)
	var eq_row = HBoxContainer.new()
	eq_row.add_theme_constant_override("separation", 5)
	equip_panel.add_child(eq_row)

	var left_col = VBoxContainer.new()
	left_col.add_theme_constant_override("separation", 6)
	left_col.alignment = BoxContainer.ALIGNMENT_CENTER
	eq_row.add_child(left_col)
	for sk in LEFT_COL:
		var tile = EquipTile.new()
		tile.custom_minimum_size = Vector2(64, 66)
		tile.pressed.connect(_on_slot_clicked.bind(sk))
		left_col.add_child(tile)
		eq_tiles[sk] = tile

	var mid_col = VBoxContainer.new()
	mid_col.alignment = BoxContainer.ALIGNMENT_CENTER
	mid_col.add_theme_constant_override("separation", 8)
	eq_row.add_child(mid_col)
	hero_box = HeroPreview.new()
	mid_col.add_child(hero_box)
	var hint_lbl = Label.new()
	hint_lbl.text = "Ketuk slot\nuntuk ganti"
	hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_lbl.add_theme_font_size_override("font_size", 11)
	hint_lbl.add_theme_color_override("font_color", Color("9fb0a4"))
	mid_col.add_child(hint_lbl)

	var right_col = VBoxContainer.new()
	right_col.add_theme_constant_override("separation", 4)
	right_col.alignment = BoxContainer.ALIGNMENT_CENTER
	eq_row.add_child(right_col)
	for sk in RIGHT_COL:
		var tile = EquipTile.new()
		tile.custom_minimum_size = Vector2(64, 55)
		tile.pressed.connect(_on_slot_clicked.bind(sk))
		right_col.add_child(tile)
		eq_tiles[sk] = tile

	# Tengah: 6 atribut + statistik turunan
	var attr_panel = PanelContainer.new()
	attr_panel.custom_minimum_size = Vector2(204, 0)
	attr_panel.add_theme_stylebox_override("panel", _panel_box(Color("111913"), Color("3c5142")))
	body.add_child(attr_panel)
	var attr_box = VBoxContainer.new()
	attr_box.add_theme_constant_override("separation", 4)
	attr_panel.add_child(attr_box)
	var ah = Label.new()
	ah.text = "ATRIBUT"
	ah.add_theme_font_size_override("font_size", 13)
	ah.add_theme_color_override("font_color", Color("b8ceb9"))
	attr_box.add_child(ah)

	for k in Stats.KEYS:
		var row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 3)
		attr_box.add_child(row)
		var nlbl = Label.new()
		nlbl.text = Stats.NAMES[k]
		nlbl.custom_minimum_size = Vector2(34, 0)
		nlbl.add_theme_font_size_override("font_size", 12)
		nlbl.add_theme_color_override("font_color", Color("f5efe0"))
		row.add_child(nlbl)
		var vlbl = Label.new()
		vlbl.custom_minimum_size = Vector2(58, 0)
		vlbl.add_theme_font_size_override("font_size", 12)
		row.add_child(vlbl)
		var hlbl = Label.new()
		hlbl.text = Stats.HINTS[k]
		hlbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hlbl.add_theme_font_size_override("font_size", 9)
		hlbl.add_theme_color_override("font_color", Color("92a598"))
		row.add_child(hlbl)
		var pbtn = _mk_btn("+", 30, 30, 14)
		pbtn.pressed.connect(_on_plus.bind(k))
		row.add_child(pbtn)
		stat_rows[k] = {"val": vlbl, "btn": pbtn}

	attr_box.add_child(HSeparator.new())
	derived_lbl.add_theme_font_size_override("font_size", 11)
	derived_lbl.add_theme_color_override("font_color", Color("d8e3da"))
	derived_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	attr_box.add_child(derived_lbl)

	# Kanan: Detail slot & kandidat dari tas
	var det_panel = PanelContainer.new()
	det_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	det_panel.add_theme_stylebox_override("panel", _panel_box(Color("111913"), Color("3c5142")))
	body.add_child(det_panel)
	var det_box = VBoxContainer.new()
	det_box.add_theme_constant_override("separation", 5)
	det_panel.add_child(det_box)
	detail_title.add_theme_font_size_override("font_size", 14)
	det_box.add_child(detail_title)
	detail_meta.add_theme_font_size_override("font_size", 12)
	detail_meta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_meta.add_theme_color_override("font_color", Color("c9d6cc"))
	det_box.add_child(detail_meta)
	unequip_btn = _mk_btn("Lepas ke Tas", 0, 34, 12)
	unequip_btn.pressed.connect(_on_unequip)
	det_box.add_child(unequip_btn)
	var ch = Label.new()
	ch.text = "Dari tas (ketuk untuk pasang):"
	ch.add_theme_font_size_override("font_size", 11)
	ch.add_theme_color_override("font_color", Color("9cb0a1"))
	det_box.add_child(ch)
	var scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	det_box.add_child(scroll)
	cand_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cand_list.add_theme_constant_override("separation", 5)
	scroll.add_child(cand_list)
	detail_msg.add_theme_font_size_override("font_size", 12)
	detail_msg.add_theme_color_override("font_color", Color("ffd859"))
	detail_msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	det_box.add_child(detail_msg)

	get_viewport().size_changed.connect(_apply_insets)
	_apply_insets()

func _apply_insets():
	var ins = Layout.current_insets(get_viewport().get_visible_rect().size)
	margin.add_theme_constant_override("margin_left", int(ins.x) + 10)
	margin.add_theme_constant_override("margin_top", int(ins.y) + 8)
	margin.add_theme_constant_override("margin_right", int(ins.z) + 10)
	margin.add_theme_constant_override("margin_bottom", int(ins.w) + 8)

func open(initial_note: String = ""):
	if main.menu.visible:
		return
	if main.inv_ui and main.inv_ui.visible:
		main.inv_ui.close(false)
	_apply_insets()
	note = initial_note
	visible = true
	main.hud.release()
	get_tree().paused = true
	refresh()

func close(resume: bool = true):
	if not visible:
		return
	visible = false
	if resume:
		get_tree().paused = false
	main.hud.queue_redraw()

func go_back():
	close()

func _on_slot_clicked(sk: String):
	selected_slot = sk
	note = ""
	refresh()

func _on_plus(k: String):
	Game.spend_stat(k, main.player)
	note = Game.msg
	refresh()

func _on_unequip():
	Game.unequip_slot(selected_slot)
	note = Game.msg
	refresh()

func _on_equip_cand(bag_idx: int):
	Game.equip_item(bag_idx, selected_slot)
	note = Game.msg
	refresh()

func refresh():
	var st = Game.stats()
	var pts = int(Game.s.get("stat_points", 0))
	pts_lbl.text = "Lvl %d  •  Poin Atribut: %d" % [int(Game.s.lvl), pts]
	pts_lbl.add_theme_color_override("font_color", Color("ffd859") if pts > 0 else Color("a3b0a6"))

	for sk in Equipment.SLOTS:
		eq_tiles[sk].setup(sk, Equipment.slot_label(sk), str(Game.s.equipment.get(sk, "")), Game.items, sk == selected_slot)
	hero_box.queue_redraw()

	for k in Stats.KEYS:
		var bval = int(st.bonus[k])
		stat_rows[k].val.text = ("%d (%+d)" % [int(st.total[k]), bval]) if bval != 0 else str(int(st.total[k]))
		stat_rows[k].val.add_theme_color_override("font_color", Color("7ef07a") if bval > 0 else Color("e6efe8"))
		stat_rows[k].btn.disabled = pts <= 0

	derived_lbl.text = (
		"HP %d/%d   ATK %d   DEF %d\n"
		+ "STA %d/%d   Regen %.1f/d\n"
		+ "Lari %.0f   Hindar %.0f STA\n"
		+ "Ayun %.2fd   Jangkau %.0f\n"
		+ "Krit %d%% (x%.2f)   Drop %.0f%%"
	) % [
		int(round(float(Game.s.hp))), int(st.max_hp), int(st.atk), int(st.def),
		int(round(float(main.player.stamina))), int(round(float(st.max_stamina))), float(st.stamina_regen),
		float(st.run_spd), float(st.dodge_cost),
		float(st.swing_cd), float(st.reach),
		int(round(float(st.crit_chance) * 100.0)), float(st.crit_mult), float(st.drop_mult) * 100.0
	]

	var cur_id = str(Game.s.equipment.get(selected_slot, ""))
	if cur_id != "":
		var def = ItemDB.def_of(Game.items, cur_id)
		detail_title.text = "%s: %s" % [Equipment.slot_label(selected_slot), def.name]
		detail_title.add_theme_color_override("font_color", ItemDB.rarity_color(str(def.rarity)))
		var sum = ItemDB.equip_summary(Game.items, cur_id)
		detail_meta.text = "%s • %s" % [ItemDB.rarity_name(str(def.rarity)), sum if sum != "" else def.desc]
		unequip_btn.disabled = false
	else:
		detail_title.text = "%s: (Kosong)" % Equipment.slot_label(selected_slot)
		detail_title.add_theme_color_override("font_color", Color("a9b5ac"))
		detail_meta.text = "Belum ada perlengkapan terpasang di slot ini."
		unequip_btn.disabled = true

	for c in cand_list.get_children():
		cand_list.remove_child(c)
		c.queue_free()
	var idxs = Equipment.bag_indices_for_slot(Game.s.inventory, Game.items, selected_slot)
	if idxs.is_empty():
		var none_l = Label.new()
		none_l.text = "Tidak ada item cocok di tas."
		none_l.add_theme_font_size_override("font_size", 12)
		none_l.add_theme_color_override("font_color", Color("8d9c92"))
		cand_list.add_child(none_l)
	else:
		for bi in idxs:
			var cid = str(Game.s.inventory.slots[bi].id)
			var cdef = ItemDB.def_of(Game.items, cid)
			var row_b = _mk_btn("%s | %s" % [cdef.name, InvCompare.inline_delta(Game.items, cid, cur_id)], 0, 40, 12)
			row_b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			row_b.clip_text = true
			row_b.add_theme_color_override("font_color", InvCompare.inline_color(Game.items, cid, cur_id))
			row_b.pressed.connect(_on_equip_cand.bind(bi))
			cand_list.add_child(row_b)

	detail_msg.text = note
	main.hud.queue_redraw()

func _unhandled_key_input(e):
	if not visible:
		return
	if e.pressed and not e.echo and e.keycode == KEY_U:
		get_viewport().set_input_as_handled()
		close()
