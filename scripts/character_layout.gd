extends RefCounted

const Equipment = preload("res://scripts/equipment.gd")
const Attributes = preload("res://scripts/attributes.gd")
const Layout = preload("res://scripts/layout.gd")

static func build(ui) -> void:
	ui.shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.shade.color = Color(0.025, 0.045, 0.03, 0.94)
	ui.add_child(ui.shade)

	ui.margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.shade.add_child(ui.margin)

	var panel = PanelContainer.new()
	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = Color("17251b")
	panel_style.border_color = Color("59765b")
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(8)
	panel_style.set_content_margin_all(10)
	panel.add_theme_stylebox_override("panel", panel_style)
	ui.margin.add_child(panel)

	var root = VBoxContainer.new()
	root.add_theme_constant_override("separation", 8)
	panel.add_child(root)

	var header = HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	root.add_child(header)
	ui.header_label.text = "CHARACTER"
	ui.header_label.add_theme_font_size_override("font_size", 24)
	header.add_child(ui.header_label)
	ui.summary_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ui.summary_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ui.summary_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ui.summary_label.add_theme_font_size_override("font_size", 14)
	header.add_child(ui.summary_label)
	ui.close_button.text = "Tutup"
	ui.close_button.custom_minimum_size = Vector2(90, 38)
	ui.close_button.focus_mode = Control.FOCUS_NONE
	ui.close_button.pressed.connect(ui.close)
	header.add_child(ui.close_button)

	var body = HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 10)
	root.add_child(body)
	_build_slots(ui, body)
	_build_item_list(ui, body)
	_build_details_and_attributes(ui, body)

static func _make_panel(parent: Control, width: float = 0.0) -> VBoxContainer:
	var panel = PanelContainer.new()
	if width > 0.0:
		panel.custom_minimum_size.x = width
	else:
		panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var style = StyleBoxFlat.new()
	style.bg_color = Color("203126")
	style.border_color = Color("415b46")
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	style.set_content_margin_all(8)
	panel.add_theme_stylebox_override("panel", style)
	parent.add_child(panel)

	var content = VBoxContainer.new()
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 5)
	panel.add_child(content)
	return content

static func _section_label(parent: Control, value: String) -> void:
	var label = Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", 16)
	label.add_theme_color_override("font_color", Color("ffe29a"))
	parent.add_child(label)

static func _build_slots(ui, parent: Control) -> void:
	var content = _make_panel(parent, 214.0)
	_section_label(content, "Equipment Slots")
	var scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	content.add_child(scroll)
	ui.slot_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ui.slot_list.add_theme_constant_override("separation", 5)
	scroll.add_child(ui.slot_list)
	for slot in Equipment.SLOT_DEFS:
		var button = Button.new()
		button.custom_minimum_size = Vector2(188, 39)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.focus_mode = Control.FOCUS_NONE
		button.add_theme_font_size_override("font_size", 13)
		button.pressed.connect(ui._select_slot.bind(str(slot.id)))
		ui.slot_buttons[slot.id] = button
		ui.slot_list.add_child(button)

static func _build_item_list(ui, parent: Control) -> void:
	var content = _make_panel(parent, 228.0)
	_section_label(content, "Item di Tas")
	var hint = Label.new()
	hint.text = "Pilih slot, lalu pilih item yang cocok."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", 11)
	content.add_child(hint)
	var scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	content.add_child(scroll)
	ui.item_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ui.item_list.add_theme_constant_override("separation", 4)
	scroll.add_child(ui.item_list)

static func _build_details_and_attributes(ui, parent: Control) -> void:
	var content = _make_panel(parent)
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_section_label(content, "Perbandingan Item")
	ui.item_title.add_theme_font_size_override("font_size", 18)
	ui.item_title.add_theme_color_override("font_color", Color("f4e3bd"))
	content.add_child(ui.item_title)
	ui.detail_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ui.detail_label.custom_minimum_size.y = 42
	ui.detail_label.add_theme_font_size_override("font_size", 12)
	content.add_child(ui.detail_label)
	ui.compare_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ui.compare_label.custom_minimum_size.y = 56
	ui.compare_label.add_theme_font_size_override("font_size", 13)
	ui.compare_label.add_theme_color_override("font_color", Color("bce6c1"))
	content.add_child(ui.compare_label)

	var action_row = HBoxContainer.new()
	action_row.add_theme_constant_override("separation", 8)
	content.add_child(action_row)
	for pair in [[ui.equip_button, "Pasang"], [ui.unequip_button, "Lepas"]]:
		var button: Button = pair[0]
		button.text = pair[1]
		button.custom_minimum_size = Vector2(95, 38)
		button.focus_mode = Control.FOCUS_NONE
		button.add_theme_font_size_override("font_size", 14)
		action_row.add_child(button)
	ui.equip_button.pressed.connect(ui._equip_selected)
	ui.unequip_button.pressed.connect(ui._unequip_selected)

	content.add_child(HSeparator.new())
	var attr_header = HBoxContainer.new()
	content.add_child(attr_header)
	var attr_title = Label.new()
	attr_title.text = "Atribut"
	attr_title.add_theme_font_size_override("font_size", 17)
	attr_header.add_child(attr_title)
	ui.points_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ui.points_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ui.points_label.add_theme_color_override("font_color", Color("ffe066"))
	ui.points_label.add_theme_font_size_override("font_size", 14)
	attr_header.add_child(ui.points_label)

	var attr_scroll = ScrollContainer.new()
	attr_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	attr_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	content.add_child(attr_scroll)
	var attr_box = VBoxContainer.new()
	attr_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	attr_box.add_theme_constant_override("separation", 3)
	attr_scroll.add_child(attr_box)
	for def in Attributes.DEFINITIONS:
		var row = HBoxContainer.new()
		row.custom_minimum_size.y = 34
		row.add_theme_constant_override("separation", 5)
		attr_box.add_child(row)
		var label = Label.new()
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size", 12)
		label.tooltip_text = str(def.desc)
		row.add_child(label)
		var add_button = Button.new()
		add_button.text = "+"
		add_button.custom_minimum_size = Vector2(38, 30)
		add_button.focus_mode = Control.FOCUS_NONE
		add_button.pressed.connect(ui._spend_attribute.bind(str(def.id)))
		row.add_child(add_button)
		ui.attribute_rows[def.id] = {"label": label, "button": add_button}

static func apply_insets(ui) -> void:
	var view = ui.get_viewport().get_visible_rect().size
	var ins = Layout.current_insets(view)
	ui.margin.add_theme_constant_override("margin_left", int(ins.x) + 10)
	ui.margin.add_theme_constant_override("margin_top", int(ins.y) + 8)
	ui.margin.add_theme_constant_override("margin_right", int(ins.z) + 10)
	ui.margin.add_theme_constant_override("margin_bottom", int(ins.w) + 8)
