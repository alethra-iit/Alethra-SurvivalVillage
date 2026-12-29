extends Control
const BuildingSystem = preload("res://scripts/building_system.gd")
var main
var panel: PanelContainer
var list: VBoxContainer
var status: Label

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()
	visible = false

func _build_ui() -> void:
	var shade := ColorRect.new(); shade.set_anchors_preset(Control.PRESET_FULL_RECT); shade.color = Color(0,0,0,0.72); add_child(shade)
	panel = PanelContainer.new(); panel.set_anchors_preset(Control.PRESET_CENTER); panel.position = Vector2(-300,-225); panel.size = Vector2(600,450); add_child(panel)
	var root := VBoxContainer.new(); root.add_theme_constant_override("separation",7); panel.add_child(root)
	var header := HBoxContainer.new(); root.add_child(header)
	var title := Label.new(); title.text = "KONSTRUKSI DESA"; title.add_theme_font_size_override("font_size",23); header.add_child(title)
	var close := Button.new(); close.text = "Tutup"; close.pressed.connect(close_menu); header.add_child(close)
	status = Label.new(); status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; root.add_child(status)
	var scroll := ScrollContainer.new(); scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL; root.add_child(scroll)
	list = VBoxContainer.new(); list.size_flags_horizontal = Control.SIZE_EXPAND_FILL; scroll.add_child(list)
	var actions := HBoxContainer.new(); root.add_child(actions)
	var rotate := Button.new(); rotate.text = "Putar 90°"; rotate.pressed.connect(_rotate); actions.add_child(rotate)
	var cancel := Button.new(); cancel.text = "Batal Mode"; cancel.pressed.connect(_cancel); actions.add_child(cancel)
	var upgrade_btn := Button.new(); upgrade_btn.text = "Upgrade terdekat"; upgrade_btn.pressed.connect(_upgrade); actions.add_child(upgrade_btn)
	var demolish_btn := Button.new(); demolish_btn.text = "Bongkar terdekat"; demolish_btn.pressed.connect(_demolish); actions.add_child(demolish_btn)

func open_menu() -> void:
	visible = true
	main.hud.release()
	refresh()

func close_menu() -> void:
	visible = false
	main.hud.queue_redraw()

func refresh() -> void:
	for child in list.get_children(): child.queue_free()
	var ids := Game.buildings.keys(); ids.sort()
	for id in ids:
		var def: Dictionary = Game.buildings[id]
		var cost_text := []
		for item in def.get("cost", {}): cost_text.append("%s %d" % [Game.items.get(item, {}).get("name", item), int(def.cost[item])])
		var b := Button.new()
		b.text = "%s — %s — %ds" % [str(id).capitalize(), ", ".join(cost_text), int(def.get("build_time", 0))]
		b.custom_minimum_size.y = 38; b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(_select.bind(str(id))); list.add_child(b)
	status.text = "Gudang: +%d slot | Kapasitas aktif: %d | Mode: %s" % [Game.warehouse_slots(), Game.inventory_capacity(), main.world.selected_kind]

func _select(id: String) -> void:
	main.world.selected_kind = id
	main.world.build = main.world.KINDS.find(id)
	Game.msg = "Ghost %s aktif. Geser ke lokasi lalu tekan AKSI." % id.capitalize()
	close_menu()

func _rotate() -> void:
	main.world.build_rotation = fposmod(main.world.build_rotation + PI/2.0, TAU)
	Game.msg = "Rotasi ghost: %d°" % roundi(rad_to_deg(main.world.build_rotation))
	refresh()

func _cancel() -> void:
	main.world.build = 0; main.world.selected_kind = ""; Game.msg = "Mode konstruksi dibatalkan"; refresh()

func _nearest_building() -> Dictionary:
	var best: Dictionary = {}; var distance := 90.0
	for thing in Game.s.things:
		if not Game.buildings.has(str(thing.get("k", ""))): continue
		var d := main.player.position.distance_to(Vector2(float(thing.x),float(thing.y)))
		if d < distance: distance = d; best = thing
	return best

func _upgrade() -> void:
	var t := _nearest_building()
	if t.is_empty(): Game.msg = "Tidak ada bangunan di dekat pemain"
	else: BuildingSystem.upgrade(t)
	refresh(); main.hud.queue_redraw()

func _demolish() -> void:
	var t := _nearest_building()
	if t.is_empty(): Game.msg = "Tidak ada bangunan di dekat pemain"
	else: BuildingSystem.demolish(t)
	refresh(); main.hud.queue_redraw()
