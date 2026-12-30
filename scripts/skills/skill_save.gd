extends RefCounted
# Migrasi dan pembersihan data skill di dalam save (v13).

# Save lama: level yang sudah dicapai tetap mendapat poin skill. MP -1 = penuh.
static func reset(d: Dictionary) -> void:
	d.skills = {}
	d.skill_points = maxi(0, int(d.get("lvl", 1)) - 1) * int(Game.skills.points_per_level)
	d.mp = -1.0
	d.cooldowns = {}
	d.buffs = {}

# Data rusak atau tidak dikenal dibuang; JSON membaca angka sebagai float.
static func clean(d: Dictionary) -> void:
	var learned := {}
	if d.get("skills") is Dictionary:
		for id in d.skills:
			if Game.skills.nodes.has(id) and _num(d.skills[id]) >= 1:
				learned[id] = mini(int(d.skills[id]), int(Game.skills.nodes[id].max))
	d.skills = learned
	d.skill_points = maxi(0, int(_num(d.get("skill_points"))))
	d.mp = _num(d.get("mp"), -1.0)
	for key in ["cooldowns", "buffs"]:
		var timers := {}
		if d.get(key) is Dictionary:
			for id in d[key]:
				var known: bool = Game.skills.abilities.has(id)
				if known and _num(d[key][id]) > 0:
					var limit: float = float(Game.skills.abilities[id].cooldown)
					timers[id] = minf(_num(d[key][id]), limit)
		d[key] = timers

static func _num(value, fallback := 0.0) -> float:
	return float(value) if value is float or value is int else fallback
