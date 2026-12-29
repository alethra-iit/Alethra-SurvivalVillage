extends CanvasLayer

var main
var shade := ColorRect.new()
var panel := PanelContainer.new()
var list := VBoxContainer.new()
var status := Label.new()
var station_label := Label.new()
var close_button := Button.new()

func _ready() -> void:
	layer = 12
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.01, 0.025, 0.015, 0.94)
	add_child(shade)
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_bottom", 18)
	shade.add_child(margin)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_child(panel)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 8)
	panel.add_child(root)
	var header := HBoxContainer.new()
	root.add_child(header)
	var title := Label.new(); title.text = "CRAFTING"; title.add_theme_font_size_override("font_size", 25)
	header.add_child(title)
	station_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	station_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	header.add_child(station_label)
	close_button.text = "Tutup"; close_button.custom_minimum_size = Vector2(90, 38)
	close_button.pressed.connect(close); header.add_child(close_button)
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(status)
	var farm_row := HBoxContainer.new()
	farm_row.add_theme_constant_override("separation", 5)
	root.add_child(farm_row)
	for crop_id in ["wheat", "carrot", "potato", "tomato", "corn"]:
		var crop_button := Button.new()
		crop_button.text = str(Game.farming_data().crops[crop_id].name)
		crop_button.custom_minimum_size = Vector2(105, 38)
		crop_button.pressed.connect(_select_seed.bind(crop_id))
		farm_row.add_child(crop_button)
	var fertilizer_button := Button.new()
	fertilizer_button.text = "Pupuk petak terdekat"
	fertilizer_button.custom_minimum_size = Vector2(170, 38)
	fertilizer_button.pressed.connect(_fertilize)
	farm_row.add_child(fertilizer_button)
	var scroll := ScrollContainer.new(); scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(scroll)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 6)
	scroll.add_child(list)

func open() -> void:
	if main.menu.visible: return
	if main.inv_ui.visible: main.inv_ui.close()
	if main.character_ui.visible: main.character_ui.close()
	visible = true
	main.hud.release()
	get_tree().paused = true
	refresh()

func close() -> void:
	if not visible: return
	visible = false
	get_tree().paused = false
	main.hud.queue_redraw()

func refresh() -> void:
	for child in list.get_children(): list.remove_child(child); child.queue_free()
	var workbench := Game.has_station("workbench")
	var blacksmith := Game.has_station("blacksmith")
	station_label.text = "Workbench: %s   Blacksmith: %s" % ["Siap" if workbench else "Belum ada", "Siap" if blacksmith else "Belum ada"]
	var ids = Game.recipes.keys(); ids.sort()
	for recipe_id in ids:
		var recipe: Dictionary = Game.recipes[recipe_id]
		if recipe_id == "repair": continue
		var station = str(recipe.get("station", ""))
		var cost: Dictionary = recipe.get("cost", {})
		var parts := []
		var enough := true
		for item_id in cost:
			var have = Game.count(str(item_id)); var need = int(cost[item_id])
			if have < need: enough = false
			parts.append("%s %d/%d" % [Game.items.get(item_id, {}).get("name", item_id), have, need])
		var station_ok = Game.has_station(station)
		var result_id = str(recipe.get("result", recipe_id))
		var label = "%s  ·  %s  ·  %s" % [Game.items.get(result_id, {}).get("name", result_id), " + ".join(parts), station.capitalize() if station != "" else "Tanpa stasiun"]
		var button := Button.new()
		button.text = label
		button.custom_minimum_size = Vector2(0, 46)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.disabled = not station_ok or not enough
		button.pressed.connect(_craft.bind(str(recipe_id)))
		list.add_child(button)
	status.text = Game.msg + "\nPilih resep yang aktif. Kapak untuk pohon, beliung untuk batu/bijih."

func _select_seed(crop_id: String) -> void:
	Game.plant_seed(crop_id)
	refresh()
	main.hud.queue_redraw()

func _fertilize() -> void:
	Game.fertilize_nearest(main.player.position)
	refresh()
	main.hud.queue_redraw()

func _craft(recipe_id: String) -> void:
	Game.craft_recipe(recipe_id)
	refresh()
	main.hud.queue_redraw()
