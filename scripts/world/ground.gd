extends RefCounted
# Tanah bertekstur, hiasan, dan jalan menuju pintu keluar (tools/make_ground.py).
const Areas = preload("res://scripts/areas/areas.gd")
const GRASS = preload("res://assets/sprites/ground_grass.png")
const ROCK = preload("res://assets/sprites/ground_rock.png")
const DIRT = preload("res://assets/sprites/ground_dirt.png")  # tepi kolam
const Road = preload("res://scripts/world/road.gd")
const WATER = preload("res://assets/sprites/ground_water.png")
const DECO = preload("res://assets/sprites/ground_deco.png")

# Per wilayah: tekstur dasar, warna jalan, jalan batu atau tanah, pilihan hiasan (indeks di ground_deco).
const STYLE := {
	"village": [GRASS, "c6ad6c", false, [0, 1, 0, 1, 2, 3, 5]],
	"forest": [GRASS, "9c8050", false, [0, 1, 0, 1, 7, 8, 4]],
	"lake": [GRASS, "cbb474", false, [0, 1, 0, 2, 3, 6]],
	"mountain": [ROCK, "aca080", false, [5, 6, 5, 6, 0]],
	"cave": [ROCK, "645a68", false, [5, 6, 6, 9]],
	"tirta": [GRASS, "cbb474", false, [0, 1, 0, 2, 4, 6]],
	"karang": [ROCK, "bfa472", false, [5, 6, 0, 8]],
	"kota": [ROCK, "bcb28e", true, [5, 0]],
	"rift": [ROCK, "6c4c88", true, [9, 6, 9, 5]],
}
const ROAD_HALF := 32.0
static var cache := {}  # kunci pintu terbuka -> {paths, shapes}: dihitung sekali saja

# Warna diterangkan sedikit karena tekstur abu-abu menggelapkannya.
static func _lit(c: Color) -> Color:
	return Color(minf(c.r * 1.11, 1.0), minf(c.g * 1.11, 1.0), minf(c.b * 1.11, 1.0), c.a)

static func polygon(w: CanvasItem, points: PackedVector2Array, tex: Texture2D, col: Color) -> void:
	var uv := PackedVector2Array()
	for p in points: uv.append(p / 256.0)
	w.draw_colored_polygon(points, _lit(col), uv, tex)

static func ellipse(w: CanvasItem, c: Vector2, r: Vector2, tex: Texture2D, col: Color) -> void:
	var points := PackedVector2Array()
	for i in 48: points.append(c + Vector2.from_angle(i * TAU / 48) * r)
	polygon(w, points, tex, col)

static func base(w: CanvasItem, half: Vector2, col: Color, view: Rect2, plaza = null) -> void:
	if STYLE[Areas.current()][0] == GRASS: grass(w, half, col, view, plaza)
	else: w.draw_texture_rect(STYLE[Areas.current()][0], Rect2(-half, half * 2), true, _lit(col))

# Rumput tanpa ubin berulang: warna dasar rata, lalu bercak dan rumpun yang jenis
# serta posisinya diacak dari koordinat petak (tetap sama tiap frame dan tiap muat).
const PLAZA_RADIUS := 420.0
const PATCH_CELL := 144.0
const TUFT_CELL := 44.0

static func _rand(gx: int, gy: int, salt: int) -> int:
	return absi(hash(Vector3i(gx, gy, salt)))

# Jari-jari alun-alun bergelombang supaya tepinya tidak berupa lingkaran sempurna.
static func _plaza_edge(angle: float) -> float:
	return PLAZA_RADIUS + 22.0 * sin(angle * 5.0 + 1.3) + 12.0 * sin(angle * 11.0) + 6.0 * sin(angle * 23.0 + 2.0)

static func _in_plaza(p: Vector2) -> bool:
	return p.length() < _plaza_edge(p.angle())

# Potongan hanya digambar bila utuh di dalam peta.
static func _stamp(w: CanvasItem, src: Rect2, at: Vector2, col: Color, map: Rect2) -> void:
	var dst := Rect2(at.snapped(Vector2(2, 2)), src.size * 2.0)
	if map.encloses(dst): w.draw_texture_rect_region(GRASS, dst, src, col)

static func grass(w: CanvasItem, half: Vector2, col: Color, view: Rect2, plaza = null) -> void:
	var map := Rect2(-half, half * 2)
	w.draw_rect(map, col)
	if plaza != null:
		var points := PackedVector2Array()
		for i in 160:
			var angle := i * TAU / 160
			points.append((Vector2.from_angle(angle) * _plaza_edge(angle)).clamp(-half, half))
		w.draw_colored_polygon(points, plaza)
	var area := view.intersection(map)
	# Bercak terang/gelap samar.
	for gy in range(floori(area.position.y / PATCH_CELL) - 1, ceili(area.end.y / PATCH_CELL) + 1):
		for gx in range(floori(area.position.x / PATCH_CELL) - 1, ceili(area.end.x / PATCH_CELL) + 1):
			var h := _rand(gx, gy, 1)
			if h % 4 == 0: continue
			var at := Vector2(gx, gy) * PATCH_CELL + Vector2((h >> 3) % 120, (h >> 11) % 120) - Vector2(32, 16)
			var n := (h >> 19) % 6
			var ground: Color = plaza if plaza != null and _in_plaza(at + Vector2(64, 48)) else col
			var tone := Color("d2cc66") if (h >> 23) % 2 == 0 else Color("2c4a30")
			_stamp(w, Rect2((n % 2) * 64, 32 + (n / 2) * 48, 64, 48), at, ground.lerp(tone, 0.09), map)
	# Rumpun dan semanggi.
	for gy in range(floori(area.position.y / TUFT_CELL) - 1, ceili(area.end.y / TUFT_CELL) + 1):
		for gx in range(floori(area.position.x / TUFT_CELL) - 1, ceili(area.end.x / TUFT_CELL) + 1):
			var h := _rand(gx, gy, 2)
			if h % 10 < 1: continue
			var at := Vector2(gx, gy) * TUFT_CELL + Vector2((h >> 4) % 44, (h >> 11) % 44)
			var n := (h >> 18) % 8
			var ground: Color = plaza if plaza != null and _in_plaza(at + Vector2(16, 16)) else col
			_stamp(w, Rect2(n * 16, 0, 16, 16), at, ground.lerp(Color("2c4a30"), 0.58), map)
			_stamp(w, Rect2(n * 16, 16, 16, 16), at, ground.lerp(Color("d2cc66"), 0.58), map)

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
	for v in verts: uv.append(v / 256.0)
	return {"verts":verts, "index":index, "uv":uv}

