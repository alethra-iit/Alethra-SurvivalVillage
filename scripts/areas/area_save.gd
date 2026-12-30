extends RefCounted
# Migrasi dan pembersihan data wilayah serta boss di dalam save (v15).
const HOME = "village"

# Save lama: pemain berada di desa, wilayah lain belum dijelajahi.
static func reset(d: Dictionary) -> void:
	d.area = HOME
	d.areas = {}
	d.visited = {HOME:true}
	d.boss = {"kills":0, "ready_day":1}

static func clean(d: Dictionary) -> void:
	if not (d.get("area") is String and Game.areas.has(d.get("area"))):
		d.area = HOME
		d.pos = [0, 60]
		d.enemies = []
	var areas := {}
	if d.get("areas") is Dictionary:
		for id in d.areas:
			var a = d.areas[id]
			if id == HOME or not Game.areas.has(id) or not a is Dictionary: continue
			if not a.get("things") is Array or not a.get("depleted") is Array: continue
			areas[id] = {"things":a.things.filter(_node), "depleted":a.depleted.filter(_node)}
	d.areas = areas
	if not d.get("visited") is Dictionary: d.visited = {}
	d.visited[HOME] = true
	d.visited[d.area] = true
	var boss = d.get("boss")
	if not boss is Dictionary: boss = {}
	d.boss = {"kills":maxi(0, _int(boss.get("kills"), 0)), "ready_day":maxi(1, _int(boss.get("ready_day"), 1))}

static func _node(t) -> bool:
	return t is Dictionary and Game.resources.has(t.get("k", "")) and t.has("x") and t.has("y")

static func _int(value, fallback: int) -> int:
	return int(value) if value is float or value is int else fallback
