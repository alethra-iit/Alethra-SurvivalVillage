extends RefCounted
# Halaman "Dunia" di panel debug.
const Areas = preload("res://scripts/areas/areas.gd")
const Travel = preload("res://scripts/areas/travel.gd")
const ACTIONS = [["w_back","< Kembali"],["w_village","Ke Desa"],["w_forest","Ke Hutan"],["w_lake","Ke Danau"],["w_mountain","Ke Gunung"],
	["w_cave","Ke Gua"],["w_shore","Ke Tepi Air"],["w_rod","+Joran"],["w_bite","Ikan Menggigit"],["w_rare","+Bahan Langka"],
	["w_boss","Ke Boss"],["w_weak","Boss HP 10%"],["w_ready","Boss Siap"],["w_respawn","Respawn Kini"],["w_map","Buka Peta"],
	["w_old14","Buat Save v14"]]

static func run(panel, id: String) -> void:
	var main = panel.main
	match id:
		"w_back": panel.page = 0
		"w_village", "w_forest", "w_lake", "w_mountain", "w_cave":
			Travel.go(main, id.trim_prefix("w_"))
		"w_shore":
			if not Travel.go(main, "lake"): return
			var w: Array = Game.areas.lake.water
			main.player.position = Vector2(w[0], w[1] - w[3] - 30)
			main.enemies.clear()
		"w_rod": Game.add("rod", 1, true)
		"w_bite":
			if main.fishing.state == "wait": main.fishing.bite()
			else: Game.msg = "Lempar kail dulu (AKSI di tepi air)"
		"w_rare":
			for k in ["crystal", "heartwood", "moonflower", "mithril", "pearl", "crystal_heart", "fish_moon", "fish_catfish", "fish_carp", "fish_wader"]:
				Game.add(k, 10, true)
			for k in ["herb", "coal", "copper", "wood"]: Game.add(k, 10, true)
			Game.msg = "Bahan langka ditambahkan"
		"w_boss":
			Game.s.boss.ready_day = int(Game.s.day)
			if not Travel.go(main, "cave"): return
			main.player.position = Vector2(Game.areas.cave.boss.x, Game.areas.cave.boss.y + 200)
		"w_weak":
			var boss = main.enemies.boss()
			if boss == null:
				Game.msg = "Boss tidak ada di sini"
				return
			boss.hp = boss.max_hp * 0.1
		"w_ready":
			Game.s.boss.ready_day = int(Game.s.day)
			Game.msg = "Boss siap muncul di Gua"
		"w_respawn":
			for d in Game.s.depleted: d.left = 0.0
			for a in Game.s.areas.values():
				for d in a.depleted: d.left = 0.0
		"w_map":
			panel.open = false
			main.menu.open_map()
		"w_old14": panel.make_old_save(14)
