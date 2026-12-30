extends VBoxContainer
# Layar Karakter: Perlengkapan (slot + perbandingan), Atribut, dan Tempa.
const Gear = preload("res://scripts/character/gear.gd")
const W = preload("res://scripts/menu/widgets.gd")
const TABS = {"gear":"Perlengkapan", "stats":"Atribut", "forge":"Tempa"}

static var tab = "gear"

var main
var slot = "main_hand"
var picked = null  # item di tas yang sedang dibandingkan
var buttons = {}

func _ready():
	add_theme_constant_override("separation", 6)
	refresh()

func btn(key, text, action: Callable, width, height = 46, color = Color.WHITE) -> Button:
	var b = W.button(text, action)
	b.custom_minimum_size = Vector2(width, height)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	b.add_theme_font_size_override("font_size", 15)
	b.add_theme_color_override("font_color", color)
	buttons[key] = b
	return b

func line(text, width, size = 15, color = Color.WHITE) -> Label:
	var l = W.label(text, size, width)
	l.add_theme_color_override("font_color", color)
	return l

func row(parent) -> HBoxContainer:
	var h = HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 10)
	parent.add_child(h)
	return h

func column(parent, width) -> VBoxContainer:
	var v = VBoxContainer.new()
	v.custom_minimum_size.x = width
	parent.add_child(v)
	return v

func scroller(parent, width) -> VBoxContainer:
	var s = ScrollContainer.new()
	s.custom_minimum_size = Vector2(width, 330)
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	parent.add_child(s)
	return column(s, width - 16)

func color_of(item) -> Color:
	return Color(Game.meta.rarities[Game.gear[item.id].rarity].col)

# Ditunda agar tombol yang sedang ditekan tidak dihapus di tengah sinyalnya.
func changed():
	main.player.stamina = min(main.player.stamina, Game.max_stamina())
	main.hud.queue_redraw()
	refresh.call_deferred()

func refresh():
	for c in get_children():
		remove_child(c)
		c.queue_free()
	buttons = {}
	var top = row(self)
	for k in TABS:
		var text = TABS[k]
		if k == "stats" and int(Game.s.points) > 0: text += " (%d)" % Game.s.points
		top.add_child(btn("tab_" + k, text, func():
			tab = k
			refresh.call_deferred(), 180, 46, Color("ffd94a") if tab == k else Color.WHITE))
	var body = VBoxContainer.new()
	body.custom_minimum_size = Vector2(800, 344)
	add_child(body)
	match tab:
		"gear": gear_tab(body)
		"stats": stats_tab(body)
		"forge": forge_tab(body)
	add_child(btn("close", "Tutup", main.menu.close, 200))
	buttons.close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER

func gear_tab(body):
	var h = row(body)
	var grid = GridContainer.new()
	grid.columns = 3
	h.add_child(grid)
	for k in Gear.SLOTS:
		var item = Game.s.equip.get(k)
		var has = Gear.valid(item)
		var b = btn(k, "%s\n%s" % [Gear.SLOTS[k], Gear.title(item) if has else "-"], func(): choose(k),
			108, 86, color_of(item) if has else Color(0.65, 0.65, 0.65))
		b.add_theme_font_size_override("font_size", 13)
		if k == slot:
			var s = StyleBoxFlat.new()
			s.bg_color = Color(1, 1, 1, 0.2)
			s.border_color = Color.WHITE
			s.set_border_width_all(3)
			for state in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(state, s)
		grid.add_child(b)
	var list = scroller(h, 200)
	list.add_child(line("Di tas", 184, 14))
	var found = Gear.for_slot(slot)
	if picked not in found: picked = null if found.is_empty() else found[0]
	for i in found.size():
		var item = found[i]
		list.add_child(btn("item%d" % i, ("> " if item == picked else "") + Gear.title(item), func():
			picked = item
			refresh.call_deferred(), 184, 48, color_of(item)))
	if found.is_empty(): list.add_child(line("Belum ada. Buat di tab Tempa.", 184, 13))
	compare_panel(column(h, 240))

