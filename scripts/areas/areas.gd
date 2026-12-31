extends RefCounted
# Wilayah dunia. Data: data/areas.json.
# s.things / s.depleted selalu milik desa (ladang, gudang, penduduk tetap jalan saat
# pemain pergi). Wilayah lain disimpan di s.areas[id] = {"things", "depleted"}.
const Cliffs = preload("res://scripts/world/cliffs.gd")
const Gen = preload("res://scripts/world/gen.gd")
const Arc = preload("res://scripts/story/arc.gd")
const Trees = preload("res://scripts/world/trees.gd")
const Solid = preload("res://scripts/world/solid.gd")
const HOME = "village"

static func current() -> String:
	var id := str(Game.s.get("area", HOME))
	return id if Game.areas.has(id) else HOME

static func away() -> bool:
	return current() != HOME

static func data(id := "") -> Dictionary:
	return Game.areas[id if id != "" else current()]

static func indoor() -> bool:
	return data().get("indoor", false)

static func half() -> Vector2:
	return Vector2(data().half[0], data().half[1])

# Sumber daya dan bangunan di wilayah tempat pemain berada.
static func things() -> Array:
	if not away(): return Game.s.things
	ensure(current())
	return Game.s.areas[current()].things

static func depleted() -> Array:
	if not away(): return Game.s.depleted
	ensure(current())
	return Game.s.areas[current()].depleted

# Isi wilayah dibuat saat pertama kali dikunjungi; hasilnya selalu sama.
static func ensure(id: String) -> void:
	if id == HOME or Game.s.areas.has(id): return
	var area := {"things":generate(id), "depleted":[]}
	Trees.mix(area.things, area.depleted)
	Game.s.areas[id] = area

static func generate(id: String) -> Array:
	var out := []
	var d := data(id)
	var limit := Vector2(d.half[0], d.half[1]) - Vector2(70, 70)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(id)
	var nodes: Dictionary = d.get("nodes", {})
	# Jenis langka ditempatkan dulu agar pasti mendapat tempat.
	var kinds := nodes.keys()
	kinds.sort_custom(func(a, b): return int(nodes[a]) < int(nodes[b]))
	for k in kinds:
		var left := int(nodes[k])
		for attempt in 800:
			if left == 0: break
			var p := Vector2(rng.randf_range(-limit.x, limit.x), rng.randf_range(-limit.y, limit.y))
			# Pusat permukiman dibiarkan kosong untuk warga dan lapak.
			if d.has("settlement") and maxf(absf(p.x), absf(p.y)) < 280: continue
			if terrain(p, 40.0, id) or near_passage(p, 130.0, id) or in_arena(p, id): continue
			if out.any(func(t): return p.distance_to(Vector2(t.x, t.y)) < 62): continue
			out.append(Gen.node(k, p, Game.resources[k].hp))
			left -= 1
	return out

# Bentuk tepi air (data/water_shape.json, dibuat tools/make_ground.py): bagian dari
# jari-jari elips "water" per sudut. Gambar dan tabrakan memakai angka yang sama.
static var shapes = null

static func water_scale(angle: float, id := "") -> float:
	if shapes == null:
		shapes = JSON.parse_string(FileAccess.get_file_as_string("res://data/water_shape.json"))
	var list: Array = shapes.get(id if id != "" else current(), [])
	if list.is_empty(): return 1.0
	var at := fposmod(angle, TAU) / TAU * list.size()
	var i := int(at) % list.size()
	return lerpf(list[i], list[(i + 1) % list.size()], at - floorf(at))

static func in_water(p: Vector2, grow := 0.0, id := "") -> bool:
	var d := data(id)
	if not d.has("water"): return false
	var w: Array = d.water
	var offset := p - Vector2(w[0], w[1])
	var radius := Vector2(w[2], w[3])
	var f := water_scale((offset / radius).angle(), id)
	return (offset / (radius * f + Vector2(grow, grow))).length_squared() < 1.0

# Telapak kaki pemain relatif terhadap posisinya (sprite berakhir 14 px di bawah).
const SOLES := [Vector2(-7, 10), Vector2(7, 10), Vector2(-7, 14), Vector2(0, 14), Vector2(7, 14)]

