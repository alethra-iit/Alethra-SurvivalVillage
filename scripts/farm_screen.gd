extends VBoxContainer
const Style = preload("res://scripts/character/style.gd")
const Farming = preload("res://scripts/farming.gd")
const W = preload("res://scripts/menu/widgets.gd")
const BuildingSystem = preload("res://scripts/building_system.gd")
const Weather = preload("res://scripts/time/weather.gd")
const Calendar = preload("res://scripts/time/calendar.gd")
var main
var plot: Dictionary
var selected = "carrot"
var buttons = {}

func _ready():
	add_theme_constant_override("separation", 7)
	refresh()

func label(text: String, width := 760, size := 16) -> Label:
	var l = W.label(text, size, width)
	return l

func button(text: String, action: Callable, width := 180) -> Button:
	var b = W.button(text, action)
	b.custom_minimum_size = Vector2(width, 44)
	b.add_theme_font_size_override("font_size", 14)
	return b

func refresh():
	for child in get_children():
		remove_child(child)
		child.queue_free()
	buttons = {}
	add_child(label("LADANG — CANGKUL, TANAM, SIRAM, PUPUK, PANEN", 800, 20))
	var crop = str(plot.get("crop", ""))
	var status = "Tanah belum dicangkul"
	if plot.get("soil", false): status = "Tanah siap ditanami"
	if crop != "":
		status = "%s — pertumbuhan %d%% — air %.0f dtk — %s" % [
			Game.crops[crop].name, roundi(float(plot.get("growth", 0.0)) * 100.0),
			float(plot.get("water", 0.0)), "sudah dipupuk" if plot.get("fertilized", false) else "belum dipupuk"]
	add_child(label(status, 800, 16))
	var shown = crop if crop != "" else selected
	add_child(label("Musim %s, %s: %s tumbuh x%.2f%s" % [Calendar.season().name, Weather.data().name,
		Game.crops[shown].name, Weather.crop_factor(shown), " · tersiram hujan" if Weather.raining() else ""], 800, 14))
	var seeds = HBoxContainer.new()
	seeds.alignment = BoxContainer.ALIGNMENT_CENTER
	for id in Game.crops:
		var d = Game.crops[id]
		var b = button("%s (%d)" % [d.name, Game.count(d.seed)], func():
			selected = id
			refresh.call_deferred(), 142)
		Style.tab(b, selected == id)
		seeds.add_child(b)
	add_child(seeds)
	var actions = HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	var till = button("Cangkul", func():
		Farming.till(plot)
		refresh.call_deferred(), 140)
	till.disabled = plot.get("soil", false) or crop != ""
	actions.add_child(till)
	var plant = button("Tanam", func():
		Farming.plant(plot, selected)
		refresh.call_deferred(), 140)
	plant.disabled = crop != "" or not plot.get("soil", false) or Game.count(Game.crops[selected].seed) <= 0
	actions.add_child(plant)
	var water = button("Siram", func():
		Farming.water(plot)
		refresh.call_deferred(), 140)
	water.disabled = crop == ""
	actions.add_child(water)
	var fert = button("Pupuk", func():
		Farming.fertilize(plot)
		refresh.call_deferred(), 140)
	fert.disabled = crop == "" or plot.get("fertilized", false) or Game.count("fertilizer") <= 0
	actions.add_child(fert)
	var harvest = button("Panen", func():
		Farming.harvest(plot)
		refresh.call_deferred(), 140)
	harvest.disabled = crop == "" or float(plot.get("growth", 0.0)) < 1.0
	actions.add_child(harvest)
	add_child(actions)
	add_child(label("Pupuk meningkatkan hasil menjadi kualitas Unggul. Tanaman hanya tumbuh saat air tersedia.", 800, 13))
	if BuildingSystem.damaged(plot):
		var cost: Dictionary = Game.recipes.repair.cost
		var cost_text = ", ".join(cost.keys().map(func(k): return "%s %d" % [Game.items[k].name, cost[k]]))
		var repair = button("Perbaiki Petak (HP %d/%d · %s)" % [float(plot.hp), BuildingSystem.max_hp(plot), cost_text], func():
			BuildingSystem.repair(plot)
			refresh.call_deferred(), 420)
		repair.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		buttons["repair"] = repair
		add_child(repair)
	var close = button("Tutup", main.menu.close, 200)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	add_child(close)
