extends Node2D
# Panel uji. Tombol DBG (atau F1) membuka/menutup.
const Layout = preload("res://scripts/layout.gd")
const Save = preload("res://scripts/save.gd")
const Inventory = preload("res://scripts/inventory.gd")
const Equipment = preload("res://scripts/equipment.gd")
const ACTIONS = [
	["items", "+Bahan"], ["heal", "Isi HP"], ["night", "Ke Malam"], ["morning", "Ke Pagi"],
	["clear", "Hapus Monster"], ["fps", "FPS"], ["auto", "Autosave Kini"], ["fast", "Autosave 5 dtk"],
	["minimize", "Tes Minimize"], ["old", "Buat Save v2"], ["old3", "Buat Save v3"], ["old4", "Buat Save v4"],
	["test_items", "+Item Uji"], ["split_test", "+Stak Besar"], ["fill_bag", "Isi Tas"], ["clear_bag", "Kosongkan Tas"],
	["gear_set", "+Set Gear"], ["swords", "+5 Pedang"], ["pts", "+5 Poin"]
]
var main
var open = false
var fps = false

func toggle_pos():
	var v = get_viewport_rect().size
	return Vector2(v.x - Layout.current_insets(v).z - 320, Layout.current_insets(v).y + 40)

func rect(i):
	var v = get_viewport_rect().size
	return Rect2(v.x / 2 - 328 + (i % 4) * 166, 112 + (i / 4) * 56, 158, 48)

func run(id):
	match id:
		"items":
			for k in ["wood", "stone", "food", "leather"]: Game.add(k, 20)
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
		"old": make_old_save(2, false)
		"old3": make_old_save(3, true)
		"old4": make_old_save(4, true)
		"test_items":
			var pack = {"berry": 6, "herb": 4, "iron_ore": 3, "amber": 2, "tonic": 3, "potion": 2, "bundle": 2, "manual": 2}
			for k in pack: Game.add(k, pack[k])
			Game.msg = "Item uji ditambahkan ke tas"
		"split_test":
			Game.add("wood", 45)
			Game.add("stone", 25)
			Game.msg = "+45 Kayu & +25 Batu (multi-stak)"
		"fill_bag":
			var slots = Game.s.inventory.slots
			var picks = ["herb", "stone", "wood"]
			var added = 0
			for i in slots.size():
				if slots[i] == null:
					slots[i] = {"id": picks[i % picks.size()], "qty": 1}
					added += 1
			Game.msg = "Tas diisi (%d slot kosong terisi)" % added
		"clear_bag":
			var old_q = Game.s.inventory.quick.duplicate()
			Game.s.inventory = Inventory.empty(Inventory.BASE_SLOTS)
			Game.s.inventory.quick = old_q
			Game.msg = "Tas dikosongkan"
		"gear_set":
			for gid in ["helm_iron", "armor_iron", "legs_iron", "boots_swift", "shield_iron", "sword_3", "ring_power", "ring_vital", "ring_wind", "amulet_luck"]:
				Game.add(gid, 1)
			Game.msg = "Set perlengkapan ditambahkan"
		"swords":
			for sid in ["sword_1", "sword_2", "sword_3", "sword_4", "sword_5"]:
				Game.add(sid, 1)
			Game.msg = "Pedang T1-T5 ditambahkan"
		"pts":
			Game.s.stat_points = int(Game.s.get("stat_points", 0)) + 5
			Game.msg = "+5 poin atribut"
	if main.inv_ui and main.inv_ui.visible:
		main.inv_ui.refresh()
	if main.char_ui and main.char_ui.visible:
		main.char_ui.refresh()
	main.hud.queue_redraw()

# Buat save format lama (v2, v3, atau v4) di slot kosong pertama.
func make_old_save(ver: int, keep_time: bool):
	for n in range(1, Save.SLOTS + 1):
		if FileAccess.file_exists(Save.path(n)): continue
		main.pack()
		var old = Game.s.duplicate(true)
		old.version = ver
		if ver < 4:
			old.inv = {"wood": 45, "stone": 30, "food": 25, "leather": 18} if ver == 3 else Game.inv_totals()
			old.erase("inventory")
			old.sword = 1 if ver == 3 else Equipment.highest_sword_tier(Game.s.inventory, Game.s.equipment, Game.recipes)
		else:
			old.lvl = 4
			old.sword = 3
			old.inventory = Inventory.from_legacy({"wood": 12, "stone": 10, "food": 6, "iron_ore": 5, "amber": 2}, Game.items)
		old.erase("equipment")
		old.erase("attrs")
		old.erase("stat_points")
		if not keep_time:
			old.erase("saved_at")
		else:
			old.saved_at = Time.get_unix_time_from_system()
		Game.msg = ("Save v%d dibuat di slot %d" % [ver, n]) if Save.write(n, old) else ("Gagal menulis slot %d" % n)
		return
	Game.msg = "Semua slot terisi, tidak ada yang ditimpa"

func _input(e):
	if main.menu.visible or (main.inv_ui and main.inv_ui.visible) or (main.char_ui and main.char_ui.visible):
		open = false
		return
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
			return

func _process(_delta): queue_redraw()

func _draw():
	if main.menu.visible or (main.inv_ui and main.inv_ui.visible) or (main.char_ui and main.char_ui.visible):
		return
	var font = ThemeDB.fallback_font
	var p = toggle_pos()
	draw_circle(p, 30, Color(0.4,0.1,0.5,0.7))
	draw_string(font, p + Vector2(-30,5), "DBG", HORIZONTAL_ALIGNMENT_CENTER, 60, 14)
	if fps:
		var v = get_viewport_rect().size
		var ins = Layout.current_insets(v)
		draw_string(font, Vector2(v.x - ins.z - 220, ins.y + 104),
			"FPS %d  Monster %d" % [Engine.get_frames_per_second(), main.enemies.alive().size()], HORIZONTAL_ALIGNMENT_RIGHT, 210, 16)
	if not open: return
	for i in ACTIONS.size():
		var r = rect(i)
		draw_rect(r, Color(0.15,0.05,0.2,0.92))
		draw_rect(r, Color(0.6,0.35,0.75,0.6), false, 1.5)
		draw_string(font, r.position + Vector2(0,30), ACTIONS[i][1], HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 14)
