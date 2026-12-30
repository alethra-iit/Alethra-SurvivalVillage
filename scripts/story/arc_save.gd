extends RefCounted
# Migrasi dan pembersihan data Tahap 16 (v17).
const Arc = preload("res://scripts/story/arc.gd")
const Areas = preload("res://scripts/areas/areas.gd")

static func reset(d: Dictionary) -> void:
	d.arc = Arc.blank()
	_clear_cave_passage(d)

# Gua mendapat pintu Retakan. Sumber daya lama yang menutupinya dipindah.
static func _clear_cave_passage(d: Dictionary) -> void:
	if not d.get("areas") is Dictionary: return
	var a = d.areas.get("cave")
	if not a is Dictionary or not a.get("things") is Array or not a.get("depleted") is Array: return
	var all: Array = (a.things + a.depleted).filter(func(t): return t is Dictionary and t.has("x") and t.has("y"))
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("cave/v17")
	var limit := Vector2(Game.areas.cave.half[0], Game.areas.cave.half[1]) - Vector2(70, 70)
	for t in all:
		if not Areas.near_passage(Vector2(t.x, t.y), 130.0, "cave"): continue
		for attempt in 800:
			var p := Vector2(rng.randf_range(-limit.x, limit.x), rng.randf_range(-limit.y, limit.y))
			if Areas.terrain(p, 40.0, "cave") or Areas.near_passage(p, 130.0, "cave") or Areas.in_arena(p, "cave"): continue
			if all.any(func(o): return p.distance_to(Vector2(o.x, o.y)) < 62): continue
			t.x = p.x
			t.y = p.y
			break

# Pilihan hanya sah bila ada di data; boss terakhir sah bila misinya aktif/selesai.
static func clean(d: Dictionary) -> void:
	var raw = d.get("arc")
	var out := Arc.blank()
	if raw is Dictionary:
		out.slain = raw.get("slain") is bool and raw.slain
		var picked = raw.get("choices")
		if picked is Dictionary:
			for quest in Game.story.choices:
				var key: String = Game.story.choices[quest].key
				if picked.get(key) is String and not Arc.option(quest, picked[key]).is_empty():
					out.choices[key] = picked[key]
	if d.quests.get("m12", {}).get("st", "") == "done": out.slain = true
	d.arc = out
