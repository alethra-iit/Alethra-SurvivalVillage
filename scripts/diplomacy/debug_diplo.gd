extends RefCounted
# Halaman "Antardesa" di panel debug.
const Areas = preload("res://scripts/areas/areas.gd")
const Travel = preload("res://scripts/areas/travel.gd")
const Npcs = preload("res://scripts/npc/npcs.gd")
const Diplomacy = preload("res://scripts/diplomacy/diplomacy.gd")
const Quests = preload("res://scripts/quest/quests.gd")
const DebugQuest = preload("res://scripts/quest/debug_quest.gd")
const Day = preload("res://scripts/time/day.gd")
const ACTIONS = [["a_back","< Kembali"],["a_tirta","Ke Tirta"],["a_karang","Ke Karang"],["a_kota","Ke Kota"],["a_lead","Ke Pemimpin"],
	["a_trade","Ke Pedagang"],["a_coins","+500 Koin"],["a_goods","+Barang Dagang"],["a_repup","Reputasi +25"],["a_repdown","Reputasi -25"],
	["a_level","Village Lv 3"],["a_day","Hari Berikut"],["a_accept","Terima Misi Daerah"],["a_fill","Penuhi Target"],["a_noon","Jam Siang"],
	["a_reset","Reset Diplomasi"],["a_old15","Buat Save v15"]]

# Wilayah tempat pemain berada, atau semua bila di luar permukiman.
static func _targets() -> Array:
	var here := str(Areas.data().get("settlement", ""))
	return [here] if here != "" else Diplomacy.ids()

static func run(panel, id: String) -> void:
	var main = panel.main
	match id:
		"a_back": panel.page = 0
		"a_tirta", "a_karang", "a_kota":
			Travel.go(main, id.trim_prefix("a_"))
		"a_lead", "a_trade":
			var service := "diplomacy" if id == "a_lead" else "market"
			for npc in Game.npcs.people:
				var d: Dictionary = Game.npcs.people[npc]
				if d.get("service", "") == service and Npcs.here(npc):
					main.player.position = main.world.npcs.at(npc) + Vector2(0, 40)
					Game.msg = "Di dekat " + d.name
					return
			Game.msg = "Pergi ke desa lain atau kota dulu"
		"a_coins": Game.s.coins = int(Game.s.coins) + 500
		"a_goods":
			for sid in Diplomacy.ids():
				for item in Diplomacy.data(sid).buys: Game.add(item, 10, true)
			Game.add("fiber", 20, true)
			Game.msg = "Barang dagang ditambahkan"
		"a_repup", "a_repdown":
			for sid in _targets(): Diplomacy.change_rep(sid, 25 if id == "a_repup" else -25)
			Game.msg = "Reputasi diubah"
		"a_level":
			Game.s.village_level = maxi(3, int(Game.s.village_level))
			Game.msg = "Village Level %d" % int(Game.s.village_level)
		"a_day":
			if Game.s.raid.get("phase", "") == "active":
				Game.msg = "Tunggu raid selesai"
				return
			Day.next()
			Game.s.t = 0.3
			main.world.npcs.reset()
		"a_accept":
			for q in Game.quests:
				if Game.quests[q].has("region"): Quests.accept(q)
		"a_fill":
			for q in Game.quests:
				if Game.quests[q].has("region") and Quests.is_active(q): DebugQuest.fill(main, q)
			Game.msg = "Target misi daerah dipenuhi"
		"a_noon":
			Game.s.t = 0.3
			main.world.npcs.reset()
		"a_reset":
			Game.s.diplo = Diplomacy.blank()
			for q in Game.quests:
				if Game.quests[q].has("region"): Game.s.quests.erase(q)
			Game.msg = "Diplomasi dan misi daerah direset"
		"a_old15": panel.make_old_save(15)
