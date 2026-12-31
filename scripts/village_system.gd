extends RefCounted
# Rekrutmen, profesi, kebutuhan pangan, dan perkembangan desa.
const Weather = preload("res://scripts/time/weather.gd")
const Skills = preload("res://scripts/skills/skills.gd")
const PROFESSIONS = ["farmer", "woodcutter", "miner", "guard"]

# Setengah sisi area bangun (kotak) menurut level desa: 300 di level 1,
# bertambah 60 tiap level, paling besar 600 (level 6).
static func build_half(level := -1) -> float:
	if level < 0: level = int(Game.s.village_level)
	return minf(300.0 + 60.0 * (level - 1), 600.0)

static func housing_capacity() -> int:
	var total := 0
	for b in Game.s.things:
		if b.get("k", "") == "house" and not b.get("under_construction", false) and not b.get("ruined", false):
			total += int(Game.villagers.housing_per_house) * int(b.get("level", 1))
	return total

static func recruit() -> bool:
	if Game.s.residents.size() >= housing_capacity():
		Game.msg = "Rumah tidak cukup. Bangun atau upgrade rumah."
		return false
	if not Game.pay(Game.villagers.recruit_cost):
		return false
	var index: int = Game.s.residents.size()
	var name := str(Game.villagers.names[index % Game.villagers.names.size()])
	var resident := {"id": int(Time.get_ticks_msec()) + index, "name": name,
		"profession":"farmer", "happiness":75, "activity":"idle"}
	Game.s.residents.append(resident)
	add_xp(int(Game.villagers.xp_per_resident))
	Game.msg = "%s bergabung sebagai petani" % name
	return true

static func assign(resident: Dictionary, profession: String) -> bool:
	if not PROFESSIONS.has(profession) or not Game.s.residents.has(resident):
		return false
	resident["profession"] = profession
	resident["activity"] = profession
	Game.msg = "%s ditugaskan: %s" % [resident.name, Game.villagers.professions[profession].name]
	return true

static func add_xp(amount: int) -> void:
	amount = roundi(amount * (1.0 + Skills.bonus("village_xp")))
	Game.s.village_xp = int(Game.s.get("village_xp", 0)) + amount
	while Game.s.village_xp >= int(Game.s.village_level) * 100:
		Game.s.village_xp -= int(Game.s.village_level) * 100
		Game.s.village_level = int(Game.s.village_level) + 1
		Game.msg = "Village Level naik ke %d!" % int(Game.s.village_level)

static func daily_update() -> void:
	var residents: Array = Game.s.residents
	# Penjaga yang terluka pulih saat pagi.
	for r in residents:
		r.erase("hp")
		r.erase("down")
	if residents.is_empty():
		return
	var food_need := int(Game.villagers.food_per_resident) * residents.size()
	var available := Game.count("food")
	var consumed := mini(food_need, available)
	if consumed > 0:
		Game.add("food", -consumed, true)
	var fed := consumed == food_need
	for r in residents:
		r["happiness"] = clampi(int(r.get("happiness", 70)) + (3 if fed else -12), 0, 100)
	if not fed:
		Game.msg = "Makanan kurang! Penduduk kehilangan happiness."
	else:
		Game.msg = "Kebutuhan makanan penduduk terpenuhi (%d)" % food_need
	for profession in PROFESSIONS:
		var workers: Array = residents.filter(func(r): return r.get("profession", "farmer") == profession)
		if workers.is_empty():
			continue
		var cfg: Dictionary = Game.villagers.professions[profession]
		var amount := int(cfg.daily) * workers.size()
		if amount > 0:
			amount += int(Skills.bonus("worker_yield")) * workers.size()
			Game.add(str(cfg.resource), amount)
	add_xp(int(Game.villagers.xp_per_day))

# Warga (selain penjaga) pulang ke rumah saat malam atau cuaca buruk.
static func resting() -> bool:
	return (Game.night() or Weather.bad()) and Game.s.raid.get("phase", "") != "active"

static func activity_target(resident: Dictionary, index: int, player: Vector2) -> Vector2:
	var offset = Vector2(34 + (index % 3) * 15, -38 - (index / 3) * 14)
	var profession = str(resident.get("profession", "farmer"))
	if resting():
		var houses: Array = Game.s.things.filter(func(t): return t.k == "house" and not t.get("under_construction", false) and not t.get("ruined", false))
		if not houses.is_empty():
			var home: Dictionary = houses[index % houses.size()]
			return Vector2(home.x, home.y) + Vector2(-22 + (index / houses.size()) % 3 * 22, 34)
	for thing in Game.s.things:
		if profession == "farmer" and thing.get("k", "") == "farm":
			return Vector2(thing.x, thing.y) + offset
		if profession == "guard" and thing.get("k", "") == "tower":
			return Vector2(thing.x, thing.y) + offset
		if profession == "woodcutter" and thing.get("k", "") == "tree":
			return Vector2(thing.x, thing.y) + offset
		if profession == "miner" and thing.get("k", "") == "rock":
			return Vector2(thing.x, thing.y) + offset
	return player + offset
