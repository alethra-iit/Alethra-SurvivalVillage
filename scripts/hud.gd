extends Node2D
const Sprites = preload("res://scripts/art/sprites.gd")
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
const ICONS := {"attack": 0, "dodge": 1, "use": 2, "build": 5, "bag": 12, "rotate": 14}
# Ikon SERANG mengikuti senjata di Tangan Utama.
const WEAPON_ICONS := {"fist": 7, "sword": 0, "spear": 8, "bow": 9}
var stick = Vector2.ZERO
var finger = -1
var origin = Vector2.ZERO

var ins = Vector4.ZERO

func at(id): return Layout.pos(id, get_viewport_rect().size, ins)

func quick_at(i): return Layout.quick_pos(i, get_viewport_rect().size, ins)

# PUTAR hanya saat memasang bangunan; TIDUR sore di dekat tempat tidur.
func shown(id) -> bool:
	var m = get_parent().get_parent()
	if id == "build": return not Areas.away()
	if id == "rotate": return m.world.selected_build_id() != ""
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
			# Ketuk gambar Barak Pekerja untuk membuka Village Management.
			var world = get_parent().get_parent().world
			if not world.building_mode():
				var at: Vector2 = world.get_global_transform_with_canvas().affine_inverse() * e.position
				if not world.barracks_at(at).is_empty():
					pressed.emit("village")
					return
			# Ketuk kotak misi di kiri untuk membuka daftar misi.
			if Tracker.rect(Vector2(ins.x + 10, ins.y)).has_point(e.position):
				pressed.emit("quests")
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

# Searah jarum jam dari atas: Pagi, Siang, Sore, Malam, Subuh. Luas tiap bagian
# sebanding dengan lamanya (satu putaran = 24 jam).
const CLOCK_PARTS := [[6.0, 3.0, "ffb3a0"], [9.0, 6.0, "ffd94a"], [15.0, 3.0, "ff6a2a"], [18.0, 10.0, "34407a"], [4.0, 2.0, "8a6cc0"]]

# Ikon piksel tiap bagian (terbit, matahari, terbenam, bulan, bintang fajar) dan letaknya
# relatif terhadap setengah ukuran jam.
const CLOCK_ICONS := [
	["..#..", "#...#", ".###.", "#####"],
	["...#...", ".#...#.", "..###..", "#.###.#", "..###..", ".#...#.", "...#..."],
	[".###.", "#####", ".....", ".###."],
	["..###.", ".##...", "###...", "###...", "###...", "####..", ".#####", "..###."],
	[".#.", "###", ".#.", "...", "###"],
]
const CLOCK_ICON_POS := [Vector2(0.26, -0.63), Vector2(0.6, 0.0), Vector2(0.26, 0.63), Vector2(-0.54, 0.14), Vector2(-0.19, -0.7)]

# Warna bingkai jam menurut musim (id di data/calendar.json).
const CLOCK_RIM := {"semi":"8fd65a", "panas":"ffc93c", "gugur":"e0702a", "dingin":"cfeaff"}

