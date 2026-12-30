extends RefCounted
# Halaman "Skill" di panel debug.
const Skills = preload("res://scripts/skills/skills.gd")
const Abilities = preload("res://scripts/skills/abilities.gd")
const ACTIONS = [["k_back","< Kembali"],["k_points","+5 Poin Skill"],["k_all","Pelajari Semua"],["k_reset","Reset Skill"],["k_full","Isi HP/TNG/MP"],
	["k_empty","Kosongkan TNG/MP"],["k_cd","Hapus Cooldown"],["k_ring","Kepung Monster"],["k_farm","Lahan Uji"],["k_cast_whirl","Pakai Pusaran"],
	["k_cast_wind","Pakai Napas"],["k_cast_rain","Pakai Hujan"],["k_cast_rally","Pakai Seruan"],["k_old12","Buat Save v12"]]

static func run(panel, id: String) -> void:
	var main = panel.main
	match id:
		"k_back": panel.page = 0
		"k_points":
			Game.s.skill_points = int(Game.s.skill_points) + 5
			Game.msg = "Poin skill: %d" % Game.s.skill_points
		"k_all":
			for node in Game.skills.nodes: Game.s.skills[node] = int(Game.skills.nodes[node].max)
			Game.msg = "Semua skill maksimal"
		"k_reset":
			Skills.reset_all()
			Game.msg = "Skill direset, poin dikembalikan"
		"k_full":
			Game.s.hp = Game.max_hp()
			Game.s.mp = Game.max_mp()
			main.player.stamina = Game.max_stamina()
		"k_empty":
			Game.s.mp = 0.0
			main.player.stamina = 0.0
		"k_cd":
			Game.s.cooldowns = {}
			Game.msg = "Cooldown dihapus"
		"k_ring":
			for i in 6:
				main.enemies.spawn("goblin", main.player.position + Vector2.from_angle(i * TAU / 6) * 75.0, false)
		"k_farm":
			for i in 3:
				var plot = main.world.Gen.node("farm", main.player.position + Vector2(-60 + 60 * i, -70), Game.buildings.farm.hp)
				plot.merge({"level":1,"paid":{},"rotation":0,"under_construction":false,"construction_left":0.0,
					"soil":true,"crop":"carrot","growth":0.2,"water":0.0,"fertilized":false}, true)
				Game.s.things.append(plot)
			Game.msg = "3 petak wortel dibuat"
		"k_old12": panel.make_old_save(12)
		_:
			var ability := id.trim_prefix("k_cast_")
			panel.open = false
			Abilities.cast(ability, main)
