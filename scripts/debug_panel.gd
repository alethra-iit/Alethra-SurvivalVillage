extends Node2D
# Panel uji. Tombol DBG (atau F1) membuka/menutup.
const Layout = preload("res://scripts/layout.gd")
const Save = preload("res://scripts/save.gd")
const Gear = preload("res://scripts/character/gear.gd")
const BuildingSystem = preload("res://scripts/building_system.gd")
const VillageSystem = preload("res://scripts/village_system.gd")
const Defense = preload("res://scripts/defense/debug_defense.gd")
const DebugQuest = preload("res://scripts/quest/debug_quest.gd")
const DebugSkill = preload("res://scripts/skills/debug_skill.gd")
const DebugTime = preload("res://scripts/time/debug_time.gd")
const DebugDiplo = preload("res://scripts/diplomacy/debug_diplo.gd")
const DebugWorld = preload("res://scripts/areas/debug_world.gd")
const Areas = preload("res://scripts/areas/areas.gd")
const DebugArc = preload("res://scripts/story/debug_arc.gd")
const Travel = preload("res://scripts/areas/travel.gd")
const DebugChecks = preload("res://scripts/debug_checks.gd")
# Alat yang bekerja pada desa: pulang dulu agar tidak menaruh apa pun di wilayah lain.
const HOME_ONLY = ["night", "morning", "old", "old3", "old4", "old5", "old6", "old7", "animals", "warehouse",
	"house", "readycrop", "stations", "finishbuild", "q_goto", "q_fill", "q_finish", "q_next", "q_old11",
	"s_ch3", "s_ch4", "s_ch5", "s_ch6", "s_ready", "s_rift", "s_old16",
	"k_old12", "t_old13", "t_camp", "t_sleep", "w_old14", "a_old15", "c_buildings", "c_farm"]
const ACTIONS = [["items","+Bahan"],["heal","Isi HP"],["night","Ke Malam"],["morning","Ke Pagi"],
	["clear","Hapus Monster"],["fps","FPS"],
	["auto","Autosave Kini"],["fast","Autosave 5 dtk"],["minimize","Tes Minimize"],["old","Buat Save v2"],
	["all","+Semua Item"],["dropall","Jatuhkan semua item"],["stack","+250 Kayu"],["weak","HP & Tenaga Turun"],["old3","Buat Save v3"],
	["level","+1 Level"],["gear","+Semua Alat"],["respec","Reset Atribut"],["old4","Buat Save v4"],
	["weapon","Ganti Senjata"],["skeleton","+Skeleton"],["orc","+Orc"],["swarm","+30 Monster"],["ai","Lihat AI"],["old5","Buat Save v5"],
	["mats","+Bahan Baru"],["regrow","Respawn Kini"],["stations","Buat Stasiun"],["old6","Buat Save v6"],
	["farmkit","+Paket Tani"],["animals","Buat Kandang"],["readycrop","Panen Siap"],["old7","Buat Save v7"],
	["warehouse","Buat Gudang"],["finishbuild","Selesaikan Bangunan"],["overflow","Tes Kapasitas"],
	["house","Buat Rumah"],["recruit","Rekrut Penduduk"],["workers","Isi Profesi"],["foodtest","Tes Lapar"],["defense","Pertahanan >"],["story","Misi & NPC >"],["skillpage","Skill >"],["timepage","Waktu >"],["worldpage","Dunia >"],["diplopage","Antardesa >"],["arcpage","Cerita >"],["mediapage","Media >"],["checkpage","Cek >"]]
var main
const DebugMedia = preload("res://scripts/audio/debug_media.gd")
var open = false
var fps = false
var page = 0  # 9 = cek perbaikan; 8 = media; 7 = cerita; 0 = umum, 1 = pertahanan, 2 = misi & NPC, 3 = skill, 4 = waktu, 5 = dunia, 6 = antardesa

func actions() -> Array:
	return [ACTIONS, Defense.ACTIONS, DebugQuest.ACTIONS, DebugSkill.ACTIONS, DebugTime.ACTIONS, DebugWorld.ACTIONS, DebugDiplo.ACTIONS, DebugArc.ACTIONS, DebugMedia.ACTIONS, DebugChecks.ACTIONS][page]

func toggle_pos():
	var v = get_viewport_rect().size
	return Vector2(v.x - Layout.current_insets(v).z + Layout.DEBUG_BTN[0], Layout.current_insets(v).y + Layout.DEBUG_BTN[1])

