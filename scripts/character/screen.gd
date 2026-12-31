extends VBoxContainer
# Layar Karakter: Perlengkapan (slot + perbandingan), Atribut, dan Skill (termasuk Tempa).
const Gear = preload("res://scripts/character/gear.gd")
const W = preload("res://scripts/menu/widgets.gd")
const Icon = preload("res://scripts/inventory/icon.gd")
const Doll = preload("res://scripts/character/doll.gd")
const Style = preload("res://scripts/character/style.gd")
const SkillScreen = preload("res://scripts/skills/screen.gd")
const TABS = {"gear":"Perlengkapan", "stats":"Atribut", "skill":"Skill"}
# Pusat kotak slot pada assets/ui/paperdoll.png.
const SLOT_AT = {"head":Vector2(59, 131), "body":Vector2(59, 212), "feet":Vector2(59, 292),
	"main_hand":Vector2(278, 131), "off_hand":Vector2(278, 212), "acc1":Vector2(278, 292),
	"acc2":Vector2(128, 377), "acc3":Vector2(210, 377)}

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
	Style.skin(b, "btn_slate")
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
		if k == "skill" and int(Game.s.skill_points) > 0: text += " (%d)" % Game.s.skill_points
		var b = btn("tab_" + k, text, func():
			tab = k
			refresh.call_deferred(), 186, 44, Style.GOLD if tab == k else Color.WHITE)
		Style.skin(b, "tab_on" if tab == k else "tab_off")
		b.add_theme_font_size_override("font_size", 17)
		top.add_child(b)
	var body = HBoxContainer.new()
	body.custom_minimum_size = Vector2(850, 420)
	body.add_theme_constant_override("separation", 8)
	add_child(body)
	if tab == "gear":
		gear_tab(body)
		return
	var v = Style.panel(body, "panel_gold", Vector2(850, 420))
	var content = VBoxContainer.new()
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(content)
	if tab == "stats": stats_tab(content)
	else:
		var skill = SkillScreen.new()
		skill.main = main
		skill.changed.connect(changed)
		main.menu.skill_screen = skill
		content.add_child(skill)
	close_button(v)

func close_button(parent):
	var b = btn("close", "Tutup", main.menu.close, 200, 44)
	Style.skin(b, "btn_brown")
	b.size_flags_horizontal = Control.SIZE_SHRINK_END
	parent.add_child(b)

func gear_tab(body):
	paperdoll(body)
	var bag = Style.panel(body, "panel_steel", Vector2(214, 368), 10)
	bag.get_parent().size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	bag.add_child(line("Di tas", 190, 15))
	var list = scroller(bag, 194)
	list.get_parent().size_flags_vertical = Control.SIZE_EXPAND_FILL
	var found = Gear.for_slot(slot)
	if picked not in found: picked = null if found.is_empty() else found[0]
	for i in found.size():
		var item = found[i]
		var b = btn("item%d" % i, ("> " if item == picked else "") + Gear.title(item), func():
			picked = item
			refresh.call_deferred(), 178, 48, color_of(item))
		b.icon = Icon.gear_texture(item.id)
		Style.skin(b, "btn_slate" if item == picked else "btn_item")
		list.add_child(b)
	if found.is_empty(): list.add_child(line("Belum ada.\nBuat di Skill > Tempa.", 178, 13))
	var right = VBoxContainer.new()
	right.add_theme_constant_override("separation", 8)
	body.add_child(right)
	compare_panel(Style.panel(right, "panel_gold", Vector2(283, 368), 14))
	close_button(right)

