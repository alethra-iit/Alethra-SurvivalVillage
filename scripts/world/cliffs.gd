extends RefCounted
# Tebing batu (data "walls" di areas.json: x, y, r). Alasnya poligon tidak beraturan
# di dalam lingkaran r; poligon yang sama dipakai untuk tabrakan dan gambar.
const ROCK = preload("res://assets/sprites/ground_rock.png")
const FEET := Vector2(0, 14)  # gambar digeser ke telapak kaki karakter
const SIDES := 11
static var prints := {}
static var meshes := {}

static func variant(wall: Array) -> int:
	# Bergiliran sesuai urutan di areas.json: datar, runcing, bertingkat, gugusan.
	for id in Game.areas:
		var i: int = Game.areas[id].get("walls", []).find(wall)
		if i >= 0: return i % 4
	return 0

static func _ring(rng: RandomNumberGenerator, c: Vector2, r: float, squash: float, n := SIDES) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in n:
		var a := (i + rng.randf_range(-0.3, 0.3)) * TAU / n
		out.append(c + Vector2(cos(a), sin(a) * squash) * r * rng.randf_range(0.8, 1.0))
	return out

# Alas dalam koordinat posisi pemain (dipakai tabrakan).
static func footprint(wall: Array) -> PackedVector2Array:
	var key := str(wall)
	if not prints.has(key):
		var rng := RandomNumberGenerator.new()
		rng.seed = hash(key)
		prints[key] = _ring(rng, Vector2(wall[0], wall[1]), float(wall[2]), [0.82, 0.95, 0.9, 0.75][variant(wall)])
	return prints[key]

static func hits(wall: Array, p: Vector2, grow: float) -> bool:
	if p.distance_to(Vector2(wall[0], wall[1])) >= float(wall[2]) + grow: return false
	var poly := footprint(wall)
	if Geometry2D.is_point_in_polygon(p, poly): return true
	if grow <= 0.0: return false
	for i in poly.size():
		if Geometry2D.get_closest_point_to_segment(p, poly[i], poly[(i + 1) % poly.size()]).distance_to(p) < grow: return true
	return false

static func _tris(out: Array, pts: Array, col: Color) -> void:
	var index := PackedInt32Array()
	for i in range(1, pts.size() - 1): index.append_array([0, i, i + 1])
	var verts := PackedVector2Array(pts)
	var uv := PackedVector2Array()
	for v in verts: uv.append(v / 512.0)
	out.append({"v":verts, "i":index, "uv":uv, "c":col})

# Satu bongkah: sisi tegak (kiri terang, kanan gelap), lalu muka atas.
static func _block(out: Array, lines: Array, rng: RandomNumberGenerator, base: PackedVector2Array, height: float, shrink: float, col: Color) -> PackedVector2Array:
	var c := Vector2.ZERO
	for p in base: c += p / base.size()
	var top := PackedVector2Array()
	for p in base: top.append(c + (p - c) * shrink * rng.randf_range(0.9, 1.08) - Vector2(0, height * rng.randf_range(0.8, 1.15)))
	var order := range(base.size())
	order.sort_custom(func(a, b): return base[a].y + base[(a + 1) % base.size()].y < base[b].y + base[(b + 1) % base.size()].y)
	for i in order:
		var j: int = (i + 1) % base.size()
		var normal := (base[j] - base[i]).orthogonal().normalized()
		if normal.dot((base[i] + base[j]) / 2.0 - c) < 0: normal = -normal
		var shade := clampf(0.12 - normal.x * 0.38 - maxf(normal.y, 0.0) * 0.16, -0.45, 0.3)
		var side := col.lightened(shade) if shade > 0 else col.darkened(-shade)
		var mid_a := base[i].lerp(top[i], 0.5) + normal * 4.0
		var mid_b := base[j].lerp(top[j], 0.45) + normal * 2.0
		_tris(out, [base[i], base[j], mid_b, mid_a], side.darkened(0.12))
		_tris(out, [mid_a, mid_b, top[j], top[i]], side)
		if normal.y > -0.2:
			lines.append([PackedVector2Array([top[i], mid_a, base[i], base[j]]), col.darkened(0.6), 2.0, out.size()])
			if rng.randf() < 0.45:  # retakan
				var from := top[i].lerp(top[j], rng.randf_range(0.3, 0.7))
				var to := from.lerp(base[i].lerp(base[j], 0.5), rng.randf_range(0.4, 0.8))
				lines.append([PackedVector2Array([from, from.lerp(to, 0.5) + Vector2(5, 0), to]), col.darkened(0.5), 2.0, out.size()])
	var cap := [c - Vector2(0, height)]
	cap.append_array(Array(top))
	cap.append(top[0])
	_tris(out, cap, col.lightened(0.28))
	var rim := PackedVector2Array(top)
	rim.append(top[0])
	lines.append([rim, col.lightened(0.45), 2.0, out.size()])
	return top