func rect(i):
	var v = get_viewport_rect().size
	return Rect2(v.x / 2 - 391 + (i % 5) * 158, 95 + (i / 5) * 44, 150, 40)

func run(id):
	if Areas.away() and (id in HOME_ONLY or (id.begins_with("d_") and id != "d_back")):
		Travel.go(main, Areas.HOME)
	if id.begins_with("s_") and id.length() > 2 and DebugArc.has(id):
		DebugArc.run(self, id)
		return
	if id.begins_with("c_"):
		DebugChecks.run(self, id)
		return
	if id.begins_with("m_"):
		DebugMedia.run(self, id)
		return
	if id.begins_with("a_"):
		DebugDiplo.run(self, id)
		return
	if id.begins_with("w_"):
		DebugWorld.run(self, id)
		return
	if id.begins_with("d_"):
		Defense.run(self, id)
		return
	if id.begins_with("q_"):
		DebugQuest.run(self, id)
		return
	if id.begins_with("k_"):
		DebugSkill.run(self, id)
		return
	if id.begins_with("t_"):
		DebugTime.run(self, id)
		return
	match id:
		"arcpage": page = 7
		"mediapage": page = 8
		"checkpage": page = 9
		"worldpage": page = 5
		"diplopage": page = 6
		"timepage": page = 4
		"skillpage": page = 3
		"defense": page = 1
		"story": page = 2
		"items":
			for k in Game.items:
				if Game.items[k].get("hud", false): Game.add(k, 20)
		"all":
			for k in Game.items:
				if Game.items[k].cat != "alat": Game.add(k, 3, true)
				elif Game.count(k) == 0: Game.add(k, 1, true)
			Game.msg = "+3 semua item"
		"stack": Game.add("wood", 250)
		"weak":
			Game.s.hp = 10
			main.player.stamina = 0.0
		"heal": Game.s.hp = Game.max_hp()
		"night":
			if not Game.night(): Game.s.t = Game.NIGHT + 0.001
		"morning":
			Defense.abort(main)
			Game.s.t = 1.0
		"clear":
			if Game.s.raid.get("phase", "") != "none": Defense.abort(main)
			main.enemies.clear()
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
		"old5": make_old_save(5)
		"old6": make_old_save(6)
		"old7": make_old_save(7)
		"dropall":
			var i := 0
			for k in Game.items:
				var at: Vector2 = main.player.position + Vector2(-190 + (i % 9) * 48, 70 + i / 9 * 36)
				Game.s.drops.append({"id":k, "n":1, "x":at.x, "y":at.y, "area":Areas.current(), "keep":false, "wait":0.7})
				i += 1
		"farmkit":
			for k in ["hoe","fertilizer","carrot_seed","potato_seed","wheat_seed","tomato_seed","corn_seed"]: Game.add(k, 20)
			Game.msg = "Paket pertanian ditambahkan"
		"animals":
			for k in ["chicken_coop","cow_shed"]:
				# Kandang besar: cukup jauh supaya tidak saling menimpa dan tidak menimpa pemain.
				var at = main.player.position + Vector2(-110 if k == "chicken_coop" else 110, -80)
				Game.s.things.append(main.world.Gen.node(k, at, Game.buildings[k].hp))
			Game.msg = "Kandang ayam dan sapi dibuat"
		"warehouse":
			var at = main.player.position + Vector2(0, -150)
			var t = main.world.Gen.node("warehouse", at, Game.buildings.warehouse.hp)
			t.merge({"level":1,"paid":{"wood":30,"stone":20},"rotation":0,"under_construction":false,"construction_left":0.0}, true)
			Game.s.things.append(t)
			Game.msg = "Gudang debug dibuat (+200 kapasitas)"
		"finishbuild":
			for t in Game.s.things:
				if t.get("under_construction", false): t.construction_left = 0.0
			BuildingSystem.tick(0.01)
			Game.msg = "Semua konstruksi diselesaikan"
		"overflow":
			Game.add("wood", Game.storage_capacity() * 2)
			Game.msg = "Tes overflow: item lama tidak dihapus"
		"house":
			var at = main.player.position + Vector2(100, -80)
			var h = main.world.Gen.node("house", at, Game.buildings.house.hp)
			h.merge({"level":1,"under_construction":false}, true)
			Game.s.things.append(h)
			Game.msg = "Rumah debug dibuat"
		"recruit":
			Game.add("food", 100, true)
			Game.add("wood", 100, true)
			for i in 3: VillageSystem.recruit()
		"workers":
			for i in Game.s.residents.size():
				VillageSystem.assign(Game.s.residents[i], VillageSystem.PROFESSIONS[i % VillageSystem.PROFESSIONS.size()])
		"foodtest":
			Game.s.inv.food = 0
			VillageSystem.daily_update()
		"readycrop":
			var plots = Game.s.things.filter(func(t): return t.k == "farm")
			if plots.is_empty():
				var at = main.player.position + Vector2(0, -60)
				var plot = main.world.Gen.node("farm", at, Game.buildings.farm.hp)
				Game.s.things.append(plot)
				plots.append(plot)
			plots[0].merge({"soil":true,"crop":"carrot","growth":1.0,"water":90.0,"fertilized":true}, true)
			Game.msg = "Petak siap panen"
		"mats":
			for k in ["iron", "copper", "coal", "fiber", "herb", "arrow"]: Game.add(k, 50, true)
		"regrow":
			for d in Game.s.depleted: d.left = 0.0
		"stations":
			# Stasiun besar: diberi jarak supaya tidak saling menimpa.
			var spots = {"workbench": Vector2(-130, -55), "blacksmith": Vector2(80, -55)}
			for k in spots:
				var at = main.player.position + spots[k]
				Game.s.things.append(main.world.Gen.node(k, at, Game.buildings[k].hp))
		"weapon": next_weapon()
		"skeleton", "orc":
			main.enemies.spawn(id, main.player.position + main.player.face * 120, false)
		"swarm":
			for i in 30:
				var kinds = Game.monsters.keys().filter(func(k): return not Game.monsters[k].has("boss"))
				var kind = kinds[i % kinds.size()]
				main.enemies.spawn(kind, main.player.position + Vector2.from_angle(i * TAU / 30) * 320, false)
		"ai": main.enemies.show_ai = not main.enemies.show_ai
		"level": Game.gain(int(Game.s.lvl) * 50)
		"gear":
			for k in Game.gear:
				if Gear.find(k) == null: Game.s.gear.append({"id":k, "lv":1})
			Game.msg = "Semua peralatan ada di tas karakter"
		"respec":
			for a in Game.s.stats: Game.s.stats[a] = 0
			Game.s.points = (int(Game.s.lvl) - 1) * Gear.POINTS_PER_LEVEL
			Game.s.hp = min(Game.s.hp, Game.max_hp())

