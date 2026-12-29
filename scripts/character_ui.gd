extends CanvasLayer

const Equipment = preload("res://scripts/equipment.gd")
const Attributes = preload("res://scripts/attributes.gd")
const Inventory = preload("res://scripts/inventory.gd")
const ItemDB = preload("res://scripts/item_db.gd")
const CharacterLayout = preload("res://scripts/character_layout.gd")

var main
var selected_slot: String = "main_hand"
var selected_item_index: int = -1
var shade = ColorRect.new()
var margin = MarginContainer.new()
var header_label = Label.new()
var summary_label = Label.new()
var close_button = Button.new()
var slot_list = VBoxContainer.new()
var item_list = VBoxContainer.new()
var item_title = Label.new()
var detail_label = Label.new()
var compare_label = Label.new()
var equip_button = Button.new()
var unequip_button = Button.new()
var points_label = Label.new()
var attribute_rows = {}
var slot_buttons = {}

func _ready() -> void:
	layer = 11
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	CharacterLayout.build(self)

func open() -> void:
	if main.menu.visible: return
	if main.inv_ui.visible: main.inv_ui.close()
	CharacterLayout.apply_insets(self)
	selected_slot = "main_hand"
	selected_item_index = -1
	visible = true
	main.hud.release()
	get_tree().paused = true
	refresh()

func close() -> void:
	if not visible: return
	visible = false
	get_tree().paused = false
	main.hud.queue_redraw()

func _select_slot(slot_id: String) -> void:
	selected_slot = slot_id
	selected_item_index = -1
	refresh()

func _select_item(index: int) -> void:
	selected_item_index = index
	refresh()

func _selected_instance() -> Dictionary:
	if selected_item_index < 0 or selected_item_index >= Game.s.bag.size(): return {}
	var raw = Game.s.bag[selected_item_index]
	if Inventory.slot_empty(raw): return {}
	return raw.duplicate(true)

func _current_instance() -> Dictionary:
	var current = Game.s.equipment.get(selected_slot, {})
	return current.duplicate(true) if current is Dictionary else {}

func _refresh_slots() -> void:
	for slot in Equipment.SLOT_DEFS:
		var id = str(slot.id)
		var instance = Game.s.equipment.get(id, {})
		slot_buttons[id].text = "%s: %s" % [slot.name, Equipment.item_name(instance, Game.items)]
		slot_buttons[id].modulate = Color("ffe29a") if id == selected_slot else Color.WHITE

func _refresh_items() -> void:
	for child in item_list.get_children():
		item_list.remove_child(child)
		child.queue_free()
	var count = 0
	for i in Game.s.bag.size():
		var instance = Game.s.bag[i]
		var id = Inventory.slot_id(instance)
		if id == "" or not Equipment.fits(selected_slot, id, Game.items):
			continue
		count += 1
		var button = Button.new()
		button.text = Equipment.item_name(instance, Game.items)
		button.custom_minimum_size = Vector2(0, 40)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.focus_mode = Control.FOCUS_NONE
		button.add_theme_font_size_override("font_size", 13)
		button.modulate = Color("ffe29a") if i == selected_item_index else ItemDB.rarity_color(Game.items, id)
		button.pressed.connect(_select_item.bind(i))
		item_list.add_child(button)
	if count == 0:
		var empty = Label.new()
		empty.text = "Tidak ada item untuk slot ini."
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty.add_theme_font_size_override("font_size", 12)
		item_list.add_child(empty)

