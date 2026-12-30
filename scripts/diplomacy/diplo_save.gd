extends RefCounted
# Migrasi dan pembersihan data Tahap 15 (v16).
const Diplomacy = preload("res://scripts/diplomacy/diplomacy.gd")
const Areas = preload("res://scripts/areas/areas.gd")

static func reset(d: Dictionary) -> void:
	d.diplo = Diplomacy.blank()
	_clear_new_passages(d)

# Hutan, Danau, dan Gunung mendapat pintu baru. Sumber daya lama yang menutupi
# pintu dipindah ke tempat kosong; jumlah dan waktu respawn tidak berubah.
static func _clear_new_passages(d: Dictionary) -> void:
	if not d.get("areas") is Dictionary: return
	for id in ["forest", "lake", "mountain"]:
		var a = d.areas.get(id)
		if not a is Dictionary or not a.get("things") is Array or not a.get("depleted") is Array: continue
		var all: Array = (a.things + a.depleted).filter(func(t): return t is Dictionary and t.has("x") and t.has("y"))
		var rng := RandomNumberGenerator.new()
		rng.seed = hash(id + "/v16")
		for t in all:
			if not Areas.near_passage(Vector2(t.x, t.y), 130.0, id): continue
			var p := _free_spot(rng, id, all)
			if p == Vector2.INF: continue
			t.x = p.x
			t.y = p.y

static func _free_spot(rng: RandomNumberGenerator, id: String, all: Array) -> Vector2:
	var limit := Vector2(Game.areas[id].half[0], Game.areas[id].half[1]) - Vector2(70, 70)
	for attempt in 800:
		var p := Vector2(rng.randf_range(-limit.x, limit.x), rng.randf_range(-limit.y, limit.y))
		if Areas.terrain(p, 40.0, id) or Areas.near_passage(p, 130.0, id): continue
		if all.any(func(o): return p.distance_to(Vector2(o.x, o.y)) < 62): continue
		return p
	return Vector2.INF

static func clean(d: Dictionary) -> void:
	var raw = d.get("diplo")
	var out := Diplomacy.blank()
	if raw is Dictionary:
		out.peace = raw.get("peace") == true
		for id in Diplomacy.ids():
			var rep = _part(raw, "rep").get(id)
			if rep is float or rep is int: out.rep[id] = clampi(int(rep), -100, 100)
			if _part(raw, "pact").get(id) == true: out.pact[id] = true
			if _part(raw, "ally").get(id) == true: out.ally[id] = true
			out.gift_day[id] = _int(_part(raw, "gift_day").get(id))
			var m = _part(raw, "market").get(id)
			if m is Dictionary:
				out.market[id] = {"day":_int(m.get("day")), "bought":_counts(m.get("bought")),
					"sold":_counts(m.get("sold")), "coins":_int(m.get("coins")), "rep":_int(m.get("rep"))}
	d.diplo = out

static func _part(raw: Dictionary, key: String) -> Dictionary:
	return raw[key] if raw.get(key) is Dictionary else {}

static func _counts(value) -> Dictionary:
	var out := {}
	if value is Dictionary:
		for k in value:
			if Game.items.has(k): out[k] = _int(value[k])
	return out

static func _int(value) -> int:
	return int(value) if value is float or value is int else 0