# Buang isi Tahap 6 agar menyerupai save lama.
func _strip_new(old):
	old.erase("depleted")
	old.things = old.things.filter(func(t): return t.k in ["tree", "rock", "farm", "house", "tower", "wall"])
	for thing in old.things:
		if thing.k == "farm":
			for key in ["soil", "crop", "growth", "water", "fertilized"]: thing.erase(key)
	for key in ["hoe","fertilizer","carrot_seed","potato_seed","wheat_seed","tomato_seed","corn_seed",
		"carrot","potato","wheat","tomato","corn","egg","milk","stew","bread"]:
		old.inv.erase(key)
	for k in ["fiber", "herb", "coal", "copper", "iron", "axe", "pickaxe", "arrow"]: old.inv.erase(k)

# Save Tahap 9: tanpa raid, puing, dan bangunan baru. Desa tetap ada.
func _strip_stage10(old):
	old.erase("raid")
	old.things = old.things.filter(func(t): return t.k not in ["stone_wall", "gate", "archer_tower"])
	for t in old.things:
		t.erase("ruined")
	for r in old.residents:
		r.erase("hp")
		r.erase("down")
	for e in old.enemies:
		e.erase("hm")
		e.erase("am")

# Pedang -> tombak -> busur -> gada batu -> gada besi; yang belum ada dibuat gratis.
func next_weapon():
	var order = ["sword", "spear", "bow", "club", "iron_club"]
	var now = Game.s.equip.get("main_hand")
	var id = order[(order.find(now.id if Gear.valid(now) else "") + 1) % order.size()]
	var item = Gear.find(id)
	if item == null:
		item = {"id":id, "lv":1}
		Game.s.gear.append(item)
	Gear.equip(item, "main_hand")
	if id == "bow" and Game.count("arrow") == 0: Game.add("arrow", 50)
	Game.msg = "Senjata: " + Gear.title(item)

