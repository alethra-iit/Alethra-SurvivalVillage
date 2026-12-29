extends Node2D
signal pressed(id)
const Layout = preload("res://scripts/layout.gd")
const Settings = preload("res://scripts/settings.gd")
const ItemDB = preload("res://scripts/item_db.gd")
const ItemIcon = preload("res://scripts/inv/item_icon.gd")
const Inventory = preload("res://scripts/inventory.gd")
var stick = Vector2.ZERO; var finger = -1; var origin = Vector2.ZERO; var ins = Vector4.ZERO
func at(id): return Layout.pos(id, get_viewport_rect().size, ins)
func release(): finger = -1; stick = Vector2.ZERO
func _notification(what):
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT: release()
func _input(e):
	if e is InputEventScreenTouch:
		if e.pressed:
			var v = get_viewport_rect().size
			for id in Layout.BTN:
				if e.position.distance_to(at(id)) <= Layout.BTN[id][3] + 4: pressed.emit(id); return
			for i in Layout.QUICK_COUNT:
				if Layout.quick_rect(i, v, ins).has_point(e.position): pressed.emit("quick_%d" % i); return
			if finger < 0 and e.position.x < v.x / 2: finger = e.index; origin = e.position
		elif e.index == finger: release()
	elif e is InputEventScreenDrag and e.index == finger: stick = (e.position - origin).limit_length(70) / 70
func text(p, t, size = 16): draw_string(ThemeDB.fallback_font, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, size)
func _draw_quick_slots(v: Vector2) -> void:
	var font = ThemeDB.fallback_font; var alpha = Settings.button_alpha()
	for i in Layout.QUICK_COUNT:
		var r = Layout.quick_rect(i, v, ins); var id = str(Game.s.quick[i])
		draw_rect(r, Color(0, 0, 0, alpha))
		var border = Color(1, 1, 1, 0.35)
		if id != "":
			var cnt = Game.count(id)
			border = ItemDB.rarity_color(Game.items, id) if cnt > 0 else Color("666666")
			var col = ItemDB.color_of(Game.items, id)
			if cnt <= 0: col.a = 0.35
			ItemIcon.draw(self, r.get_center() + Vector2(0, -2), 14.0, ItemDB.icon_of(Game.items, id), col)
			draw_string(font, r.position + Vector2(0, r.size.y - 4), str(cnt), HORIZONTAL_ALIGNMENT_RIGHT, r.size.x - 4, 12, Color.WHITE if cnt > 0 else Color("aaaaaa"))
		draw_rect(r, border, false, 2.0)
		draw_string(font, r.position + Vector2(4, 12), str(i + 1), HORIZONTAL_ALIGNMENT_LEFT, 14, 11, Color("ffe066"))
func _draw():
	var v = get_viewport_rect().size; ins = Layout.current_insets(v)
	var base = origin if finger >= 0 else Layout.stick_base(v, ins)
	draw_circle(base, 70, Color(1,1,1,0.15)); draw_circle(base + stick * 70, 28, Color(1,1,1,0.4))
	for id in Layout.BTN:
		var b = Layout.BTN[id]
		draw_circle(at(id), b[3], Color(0,0,0,Settings.button_alpha()))
		draw_string(ThemeDB.fallback_font, at(id) + Vector2(-b[3], 5), b[0], HORIZONTAL_ALIGNMENT_CENTER, b[3] * 2, 15)
	_draw_quick_slots(v)
	var m = get_parent().get_parent(); var o = Vector2(ins.x + 10, ins.y)
	draw_rect(Rect2(o + Vector2(0,10), Vector2(200.0 * clamp(Game.s.hp / float(Game.max_hp()), 0, 1), 14)), Color.RED)
	draw_rect(Rect2(o + Vector2(0,28), Vector2(2.0 * 100.0 * m.player.stamina / Game.max_stamina(), 10)), Color.GREEN)
	text(o + Vector2(0,58), "Lv %d  XP %d  ATK %d  DEF %.0f  Poin %d  Slot %d%s" % [Game.s.lvl, Game.s.xp, Game.atk(), Game.defense(), Game.s.attribute_points, Game.slot,
		"" if Game.active == Game.slot or Game.active == 0 else "  (autosave: %d)" % Game.active], 15)
	text(o + Vector2(0,80), "Kayu %d  Batu %d  Makanan %d  Kulit %d  Tas %d/%d" % [
		Game.count("wood"), Game.count("stone"), Game.count("food"), Game.count("leather"),
		Inventory.used_slots(Game.s.bag), Game.inventory_capacity()], 15)
	text(o + Vector2(0,102), "Tembaga %d  Besi %d  Bara %d  Serat %d  Herba %d  Panah %d" % [Game.count("copper_ore"), Game.count("iron_ore"), Game.count("coal"), Game.count("fiber"), Game.count("herb"), Game.count("arrow")], 14)
	text(o + Vector2(0,124), "Hari %d %s  Penduduk %d" % [Game.s.day, "MALAM - RAID!" if Game.night() else "Siang", Game.population()], 15)
	var k = m.world.KINDS[m.world.build]
	if k != "": text(o + Vector2(0,146), "Bangun %s %s, tekan AKSI" % [k, str(Game.buildings[k].cost)], 15)
	text(o + Vector2(0,168), Game.msg, 15)
	if m.flash > 0: text(o + Vector2(0,190), "Tersimpan otomatis", 14)
