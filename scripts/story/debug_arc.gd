extends RefCounted
# Halaman "Cerita" di panel debug.
const Arc = preload("res://scripts/story/arc.gd")
const Quests = preload("res://scripts/quest/quests.gd")
const DebugQuest = preload("res://scripts/quest/debug_quest.gd")
const Areas = preload("res://scripts/areas/areas.gd")
const Travel = preload("res://scripts/areas/travel.gd")
const Gear = preload("res://scripts/character/gear.gd")
const ACTIONS = [["s_back","< Kembali"],["s_ch3","Lompat Bab 3"],["s_ch4","Lompat Bab 4"],["s_ch5","Lompat Bab 5"],["s_ch6","Lompat Bab 6"],
	["s_ready","Siap Lapor"],["s_rift","Ke Boss Akhir"],["s_weak","Boss HP 10%"],["s_kit","Bekal Tempur"],["s_journal","Jurnal"],
	["s_reset","Reset Cerita"],["s_old16","Buat Save v16"]]

static func has(id: String) -> bool:
	return ACTIONS.any(func(a): return a[0] == id)

# Selesaikan misi utama (pilihan pertama) sampai sebelum "target".
static func skip_to(main, target: String) -> void:
	for id in Game.quests:
		if id == target: break
		if Game.quests[id].type != "main" or Quests.finished(id): continue
		if not Quests.is_active(id) and not Quests.accept(id): return
		if not finish(main, id): return
	Game.msg = "Lompat ke: " + Game.quests[target].name

static func finish(main, id: String) -> bool:
	DebugQuest.fill(main, id)
	var options := Arc.choices_of(id)
	return Quests.turn_in(id, options[0].id if not options.is_empty() else "")

static func run(panel, id: String) -> void:
	var main = panel.main
	match id:
		"s_back": panel.page = 0
		"s_ch3": skip_to(main, "m7")
		"s_ch4": skip_to(main, "m9")
		"s_ch5": skip_to(main, "m10")
		"s_ch6": skip_to(main, "m11")
		# Penuhi target misi utama aktif tanpa menyerahkannya, untuk menguji pilihan.
		"s_ready":
			var quest := Quests.tracked()
			if quest == "" or Game.quests[quest].type != "main": quest = Quests.next_main()
			if quest == "": Game.msg = "Tidak ada misi utama"
			else:
				Quests.accept(quest)
				DebugQuest.fill(main, quest)
				Game.s.tracked = quest
				Game.msg = "Siap lapor: " + Game.quests[quest].name
		"s_rift":
			if Arc.slain():
				Game.msg = "Boss terakhir sudah runtuh (pakai Reset Cerita)"
				return
			skip_to(main, "m12")
			Quests.accept("m12")
			Game.s.tracked = "m12"
			if Travel.go(main, "rift"):
				var boss: Dictionary = Game.areas.rift.boss
				main.player.position = Vector2(float(boss.x) - 240, float(boss.y))
				panel.open = false
		"s_weak":
			var boss = main.enemies.boss()
			if boss == null: Game.msg = "Tidak ada boss di sini"
			else: boss.hp = boss.max_hp * 0.1
		"s_kit":
			while int(Game.s.lvl) < 12: Game.gain(int(Game.s.lvl) * 50)
			for item in ["crystal_blade", "mithril_armor"]:
				var owned = Gear.find(item)
				if owned == null:
					owned = {"id":item, "lv":1}
					Game.s.gear.append(owned)
				if owned in Game.s.gear: Gear.equip(owned, Game.gear[item].slot)
			Game.add("potion", 10, true)
			Game.s.hp = Game.max_hp()
			Game.msg = "Level 12, pedang dan zirah, 10 ramuan"
		"s_journal":
			panel.open = false
			main.menu.open_journal()
		"s_reset":
			if Areas.current() == "rift": Travel.go(main, Areas.HOME)
			for quest in Game.quests:
				if Game.quests[quest].type == "main": Game.s.quests.erase(quest)
			Game.s.arc = Arc.blank()
			Game.s.tracked = ""
			Game.msg = "Misi utama dan pilihan cerita direset"
		"s_old16": panel.make_old_save(16)
