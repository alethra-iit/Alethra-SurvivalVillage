extends Node2D
signal pressed(id)
const Layout = preload("res://scripts/layout.gd")
const UI = preload("res://scripts/ui_style.gd")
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
const ContextAction = preload("res://scripts/context_action.gd")
const ICON_SHEET = preload("res://assets/sprites/hud.png")
# Tombol bergambar (urutan sel hud.png); tombol lain tetap memakai label.
const ICONS := {"attack": 0, "dodge": 1, "use": 2, "build": 5, "bag": 12}
# Ikon SERANG mengikuti senjata di Tangan Utama.
const WEAPON_ICONS := {"fist": 7, "sword": 0, "spear": 8, "bow": 9}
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
				if Layout.rect(id, get_viewport_rect().size, ins).grow(3).has_point(e.position):
					pressed.emit(id)
					return
			for i in Layout.QUICK_N:
				if Layout.square(quick_at(i), Layout.QUICK_R + 2).has_point(e.position):
					pressed.emit("quick%d" % i)
					return
			if Layout.square(quick_at(Layout.WEAPON_SLOT), Layout.QUICK_R + 2).has_point(e.position):
				pressed.emit("weapon")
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
	# Garis tepi gelap agar terbaca tanpa latar.
	draw_string_outline(ThemeDB.fallback_font, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 4, Color(0, 0, 0, 0.85))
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
		var r := Layout.rect(id, v, ins)
		# TAS hanya ikon, tanpa latar dan bingkai.
		if id != "bag": UI.button(self, r, Settings.button_alpha(), Color("e0705a") if id == "attack" else Color(UI.BORDER, 0.8))
		if ICONS.has(id):
			# Skala 2x bulat agar piksel tetap tajam dan seukuran di semua tombol.
			var side := 48.0
			var cell: int = ICONS[id]
			if id == "attack": cell = WEAPON_ICONS.get(Game.Gear.weapon_type(), 7)
			elif id == "use":
				var plan := ContextAction.plan(m)
				if plan.has("item"):
					Icon.paint(self, plan.item, r.get_center(), 18)
					continue
				cell = plan.cell
			draw_texture_rect_region(ICON_SHEET, Rect2(r.get_center() - Vector2(side, side) / 2, Vector2(side, side)), Rect2(cell * 24, 0, 24, 24))
			continue
		var label: String = b[0]
		var size := 17 if r.size.y > 50 else 13
		draw_string(ThemeDB.fallback_font, Vector2(r.position.x, r.get_center().y + size * 0.36), label, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, size)
	for i in Layout.QUICK_N: _draw_quick(i)
	_draw_weapon()
	# Tanda kuning di sudut: ada poin skill atau atribut yang belum dipakai.
	for mark in [["skills", Game.s.skill_points], ["char", Game.s.points]]:
		if int(mark[1]) > 0:
			var corner := Layout.rect(mark[0], v, ins)
			UI.panel(self, Layout.square(Vector2(corner.end.x - 3, corner.position.y + 3), 6), Color("ffd94a"))
	var o = Vector2(ins.x + 10, ins.y)
	# Status di kanan peta: tepi atas dan bawahnya sejajar dengan peta, tanpa latar.
	var map := Layout.map_rect(v, ins)
	var st := Vector2(map.end.x + 6, map.position.y)
	_bar(st, 16, Game.s.hp / float(Game.max_hp()), Color("c93c3c"), "HP %d/%d" % [int(Game.s.hp), Game.max_hp()])
	_bar(st + Vector2(0, 18), 13, m.player.stamina / Game.max_stamina(), Color("3f9e4a"), "Tenaga %d" % int(m.player.stamina))
	_bar(st + Vector2(0, 33), 13, Game.s.mp / float(Game.max_mp()), Color("3f7fd6"), "MP %d/%d" % [int(Game.s.mp), int(Game.max_mp())])
	text(st + Vector2(0, 60), "Lv %d  XP %d  Serang %d  Slot %d%s" % [Game.s.lvl, Game.s.xp, Game.atk(), Game.slot,
		"" if Game.active == Game.slot or Game.active == 0 else "  (autosave: %d)" % Game.active], 13)
	var inv = []
	for k in Game.items:
		if Game.items[k].get("hud", false): inv.append("%s %d" % [Game.items[k].name, Game.s.inv[k]])
	var ammo = "  Panah %d" % Game.count("arrow") if Game.Gear.weapon_type() == "bow" else ""
	text(st + Vector2(0, 75), "  ".join(inv) + ammo, 13)
	var part = "MALAM - RAID!" if Game.s.raid.get("phase", "") == "active" else Calendar.part()
	text(st + Vector2(0, 90), "Hari %d  %s %s  %s %d · %s" % [Game.s.day, Calendar.clock(), part,
		Calendar.season().name, Calendar.day_of_season(), Weather.data().name], 13)
	text(st + Vector2(0, 105), "Gudang %d/%d  Koin %d  Penduduk %d" % [Game.inventory_used(), Game.storage_capacity(), Game.s.coins, Game.s.residents.size()], 13)
	var k = m.world.selected_build_id()
	if k != "":
		text(o + Vector2(0, 148), "Ghost %s · rotasi %d° · tekan AKSI" % [Game.buildings[k].name, m.world.build_rotation * 90], 14)
	text(o + Vector2(0, 132), Game.msg, 14)
	if m.flash > 0 and k == "": text(o + Vector2(0, 148), "Tersimpan otomatis", 13)
	Abilities.paint(self, v, ins, m.player)
	Tracker.paint(self, o, m)
	if not Areas.away(): Banner.paint(self, v, ins)
	Minimap.paint(self, v, ins, m)
	Minimap.boss_bar(self, v, ins, m)

