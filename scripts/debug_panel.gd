extends Node2D
const Layout = preload("res://scripts/layout.gd")
const Save = preload("res://scripts/save.gd")
const Inventory = preload("res://scripts/inventory.gd")
const ACTIONS = [
	["items","+Bahan"],["heal","Isi HP"],["night","Ke Malam"],["morning","Ke Pagi"],
	["clear","Hapus Monster"],["fps","FPS"],["auto","Autosave Kini"],["fast","Autosave 5 dtk"],
	["minimize","Tes Minimize"],["old","Buat Save v2"],["inv_pack","+Item Uji"],["inv_fill","Penuhi Tas"],
	["inv_clear","Kosongkan Tas"],["old_v3","Buat Save v3"],["gear_pack","+Equipment"],
	["level","Level +1"],["old_v4","Buat Save v4"],
	["combat_pack","+ Senjata Tahap 5"],["spawn_skeleton","Spawn Skeleton"],["spawn_orc","Spawn Orc"],["pool_stats","Stat Pool"],
	["stage6_pack","+Resource & Tool"],["craft_screen","Crafting UI"],
	["stage7_pack","+Tahap 7 Farm"],["test_farm","Tes Petak"],["test_animals","Tes Kandang"],
	["stage8_pack","+Tahap 8 Bangunan"],["test_warehouse","Tes Gudang"],
]
var main; var open = false; var fps = false
func toggle_pos():
	var v = get_viewport_rect().size
	return Vector2(v.x - Layout.current_insets(v).z - 320, Layout.current_insets(v).y + 40)
func rect(i):
	var v = get_viewport_rect().size
	return Rect2(v.x / 2 - 175 + (i % 2) * 180, 70 + (i / 2) * 31, 170, 28)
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
			main.test_interval = 0.0 if main.test_interval > 0 else 5.0; main.auto_t = 0.0
			Game.msg = "Autosave tiap 5 detik: " + ("AKTIF" if main.test_interval > 0 else "mati")
		"minimize": open = false; main.to_background()
		"old": make_old_save(2)
		"old_v3": make_old_save(3)
		"inv_pack":
			var pack = {"berry":8,"herb":4,"bandage":2,"stamina_tonic":2,"potion":2,"golden_apple":2,"elixir":1}
			var missed = 0
			for k in pack: missed += pack[k] - Game.add(k, pack[k])
			if missed == 0: Game.msg = "Item uji ditambahkan ke tas"
		"inv_fill":
			var pool = ["wood", "stone", "berry", "herb"]; var n = 0
			for i in range(Game.s.bag.size()):
				if Inventory.slot_empty(Game.s.bag[i]): Game.s.bag[i] = {"id": pool[i % pool.size()], "qty": 3 + (i % 4)}; n += 1
			Game.msg = "Diisi %d slot kosong dengan tumpukan kecil" % n
		"inv_clear": Game.s.bag = Inventory.empty_bag(); Game.msg = "Tas dikosongkan"
		"gear_pack":
			for gear_id in ["leather_cap", "hunter_vest", "sturdy_pants", "swift_boots", "iron_sword", "battle_axe", "wood_shield", "iron_shield", "copper_ring", "vitality_amulet", "lucky_charm", "explorer_charm"]: Game.add(gear_id, 1)
			Game.msg = "Item equipment uji ditambahkan"
		"level": Game.s.xp = int(Game.s.lvl) * 50 - 1; Game.gain(1)
		"old_v4": make_old_save(4)
		"combat_pack":
			for weapon_id in ["iron_sword", "iron_spear", "hunter_bow"]: Game.add(weapon_id, 1)
			Game.msg = "Senjata uji masuk TAS; pasang dari Character"
		"spawn_skeleton": main.enemies.spawn("skeleton", main.player.position + Vector2(130, 0), false)
		"spawn_orc": main.enemies.spawn("orc", main.player.position + Vector2(170, 20), false)
		"pool_stats": Game.msg = "Pool monster aktif %d / tersimpan %d; panah aktif %d / pool %d" % [main.enemies.alive().size(), main.enemies.pool.size(), main.projectiles.active.size(), main.projectiles.pool.size()]
		"stage6_pack":
			for res_id in ["copper_ore","iron_ore","coal","fiber","herb","wooden_axe","stone_pickaxe","arrow"]: Game.add(res_id, 20 if res_id in ["copper_ore","iron_ore","coal","fiber","herb","arrow"] else 1)
			Game.msg = "Resource dan tool Tahap 6 ditambahkan"
		"craft_screen": main.crafting_ui.open()
		"stage7_pack":
			for farm_id in ["hoe","fertilizer","wheat_seed","carrot_seed","potato_seed","tomato_seed","corn_seed"]: Game.add(farm_id, 10 if farm_id.ends_with("_seed") or farm_id == "fertilizer" else 1)
			Game.msg = "Cangkul, pupuk, dan lima jenis benih ditambahkan"
		"test_farm":
			var plot: Variant = null
			for thing in Game.s.things:
				if thing.k == "farm": plot = thing; break
			if plot == null:
				plot = {"k":"farm","x":main.player.position.x + 70,"y":main.player.position.y,"hp":40,"g":-1.0}; Game.s.things.append(plot)
			plot.tilled = true; plot.crop = "wheat"; plot.growth = 2.0; plot.watered = true; plot.fertilized = true; plot.quality = "good"
			Game.add("fertilizer", 2); Game.msg = "Petak uji siap panen; buka LADANG/Crafting untuk pilih benih"
		"stage8_pack":
			Game.add("wood", 120); Game.add("stone", 90); Game.add("iron_ore", 20); Game.add("fiber", 20)
			Game.msg = "Bahan konstruksi Tahap 8 ditambahkan"
		"test_warehouse":
			Game.s.things.append({"k":"warehouse","x":main.player.position.x + 80,"y":main.player.position.y,"hp":160,"level":1,"constructing":false,"build_left":0.0})
			Game.ensure_inventory_capacity(); Game.msg = "Gudang uji aktif: kapasitas bertambah 12 slot"
		"test_animals":
			Game.s.things.append({"k":"chicken_coop","x":main.player.position.x + 90,"y":main.player.position.y + 40,"hp":90,"g":-1.0})
			Game.s.things.append({"k":"cow_barn","x":main.player.position.x + 140,"y":main.player.position.y + 40,"hp":120,"g":-1.0})
			Game.msg = "Kandang ayam dan sapi ditambahkan"
