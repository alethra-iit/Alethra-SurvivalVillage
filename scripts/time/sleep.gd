extends RefCounted
# Tidur: di dekat Rumah (pulih penuh) atau api unggun desa (pulih setengah).
# Raid malam tidak bisa dilewati: bila belum terjadi, pemain terbangun saat malam.
const Day = preload("res://scripts/time/day.gd")
const Solid = preload("res://scripts/world/solid.gd")
const Areas = preload("res://scripts/areas/areas.gd")
const BuildingSystem = preload("res://scripts/building_system.gd")

static func campfire() -> Vector2:
	return Vector2(Game.calendar.campfire[0], Game.calendar.campfire[1])

# "house", "campfire", atau "" bila tidak di dekat tempat tidur.
static func spot(p: Vector2) -> String:
	if Areas.away(): return ""
	for t in Game.s.things:
		if t.k == "house" and BuildingSystem.working(t) and Solid.reach(t, p) < float(Game.calendar.sleep_reach):
			return "house"
	return "campfire" if p.distance_to(campfire()) < float(Game.calendar.sleep_reach) else ""

# Tombol TIDUR hanya muncul sejak sore di dekat tempat tidur.
static func offered(p: Vector2) -> bool:
	return float(Game.s.t) >= float(Game.calendar.sleep_from) and spot(p) != ""

static func problem(main) -> String:
	var p: Vector2 = main.player.position
	if spot(p) == "": return "Dekati Rumah atau api unggun desa"
	if float(Game.s.t) < float(Game.calendar.sleep_from): return "Belum waktunya tidur"
	if Game.s.raid.get("phase", "") == "active": return "Tidak bisa tidur saat raid"
	for e in main.enemies.alive():
		if e.position.distance_to(p) < float(Game.calendar.sleep_safe): return "Ada monster di dekatmu"
	return ""

static func raid_pending() -> bool:
	return int(Game.s.raid_day) != int(Game.s.day)

static func sleep(main) -> bool:
	var why := problem(main)
	if why != "":
		Game.msg = why
		return false
	if raid_pending():
		var target := maxf(float(Game.s.t), Game.NIGHT + 0.001)
		Day.advance(main, (target - float(Game.s.t)) * float(Game.calendar.day_seconds))
		Game.s.t = target
		main.world.npcs.reset()
		Game.msg = "Kamu terbangun: monster menyerang!"
		return true
	var house := spot(main.player.position) == "house"
	Day.advance(main, (1.0 - float(Game.s.t)) * float(Game.calendar.day_seconds))
	Day.next()
	var ratio := 1.0 if house else float(Game.calendar.campfire_restore)
	Game.s.hp = minf(float(Game.max_hp()), float(Game.s.hp) + Game.max_hp() * ratio)
	Game.s.mp = minf(Game.max_mp(), float(Game.s.mp) + Game.max_mp() * ratio)
	main.player.stamina = Game.max_stamina()
	main.world.npcs.reset()
	main.world.guards.reset()
	main.autosave()
	return true
