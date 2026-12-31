extends RefCounted
# Tanah, tepian, air, dan hiasan. Semua gambarnya dari tools/make_ground.py.
const Areas = preload("res://scripts/areas/areas.gd")
const Village = preload("res://scripts/village_system.gd")
const GRASS = preload("res://assets/sprites/ground_grass.png")
const ROCK = preload("res://assets/sprites/ground_rock.png")
const DIRT = preload("res://assets/sprites/ground_dirt.png")
const COBBLE = preload("res://assets/sprites/ground_cobble.png")
const DECO = preload("res://assets/sprites/ground_deco.png")
const PATCH = preload("res://assets/sprites/ground_patch.png")
const EDGE = preload("res://assets/sprites/ground_edge.png")
# Kolam dipanggang per wilayah yang punya "water" di areas.json: [air+tebing, rumput bibir].
const WATERS := {
	"lake": [preload("res://assets/sprites/water_lake.png"), preload("res://assets/sprites/water_lake_rim.png")],
	"tirta": [preload("res://assets/sprites/water_tirta.png"), preload("res://assets/sprites/water_tirta_rim.png")],
}

# Per wilayah: tekstur dasar, warna jalan, tekstur jalan, tepi berumput, hiasan satuan, bunga, rumput tinggi.
const STYLE := {
	"village": [GRASS, "c4ad6c", DIRT, true, [0, 0, 0, 1, 1, 12, 12, 14, 6, 5, 16], [2, 3, 4, 13, 14], [10, 11]],
	"forest": [GRASS, "a38d5c", DIRT, true, [0, 0, 1, 1, 12, 16, 16, 7, 8, 8, 6], [2, 4, 14], [10, 11]],
	"lake": [GRASS, "ccb878", DIRT, true, [0, 0, 1, 1, 12, 6, 5, 14], [2, 3, 4, 14], [10, 11]],
	"mountain": [ROCK, "b8ae8a", DIRT, false, [6, 6, 5, 5, 15, 17, 0], [], [17]],
	"cave": [ROCK, "7c6f7c", DIRT, false, [6, 6, 5, 15, 9], [], []],
	"tirta": [GRASS, "ccb878", DIRT, true, [0, 0, 1, 12, 14, 6, 16], [2, 3, 4, 13], [10, 11]],
	"karang": [ROCK, "c2a574", DIRT, false, [6, 6, 5, 15, 8, 17], [], [17]],
	"kota": [ROCK, "c8c0a0", COBBLE, false, [6, 0, 0, 5], [2, 13], []],
	"rift": [ROCK, "76588f", COBBLE, false, [9, 9, 6, 5], [], []],
}
const TINTED := [0, 1, 10, 11]  # rumput abu-abu yang diwarnai musim
const BLOOMS := [2, 3, 4, 7, 13, 14]  # hilang saat musim dingin
const TILE := 512.0
const CHUNK := 256.0
const ROAD_HALF := 32.0
const TOWN_AT := Vector2(0, -20)
const TOWN_R := 230.0
static var cache := {}  # kunci pintu terbuka -> jalan dan letak hiasan: dihitung sekali saja

# Warna diterangkan sedikit karena tekstur pengali menggelapkannya.
static func _lit(c: Color) -> Color:
	return Color(minf(c.r * 1.11, 1.0), minf(c.g * 1.11, 1.0), minf(c.b * 1.11, 1.0), c.a)

static func polygon(w: CanvasItem, points: PackedVector2Array, tex: Texture2D, col: Color) -> void:
	var uv := PackedVector2Array()
	for p in points: uv.append(p / TILE)
	w.draw_colored_polygon(points, _lit(col), uv, tex)

static func ellipse(w: CanvasItem, c: Vector2, r: Vector2, tex: Texture2D, col: Color) -> void:
	var points := PackedVector2Array()
	for i in 48: points.append(c + Vector2.from_angle(i * TAU / 48) * r)
	polygon(w, points, tex, col)