func _bar(p: Vector2, height: float, ratio: float, color: Color, label: String):
	const WIDTH := 250.0
	UI.panel(self, Rect2(p, Vector2(WIDTH, height)), Color(0, 0, 0, 0.45))
	var fill := WIDTH * clampf(ratio, 0, 1)
	if fill >= 1: UI.panel(self, Rect2(p, Vector2(fill, height)), color)
	var base := p + Vector2(0, height - 3)
	draw_string_outline(ThemeDB.fallback_font, base, label, HORIZONTAL_ALIGNMENT_CENTER, WIDTH, 11, 3, Color(0, 0, 0, 0.7))
	draw_string(ThemeDB.fallback_font, base, label, HORIZONTAL_ALIGNMENT_CENTER, WIDTH, 11)

# Slot senjata (abu-abu): isi Tangan Utama. Tekan untuk ganti senjata.
func _draw_weapon():
	var p: Vector2 = quick_at(Layout.WEAPON_SLOT)
	var r := Layout.QUICK_R
	var item = Game.s.equip.get("main_hand")
	UI.panel(self, Layout.square(p, r), Color(0.5, 0.5, 0.53, 0.9), Color(0.82, 0.82, 0.85))
	var cell: int = WEAPON_ICONS.get(Game.Gear.weapon_type(), 7)
	draw_texture_rect_region(ICON_SHEET, Rect2(p - Vector2(24, 24), Vector2(48, 48)), Rect2(cell * 24, 0, 24, 24),
		Color(1, 1, 1, 1.0 if Game.Gear.valid(item) else 0.35))

# Kotak kosong menampilkan nomor; isinya diatur di layar TAS.
func _draw_quick(i):
	var p = quick_at(i)
	var r = Layout.QUICK_R
	var box := Layout.square(p, r)
	var id = Game.s.quick[i]
	UI.button(self, box, Settings.button_alpha(), Color(Items.rarity(id).col) if Items.slottable(id) else Color(UI.BORDER, 0.8))
	if i == get_parent().get_parent().selected_slot:
		draw_rect(box.grow(2), Color("ffd94a"), false, 4.0)
	if not Items.slottable(id):
		draw_string(ThemeDB.fallback_font, p + Vector2(-r, 6), str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, r * 2, 16)
		return
	var n = Items.count(id)
	Icon.paint(self, id, p - Vector2(0, 3), 12, 1.0 if n > 0 else 0.3)
	draw_string(ThemeDB.fallback_font, p + Vector2(-r, r - 4), str(n), HORIZONTAL_ALIGNMENT_CENTER, r * 2, 13)
