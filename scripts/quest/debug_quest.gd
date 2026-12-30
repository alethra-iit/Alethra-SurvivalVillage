extends RefCounted
# Halaman "Misi & NPC" di panel debug.
const Quests = preload("res://scripts/quest/quests.gd")
const Relations = preload("res://scripts/npc/relations.gd")
const Npcs = preload("res://scripts/npc/npcs.gd")
const ACTIONS = [["q_back","< Kembali"],["q_coins","+100 Koin"],["q_goto","Ke NPC Berikut"],["q_time","Ganti Waktu"],
	["q_rel","+25 Relasi"],["q_day","Reset Jatah Harian"],["q_accept","Terima Semua"],["q_fill","Penuhi Target"],
	["q_finish","Selesaikan Misi"],["q_next","Lompati Misi Utama"],["q_reset","Reset Misi+NPC"],["q_shop","Buka Toko"],
	["q_old11","Buat Save v11"]]

static var cursor := 0

# Memenuhi target misi aktif (bahan diberikan, hitungan diisi, bangunan/penduduk dibuat).
static func fill(main, id: String) -> void:
	for i in Game.quests[id].objectives.size():
		var o: Dictionary = Game.quests[id].objectives[i]
		var need := int(o.n) - Quests.value(id, i)
		if need <= 0: continue
		match str(o.type):
			"give", "have": Game.add(o.target, need, true)
			"build":
				var kind: String = "wall" if o.target == "segment" else o.target
				for k in need: _place(main, kind)
			"recruit", "guard":
				for k in need:
					if Game.s.residents.size() >= preload("res://scripts/village_system.gd").housing_capacity():
						_place(main, "house")
					Game.s.residents.append({"id":Time.get_ticks_msec() + k, "name":Game.villagers.names[Game.s.residents.size() % Game.villagers.names.size()],
						"profession":"guard" if o.type == "guard" else "farmer", "happiness":75, "activity":"idle"})
			"slain":
				if o.target == "rift_lord": Game.s.arc.slain = true
				else: Game.s.boss.kills = maxi(int(Game.s.boss.kills), int(o.n))
			"vlevel": Game.s.village_level = maxi(int(Game.s.village_level), int(o.n))
			_: Game.s.quests[id].p[i] = int(o.n)

static func _place(main, kind: String) -> void:
	for ring in range(1, 8):
		for step in 12:
			var at: Vector2 = preload("res://scripts/building_system.gd").snap(kind, Vector2.from_angle(step * TAU / 12) * (60.0 + ring * 48.0))
			if not main.world.can_place(at, kind): continue
			var t = main.world.Gen.node(kind, at, Game.buildings[kind].hp)
			t.merge({"level":1,"paid":{},"rotation":0,"under_construction":false,"construction_left":0.0}, true)
			Game.s.things.append(t)
			return

static func run(panel, id: String) -> void:
	var main = panel.main
	match id:
		"q_back": panel.page = 0
		"q_coins": Game.s.coins = int(Game.s.coins) + 100
		"q_goto":
			var ids: Array = Game.npcs.people.keys().filter(func(n): return Npcs.area_of(n) == "village")
			var npc: String = ids[cursor % ids.size()]
			cursor += 1
			main.player.position = main.world.npcs.at(npc) + Vector2(0, 40)
			Game.msg = "Di dekat " + Game.npcs.people[npc].name
		"q_time":
			var next: int = (Npcs.phase() + 1) % Game.npcs.phases.size()
			# Malam langsung memicu raid; "Hapus Monster" untuk membatalkannya.
			Game.s.t = float(Game.npcs.phases[next].from) + 0.01
			main.world.npcs.reset()
			Game.msg = "Waktu: " + Game.npcs.phases[next].name
		"q_rel":
			for npc in Game.npcs.people: Relations.add(npc, 25)
			Game.msg = "Relasi semua NPC +25"
		"q_day":
			for npc in Game.npcs.people: Relations.state(npc).merge({"talk_day":0, "gift_day":0}, true)
			for q in Game.s.quests: Game.s.quests[q].day = 0
			Game.msg = "Jatah obrolan, hadiah, dan misi harian direset"
		"q_accept":
			for q in Game.quests: Quests.accept(q)
		"q_fill":
			for q in Game.quests:
				if Quests.is_active(q): fill(main, q)
			Game.msg = "Target misi aktif dipenuhi"
		"q_finish":
			var q := Quests.tracked()
			if q == "": Game.msg = "Tidak ada misi aktif"
			else:
				fill(main, q)
				Quests.turn_in(q)
		"q_next":
			var q := Quests.tracked()
			if q == "" or Game.quests[q].type != "main": q = Quests.next_main()
			if q != "":
				Quests.accept(q)
				fill(main, q)
				Quests.turn_in(q)
		"q_reset":
			Game.s.quests = {}
			Game.s.npcs = {}
			Game.s.tracked = ""
			Game.msg = "Misi dan hubungan direset"
		"q_shop":
			panel.open = false
			if not preload("res://scripts/shop/shop.gd").is_open():
				preload("res://scripts/defense/debug_defense.gd").abort(main)
				Game.s.t = 0.3
			main.menu.open_shop()
		"q_old11": panel.make_old_save(11)