# Kotak bertepi tidak rata (alun-alun desa dan permukiman). r = setengah sisi.
static func _boxy(c: Vector2, r: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	var corners := [Vector2(-r, -r), Vector2(r, -r), Vector2(r, r), Vector2(-r, r)]
	for side in 4:
		var a: Vector2 = corners[side]
		var b: Vector2 = corners[(side + 1) % 4]
		var out := (b - a).normalized().orthogonal()
		for i in 24:
			var wave := 5.0 * sin(i * 1.3 + side) + 3.0 * sin(i * 2.9) if i > 0 else 0.0
			points.append(c + a.lerp(b, i / 24.0) + out * wave)
	return points

# Jarak "kotak" dari pusat desa.
static func _square_dist(p: Vector2) -> float:
	return maxf(absf(p.x), absf(p.y))

# Dasar wilayah, alun-alun desa (bila "plaza" diisi), lalu bercak warna.
static func base(w: CanvasItem, half: Vector2, col: Color, view: Rect2, plaza := Color(0, 0, 0, 0)) -> void:
	var style: Array = STYLE[Areas.current()]
	w.draw_texture_rect(style[0], Rect2(-half, half * 2), true, _lit(col))
	var plan := _roads()
	if plaza.a > 0.0:
		polygon(w, _boxy(Vector2.ZERO, Village.build_half()), GRASS, plaza)
		_each(plan.rim, view, func(e): _clump(w, e[0], e[1], _lit(plaza)))
	var grassy: bool = style[3]
	_each(plan.patch, view, func(e):
		var under := plaza if plaza.a > 0.0 and _square_dist(e[0]) < Village.build_half() - 40.0 else col
		var shade: Color
		if e[2] == 0: shade = under.darkened(0.11)
		elif e[2] == 1: shade = under.lightened(0.07)
		else: shade = under.lerp(Color("c2ae52") if grassy else Color("69893c"), 0.22)
		shade.a = 0.6
		w.draw_texture_rect_region(PATCH, Rect2(e[0] - Vector2(64, 48), Vector2(128, 96)), Rect2(e[1] * 64, 0, 64, 48), _lit(shade)))

static func _clump(w: CanvasItem, p: Vector2, cell: int, tint: Color) -> void:
	w.draw_texture_rect_region(EDGE, Rect2(p - Vector2(16, 14), Vector2(32, 28)), Rect2(cell * 16, 0, 16, 14), tint)

static func _add(buckets: Dictionary, p: Vector2, entry: Array) -> void:
	var key := Vector2i((p / CHUNK).floor())
	if not buckets.has(key): buckets[key] = []
	buckets[key].append(entry)

static func _each(buckets: Dictionary, view: Rect2, draw: Callable) -> void:
	for y in range(floori(view.position.y / CHUNK), ceili(view.end.y / CHUNK)):
		for x in range(floori(view.position.x / CHUNK), ceili(view.end.x / CHUNK)):
			for entry in buckets.get(Vector2i(x, y), []): draw.call(entry)

static func _in_road(roads_made: Array, p: Vector2, margin: float) -> bool:
	return roads_made.any(func(road): return _near(road, p, margin))

static func _near(road: Dictionary, p: Vector2, margin: float) -> bool:
	var pts: PackedVector2Array = road.points
	for i in pts.size() - 1:
		var reach: float = road.widths[i] + margin
		if absf(p.x - pts[i].x) > reach + 24.0 or absf(p.y - pts[i].y) > reach + 24.0: continue
		if Geometry2D.get_closest_point_to_segment(p, pts[i], pts[i + 1]).distance_to(p) < reach: return true
	return false

# Letak bercak, rumput tepi jalan, dan hiasan. Acaknya tetap per wilayah.
static func _plan(roads_made: Array) -> Dictionary:
	var id := Areas.current()
	var style: Array = STYLE[id]
	var half := Areas.half()
	var town: bool = Areas.data().get("settlement", "") != ""
	var village := id == Areas.HOME
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(id + "tanah")
	var out := {"patch":{}, "fringe":{}, "deco":{}, "rim":{}}
	for gy in range(-half.y / 150, half.y / 150 + 1):
		for gx in range(-half.x / 150, half.x / 150 + 1):
			if rng.randf() > 0.75: continue
			var p := (Vector2(gx, gy) * 150.0 + Vector2(rng.randf_range(-60, 60), rng.randf_range(-60, 60))).snapped(Vector2(2, 2))
			_add(out.patch, p, [p, rng.randi() % 4, rng.randi() % 3])

	# Tepi alun-alun: rumput (desa) atau tanah luar (permukiman) menjorok ke dalamnya.
	if village or town:
		var ring := _boxy(TOWN_AT, TOWN_R) if town else _boxy(Vector2.ZERO, Village.build_half())
		for i in ring.size():
			var a := ring[i]
			var b := ring[(i + 1) % ring.size()]
			var count := maxi(1, int(a.distance_to(b) / 12.0))
			for k in count:
				var p := (a.lerp(b, float(k) / count) + Vector2(rng.randf_range(-4, 4), rng.randf_range(-4, 4))).snapped(Vector2(2, 2))
				if rng.randf() < 0.15 or _in_road(roads_made, p, 4.0): continue
				_add(out.rim, p, [p, rng.randi() % 6 if style[3] else 6 + rng.randi() % 4])

	var grassy: bool = style[3]
	var neat := id == "kota"
	for road in roads_made:
		var pts: PackedVector2Array = road.points
		var spots := []  # [titik, normal keluar]
		for i in pts.size() - 1:
			var side := (pts[i + 1] - pts[i]).normalized().orthogonal()
			var steps := maxi(1, int(pts[i].distance_to(pts[i + 1]) / (11.0 if grassy else 18.0)))
			for k in steps:
				var t := float(k) / steps
				var width := lerpf(road.widths[i], road.widths[i + 1], t)
				for s in [1.0, -1.0]: spots.append([pts[i].lerp(pts[i + 1], t) + side * s * width, side * s])
		for k in 17:  # ujung bulat
			var n := Vector2.from_angle(k * TAU / 16)
			spots.append([pts[0] + n * road.widths[0], n])
		for spot in spots:
			var n: Vector2 = spot[1]
			var p: Vector2 = (spot[0] + n * rng.randf_range(-1.0 if neat else -3.0, 5.0)).snapped(Vector2(2, 2))
			if _in_road(roads_made, p, -7.0) or (town and _square_dist(p - TOWN_AT) < TOWN_R): continue
			if rng.randf() > (0.92 if grassy else 0.6): continue
			_add(out.fringe, p, [p, rng.randi() % 6 if grassy else 6 + rng.randi() % 4, n.y > 0.4])
			if rng.randf() < 0.07:  # kerikil di dalam jalan
				var q := (p - n * rng.randf_range(10, 20)).snapped(Vector2(2, 2))
				_add(out.deco, q, [q, 6 if rng.randf() < 0.7 else 5])
			elif grassy and rng.randf() < 0.07:  # rumpun di luar tepi
				var q := (p + n * rng.randf_range(8, 16)).snapped(Vector2(2, 2))
				if not _in_road(roads_made, q, 2.0): _add(out.deco, q, [q, rng.randi() % 2])

	var clump := FastNoiseLite.new()
	clump.seed = hash(id)
	clump.frequency = 0.006
	var singles: Array = style[4]
	var flowers: Array = style[5]
	var tall: Array = style[6]
	var sparse := 0.22 if neat else 0.5
	for gy in range(-half.y / 48, half.y / 48 + 1):
		for gx in range(-half.x / 48, half.x / 48 + 1):
			var at := Vector2(gx, gy) * 48.0 + Vector2(rng.randf_range(-20, 20), rng.randf_range(-20, 20))
			var list := []
			var count := 1
			var meadow := clump.get_noise_2d(at.x, at.y)
			var reeds := clump.get_noise_2d(at.x + 3000.0, at.y - 1700.0)
			if not flowers.is_empty() and meadow > 0.28 and rng.randf() < 0.45:
				list = [flowers[absi(int((at.x + at.y * 3.0) / 420.0)) % flowers.size()]]  # satu warna per rumpun
				count = rng.randi_range(2, 4)
			elif not tall.is_empty() and reeds > 0.2 and rng.randf() < 0.65:
				list = tall
				count = rng.randi_range(2, 4)
			elif rng.randf() < sparse:
				list = singles
			if list.is_empty(): continue
			for i in count:
				var p := (at + Vector2(rng.randf_range(-18, 18), rng.randf_range(-14, 14)) * minf(i, 1)).snapped(Vector2(2, 2))
				var kind: int = list[rng.randi() % list.size()]
				if absf(p.x) > half.x or absf(p.y) > half.y or Areas.in_water(p, 46.0): continue
				if _in_road(roads_made, p, 12.0) or (town and _square_dist(p - TOWN_AT) < TOWN_R + 12.0): continue
				if village and p.length() < 40.0: continue
				_add(out.deco, p, [p, kind])
	for key in out.deco: out.deco[key].sort_custom(func(a, b): return a[0].y < b[0].y)
	return out

# Titik jalan dari pusat wilayah ke tepi peta. "hub" dan "via" di areas.json untuk memutari rintangan.
static func road_points(e: Dictionary) -> PackedVector2Array:
	var hub: Array = Areas.data().get("hub", [0, 0])
	var control := [Vector2(hub[0], hub[1])]
	for v in e.get("via", []): control.append(Vector2(v[0], v[1]))
	var gate: Vector2 = Areas.rect(e.rect).get_center()
	var half := Areas.half()
	var edge := gate
	if e.rect[2] > e.rect[3]: edge.y = half.y * signf(gate.y)
	else: edge.x = half.x * signf(gate.x)
	control.append_array([gate, edge])
	# Catmull-Rom agar belokan membulat.
	var out := PackedVector2Array()
	for i in control.size() - 1:
		var a: Vector2 = control[maxi(i - 1, 0)]
		var d: Vector2 = control[mini(i + 2, control.size() - 1)]
		for k in 6:
			out.append(control[i].cubic_interpolate(control[i + 1], a, d, k / 6.0))
	out.append(edge)
	return out

# Titik tiap 16 px, digeser berkelok, dengan setengah lebar berubah-ubah.
# Kelokan mengecil di kedua ujung agar tetap bertemu di pusat dan pas di pintu.
static func _shape(path: PackedVector2Array, seed_value: int, neat: bool) -> Dictionary:
	var curve := Curve2D.new()
	curve.bake_interval = 8.0
	for p in path: curve.add_point(p)
	var length := curve.get_baked_length()
	var count := ceili(length / 16.0)
	var phase := float(absi(seed_value) % 628) / 100.0
	var points := PackedVector2Array()
	var widths := PackedFloat32Array()
	for i in count + 1:
		var d := length * i / count
		var p := curve.sample_baked(d)
		var width := ROAD_HALF
		if not neat:
			var along := (curve.sample_baked(minf(d + 8, length)) - curve.sample_baked(maxf(d - 8, 0))).normalized()
			var fade := clampf(minf(d, length - d) / 140.0, 0.0, 1.0)
			p += along.orthogonal() * (22.0 * sin(d / 75.0 + phase) + 8.0 * sin(d / 31.0 + phase * 2.0)) * fade
			width = 30.0 + 11.0 * sin(d / 58.0 + phase * 3.0) + 5.0 * sin(d / 23.0 + phase)
		points.append(p)
		widths.append(width)
	return {"points":points, "widths":widths}

# Pita jalan sebagai daftar segitiga (aman walau tumpang tindih di belokan).
static func _mesh(road: Dictionary, extra: float) -> Dictionary:
	var pts: PackedVector2Array = road.points
	var verts := PackedVector2Array()
	var index := PackedInt32Array()
	for i in pts.size():
		var side: Vector2 = (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized().orthogonal() * (road.widths[i] + extra)
		verts.append(pts[i] + side)
		verts.append(pts[i] - side)
		if i > 0:
			var v := i * 2
			index.append_array([v - 2, v - 1, v, v - 1, v + 1, v])
	# Ujung bulat di pusat wilayah.
	var center := verts.size()
	verts.append(pts[0])
	for k in 17: verts.append(pts[0] + Vector2.from_angle(k * TAU / 16) * (road.widths[0] + extra))
	for k in 16: index.append_array([center, center + 1 + k, center + 2 + k])
	var uv := PackedVector2Array()
	for v in verts: uv.append(v / TILE)
	return {"verts":verts, "index":index, "uv":uv}

static func _roads() -> Dictionary:
	var open: Array = Areas.data().exits.filter(func(e): return Areas.Arc.exit_open(e))
	var key := "%s:%d:%d" % [Areas.current(), open.size(), int(Village.build_half())]
	if not cache.has(key):
		var neat := Areas.current() == "kota"  # jalan kerajaan tetap lurus dan rata
		var roads_made := open.map(func(e): return _shape(road_points(e), hash(Areas.current() + str(e.to)), neat))
		cache[key] = {"roads":roads_made,
			"edge":roads_made.map(func(r): return _mesh(r, 5.0)),
			"fill":roads_made.map(func(r): return _mesh(r, 0.0))}
		cache[key].merge(_plan(roads_made))
	return cache[key]

static func _strip(w: CanvasItem, mesh: Dictionary, tex: Texture2D, col: Color) -> void:
	RenderingServer.canvas_item_add_triangle_array(w.get_canvas_item(), mesh.index, mesh.verts,
		PackedColorArray([_lit(col)]), mesh.uv, PackedInt32Array(), PackedFloat32Array(), tex.get_rid())

# "ground" = warna tanah di sekitarnya; "plaza" untuk bagian jalan di dalam alun-alun desa.
static func roads(w: CanvasItem, view: Rect2, ground: Color, plaza := Color(0, 0, 0, 0)) -> void:
	var style: Array = STYLE[Areas.current()]
	var col := Color(str(style[1]))
	var made := _roads()
	# Semua tepi dulu, baru isi, supaya persimpangan menyatu.
	for mesh in made.edge: _strip(w, mesh, style[2], col.lerp(ground, 0.45))
	for mesh in made.fill: _strip(w, mesh, style[2], col)
	# Bayangan di bibir atas dan sorot di bibir bawah, lalu rumpunnya di atas.
	_each(made.fringe, view, func(e):
		if e[2]: _clump(w, e[0] + Vector2(0, -4), e[1], Color(_lit(col.lightened(0.22)), 0.75))
		else: _clump(w, e[0] + Vector2(2, 4), e[1], Color(0.22, 0.15, 0.05, 0.34)))
	_each(made.fringe, view, func(e):
		var under := plaza if plaza.a > 0.0 and _square_dist(e[0]) < Village.build_half() else ground
		_clump(w, e[0], e[1], _lit(under)))

# Halaman permukiman desa lain/kota; dipanggil sebelum jalan digambar.
static func town_square(w: CanvasItem, view: Rect2, ground: Color, blend := 0.18) -> void:
	var style: Array = STYLE[Areas.current()]
	polygon(w, _boxy(TOWN_AT, TOWN_R), style[2], Color(str(style[1])).lerp(ground, blend))
	_each(_roads().rim, view, func(e): _clump(w, e[0], e[1], _lit(ground)))

static func water(w: CanvasItem, at: Vector2, ground: Color) -> void:
	var made: Array = WATERS[Areas.current()]
	var size: Vector2 = made[0].get_size() * 2.0
	var box := Rect2((at - size / 2.0).snapped(Vector2(2, 2)), size)
	w.draw_texture_rect(made[0], box, false)
	w.draw_texture_rect(made[1], Rect2(box.position + Vector2(2, 6), box.size), false, Color(0.08, 0.1, 0.02, 0.4))
	w.draw_texture_rect(made[1], box, false, _lit(ground))

static func deco(w: CanvasItem, i: int, p: Vector2, tint := Color.WHITE) -> void:
	w.draw_texture_rect_region(DECO, Rect2(p - Vector2(16, 28), Vector2(32, 32)), Rect2(i * 16, 0, 16, 16), tint)

# Hiasan tersebar tetap; hanya potongan peta yang tampak yang digambar.
static func scatter(w: CanvasItem, view: Rect2, col: Color, winter := false, plaza := Color(0, 0, 0, 0)) -> void:
	_each(_roads().deco, view, func(e):
		var k: int = e[1]
		if winter and k in BLOOMS: k = 0
		var tint := Color.WHITE
		if k in TINTED:
			var under := plaza if plaza.a > 0.0 and _square_dist(e[0]) < Village.build_half() else col
			tint = _lit(under).lightened(0.1 if k >= 10 else 0.04)
		deco(w, k, e[0], tint))