# Save format lama (v2 Tahap 1, v3 Tahap 2, v4 Tahap 3, v5 Tahap 4, v6 Tahap 5) di slot kosong pertama. Tidak menimpa apa pun.
# v3 ke atas memakai nilai tetap agar hasil migrasi mudah dicek.
func make_old_save(version):
	for n in range(1, Save.SLOTS + 1):
		if FileAccess.file_exists(Save.path(n)): continue
		main.pack()
		var old = Game.s.duplicate(true)
		old.version = version
		# Kalender dan cuaca baru ada sejak v14.
		if version < 14:
			for key in ["cal_start", "weather", "forecast"]: old.erase(key)
		# Pilihan cerita baru ada sejak v17, diplomasi sejak v16.
		old.erase("arc")
		if old.area == "rift":
			old.area = "village"
			old.pos = [0, 60]
			old.enemies = []
		old.areas.erase("rift")
		old.visited.erase("rift")
		if version < 16: old.erase("diplo")
		# Wilayah dan boss baru ada sejak v15.
		if version < 15:
			for key in ["area", "areas", "visited", "boss"]: old.erase(key)
		elif Game.areas[old.area].has("settlement"):
			# Permukiman belum ada di v15.
			old.area = "village"
			old.pos = [0, 60]
			old.enemies = []
		if version >= 15:
			for town in Game.settlements.list:
				old.areas.erase(town)
				old.visited.erase(town)
		# Data skill baru ada sejak v13.
		if version < 13:
			for key in ["skills", "skill_points", "mp", "cooldowns", "buffs"]: old.erase(key)
		# Save sebelum v12 belum punya data cerita.
		if version < 12:
			for key in ["coins", "npcs", "quests", "tracked"]: old.erase(key)
		if version >= 10:
			if version == 10: _strip_stage10(old)
			Game.msg = ("Save v%d dibuat di slot %d" if Save.write(n, old) else "Gagal menulis v%d di slot %d") % [version, n]
			return
		_strip_new(old)
		if version < 6:
			for e in old.enemies:
				e.erase("st")
				e.erase("ag")
			old.inv.erase("bone")
		if version < 5:
			old.sword = Gear.sword_level()
			for key in ["equip", "gear", "stats", "points"]: old.erase(key)
		old.erase("raid")
		for e in old.enemies:
			e.erase("hm")
			e.erase("am")
		if version < 4: old.erase("quick")
		if version < 3: old.erase("saved_at")
		else:
			old.inv = {"wood":137,"stone":64,"food":23,"leather":11}
			old.saved_at = Time.get_unix_time_from_system()
		if version >= 4:
			old.lvl = 5
			if version == 4: old.sword = 3
			else:
				old.points = 12
				old.equip.main_hand = {"id":"bow" if version == 6 else "sword", "lv":1 if version == 6 else 3}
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
	for i in actions().size():
		if rect(i).has_point(e.position):
			get_viewport().set_input_as_handled()
			run(actions()[i][0])
			return

func _process(_delta): queue_redraw()

func _draw():
	var font = ThemeDB.fallback_font
	var p = toggle_pos()
	draw_rect(Layout.square(p, 20).grow_individual(18, 0, 18, 0), Color(0.4,0.1,0.5,0.7))
	draw_string(font, p + Vector2(-30,5), "DBG", HORIZONTAL_ALIGNMENT_CENTER, 60, 14)
	if fps:
		var v = get_viewport_rect().size
		draw_string(font, Vector2(v.x - Layout.current_insets(v).z - 340, Layout.current_insets(v).y + 112),
			"FPS %d  Monster %d  Node %d  Panah %d" % [Engine.get_frames_per_second(), main.enemies.list.size(), main.enemies.pool.created, main.combat.arrows.size()], HORIZONTAL_ALIGNMENT_CENTER, 200, 16)
		draw_string(font, Vector2(v.x - Layout.current_insets(v).z - 340, Layout.current_insets(v).y + 132),
			DebugChecks.stats(), HORIZONTAL_ALIGNMENT_CENTER, 200, 14)
	if not open: return
	for i in actions().size():
		var r = rect(i)
		draw_rect(r, Color(0.15,0.05,0.2,0.9))
		draw_string(font, r.position + Vector2(0,26), actions()[i][1], HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 15)
