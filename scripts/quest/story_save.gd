extends RefCounted
# Migrasi dan pembersihan data Tahap 11 di dalam save.
const Relations = preload("res://scripts/npc/relations.gd")

# Save sebelum v12 belum punya cerita: mulai dari awal dengan koin awal.
static func reset(d: Dictionary, defaults: Dictionary) -> void:
	d.coins = defaults.coins
	d.npcs = {}
	d.quests = {}
	d.tracked = ""

# JSON membaca angka sebagai float; data rusak atau tidak dikenal dibuang.
static func clean(d: Dictionary, defaults: Dictionary) -> void:
	d.coins = maxi(0, _int(d.get("coins"), defaults.coins))
	d.tracked = str(d.get("tracked", ""))
	var people := {}
	if d.get("npcs") is Dictionary:
		for id in d.npcs:
			var e = d.npcs[id]
			if not Game.npcs.people.has(id) or not e is Dictionary: continue
			people[id] = {"rel":clampi(_int(e.get("rel"), 0), 0, int(Game.npcs.relations.max)),
				"talk_day":_int(e.get("talk_day"), 0), "gift_day":_int(e.get("gift_day"), 0),
				"rewarded":e.get("rewarded") == true}
	d.npcs = people
	var quests := {}
	if d.get("quests") is Dictionary:
		for id in d.quests:
			var e = d.quests[id]
			if not Game.quests.has(id) or not e is Dictionary or not e.get("st") in ["active", "done"]: continue
			var old = e.get("p") if e.get("p") is Array else []
			var counts := []
			for i in Game.quests[id].objectives.size():
				counts.append(_int(old[i], 0) if i < old.size() else 0)
			quests[id] = {"st":e.st, "p":counts, "day":_int(e.get("day"), 0), "times":_int(e.get("times"), 0)}
	d.quests = quests

static func _int(value, fallback: int) -> int:
	return int(value) if value is float or value is int else fallback
