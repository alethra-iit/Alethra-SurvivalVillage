extends Node2D
# Panel uji. Tombol DBG (atau F1) membuka/menutup.
const Layout = preload("res://scripts/layout.gd")
const Save = preload("res://scripts/save.gd")
const Gear = preload("res://scripts/character/gear.gd")
const ACTIONS = [["items","+Bahan"],["heal","Isi HP"],["night","Ke Malam"],["morning","Ke Pagi"],
	["clear","Hapus Monster"],["fps","FPS"],
	["auto","Autosave Kini"],["fast","Autosave 5 dtk"],["minimize","Tes Minimize"],["old","Buat Save v2"],
	["all","+Semua Item"],["stack","+250 Kayu"],["weak","HP & Tenaga Turun"],["old3","Buat Save v3"],
	["level","+1 Level"],["gear","+Semua Alat"],["respec","Reset Atribut"],["old4","Buat Save v4"]]
var main
var open = false
var fps = false

func toggle_pos():
	var v = get_viewport_rect().size
	return Vector2(v.x - Layout.current_insets(v).z - 320, Layout.current_insets(v).y + 40)

func rect(i):
	var v = get_viewport_rect().size
	return Rect2(v.x / 2 - 355 + (i % 4) * 180, 165 + (i / 4) * 62, 170, 54)

func run(id):
	match id:
		"items":
			for k in Game.items:
				if Game.items[k].get("hud", false): Game.add(k, 20)
		"all":
			for k in Game.items: Game.add(k, 3)
			Game.msg = "+3 semua item"
		"stack": Game.add("wood", 250)
		"weak":
			Game.s.hp = 10
			main.player.stamina = 0.0
		"heal": Game.s.hp = Game.max_hp()
		"night":
			if not Game.night(): Game.s.t = Game.NIGHT + 0.001
		"morning": Game.s.t = 1.0
		"clear": main.enemies.clear()
		"fps": fps = not fps
		"auto":
			if main.autosave(): Game.msg = "Autosave ke slot %d" % Game.active
		"fast":
			main.test_interval = 0.0 if main.test_interval > 0 else 5.0
			main.auto_t = 0.0
			Game.msg = "Autosave tiap 5 detik: " + ("AKTIF" if main.test_interval > 0 else "mati")
		"minimize":
			open = false
			main.to_background()
		"old": make_old_save(2)
		"old3": make_old_save(3)
		"old4": make_old_save(4)
		"level": Game.gain(int(Game.s.lvl) * 50)
		"gear":
			for k in Game.gear:
				if Gear.find(k) == null: Game.s.gear.append({"id":k, "lv":1})
			Game.msg = "Semua peralatan ada di tas karakter"
		"respec":
			for a in Game.s.stats: Game.s.stats[a] = 0
			Game.s.points = (int(Game.s.lvl) - 1) * Gear.POINTS_PER_LEVEL
			Game.s.hp = min(Game.s.hp, Game.max_hp())

# Save format lama (v2 Tahap 1, v3 Tahap 2, v4 Tahap 3) di slot kosong pertama. Tidak menimpa apa pun.
# v3 dan v4 memakai nilai tetap agar hasil migrasi mudah dicek.
func make_old_save(version):
	for n in range(1, Save.SLOTS + 1):
		if FileAccess.file_exists(Save.path(n)): continue
		main.pack()
		var old = Game.s.duplicate(true)
		old.version = version
		old.sword = Gear.sword_level()
		for key in ["equip", "gear", "stats", "points"]: old.erase(key)
		if version < 4: old.erase("quick")
		if version < 3: old.erase("saved_at")
		else:
			old.inv = {"wood":137,"stone":64,"food":23,"leather":11}
			old.saved_at = Time.get_unix_time_from_system()
		if version == 4:
			old.sword = 3
			old.lvl = 5
		Game.msg = ("Save v%d dibuat di slot %d" if Save.write(n, old) else "Gagal menulis v%d di slot %d") % [version, n]
		return
	Game.msg = "Semua slot terisi, tidak ada yang ditimpa"

func _input(e):
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_F1:
		open = not open
	if not (e is InputEventScreenTouch and e.pressed): return
	if e.position.distance_to(toggle_pos()) <= 34:
		open = not open
		get_viewport().set_input_as_handled()
		return
	if not open: return
	for i in ACTIONS.size():
		if rect(i).has_point(e.position):
			run(ACTIONS[i][0])
			get_viewport().set_input_as_handled()

func _process(_delta): queue_redraw()

func _draw():
	var font = ThemeDB.fallback_font
	var p = toggle_pos()
	draw_circle(p, 30, Color(0.4,0.1,0.5,0.7))
	draw_string(font, p + Vector2(-30,5), "DBG", HORIZONTAL_ALIGNMENT_CENTER, 60, 14)
	if fps:
		var v = get_viewport_rect().size
		draw_string(font, Vector2(v.x - Layout.current_insets(v).z - 340, Layout.current_insets(v).y + 112),
			"FPS %d  Monster %d" % [Engine.get_frames_per_second(), main.enemies.alive().size()], HORIZONTAL_ALIGNMENT_CENTER, 200, 16)
	if not open: return
	for i in ACTIONS.size():
		var r = rect(i)
		draw_rect(r, Color(0.15,0.05,0.2,0.9))
		draw_string(font, r.position + Vector2(0,33), ACTIONS[i][1], HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 17)
