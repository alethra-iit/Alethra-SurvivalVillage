extends Node2D
signal pressed(id)
signal quick_pressed(idx)
const Layout = preload("res://scripts/layout.gd")
const Settings = preload("res://scripts/settings.gd")
const Inventory = preload("res://scripts/inventory.gd")
const ItemDB = preload("res://scripts/item_db.gd")
const ItemIcon = preload("res://scripts/item_icon.gd")
var stick = Vector2.ZERO
var finger = -1
var origin = Vector2.ZERO
var ins = Vector4.ZERO

func at(id): return Layout.pos(id, get_viewport_rect().size, ins)

func release():
	finger = -1
	stick = Vector2.ZERO

# Cegah joystick "nyangkut" saat aplikasi diminimalkan.
func _notification(what):
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		release()

func _input(e):
	if get_tree().paused:
		return
	var v = get_viewport_rect().size
	ins = Layout.current_insets(v)
	if e is InputEventScreenTouch:
		if e.pressed:
			for id in Layout.BTN:
				if e.position.distance_to(at(id)) <= Layout.BTN[id][3] + 4:
					pressed.emit(id)
					return
			for i in Layout.QUICK_COUNT:
				if Layout.quick_rect(i, v, ins).has_point(e.position):
					quick_pressed.emit(i)
					return
			if finger < 0 and e.position.x < v.x / 2:
				finger = e.index
				origin = e.position
		elif e.index == finger:
			release()
	elif e is InputEventScreenDrag and e.index == finger:
		stick = (e.position - origin).limit_length(70) / 70

func text(p, t, size = 16):
	draw_string(ThemeDB.fallback_font, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, size)

func _draw():
	var v = get_viewport_rect().size
	ins = Layout.current_insets(v)
	var font = ThemeDB.fallback_font
	var base = origin if finger >= 0 else Layout.stick_base(v, ins)
	draw_circle(base, 70, Color(1,1,1,0.15))
	draw_circle(base + stick * 70, 28, Color(1,1,1,0.4))
	var pts = int(Game.s.get("stat_points", 0))
	for id in Layout.BTN:
		var b = Layout.BTN[id]
		var bp = at(id)
		draw_circle(bp, b[3], Color(0,0,0,Settings.button_alpha()))
		draw_string(font, bp + Vector2(-b[3], 5), b[0], HORIZONTAL_ALIGNMENT_CENTER, b[3] * 2, 15)
		if id == "char" and pts > 0:
			var dp = bp + Vector2(b[3] * 0.65, -b[3] * 0.65)
			draw_circle(dp, 9.0, Color("ffd859"))
			draw_string(font, dp + Vector2(-9, 4), str(mini(pts, 9)), HORIZONTAL_ALIGNMENT_CENTER, 18, 12, Color("141a15"))

	# Quick slot bar di bawah tengah
	var inv = Game.s.inventory
	var alpha = Settings.button_alpha()
	for i in Layout.QUICK_COUNT:
		var r = Layout.quick_rect(i, v, ins)
		var qid = str(inv.quick[i])
		var qty = Game.count(qid) if qid != "" else 0
		var border = Color(1, 1, 1, 0.35)
		if qid != "":
			var def = ItemDB.def_of(Game.items, qid)
			border = ItemDB.rarity_color(str(def.rarity))
			if qty <= 0:
				border.a = 0.45
		draw_rect(r, Color(0, 0, 0, maxf(alpha, 0.4)))
		draw_rect(r.grow(-1.0), border, false, 2.0)
		draw_string(font, r.position + Vector2(3, 12), str(i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(1, 1, 1, 0.7))
		if qid != "":
			var def2 = ItemDB.def_of(Game.items, qid)
			var ir = Rect2(r.position + Vector2(8, 6), r.size - Vector2(16, 16))
			ItemIcon.draw_icon(self, ir, str(def2.icon))
			if qty <= 0:
				draw_rect(r, Color(0, 0, 0, 0.5))
			draw_string(font, Vector2(r.position.x, r.end.y - 4), str(qty), HORIZONTAL_ALIGNMENT_RIGHT, r.size.x - 4, 12, Color.WHITE if qty > 0 else Color("ff7070"))

	var m = get_parent().get_parent()
	var o = Vector2(ins.x + 10, ins.y)
	draw_rect(Rect2(o + Vector2(0,10), Vector2(200.0 * clampf(float(Game.s.hp) / maxf(1.0, float(Game.max_hp())), 0.0, 1.0), 14)), Color.RED)
	draw_rect(Rect2(o + Vector2(0,28), Vector2(200.0 * clampf(float(m.player.stamina) / maxf(1.0, Game.max_stamina()), 0.0, 1.0), 10)), Color.GREEN)
	var mh = str(Game.s.equipment.get("main_hand", ""))
	var wtxt = "Tgn" if mh == "" else ItemDB.def_of(Game.items, mh).name
	var pt_txt = "  +%dP" % pts if pts > 0 else ""
	text(o + Vector2(0,58), "Lv %d%s  XP %d  %s  Slot %d%s" % [Game.s.lvl, pt_txt, Game.s.xp, wtxt, Game.slot,
		"" if Game.active == Game.slot or Game.active == 0 else "  (autosave: %d)" % Game.active], 15)
	var res = []
	for k in ["wood", "stone", "food", "leather"]:
		res.append("%s %d" % [Game.items[k].name, Game.count(k)])
	res.append("Tas %d/%d" % [Inventory.used_slots(inv), inv.slots.size()])
	text(o + Vector2(0,80), "  ".join(res), 15)
	text(o + Vector2(0,102), "Hari %d %s  Penduduk %d  ATK %d DEF %d" % [Game.s.day, "MALAM - RAID!" if Game.night() else "Siang", Game.population(), Game.atk(), Game.def()], 14)
	var bk = m.world.KINDS[m.world.build]
	if bk != "": text(o + Vector2(0,124), "Bangun %s %s, tekan AKSI" % [bk, str(Game.buildings[bk].cost)])
	text(o + Vector2(0,146), Game.msg)
	if m.flash > 0: text(o + Vector2(0,168), "Tersimpan otomatis", 14)
