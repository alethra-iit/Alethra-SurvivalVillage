extends RefCounted
# Halaman "Pertahanan" di panel debug.
const Raid = preload("res://scripts/defense/raid.gd")
const BuildingSystem = preload("res://scripts/building_system.gd")
const VillageSystem = preload("res://scripts/village_system.gd")
const ACTIONS = [["d_back","< Kembali"],["d_mats","+Bahan Benteng"],["d_fort","Buat Benteng"],["d_guards","+3 Penjaga"],["d_vup","Village Lv +1"],
	["d_vdown","Village Lv -1"],["d_warn","Peringatan Raid"],["d_start","Mulai Raid Kini"],["d_wave","Gelombang Berikut"],["d_win","Menangkan Raid"],
	["d_timeout","Habiskan Waktu"],["d_abort","Batalkan Raid"],["d_hurt","Rusak Bangunan"],["d_ruin","Hancurkan Terdekat"],["d_fix","Pulihkan Semua"],
	["d_old10","Buat Save v10"]]

# Batalkan raid/peringatan dan lewati raid hari ini.
static func abort(main) -> void:
	Raid.finish(main.enemies, "batal")
	Game.s.raid_day = int(Game.s.day)

static func nearest_building(main):
	var best = null
	var reach = INF
	for t in Game.s.things:
		var d = main.player.position.distance_to(main.world.pos(t))
		if Game.buildings.has(t.k) and not t.get("ruined", false) and d < reach:
			reach = d
			best = t
	return best

static func _place(main, kind: String, at: Vector2, rotation := 0) -> void:
	at = BuildingSystem.snap(kind, at)
	if not main.world.can_place(at, kind): return
	var t = main.world.Gen.node(kind, at, Game.buildings[kind].hp)
	t.merge({"level":1,"paid":{},"rotation":rotation,"under_construction":false,"construction_left":0.0}, true)
	Game.s.things.append(t)

static func run(panel, id: String) -> void:
	var main = panel.main
	match id:
		"d_back": panel.page = 0
		"d_mats":
			for k in ["wood", "stone", "fiber", "food", "iron"]: Game.add(k, 80, true)
		"d_fort":
			# Sisi timur, barat, utara, selatan: gerbang diapit tembok batu, plus menara pemanah.
			for side in 4:
				var out = Vector2.RIGHT.rotated(side * PI / 2.0).round()
				var across = Vector2(-out.y, out.x)
				var turn = 1 if side % 2 == 0 else 0
				_place(main, "gate", out * 192, turn)
				for k in [-2, -1, 1, 2]: _place(main, "stone_wall", out * 192 + across * 48 * k, turn)
			for at in [Vector2(130, 130), Vector2(-130, -130)]: _place(main, "archer_tower", at)
			Game.msg = "Benteng uji dibuat di sekitar pusat desa"
		"d_guards":
			for i in 3:
				var n = Game.s.residents.size()
				if n >= VillageSystem.housing_capacity():
					_place(main, "house", Vector2(-120 + 60 * (n % 5), 90))
				Game.add("food", 5, true)
				Game.add("wood", 3, true)
				if VillageSystem.recruit():
					VillageSystem.assign(Game.s.residents[-1], "guard")
		"d_vup", "d_vdown":
			Game.s.village_level = maxi(1, int(Game.s.village_level) + (1 if id == "d_vup" else -1))
			Game.s.village_xp = 0
			var p = Raid.plan(Game.s.village_level)
			Game.msg = "Village Lv %d: %d gelombang x %d" % [p.level, p.waves, p.per_wave]
		"d_warn":
			abort(main)
			Game.s.raid_day = 0
			Game.s.t = float(Game.raids.warn_at) + 0.001
			Raid.warn()
		"d_start":
			if not Raid.active():
				Game.s.t = maxf(float(Game.s.t), Game.NIGHT + 0.001)
				Raid.start(main.enemies)
		"d_wave":
			if Raid.active(): Game.s.raid.next_in = 0.0
		"d_win":
			if Raid.active():
				Game.s.raid.wave = Game.s.raid.waves
				Game.s.raid.killed = Game.s.raid.total
				Raid.finish(main.enemies, "menang")
		"d_timeout":
			if Raid.active(): Game.s.raid.elapsed = float(Game.raids.time_limit)
		"d_abort": abort(main)
		"d_hurt":
			for t in Game.s.things:
				if Game.buildings.has(t.k) and not t.get("ruined", false):
					BuildingSystem.damage(t, BuildingSystem.max_hp(t) * 0.6 if float(t.hp) > BuildingSystem.max_hp(t) * 0.6 else 0.0)
			Game.msg = "Semua bangunan dirusak"
		"d_ruin":
			var t = nearest_building(main)
			if t != null: BuildingSystem.damage(t, 100000.0)
		"d_fix":
			for t in Game.s.things:
				if Game.buildings.has(t.k):
					t.erase("ruined")
					t.hp = BuildingSystem.max_hp(t)
			for r in Game.s.residents:
				r.erase("hp")
				r.erase("down")
			Game.msg = "Bangunan dan penjaga dipulihkan"
		"d_old10": panel.make_old_save(10)