static func _roads() -> Dictionary:
	var open: Array = Areas.data().exits.filter(func(e): return Areas.Arc.exit_open(e))
	var key := "%s:%d" % [Areas.current(), open.size()]
	if not cache.has(key):
		var neat := Areas.current() == "kota"  # jalan kerajaan tetap lurus dan rata
		var cobble: bool = STYLE[Areas.current()][2]
		var roads_made := open.map(func(e): return _shape(road_points(e), hash(Areas.current() + str(e.to)), neat))
		cache[key] = {"roads":roads_made,
			"edge":roads_made.map(func(r): return _mesh(r, 4.0)),
			"fill":roads_made.map(func(r): return _mesh(r, 0.0)),
			"pieces":Road.layout(roads_made, cobble, neat, hash(Areas.current()))}
	return cache[key]

static func _strip(w: CanvasItem, mesh: Dictionary, colors: PackedColorArray) -> void:
	RenderingServer.canvas_item_add_triangle_array(w.get_canvas_item(), mesh.index, mesh.verts, colors)

# "plaza" = warna alun-alun desa, supaya rumput di tepi jalan ikut warnanya.
static func roads(w: CanvasItem, view: Rect2, ground: Color, plaza = null) -> void:
	var style: Array = STYLE[Areas.current()]
	var col := Color(str(style[1]))
	var grassy: bool = style[0] == GRASS
	# Tanah batu bertekstur sedikit lebih gelap daripada warna dasarnya.
	var outer := ground if grassy else _lit(ground).darkened(0.11)
	var made := _roads()
	# Semua tepi dulu, baru isi, supaya persimpangan menyatu. Tepi setengah tembus warna tanah.
	for mesh in made.edge:
		var colors := PackedColorArray()
		for v in mesh.verts: colors.append(col.lerp(plaza if plaza != null and _in_plaza(v) else outer, 0.55))
		_strip(w, mesh, colors)
	for mesh in made.fill: _strip(w, mesh, PackedColorArray([col.darkened(0.38) if style[2] else col]))
	var half := Areas.half()
	Road.draw(w, made.pieces, col, outer, plaza, _in_plaza, grassy, view, Rect2(-half, half * 2))

static func deco(w: CanvasItem, i: int, p: Vector2, tint := Color.WHITE) -> void:
	w.draw_texture_rect_region(DECO, Rect2(p - Vector2(16, 24), Vector2(32, 32)), Rect2(i * 16, 0, 16, 16), tint)

# Hiasan tersebar tetap (dari posisi petak), hanya yang tampak digambar.
static func scatter(w: CanvasItem, view: Rect2, col: Color, winter := false) -> void:
	var half := Areas.half()
	var area := view.intersection(Rect2(-half, half * 2))
	var kinds: Array = STYLE[Areas.current()][3]
	var blade := _lit(col).lightened(0.12)
	var paved: Array = _roads().roads
	for gy in range(floori(area.position.y / 80.0), ceili(area.end.y / 80.0)):
		for gx in range(floori(area.position.x / 80.0), ceili(area.end.x / 80.0)):
			var h := absi(hash(Vector2i(gx, gy)))
			if h % 5 > 2: continue
			var p := Vector2(gx, gy) * 80.0 + Vector2(8 + (h >> 4) % 64, 8 + (h >> 11) % 64)
			var k: int = kinds[(h >> 18) % kinds.size()]
			if winter and k in [2, 3, 4, 7]: k = 0
			# Di rumput, rumpun sudah digambar oleh grass().
			if k < 2 and STYLE[Areas.current()][0] == GRASS: continue
			if Areas.in_water(p, 30.0) or not Rect2(-half, half * 2).has_point(p): continue
			if paved.any(func(road): return _near(road, p)): continue
			deco(w, k, p, blade if k < 2 else Color.WHITE)

static func _near(road: Dictionary, p: Vector2) -> bool:
	var pts: PackedVector2Array = road.points
	for i in pts.size() - 1:
		if Geometry2D.get_closest_point_to_segment(p, pts[i], pts[i + 1]).distance_to(p) < road.widths[i] + 14: return true
	return false

static func sign_board(w: CanvasItem, at: Vector2, text: String) -> void:
	for x in [-52, 46]: w.draw_rect(Rect2(at + Vector2(x, 4), Vector2(6, 22)), Color("5a3b24"))
	w.draw_rect(Rect2(at + Vector2(-66, -14), Vector2(132, 24)), Color("3c2718"))
	w.draw_rect(Rect2(at + Vector2(-64, -12), Vector2(128, 20)), Color("8a5f38"))
	w.draw_string(ThemeDB.fallback_font, at + Vector2(-64, 4), text, HORIZONTAL_ALIGNMENT_CENTER, 128, 15, Color("fff1c0"))