func make_old_save(ver: int):
	for n in range(1, Save.SLOTS + 1):
		if FileAccess.file_exists(Save.path(n)): continue
		main.pack()
		var old = Game.s.duplicate(true)
		old.version = ver
		if ver < 4:
			old.erase("bag"); old.erase("quick"); old.erase("equipment"); old.erase("attributes"); old.erase("attribute_points")
			var inv = {}
			for k in ["wood", "stone", "food", "leather"]: inv[k] = Game.count(k)
			old.inv = inv
		else:
			old.erase("equipment"); old.erase("attributes"); old.erase("attribute_points")
			old.sword = 2
		if ver < 3: old.erase("saved_at")
		Game.msg = ("Save v%d dibuat di slot %d" % [ver, n]) if Save.write(n, old) else ("Gagal menulis slot %d" % n)
		return
	Game.msg = "Semua slot terisi, tidak ada yang ditimpa"
func _input(e):
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_F1: open = not open
	if not (e is InputEventScreenTouch and e.pressed): return
	if e.position.distance_to(toggle_pos()) <= 34: open = not open; get_viewport().set_input_as_handled(); return
	if not open: return
	for i in range(ACTIONS.size()):
		if rect(i).has_point(e.position): run(ACTIONS[i][0]); get_viewport().set_input_as_handled()
func _process(_delta): queue_redraw()
func _draw():
	var font = ThemeDB.fallback_font; var p = toggle_pos()
	draw_circle(p, 30, Color(0.4,0.1,0.5,0.7)); draw_string(font, p + Vector2(-30,5), "DBG", HORIZONTAL_ALIGNMENT_CENTER, 60, 14)
	if fps:
		var v = get_viewport_rect().size
		draw_string(font, Vector2(v.x / 2 - 100, v.y - 74 - Layout.current_insets(v).w),
			"FPS %d  Monster %d" % [Engine.get_frames_per_second(), main.enemies.alive().size()], HORIZONTAL_ALIGNMENT_CENTER, 200, 16)
	if not open: return
	for i in range(ACTIONS.size()):
		var r = rect(i)
		draw_rect(r, Color(0.15,0.05,0.2,0.9))
		draw_string(font, r.position + Vector2(0,22), ACTIONS[i][1], HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 14)
