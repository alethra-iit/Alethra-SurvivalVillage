extends VBoxContainer
# Isi tab Skill di layar Karakter: satu kategori per cabang, plus Tempa sebelum Village.
const Skills = preload("res://scripts/skills/skills.gd")
const Icon = preload("res://scripts/inventory/icon.gd")
const Gear = preload("res://scripts/character/gear.gd")
const Style = preload("res://scripts/character/style.gd")
const Abilities = preload("res://scripts/skills/abilities.gd")
const W = preload("res://scripts/menu/widgets.gd")

signal changed

static var tab := "combat"

var main
var buttons := {}

func _ready():
	add_theme_constant_override("separation", 6)
	refresh()

func btn(key: String, text: String, action: Callable, width: float) -> Button:
	var b = W.button(text, action)
	b.custom_minimum_size = Vector2(width, 46)
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	b.add_theme_font_size_override("font_size", 15)
	Style.skin(b, "btn_slate")
	buttons[key] = b
	return b

func line(text: String, width: float, size := 14, color := Color.WHITE) -> Label:
	var l = W.label(text, size, width)
	l.add_theme_color_override("font_color", color)
	return l

# Rincian ability pada peringkat "r".
func detail(id: String, r: int) -> String:
	var d: Dictionary = Abilities.data(id)
	var i := clampi(r - 1, 0, 2)
	var text := ""
	match id:
		"whirl": text = "%d%% serangan" % roundi(float(d.mult[i]) * 100)
		"wind": text = "HP +%d%%, tenaga +%d" % [roundi(float(d.heal[i]) * 100), int(d.stamina[i])]
		"rain": text = "tumbuh +%d%%" % roundi(float(d.boost[i]) * 100)
		"rally": text = "%d dtk: penjaga/menara +%d%%, luka -%d%%" % [int(d.duration[i]), roundi(float(d.power) * 100), roundi(float(d.guard_of_player) * 100)]
	return "Ability · %s · cooldown %d dtk · %s" % [Abilities.cost_text(id), int(d.cooldown), text]

func refresh():
	for c in get_children():
		remove_child(c)
		c.queue_free()
	buttons = {}
	var top := HBoxContainer.new()
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(top)
	var tabs: Array = Game.skills.branches.keys()
	tabs.insert(tabs.find("village"), "forge")
	for k in tabs:
		var b := btn("tab_" + k, Game.skills.branches.get(k, "Tempa"), func():
			tab = k
			refresh.call_deferred(), 130)
		if tab == k:
			Style.skin(b, "btn_brown")
			b.add_theme_color_override("font_color", Style.GOLD)
		top.add_child(b)
	var note := "Poin skill: %d  (1 per naik level)" % int(Game.s.skill_points)
	if tab == "forge": note = Game.msg if Game.msg != "" else "Peralatan baru dipasang otomatis bila slotnya kosong."
	add_child(line(note, 810, 14, Style.GOLD))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(820, 250)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 8)
	scroll.add_child(list)
	if tab == "forge":
		forge_rows(list)
		return
	for id in Game.skills.nodes:
		var node: Dictionary = Game.skills.nodes[id]
		if node.branch != tab: continue
		var r := Skills.rank(id)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		h.add_child(line("%s\n%d/%d" % [node.name, r, int(node.max)], 170, 15, Color("7dff8c") if r > 0 else Color.WHITE))
		var info: String = node.desc
		if node.has("ability"): info += "\n" + detail(node.ability, maxi(1, r))
		h.add_child(line(info, 420, 13))
		var why := Skills.problem(id)
		var b := btn("learn_" + id, "Pelajari" if why == "" else why, func():
			Skills.learn(id)
			main.player.stamina = minf(main.player.stamina, Game.max_stamina())
			changed.emit(), 180)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.disabled = why != ""
		h.add_child(b)
		list.add_child(h)

# Tempa peralatan (dulu tab di layar Karakter).
func forge_rows(list: VBoxContainer) -> void:
	for id in Game.gear:
		if Game.recipes[id].has("station"): continue  # ada di layar Resep
		var d = Game.gear[id]
		var item = Gear.find(id)
		var preview = {"id":id, "lv":1 if item == null else int(item.lv) + int(d.has("per_level"))}
		var h = HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		list.add_child(h)
		var pic := TextureRect.new()
		pic.texture = Icon.gear_texture(id)
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.custom_minimum_size = Vector2(32, 32)
		h.add_child(pic)
		var name_text = Gear.title(preview)
		if item != null and d.has("per_level"): name_text = "%s > +%d" % [Gear.title(item), preview.lv]
		h.add_child(line(name_text, 150, 15, Color(Game.meta.rarities[d.rarity].col)))
		h.add_child(line("%s\n%s" % [Gear.summary(preview), Gear.cost_text(id) if Gear.can_forge(id) else ""], 420, 13))
		var label = "Sudah punya" if not Gear.can_forge(id) else ("Tingkatkan" if item != null else "Tempa")
		var b = btn("forge_" + id, label, func():
			Gear.forge(id)
			changed.emit(), 170)
		b.disabled = not Gear.can_forge(id)
		if not Gear.at_station(id, main.world, main.player.position):
			b.text = "Perlu " + Gear.station_names(id)
			b.add_theme_font_size_override("font_size", 12)
			b.disabled = true
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		h.add_child(b)
