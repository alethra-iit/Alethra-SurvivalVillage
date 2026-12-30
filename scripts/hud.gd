extends Node2D
signal pressed(id)
const Layout = preload("res://scripts/layout.gd")
const Settings = preload("res://scripts/settings.gd")
const Items = preload("res://scripts/inventory/items.gd")
const Icon = preload("res://scripts/inventory/icon.gd")
const Banner = preload("res://scripts/defense/banner.gd")
const Abilities = preload("res://scripts/skills/hud_buttons.gd")
const Calendar = preload("res://scripts/time/calendar.gd")
const Weather = preload("res://scripts/time/weather.gd")
const Sleep = preload("res://scripts/time/sleep.gd")
const Tracker = preload("res://scripts/quest/tracker.gd")
const Areas = preload("res://scripts/areas/areas.gd")
const Minimap = preload("res://scripts/map/minimap.gd")
var stick = Vector2.ZERO
var finger = -1
var origin = Vector2.ZERO

var ins = Vector4.ZERO

func at(id): return Layout.pos(id, get_viewport_rect().size, ins)

func quick_at(i): return Layout.quick_pos(i, get_viewport_rect().size, ins)

# PUTAR hanya saat memasang bangunan; BICARA di dekat NPC; TIDUR sore di dekat tempat tidur.
func shown(id) -> bool:
	var m = get_parent().get_parent()
	if id == "build": return not Areas.away()
	if id == "rotate": return m.world.selected_build_id() != ""
	if id == "talk": return m.world.npcs.nearest(m.player.position) != ""
	if id == "sleep": return Sleep.offered(m.player.position)
	return true

func release():
	finger = -1
	stick = Vector2.ZERO

# Cegah joystick "nyangkut" saat aplikasi diminimalkan.
func _notification(what):
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		release()

func _input(e):
	if e is InputEventScreenTouch:
		if e.pressed:
			if Minimap.visible() and Layout.map_rect(get_viewport_rect().size, ins).has_point(e.position):
				pressed.emit("map")
				return
			for id in Layout.BTN:
				if not shown(id): continue
				# JEDA ditangani lalu berhenti, agar jari ini tidak jadi joystick.
				if e.position.distance_to(at(id)) <= Layout.BTN[id][3] + 4:
					pressed.emit(id)
					return
			for i in Layout.QUICK_N:
				if e.position.distance_to(quick_at(i)) <= Layout.QUICK_R + 2:
					pressed.emit("quick%d" % i)
					return
			var ability := Abilities.hit(e.position, get_viewport_rect().size, ins)
			if ability != "":
				pressed.emit("cast_" + ability)
				return
			if finger < 0 and e.position.x < get_viewport_rect().size.x / 2:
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
	var m = get_parent().get_parent()
	# Layar menggelap sebentar saat pindah wilayah.
	if m.fade > 0: draw_rect(Rect2(Vector2.ZERO, v), Color(0, 0, 0, minf(1.0, m.fade)))
	var base = origin if finger >= 0 else Layout.stick_base(v, ins)
	draw_circle(base, 70, Color(1,1,1,0.15))
	draw_circle(base + stick * 70, 28, Color(1,1,1,0.4))
	for id in Layout.BTN:
		if not shown(id): continue
		var b = Layout.BTN[id]
		draw_circle(at(id), b[3], Color(0,0,0,Settings.button_alpha()))
		var label: String = "TARIK!" if id == "use" and m.fishing.state == "bite" else b[0]
		draw_string(ThemeDB.fallback_font, at(id) + Vector2(-b[3], 5), label, HORIZONTAL_ALIGNMENT_CENTER, b[3] * 2, 15)
	for i in Layout.QUICK_N: _draw_quick(i)
	# Titik kuning: ada poin atribut belum dibagikan.
	# Titik kuning pada SKILL: ada poin skill belum dipakai.
	if int(Game.s.skill_points) > 0: draw_circle(at("skills") + Vector2(26, -22), 9, Color("ffd94a"))
	if int(Game.s.points) > 0: draw_circle(at("char") + Vector2(30, -28), 9, Color("ffd94a"))
	var o = Vector2(ins.x + 10, ins.y)
	draw_rect(Rect2(o + Vector2(0,6), Vector2(200.0 * clamp(Game.s.hp / float(Game.max_hp()), 0, 1), 14)), Color.RED)
	draw_rect(Rect2(o + Vector2(0,23), Vector2(200.0 * m.player.stamina / Game.max_stamina(), 9)), Color.GREEN)
	draw_rect(Rect2(o + Vector2(0,35), Vector2(200.0 * clampf(float(Game.s.mp) / Game.max_mp(), 0, 1), 8)), Color("3f8cff"))
	text(o + Vector2(206,45), "MP %d" % int(Game.s.mp), 11)
	text(o + Vector2(0,58), "Lv %d  XP %d  Serang %d  Slot %d%s" % [Game.s.lvl, Game.s.xp, Game.atk(), Game.slot,
		"" if Game.active == Game.slot or Game.active == 0 else "  (autosave: %d)" % Game.active])
	var inv = []
	for k in Game.items:
		if Game.items[k].get("hud", false): inv.append("%s %d" % [Game.items[k].name, Game.s.inv[k]])
	text(o + Vector2(0,80), "  ".join(inv))
	var ammo = "  Panah %d" % Game.count("arrow") if Game.Gear.weapon_type() == "bow" else ""
	var part = "MALAM - RAID!" if Game.s.raid.get("phase", "") == "active" else Calendar.part()
	text(o + Vector2(0,102), "Hari %d  %s %s  %s %d · %s  Penduduk %d%s" % [Game.s.day, Calendar.clock(), part,
		Calendar.season().name, Calendar.day_of_season(), Weather.data().name, Game.s.residents.size(), ammo])
	var k = m.world.selected_build_id()
	if k != "":
		text(o + Vector2(0,124), "Ghost %s · rotasi %d° · tekan AKSI" % [Game.buildings[k].name, m.world.build_rotation * 90])
	text(o + Vector2(0,146), "Gudang %d/%d  Koin %d  · %s" % [Game.inventory_used(), Game.storage_capacity(), Game.s.coins, Areas.data().name])
	text(o + Vector2(0,168), Game.msg)
	if m.flash > 0: text(o + Vector2(0,190), "Tersimpan otomatis", 14)
	Abilities.paint(self, v, ins, m.player)
	Tracker.paint(self, o, m)
	if not Areas.away(): Banner.paint(self, v, ins)
	Minimap.paint(self, v, ins, m)
	Minimap.boss_bar(self, v, ins, m)

# Kotak kosong menampilkan nomor dan membuka Tas saat ditekan.
func _draw_quick(i):
	var p = quick_at(i)
	var r = Layout.QUICK_R
	draw_circle(p, r, Color(0,0,0,Settings.button_alpha()))
	var id = Game.s.quick[i]
	if not Items.usable(id):
		draw_string(ThemeDB.fallback_font, p + Vector2(-r, 6), str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, r * 2, 16)
		return
	var n = Items.count(id)
	Icon.paint(self, id, p - Vector2(0, 3), 12, 1.0 if n > 0 else 0.3)
	draw_arc(p, r, 0, TAU, 32, Color(Items.rarity(id).col), 2)
	draw_string(ThemeDB.fallback_font, p + Vector2(-r, r - 4), str(n), HORIZONTAL_ALIGNMENT_CENTER, r * 2, 13)
