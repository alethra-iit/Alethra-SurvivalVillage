extends RefCounted
# Peta awal. Dipakai game baru dan migrasi save lama (hasilnya selalu sama).

static func node(k, p, hp) -> Dictionary:
	var out = {"k":k, "x":p.x, "y":p.y, "hp":hp, "g":-1.0}
	if k == "farm":
		out.merge({"soil":false,"crop":"","growth":0.0,"water":0.0,"fertilized":false})
	return out

# Pohon dan batu versi awal (Tahap 1-5).
static func trees_and_rocks() -> Array:
	var out = []
	var r = RandomNumberGenerator.new()
	r.seed = 7
	for i in 90:
		var p = Vector2(r.randf_range(-1150,1150), r.randf_range(-750,750))
		if p.length() > 300: out.append(node("tree" if p.x < 200 else "rock", p, 3))
	return out

# Sumber daya Tahap 6, tidak menimpa apa pun di "taken". "res" = data/resources.json.
static func extra(res: Dictionary, taken: Array) -> Array:
	var out = []
	var r = RandomNumberGenerator.new()
	r.seed = 11
	for k in res:
		var left = int(res[k].get("count", 0))
		for attempt in 600:
			if left == 0: break
			var p = Vector2(r.randf_range(-1150,1150), r.randf_range(-750,750))
			# Serat dan herbal dekat desa, bijih lebih jauh.
			if p.length() < (330 if res[k].solid == false else 520): continue
			if (taken + out).any(func(t): return p.distance_to(Vector2(t.x, t.y)) < 52): continue
			out.append(node(k, p, res[k].hp))
			left -= 1
	return out

# Pohon/batu yang sudah habis di save lama dijadwalkan muncul kembali.
static func missing(res: Dictionary, things: Array) -> Array:
	var out = []
	for n in trees_and_rocks():
		if not things.any(func(t): return t.k == n.k and absf(t.x - n.x) < 1 and absf(t.y - n.y) < 1):
			out.append({"k":n.k, "x":n.x, "y":n.y, "left":float(res[n.k].respawn)})
	return out