func _draw_clock(face: Rect2) -> void:
	var mid := face.get_center()
	var half := face.size / 2
	var h := Calendar.hour()
	var now := 3
	for i in CLOCK_PARTS.size():
		if h >= CLOCK_PARTS[i][0] and h < CLOCK_PARTS[i][0] + CLOCK_PARTS[i][1]: now = i
	var day_start: float = CLOCK_PARTS[0][0]
	for i in CLOCK_PARTS.size():
		var from: float = (CLOCK_PARTS[i][0] - day_start) / 24.0
		var span: float = CLOCK_PARTS[i][1] / 24.0
		var points := PackedVector2Array([mid])
		var steps := maxi(2, int(ceil(span * 48)))  # tepi lengkung halus
		for n in steps + 1:
			points.append(mid + Vector2.from_angle(-PI / 2 + (from + span * n / steps) * TAU) * half.x)
		var color := Color(str(CLOCK_PARTS[i][2]))
		# Bagian yang sedang berlangsung terang, yang lain diredupkan.
		draw_colored_polygon(points, color if i == now else color.darkened(0.35))
	# Ikon transparan: gelap di warna terang, putih di warna gelap.
	for i in CLOCK_PARTS.size():
		var rows: Array = CLOCK_ICONS[i]
		var ink := Color(0, 0, 0, 0.4) if i < 2 else Color(1, 1, 1, 0.45)
		var start: Vector2 = (mid + CLOCK_ICON_POS[i] * half - Vector2(str(rows[0]).length(), rows.size())).round()
		for y in rows.size():
			for x in str(rows[y]).length():
				if str(rows[y])[x] == "#": draw_rect(Rect2(start + Vector2(x, y) * 2, Vector2(2, 2)), ink)
	var turn := fposmod(h - day_start, 24.0) / 24.0
	var tip := mid + Vector2.from_angle(-PI / 2 + turn * TAU) * (half.x - 4)
	draw_line(mid, tip, Color.BLACK, 5)
	draw_line(mid, tip, Color.WHITE, 2)
	draw_circle(mid, 4, Color.BLACK)
	draw_circle(mid, 2, Color.WHITE)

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
		if id != "bag" and id != "calendar": UI.button(self, r, Settings.button_alpha(), Color("e0705a") if id == "attack" else Color(UI.BORDER, 0.8))
		if ICONS.has(id):
			# Skala 2x bulat agar piksel tetap tajam dan seukuran di semua tombol.
			var side := 48.0
			var cell: int = ICONS[id]
			if id == "attack": cell = WEAPON_ICONS.get(Game.Gear.weapon_type(), 7)
			elif id == "build" and m.world.building_mode(): cell = 13  # X: batal
			elif id == "use":
				var plan := ContextAction.plan(m)
				if plan.has("item"):
					Icon.paint(self, plan.item, r.get_center(), 18)
					continue
				cell = plan.cell
			var own: Texture2D = Icon.gear_texture(Game.s.equip.main_hand.id if Game.Gear.valid(Game.s.equip.get("main_hand")) else "fist") if id == "attack" else null
			if own: draw_texture_rect(own, Rect2(r.get_center() - Vector2(32, 32), Vector2(64, 64)), false)
			else: draw_texture_rect_region(ICON_SHEET, Rect2(r.get_center() - Vector2(side, side) / 2, Vector2(side, side)), Rect2(cell * 24, 0, 24, 24))
			continue
		# KARAKTER tanpa teks: pemain tampak depan (arah 2 = selatan), skala 3x bulat.
		if id == "char":
			for layer in Sprites.hero_layers(Game.s.hero):
				draw_texture_rect_region(layer[0], Rect2(r.get_center() - Vector2(32, 44), Vector2(64, 88)), Rect2(14, 2 * 60 + 2, 32, 44), layer[1])
			continue
		# JEDA: dua balok kayu pixel art (piksel 2x), sesuai referensi/acuan_gaya.png.
		if id == "pause":
			for x in [-12.0, 2.0]:
				var at := r.get_center() + Vector2(x, -14)
				draw_rect(Rect2(at + Vector2(2, 0), Vector2(6, 28)), Color("2b1a10"))  # garis tepi
				draw_rect(Rect2(at + Vector2(0, 2), Vector2(10, 24)), Color("2b1a10"))
				draw_rect(Rect2(at + Vector2(2, 2), Vector2(6, 24)), Color("b9783c"))  # kayu
				draw_rect(Rect2(at + Vector2(2, 2), Vector2(2, 24)), Color("e8b66a"))  # cahaya kiri
				draw_rect(Rect2(at + Vector2(6, 2), Vector2(2, 24)), Color("7a4a26"))  # bayangan
				draw_rect(Rect2(at + Vector2(2, 2), Vector2(6, 2)), Color("f6d79a"))
				for y in [9, 18]: draw_rect(Rect2(at + Vector2(4, y), Vector2(2, 4)), Color("8c5a30"))  # serat
			continue
		# Tombol waktu: jam bulat 5 bagian dengan jarum, berbingkai lingkaran.
		if id == "calendar":
			_draw_clock(r.grow(-4))
			var rim := r.size.x / 2 - 4
			draw_arc(r.get_center(), rim + 1.5, 0, TAU, 48, Color(str(CLOCK_RIM.get(Calendar.season().id, "bfa05a"))), 3, true)
			draw_arc(r.get_center(), rim + 3.5, 0, TAU, 48, Color(0, 0, 0, 0.6), 1, true)
			continue
		var label: String = b[0]
		var size := 17 if r.size.y > 50 else 13
		draw_string(ThemeDB.fallback_font, Vector2(r.position.x, r.get_center().y + size * 0.36), label, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, size)
	for i in Layout.QUICK_N: _draw_quick(i)
	_draw_weapon()
	# Tanda kuning di sudut: ada poin skill atau atribut yang belum dipakai.
	for mark in [["char", Game.s.points + Game.s.skill_points]]:
		if int(mark[1]) > 0:
			var corner := Layout.rect(mark[0], v, ins)
			UI.panel(self, Layout.square(Vector2(corner.end.x - 3, corner.position.y + 3), 6), Color("ffd94a"))
	var o = Vector2(ins.x + 10, ins.y)
	# Status di kanan tombol KARAKTER, tanpa latar.
	var st := Vector2(Layout.rect("char", v, ins).end.x + 6, ins.y + 8)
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
	if m.world.picking:
		text(o + Vector2(0, 148), "Pindah bangunan · dekati, lalu tekan AKSI", 14)
	elif k != "":
		var verb := "Ghost" if m.world.moving.is_empty() else "Pindah"
		text(o + Vector2(0, 148), "%s %s · rotasi %d° · tekan AKSI" % [verb, Game.buildings[k].name, m.world.build_rotation * 90], 14)
	# Nama tempat pemain sekarang, di tengah atas.
	draw_string_outline(ThemeDB.fallback_font, Vector2(v.x / 2 - 90, ins.y + 26), str(Areas.data().name), HORIZONTAL_ALIGNMENT_CENTER, 180, 18, 5, Color(0, 0, 0, 0.85))
	draw_string(ThemeDB.fallback_font, Vector2(v.x / 2 - 90, ins.y + 26), str(Areas.data().name), HORIZONTAL_ALIGNMENT_CENTER, 180, 18, Color("fff1c0"))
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
	var own: Texture2D = Icon.gear_texture(item.id if Game.Gear.valid(item) else "fist")
	if own:
		draw_texture_rect(own, Layout.square(p, r - 3), false)  # 48 px, di dalam slot 54 px
		return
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