func _refresh_details() -> void:
	var current = _current_instance()
	var selected = _selected_instance()
	var selected_valid = not selected.is_empty() and Equipment.fits(selected_slot, str(selected.id), Game.items)
	var current_stats = Equipment.item_stats(current, Game.items)
	if selected_valid:
		item_title.text = Equipment.item_name(selected, Game.items)
		detail_label.text = ItemDB.desc_of(Game.items, str(selected.id))
		var candidate_stats = Equipment.item_stats(selected, Game.items)
		var lines = []
		for key in Equipment.STAT_KEYS:
			var delta = float(candidate_stats.get(key, 0.0)) - float(current_stats.get(key, 0.0))
			if not is_zero_approx(delta):
				lines.append(Equipment.stat_text(key, delta, true))
		compare_label.text = "Perubahan dibanding item terpasang:\n" + (", ".join(lines) if not lines.is_empty() else "Tidak ada perubahan atribut.")
	else:
		item_title.text = "%s — %s" % [Equipment.slot_label(selected_slot), Equipment.item_name(current, Game.items)]
		detail_label.text = "Pilih item yang sesuai dari daftar di tengah untuk membandingkan statistik sebelum dipasang."
		var lines = Equipment.stat_lines(current, Game.items)
		compare_label.text = "Statistik saat ini:\n" + (", ".join(lines) if not lines.is_empty() else "Belum ada bonus perlengkapan.")
	equip_button.disabled = not selected_valid
	unequip_button.disabled = current.is_empty() or Inventory.free_slots(Game.s.bag) <= 0

func _refresh_attributes() -> void:
	var points = int(Game.s.get("attribute_points", 0))
	points_label.text = "Poin tersedia: %d" % points
	for def in Attributes.DEFINITIONS:
		var id = str(def.id)
		var value = Game.attribute_value(id)
		var row = attribute_rows[id]
		var effects = {"strength":"+2 ATK/poin", "vitality":"+8 HP/poin", "agility":"+2,5% speed/poin", "endurance":"+5 stamina, +0,5 regen/poin", "intelligence":"+3% XP/poin", "luck":"+1% kritis/poin"}
		row.label.text = "%s (%s): %d  ·  %s" % [def.name, def.short, value, effects[id]]
		row.button.disabled = points <= 0
		row.button.tooltip_text = str(def.desc)

func refresh() -> void:
	var xp_need = int(Game.s.lvl) * 50
	summary_label.text = "Lv %d  XP %d/%d   ATK %d   DEF %.0f   HP %d/%d" % [Game.s.lvl, Game.s.xp, xp_need, Game.atk(), Game.defense(), roundi(float(Game.s.hp)), Game.max_hp()]
	_refresh_slots()
	_refresh_items()
	_refresh_details()
	_refresh_attributes()

func _equip_selected() -> void:
	var instance = _selected_instance()
	if instance.is_empty() or not Equipment.fits(selected_slot, str(instance.id), Game.items): return
	var previous = _current_instance()
	Inventory.remove_at(Game.s.bag, selected_item_index, 1)
	Game.s.equipment[selected_slot] = instance
	if not previous.is_empty():
		Inventory.add_instance(Game.s.bag, Game.items, previous, false)
	Game.s.hp = minf(float(Game.s.hp), float(Game.max_hp()))
	main.player.stamina = minf(main.player.stamina, Game.max_stamina())
	Game.msg = "%s dipasang" % Equipment.item_name(instance, Game.items)
	selected_item_index = -1
	refresh()
	main.hud.queue_redraw()

func _unequip_selected() -> void:
	var current = _current_instance()
	if current.is_empty(): return
	if Inventory.add_instance(Game.s.bag, Game.items, current, false) <= 0:
		Game.msg = "Tas penuh. Kosongkan satu slot terlebih dahulu."
		refresh()
		return
	Game.s.equipment[selected_slot] = {}
	Game.s.hp = minf(float(Game.s.hp), float(Game.max_hp()))
	main.player.stamina = minf(main.player.stamina, Game.max_stamina())
	Game.msg = "%s dilepas" % Equipment.item_name(current, Game.items)
	refresh()
	main.hud.queue_redraw()

func _spend_attribute(id: String) -> void:
	if Game.spend_attribute(id, main.player):
		refresh()
		main.hud.queue_redraw()