# Bingkai slot dari acuan dengan sprite pemain di tengah; tombol tembus pandang di atas tiap kotak.
func paperdoll(body):
	var doll = TextureRect.new()
	doll.texture = load("res://assets/ui/paperdoll.png")
	doll.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	doll.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	body.add_child(doll)
	var hero = Doll.new()
	hero.position = Vector2(169 - 128, 90)
	doll.add_child(hero)
	for k in Gear.SLOTS:
		if not Gear.valid(Game.s.equip.get(k)):
			var dim = ColorRect.new()  # slot kosong: ikon digelapkan
			dim.color = Color(0.08, 0.1, 0.13, 0.72)
			dim.position = SLOT_AT[k] - Vector2(22, 22)
			dim.size = Vector2(44, 44)
			dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
			doll.add_child(dim)
		if k == "off_hand" and Gear.is_weapon(Game.s.equip.get(k)):
			var icon = AtlasTexture.new()  # senjata cadangan: ikon pedang menggantikan perisai
			icon.atlas = doll.texture
			icon.region = Rect2(SLOT_AT.main_hand - Vector2(22, 22), Vector2(44, 44))
			var spare = TextureRect.new()
			spare.texture = icon
			spare.position = SLOT_AT[k] - Vector2(22, 22)
			spare.mouse_filter = Control.MOUSE_FILTER_IGNORE
			doll.add_child(spare)
		var worn = Game.s.equip.get(k)
		var own: Texture2D = Icon.gear_texture(worn.id) if Gear.valid(worn) else null
		if own:  # menutupi gambar pedang pada bingkai
			var back = ColorRect.new()
			back.color = Color("1c222b")
			back.position = SLOT_AT[k] - Vector2(22, 22)
			back.size = Vector2(44, 44)
			back.mouse_filter = Control.MOUSE_FILTER_IGNORE
			doll.add_child(back)
			var pic = TextureRect.new()
			pic.texture = own
			pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			pic.position = SLOT_AT[k] - Vector2(16, 16)
			pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
			doll.add_child(pic)
		var b = btn(k, "", func(): choose(k), 60, 60)
		b.tooltip_text = Gear.SLOTS[k]
		var frame = StyleBoxFlat.new()
		frame.draw_center = false
		frame.border_color = Color("fff3b0")
		frame.set_border_width_all(3 if k == slot else 0)
		for state in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(state, frame)
		b.position = SLOT_AT[k] - Vector2(30, 30)
		b.size = Vector2(60, 60)
		doll.add_child(b)

func compare_panel(v):
	v.add_theme_constant_override("separation", 3)
	var now = Game.s.equip.get(slot)
	var has = Gear.valid(now)
	v.add_child(line(Gear.SLOTS[slot], 250, 13, Style.GOLD))
	v.add_child(line("Terpasang: " + (Gear.title(now) if has else "-"), 250, 16, color_of(now) if has else Color.WHITE))
	if has:
		if slot == "off_hand" and Gear.is_weapon(now):
			v.add_child(line("Senjata cadangan (bonus belum aktif)", 250, 13))
		else:
			v.add_child(line(Gear.summary(now), 250, 13))
	if picked != null:
		v.add_child(line("Ganti dengan: " + Gear.title(picked), 250, 16, color_of(picked)))
		v.add_child(line(Game.gear[picked.id].desc, 250, 13))
		for c in Gear.compare(picked, slot):
			var d = c[2] - c[1]
			var col = Color("5fd17a") if d > 0 else (Color("ff6b5a") if d < 0 else Color.WHITE)
			v.add_child(line("%s: %d > %d  (%+d)" % [c[0], c[1], c[2], d], 250, 14, col))
		if slot == "main_hand":
			var a = Game.weapons[Gear.weapon_of(now)]
			var b = Game.weapons[Gear.weapon_of(picked)]
			v.add_child(line("Jangkauan: %d > %d\nJeda serang: %.2f > %.2f dtk" % [a.range, b.range, a.cooldown, b.cooldown], 250, 13))
		var put = btn("equip", "Pasang", func():
			Gear.equip(picked, slot)
			picked = null
			changed(), 250, 42)
		Style.skin(put, "btn_brown")
		v.add_child(put)
	if has:
		v.add_child(btn("unequip", "Lepas", func():
			Gear.unequip(slot)
			changed(), 250, 42))

func choose(k):
	slot = k
	picked = null
	refresh.call_deferred()

func stats_tab(body):
	body.add_child(line("Level %d    Poin atribut: %d" % [Game.s.lvl, Game.s.points], 810, 17, Color("ffd94a")))
	for a in Game.attributes:
		var d = Game.attributes[a]
		var h = row(body)
		var bonus = int(Gear.worn(a))
		h.add_child(line("%s  %d%s" % [d.name, Gear.attribute(a), " (+%d alat)" % bonus if bonus > 0 else ""], 250, 16))
		h.add_child(line(d.desc, 360, 14))
		var b = btn("add_" + a, "+", func():
			Gear.add_point(a)
			changed(), 80, 42)
		b.disabled = int(Game.s.points) <= 0
		h.add_child(b)
	body.add_child(line("Serangan %d   Pertahanan %d (kerusakan -%d%%)   HP %d/%d   Tenaga %d\nGerak %d%%   Kritis %d%%" % [
		Game.atk(), Gear.bonus("def"), roundi((1.0 - Game.damage_taken(1.0)) * 100), Game.s.hp, Game.max_hp(), Game.max_stamina(),
		roundi(100 * (1 + Gear.bonus("speed"))), roundi(100 * Gear.bonus("crit"))], 810, 14))