func compare_panel(v):
	var now = Game.s.equip.get(slot)
	var has = Gear.valid(now)
	v.add_child(line("Terpasang: " + (Gear.title(now) if has else "-"), 240, 16, color_of(now) if has else Color.WHITE))
	if has:
		v.add_child(line(Gear.summary(now), 240, 13))
	if picked != null:
		v.add_child(line("Ganti dengan: " + Gear.title(picked), 240, 16, color_of(picked)))
		v.add_child(line(Game.gear[picked.id].desc, 240, 13))
		for c in Gear.compare(picked, slot):
			var d = c[2] - c[1]
			var col = Color("5fd17a") if d > 0 else (Color("ff6b5a") if d < 0 else Color.WHITE)
			v.add_child(line("%s: %d > %d  (%+d)" % [c[0], c[1], c[2], d], 240, 14, col))
		if slot == "main_hand":
			var a = Game.weapons[Gear.weapon_of(now)]
			var b = Game.weapons[Gear.weapon_of(picked)]
			v.add_child(line("Jangkauan: %d > %d\nJeda serang: %.2f > %.2f dtk" % [a.range, b.range, a.cooldown, b.cooldown], 240, 13))
		v.add_child(btn("equip", "Pasang", func():
			Gear.equip(picked, slot)
			picked = null
			changed(), 240))
	if has:
		v.add_child(btn("unequip", "Lepas", func():
			Gear.unequip(slot)
			changed(), 240))

func choose(k):
	slot = k
	picked = null
	refresh.call_deferred()

func stats_tab(body):
	body.add_child(line("Level %d    Poin atribut: %d" % [Game.s.lvl, Game.s.points], 800, 17, Color("ffd94a")))
	for a in Game.attributes:
		var d = Game.attributes[a]
		var h = row(body)
		var bonus = int(Gear.worn(a))
		h.add_child(line("%s  %d%s" % [d.name, Gear.attribute(a), " (+%d alat)" % bonus if bonus > 0 else ""], 250, 16))
		h.add_child(line(d.desc, 300, 14))
		var b = btn("add_" + a, "+", func():
			Gear.add_point(a)
			changed(), 80, 42)
		b.disabled = int(Game.s.points) <= 0
		h.add_child(b)
	body.add_child(line("Serangan %d   Pertahanan %d (kerusakan -%d%%)   HP %d/%d   Tenaga %d\nGerak %d%%   Kritis %d%%" % [
		Game.atk(), Gear.bonus("def"), roundi((1.0 - Game.damage_taken(1.0)) * 100), Game.s.hp, Game.max_hp(), Game.max_stamina(),
		roundi(100 * (1 + Gear.bonus("speed"))), roundi(100 * Gear.bonus("crit"))], 800, 14))

func forge_tab(body):
	body.add_child(line(Game.msg if Game.msg != "" else "Peralatan baru dipasang otomatis bila slotnya kosong.", 800, 14, Color("ffd94a")))
	var list = scroller(body, 800)
	list.get_parent().custom_minimum_size.y = 316
	for id in Game.gear:
		if Game.recipes[id].has("station"): continue  # ada di layar Resep
		var d = Game.gear[id]
		var item = Gear.find(id)
		var preview = {"id":id, "lv":1 if item == null else int(item.lv) + int(d.has("per_level"))}
		var h = row(list)
		var name_text = Gear.title(preview)
		if item != null and d.has("per_level"): name_text = "%s > +%d" % [Gear.title(item), preview.lv]
		h.add_child(line(name_text, 190, 15, color_of(preview)))
		h.add_child(line("%s\n%s" % [Gear.summary(preview), Gear.cost_text(id) if Gear.can_forge(id) else ""], 390, 13))
		var label = "Sudah punya" if not Gear.can_forge(id) else ("Tingkatkan" if item != null else "Tempa")
		var b = btn("forge_" + id, label, func():
			Gear.forge(id)
			changed(), 150)
		b.disabled = not Gear.can_forge(id)
		if not Gear.at_station(id, main.world, main.player.position):
			b.text = "Perlu " + Gear.station_names(id)
			b.add_theme_font_size_override("font_size", 12)
			b.disabled = true
		h.add_child(b)