# Seberapa dalam kaki di posisi p masuk ke air atau tebing tepinya (> 0 = masuk).
# Tebing digambar di luar garis air, paling lebar di sisi utara (tools/make_ground.py).
static func wet_depth(p: Vector2, id := "") -> float:
	var d := data(id)
	if not d.has("water"): return -1.0
	var w: Array = d.water
	var center := Vector2(w[0], w[1])
	var radius := Vector2(w[2], w[3])
	var deepest := -INF
	for sole in SOLES:
		var offset: Vector2 = p + sole - center
		var angle := (offset / radius).angle()
		var bank := 4.0 + 8.0 * maxf(0.0, -sin(angle))
		var edge := radius * water_scale(angle, id) + Vector2(bank, bank)
		deepest = maxf(deepest, 1.0 - (offset / edge).length())
	return deepest

# Air dan tebing tidak bisa dilewati.
static func terrain(p: Vector2, grow := 0.0, id := "") -> bool:
	if in_water(p, grow, id): return true
	for w in data(id).get("walls", []):
		if Cliffs.hits(w, p, grow): return true
	var town: String = data(id).get("settlement", "")
	if town != "":
		var stall: Array = Game.settlements.list[town].stall
		var counter := Rect2(Solid.STALL.position + Vector2(stall[0], stall[1]), Solid.STALL.size)
		if Solid.body(p).intersects(counter) if grow <= 0.0 else counter.grow(grow + 10).has_point(p): return true
		var foot: Rect2 = Solid.town_foot(town)
		for h in Game.settlements.list[town].houses:
			if Rect2(foot.position + Vector2(h[0], h[1]), foot.size).grow(grow + 10).has_point(p): return true
			# Benda tipis diuji dengan kotak kaki, supaya tetap pipih (grow > 0 = mencari tempat kosong).
			for thin in Solid.TOWN_EXTRA.get(town, []):
				var r := Rect2(thin.position + Vector2(h[0], h[1]), thin.size)
				if Solid.body(p).intersects(r) if grow <= 0.0 else r.grow(grow + 10).has_point(p): return true
	return false

static func water_near(p: Vector2, reach: float) -> Vector2:
	for i in 16:
		var at := p + Vector2.from_angle(i * TAU / 16) * reach
		if in_water(at): return at
	return Vector2.INF

static func in_arena(p: Vector2, id := "") -> bool:
	var d := data(id)
	if not d.has("boss"): return false
	return p.distance_to(Vector2(d.boss.x, d.boss.y)) < float(d.boss.arena)

static func rect(row: Array) -> Rect2:
	return Rect2(row[0], row[1], row[2], row[3])

static func exit_at(p: Vector2):
	for e in data().exits:
		if Arc.exit_open(e) and rect(e.rect).has_point(p): return e
	return null

# Dekat pintu keluar atau titik datang (tidak diisi sumber daya atau monster).
# Papan penunjuk di pintu yang terbuka: di pinggir jalan, sedikit ke dalam wilayah.
static func signs() -> Array:
	var out := []
	for e in data().exits:
		if not Arc.exit_open(e): continue
		var r := rect(e.rect)
		var c := r.get_center()
		var inward := Vector2.ZERO
		if r.size.x > r.size.y: inward = Vector2(140, 62 if c.y < 0 else -50)
		else: inward = Vector2(95 if c.x < 0 else -95, -96)
		out.append({"at":c + inward, "text":"Ke %s" % Game.areas[e.to].name})
	return out

# Alas papan (tiang) padat seperti benda.
static func sign_hit(area: Rect2) -> bool:
	return signs().any(func(s): return Rect2(s.at + Vector2(-72, 14), Vector2(144, 12)).intersects(area))

static func near_passage(p: Vector2, reach: float, id := "") -> bool:
	var key := id if id != "" else current()
	for e in data(key).exits:
		if rect(e.rect).grow(reach).has_point(p): return true
		for other in data(e.to).exits:
			if other.to == key and p.distance_to(Vector2(other.arrive[0], other.arrive[1])) < reach: return true
	return false

# Pusat pintu pertama pada rute terpendek dari wilayah ini ke "to".
static func way_to(to: String) -> Vector2:
	var from := current()
	var first := {from: Vector2.ZERO}
	var queue := [from]
	while not queue.is_empty():
		var at: String = queue.pop_front()
		for e in data(at).exits:
			if first.has(e.to) or not Arc.exit_open(e): continue
			first[e.to] = rect(e.rect).get_center() if at == from else first[at]
			queue.append(e.to)
	return first.get(to, Vector2.ZERO)

static func way_home() -> Vector2:
	return way_to(HOME)
