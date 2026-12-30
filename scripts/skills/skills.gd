extends RefCounted
# Aturan skill tree. Data di data/skills.json.
# Keadaan: s.skills {id: peringkat}, s.skill_points, s.mp, s.cooldowns, s.buffs.

static func rank(id: String) -> int:
	return int(Game.s.get("skills", {}).get(id, 0))

# Jumlah bonus pasif dari semua skill yang dipelajari.
static func bonus(key: String) -> float:
	var sum := 0.0
	var learned: Dictionary = Game.s.get("skills", {})
	for id in learned:
		sum += float(Game.skills.nodes.get(id, {}).get("per", {}).get(key, 0)) * int(learned[id])
	return sum

# Alasan tidak bisa dipelajari, atau "" bila bisa.
static func problem(id: String) -> String:
	var node: Dictionary = Game.skills.nodes[id]
	if rank(id) >= int(node.max): return "Maksimal"
	for need in node.get("requires", {}):
		if rank(need) < int(node.requires[need]):
			return "Butuh %s" % Game.skills.nodes[need].name
	if int(Game.s.skill_points) <= 0: return "Poin habis"
	return ""

static func learn(id: String) -> bool:
	if not Game.skills.nodes.has(id) or problem(id) != "": return false
	Game.s.skill_points = int(Game.s.skill_points) - 1
	Game.s.skills[id] = rank(id) + 1
	Game.msg = "Skill %s peringkat %d" % [Game.skills.nodes[id].name, rank(id)]
	return true

static func reset_all() -> void:
	for id in Game.s.skills:
		Game.s.skill_points = int(Game.s.skill_points) + int(Game.s.skills[id])
	Game.s.skills = {}
	Game.s.buffs = {}
	Game.s.hp = minf(float(Game.s.hp), float(Game.max_hp()))
	Game.s.mp = minf(float(Game.s.mp), Game.max_mp())

static func buff(name: String) -> float:
	return float(Game.s.get("buffs", {}).get(name, 0.0))

# Pengali kerusakan penjaga dan menara selama Seruan Desa.
static func rally_power() -> float:
	return 1.0 + float(Game.skills.abilities.rally.power) if buff("rally") > 0 else 1.0

# Sisa bagian luka pemain (1 = tanpa pengurangan).
static func rally_guard() -> float:
	return 1.0 - float(Game.skills.abilities.rally.guard_of_player) if buff("rally") > 0 else 1.0

# Biaya bahan setelah skill Hemat Bahan.
static func discounted(cost: Dictionary) -> Dictionary:
	var off := bonus("discount")
	var out := {}
	for k in cost:
		out[k] = maxi(1, ceili(float(cost[k]) * (1.0 - off) - 0.001))
	return out

static func tick(delta: float) -> void:
	Game.s.mp = minf(Game.max_mp(), float(Game.s.mp) + (float(Game.skills.mp.regen) + Game.Gear.bonus("mp_regen")) * delta)
	for key in ["cooldowns", "buffs"]:
		var timers: Dictionary = Game.s[key]
		for id in timers.keys():
			timers[id] = float(timers[id]) - delta
			if timers[id] <= 0: timers.erase(id)
