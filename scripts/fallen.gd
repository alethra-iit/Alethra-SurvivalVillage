class_name Fallen
# Sprite pohon rubuh per arah. Gugus daun dan batang diletakkan dalam 3D
# (x kanan, y tinggi, z mendekati kamera; satuan piksel), diputar ke arah
# jatuh, lalu digambar sebagai pixel art 2D.
const SIZE := 360
const ANGLES: Array[float] = [20.0, 45.0, 70.0, 90.0]
const BARK := ["4b3021", "6b4429", "8d5f36"]
static var cache := {}

# [posisi, jari-jari, palet (kosong = batang)]
static func model(kind: String, v: int) -> Array:
	var out: Array = []
	for y in range(6, 72, 3):
		out.append([Vector3(0, y, 0), 7.5 if y > 10 else 9.0, []])
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(kind + str(v))
	if kind == "tree":
		for i in 90:
			var h := 1.0 - 2.0 * (i + 0.5) / 90.0
			var ring := sqrt(1.0 - h * h)
			var a := i * 2.39996
			var k := 1.0 if i % 3 else 0.6
			out.append([Vector3(cos(a) * ring * 34, 83 + h * [36, 40, 33][v], sin(a) * ring * 34) * Vector3(k, 1, k), 11.0, Nature.LEAF])
	else:
		for tier in 4:
			var base := 88 - tier * 22
			for row in 4:
				var wide := (17 + tier * 8) * (row + 1) / 4.0
				var n := maxi(1, roundi(wide * TAU / 10.0))
				for i in n:
					var a := TAU * i / n + rng.randf()
					out.append([Vector3(cos(a) * wide, base + 34 - row * 10, sin(a) * wide), 7.0, Nature.PINE])
				if v == 1 and row == 3:
					for i in n / 2:
						var a := TAU * i * 2 / n
						out.append([Vector3(cos(a) * wide, base + 7, sin(a) * wide), 4.5, ["b9cbd6", "d5e4ea", "eef6f4", "ffffff"]])
	return out

# Satu frame: {"tex", "offset" untuk Sprite3D, "below" = jangkauan di bawah pangkal}
static func render(kind: String, v: int, d: Vector2, deg: float) -> Dictionary:
	var th := deg_to_rad(deg)
	var s := sin(th)
	var c := cos(th)
	var along := Vector3(d.x, 0, d.y)
	var items: Array = []
	for m: Array in model(kind, v) + [[Vector3(0, 82, 0), 0.0, null]]:
		var p: Vector3 = m[0]
		var a := p.dot(along)
		var side := p - along * a - Vector3(0, p.y, 0)
		var q := side + along * (a * c + p.y * s) + Vector3(0, p.y * c - a * s, 0)
		q.y = maxf(q.y + 30.0 * s * s, 3.0) # bertumpu di tanah, tidak menembus
		var at := Vector2(SIZE / 2 + q.x, SIZE / 2 + q.z * 0.7 - q.y * lerpf(1.0, 0.7, s))
		items.append([q.z * 0.7 + q.y * 0.7, at, m[1], m[2]])
	var centre: Vector2 = items.pop_back()[1]
	items.sort_custom(func(x, y): return x[0] < y[0])
	var im := Nature.blank(SIZE, SIZE)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for it: Array in items:
		var pal: Array = it[3]
		if pal.is_empty():
			Character.blob(im, it[1], it[2], it[2], BARK)
			continue
		var n: Vector2 = (it[1] - centre) / 44.0
		var light := -n.x * 0.6 - n.y
		var tone := 3 if light > 0.65 else (2 if light > -0.2 else 1)
		Nature.clump(im, it[1], it[2], mini(tone, pal.size() - 2), pal, rng)
	if d.y < -0.3 and deg > 60.0: # rebah menjauh: bekas tebangan menghadap kamera
		var cut := Vector2(SIZE / 2 + d.x * 6 * s, SIZE / 2 + d.y * 4 - 22 * s)
		Character.blob(im, cut, 8.0, 6.0, ["bd8a4c", "dcae6a", "f1dfb0"])
	var r := im.get_used_rect().grow(2).intersection(Rect2i(0, 0, SIZE, SIZE))
	var origin := Vector2(SIZE / 2, SIZE / 2) - Vector2(r.position)
	var tex := Nature.finish(im.get_region(r), "fall%s%d%s%d" % [kind, v, d, int(deg)])
	return {"tex": tex, "offset": Vector2(r.size.x / 2.0 - origin.x, origin.y - r.size.y / 2.0),
		"below": maxf(0.0, r.size.y - origin.y) / Billboard.PPU}

static func frames(kind: String, v: int, d: Vector2) -> Array:
	var key := "%s%d_%d" % [kind, v, Character.sector(d)]
	if not cache.has(key):
		var dir := Vector2.from_angle(snappedf(d.angle(), PI / 4))
		cache[key] = ANGLES.map(func(a): return render(kind, v, dir, a))
	return cache[key]