static func _build(wall: Array, indoor: bool) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(str(wall) + "rupa")
	var col := Color("494053") if indoor else Color("777064")
	var base := PackedVector2Array()
	for p in footprint(wall): base.append(p + FEET)
	var c := Vector2(wall[0], wall[1]) + FEET
	var r := float(wall[2])
	var h := clampf(r * 0.5, 36.0, 62.0)
	var out := []
	var lines := []
	match variant(wall):
		0:  # dataran tinggi
			_block(out, lines, rng, base, h, 0.84, col)
		1:  # puncak runcing
			_block(out, lines, rng, base, h * 0.6, 0.8, col)
			for o in [Vector2(-0.3, -0.2), Vector2(0.32, -0.05), Vector2(-0.02, 0.14)]:
				var at: Vector2 = c + o * r - Vector2(0, h * 0.6)
				_block(out, lines, rng, _ring(rng, at, r * 0.34, 0.7, 6), h * rng.randf_range(0.8, 1.3), 0.18, col.lightened(0.04))
		2:  # bertingkat
			_block(out, lines, rng, base, h * 0.55, 0.86, col.darkened(0.06))
			_block(out, lines, rng, _ring(rng, c + Vector2(-0.12 * r, -h * 0.55 - 0.08 * r), r * 0.55, 0.7, 8), h * 0.7, 0.75, col)
		3:  # gugusan bongkah
			_block(out, lines, rng, base, h * 0.3, 0.88, col.darkened(0.14))
			for o in [Vector2(-0.28, -0.22), Vector2(0.34, -0.08), Vector2(-0.14, 0.24)]:
				var at: Vector2 = c + o * r - Vector2(0, h * 0.3)
				_block(out, lines, rng, _ring(rng, at, r * 0.42, 0.75, 7), h * rng.randf_range(0.55, 0.95), 0.62, col)
	# Kerikil di kaki tebing; kristal di gua.
	for i in 7:
		var k := rng.randi_range(0, base.size() - 1)
		if base[k].y > c.y:
			_block(out, lines, rng, _ring(rng, base[k].lerp(c, 0.04), rng.randf_range(7, 13), 0.6, 6), 8.0, 0.6, col.lightened(0.06))
	if indoor:
		for i in 3:
			var at := c + Vector2(rng.randf_range(-0.6, 0.6) * r, rng.randf_range(0.35, 0.55) * r)
			_tris(out, [at + Vector2(-5, 0), at + Vector2(1, -22), at + Vector2(6, 0)], Color("8fdcff"))
	return [out, lines]

static func shadow(w: CanvasItem, wall: Array) -> void:
	var pts := PackedVector2Array()
	for p in footprint(wall): pts.append(p + FEET + Vector2(12, 8))
	w.draw_colored_polygon(pts, Color(0, 0, 0, 0.3))

static func paint(w: CanvasItem, wall: Array, indoor: bool) -> void:
	var key := str(wall)
	if not meshes.has(key): meshes[key] = _build(wall, indoor)
	var faces: Array = meshes[key][0]
	var lines: Array = meshes[key][1]
	var next := 0
	for n in faces.size() + 1:
		while next < lines.size() and lines[next][3] == n:
			w.draw_polyline(lines[next][0], lines[next][1], lines[next][2])
			next += 1
		if n == faces.size(): break
		var f: Dictionary = faces[n]
		RenderingServer.canvas_item_add_triangle_array(w.get_canvas_item(), f.i, f.v,
			PackedColorArray([f.c]), f.uv, PackedInt32Array(), PackedFloat32Array(), ROCK.get_rid())
