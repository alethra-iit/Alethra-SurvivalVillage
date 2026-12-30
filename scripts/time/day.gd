extends RefCounted
# Pergantian hari dan lompatan waktu (tidur).
const Calendar = preload("res://scripts/time/calendar.gd")
const Weather = preload("res://scripts/time/weather.gd")
const Farming = preload("res://scripts/farming.gd")
const Village = preload("res://scripts/village_system.gd")
const BuildingSystem = preload("res://scripts/building_system.gd")
const Skills = preload("res://scripts/skills/skills.gd")
const Diplomacy = preload("res://scripts/diplomacy/diplomacy.gd")
const Arc = preload("res://scripts/story/arc.gd")
const AwayRaid = preload("res://scripts/defense/away.gd")

static func next() -> void:
	var old_season := Calendar.season_index()
	# Raid yang tidak dihadiri diselesaikan oleh pertahanan desa.
	AwayRaid.settle()
	Game.s.t = 0.0
	Game.s.day = int(Game.s.day) + 1
	Weather.next_day()
	Game.add("wood", 3 * Game.population())
	Game.add("food", Game.population())
	Farming.daily_produce()
	Village.daily_update()
	Diplomacy.daily()
	Arc.daily()
	if Calendar.season_index() != old_season:
		Game.msg = "Musim %s tiba. %s" % [Calendar.season().name, Calendar.season().desc]

# Jalankan tanaman, konstruksi, sumber daya, dan cooldown selama "seconds"
# detik permainan, langkah 1 detik agar air dan pertumbuhan dihitung wajar.
static func advance(main, seconds: float) -> void:
	var left := seconds
	while left > 0.0:
		var step := minf(1.0, left)
		left -= step
		Farming.tick(step)
		BuildingSystem.tick(step)
		main.world.respawn(step, main.player.position)
		Skills.tick(step)
