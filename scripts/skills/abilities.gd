extends RefCounted
# Empat ability aktif: syarat, biaya, cooldown, dan efeknya.
const Skills = preload("res://scripts/skills/skills.gd")
const Farming = preload("res://scripts/farming.gd")
const Areas = preload("res://scripts/areas/areas.gd")

static func data(id: String) -> Dictionary:
	return Game.skills.abilities[id]

static func rank(id: String) -> int:
	return Skills.rank(data(id).node)

static func learned() -> Array:
	return Game.skills.abilities.keys().filter(func(id): return rank(id) > 0)

# Nilai menurut peringkat.
static func value(id: String, key: String) -> float:
	return float(data(id)[key][maxi(0, rank(id) - 1)])

static func cooldown(id: String) -> float:
	return float(Game.s.cooldowns.get(id, 0.0))

static func resource(id: String, player) -> float:
	return player.stamina if data(id).cost_type == "stamina" else float(Game.s.mp)

static func cost_text(id: String) -> String:
	var d := data(id)
	return "%d %s" % [int(d.cost), "tenaga" if d.cost_type == "stamina" else "MP"]

# Tanaman belum matang di sekitar p.
static func rain_targets(p: Vector2) -> Array:
	var reach := float(data("rain").radius)
	if Areas.away(): return []
	return Game.s.things.filter(func(t):
		return t.k == "farm" and not t.get("ruined", false) and str(t.get("crop", "")) != "" \
			and float(t.get("growth", 0.0)) < 1.0 and p.distance_to(Vector2(t.x, t.y)) <= reach)

static func problem(id: String, main) -> String:
	if rank(id) <= 0: return "Belum dipelajari"
	if cooldown(id) > 0: return "Masih cooldown %d dtk" % ceili(cooldown(id))
	if resource(id, main.player) < float(data(id).cost):
		return "Tenaga kurang" if data(id).cost_type == "stamina" else "MP kurang"
	if id == "wind" and Game.s.hp >= Game.max_hp() and main.player.stamina >= Game.max_stamina():
		return "HP dan tenaga masih penuh"
	if id == "rain" and rain_targets(main.player.position).is_empty():
		return "Tidak ada tanaman yang tumbuh di dekat sini"
	return ""

# Biaya dan cooldown hanya terpakai bila ability benar-benar aktif.
static func cast(id: String, main) -> bool:
	if not Game.skills.abilities.has(id): return false
	var why := problem(id, main)
	if why != "":
		Game.msg = why
		return false
	var d := data(id)
	if d.cost_type == "stamina": main.player.stamina -= float(d.cost)
	else: Game.s.mp = float(Game.s.mp) - float(d.cost)
	Game.s.cooldowns[id] = float(d.cooldown)
	Game.msg = Game.skills.nodes[d.node].name + "!"
	match id:
		"whirl": _whirl(main)
		"wind": _wind(main)
		"rain": _rain(main)
		"rally": _rally(main)
	return true

static func _whirl(main) -> void:
	var at: Vector2 = main.player.position
	var reach := float(data("whirl").radius)
	var damage: float = Game.atk() * value("whirl", "mult") * (1.0 + Skills.bonus("dmg"))
	main.fx.add("whirl", at, 0.45, reach)
	for e in main.enemies.alive():
		if at.distance_to(e.position) < reach + e.d.size - 13:
			main.fx.add("hit", e.position, 0.3, e.d.size)
			e.hurt(damage)

static func _wind(main) -> void:
	var heal: float = Game.max_hp() * value("wind", "heal") * (1.0 + Game.Gear.bonus("heal"))
	Game.s.hp = minf(float(Game.max_hp()), float(Game.s.hp) + heal)
	main.player.stamina = minf(Game.max_stamina(), main.player.stamina + value("wind", "stamina"))
	main.fx.add("heal", main.player.position, 1.0, 26.0)

static func _rain(main) -> void:
	for plot in rain_targets(main.player.position):
		plot.water = Farming.water_time()
		plot.growth = minf(1.0, float(plot.get("growth", 0.0)) + value("rain", "boost"))
		main.fx.add("rain", Vector2(plot.x, plot.y), 1.4, 30.0)
	main.fx.add("ring", main.player.position, 0.6, float(data("rain").radius), Color("5ab4ff"))

static func _rally(main) -> void:
	Game.s.buffs["rally"] = value("rally", "duration")
	main.fx.add("ring", main.player.position, 0.8, 260.0, Color("ffd34e"))
