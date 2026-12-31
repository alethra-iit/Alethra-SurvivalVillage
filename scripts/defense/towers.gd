extends RefCounted
# Menara yang menembak sendiri. Kekuatan dari "attack" di data/buildings.json.

const Skills = preload("res://scripts/skills/skills.gd")
const Solid = preload("res://scripts/world/solid.gd")

static func stats(t: Dictionary) -> Dictionary:
	var a: Dictionary = Game.buildings[t.k].attack
	var extra := int(t.get("level", 1)) - 1
	return {"dmg":float(a.dmg) + float(a.dmg_per_level) * extra,
		"range":float(a.range) + float(a.range_per_level) * extra, "cd":float(a.cd), "color":Color(str(a.color))}

static func can_fire(t: Dictionary) -> bool:
	if t.get("ruined", false): return false
	# Saat di-upgrade tetap menembak; saat pertama dibangun belum.
	return not t.get("under_construction", false) or t.get("upgrade_pending", false)

static func tick(delta: float, enemies: Array, shots: Array) -> void:
	for t in Game.s.things:
		if not Game.buildings.get(t.k, {}).has("attack") or not can_fire(t): continue
		t.cd = float(t.get("cd", 0.0)) - delta
		if t.cd > 0: continue
		var s := stats(t)
		var at := Vector2(t.x, t.y)
		var best = null
		var reach: float = s.range
		for e in enemies:
			var d: float = e.position.distance_to(at)
			if e.active and d < reach:
				reach = d
				best = e
		if best != null:
			best.hurt(s.dmg * Skills.rally_power())
			shots.append([at + Solid.SHOT.get(t.k, Vector2(0, -24)), best.position, 0.15, s.color])
			t.cd = s.cd
