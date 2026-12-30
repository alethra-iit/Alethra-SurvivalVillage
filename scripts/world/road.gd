extends RefCounted
# Jalan tanah dan batu (potongan dari tools/make_roads.py).
# Tanpa ubin berulang: warna dasar rata, lalu potongan disebar mengikuti lengkung jalan.
# Susunannya dihitung sekali per wilayah; warna ditentukan saat digambar (ikut musim).
const PIECES = preload("res://assets/sprites/road_pieces.png")

# Peran warna.
enum {LIGHT, DARK, PALE, GRIT, SHADOW, SHINE, GROUND, BLADE_DARK, BLADE_LIGHT, STONE_A, STONE_B, STONE_C, KERB}

static func _rand(seed_value: int, i: int, salt: int) -> int:
	return absi(hash(Vector3i(seed_value, i, salt)))

# Angka acak 0..1.
static func _unit(seed_value: int, i: int, salt: int) -> float:
	return float(_rand(seed_value, i, salt) % 1000) / 1000.0

# Apakah p berada di dalam salah satu jalan, minimal sejauh "margin" dari tepinya.
static func _inside(roads: Array, skip: int, p: Vector2, margin: float) -> bool:
	for j in roads.size():
		if j == skip: continue
		var pts: PackedVector2Array = roads[j].points
		for i in pts.size() - 1:
			var width: float = roads[j].widths[i] - margin
			if absf(p.x - pts[i].x) > width + 24 or absf(p.y - pts[i].y) > width + 24: continue
			if Geometry2D.get_closest_point_to_segment(p, pts[i], pts[i + 1]).distance_to(p) < width: return true
	return false

# Titik pada jarak d dari awal jalan: posisi, arah samping, setengah lebar.
static func _at(road: Dictionary, lengths: PackedFloat32Array, d: float) -> Array:
	var pts: PackedVector2Array = road.points
	var i := clampi(lengths.bsearch(d) - 1, 0, pts.size() - 2)
	var t := clampf((d - lengths[i]) / maxf(lengths[i + 1] - lengths[i], 0.01), 0.0, 1.0)
	return [pts[i].lerp(pts[i + 1], t), (pts[i + 1] - pts[i]).normalized().orthogonal(), lerpf(road.widths[i], road.widths[i + 1], t)]

static func _add(list: Array, src: Rect2, center: Vector2, role: int) -> void:
	list.append([Rect2((center - src.size).snapped(Vector2(2, 2)), src.size * 2.0), src, role])

# Susunan potongan. Urutan lapisan: permukaan, bibir tepi, rumpun, helai.
static func layout(roads: Array, cobble: bool, neat: bool, seed_value: int) -> Array:
	var surface := []
	var lips := []
	var clumps := []
	var blades := []
	for r in roads.size():
		var road: Dictionary = roads[r]
		var sd := seed_value + r * 7919
		var pts: PackedVector2Array = road.points
		var lengths := PackedFloat32Array([0.0])
		for i in range(1, pts.size()): lengths.append(lengths[i - 1] + pts[i - 1].distance_to(pts[i]))
		var total := lengths[lengths.size() - 1]
		var earlier := roads.slice(0, r)
		if cobble: _stones(surface, road, lengths, total, earlier, sd)
		else: _soil(surface, road, lengths, total, sd)
		# Kedua tepi, lalu setengah lingkaran di pangkal jalan.
		var edge := []  # [titik, arah keluar]
		for side in [-1.0, 1.0]:
			var d := 0.0
			var i := 0
			while d < total:
				var a := _at(road, lengths, d)
				var out: Vector2 = a[1] * side
				edge.append([a[0] + out * a[2], out])
				d += 9.0 + 6.0 * _unit(sd, i, int(side) + 10)
				i += 1
		var back: Vector2 = (pts[0] - pts[1]).normalized()
		for k in 9:
			var out := back.rotated((k - 4) * PI / 9.0)
			edge.append([pts[0] + out * road.widths[0], out])
		for i in edge.size():
			var out: Vector2 = edge[i][1]
			var h := _rand(sd, i, 3)
			if cobble:
				# Batu pinggir; rumput hanya sesekali menutupinya.
				var kerb: Vector2 = edge[i][0]
				if not _inside(roads, r, kerb, 4.0):
					_add(surface, Rect2((h % 12) * 12, 58, 12, 10), kerb, KERB)
				if h % (9 if neat else 3) != 0: continue
			# Rumpun menggigit jalan dengan kedalaman yang bergelombang.
			var push := 4.0 + 3.0 * sin(i * 0.55 + sd % 7) - float((h >> 5) % 6)
			var at: Vector2 = edge[i][0] + out * push
			if _inside(roads, r, at, 8.0): continue
			var n := (h >> 9) % 8
			# Bayangan bila tepi menghadap cahaya (kiri atas), sorot bila sebaliknya.
			if out.dot(Vector2(-0.45, -0.9)) > 0.2: _add(lips, Rect2(n * 16, 0, 16, 14), at + Vector2(2, 4), SHADOW)
			else: _add(lips, Rect2(n * 16, 0, 16, 14), at - out * 3.0, SHINE)
			_add(clumps, Rect2(n * 16, 0, 16, 14), at, GROUND)
			if (h >> 13) % 2 == 0: _add(blades, Rect2(n * 16, 14, 16, 14), at, BLADE_DARK)
			if (h >> 15) % 3 == 0: _add(blades, Rect2(n * 16, 28, 16, 14), at, BLADE_LIGHT)
			# Kerikil dan butiran tanah terlempar ke luar jalan.
			if (h >> 17) % 7 == 0:
				var stray: Vector2 = edge[i][0] + out * (14.0 + (h >> 21) % 14)
				if _inside(roads, r, stray, -10.0): continue
				if (h >> 25) % 2 == 0: _add(blades, Rect2(((h >> 27) % 8) * 8, 68, 8, 8), stray, PALE)
				else: _add(blades, Rect2(((h >> 27) % 6) * 16, 88, 16, 12), stray, LIGHT)
	return [surface, lips, clumps, blades]

# Permukaan tanah: bercak, butiran, retakan, kerikil, batu pipih.
static func _soil(list: Array, road: Dictionary, lengths: PackedFloat32Array, total: float, sd: int) -> void:
	var d := 6.0
	var i := 0
	while d < total:
		var h := _rand(sd, i, 1)
		var a := _at(road, lengths, d)
		var room: float = maxf(a[2] - 20.0, 2.0)
		_add(list, Rect2((h % 8) * 24, 42, 24, 16), a[0] + a[1] * room * (_unit(sd, i, 4) * 2.0 - 1.0), LIGHT if (h >> 4) % 2 == 0 else DARK)
		for k in 2:
			var b := _at(road, lengths, d + 14.0 * _unit(sd, i, 20 + k))
			var at: Vector2 = b[0] + b[1] * (b[2] - 10.0) * (_unit(sd, i, 30 + k) * 2.0 - 1.0)
			var g := _rand(sd, i, 40 + k)
			match g % 12:
				0, 1, 2, 3: _add(list, Rect2(((g >> 8) % 6) * 16, 88, 16, 12), at, GRIT if k == 0 else SHINE)
				4, 5, 6: _add(list, Rect2(((g >> 8) % 8) * 8, 68, 8, 8), at, PALE)
				7: _add(list, Rect2(((g >> 8) % 4) * 16, 100, 16, 8), at, GRIT)
		# Batu pipih muncul berkelompok, tidak berjarak tetap.
		if (h >> 8) % 7 == 0:
			for k in 1 + (h >> 12) % 3:
				var at: Vector2 = a[0] + a[1] * room * (_unit(sd, i, 50) * 1.6 - 0.8) + Vector2(k * 17 - 12, (k % 2) * 11)
				_add(list, Rect2(((h >> (14 + k)) % 4) * 16, 76, 16, 12), at, PALE)
		d += 19.0 + 9.0 * _unit(sd, i, 2)
		i += 1

# Jalan batu: baris batu yang mengikuti lengkung jalan, selang-seling.
static func _stones(list: Array, road: Dictionary, lengths: PackedFloat32Array, total: float, earlier: Array, sd: int) -> void:
	var d := -20.0  # menutup pangkal bundar
	var row := 0
	while d < total:
		var a := _at(road, lengths, maxf(d, 0.0))
		var along: Vector2 = a[1].orthogonal() * -1.0
		var width: float = a[2] - 8.0
		if d < 0.0: width *= 0.7
		var across := maxi(2, roundi(width * 2.0 / 20.0))
		for k in across:
			var h := _rand(sd, row * 16 + k, 5)
			var off := -width + (k + 0.5) * width * 2.0 / across + (5.0 if row % 2 == 0 else -5.0)
			var at: Vector2 = a[0] + a[1] * clampf(off, -width, width) + Vector2((h >> 3) % 5 - 2, (h >> 7) % 5 - 2)
			if d < 0.0: at += along * d
			if _inside(earlier, -1, at, 6.0): continue
			_add(list, Rect2((h % 12) * 12, 58, 12, 10), at, [STONE_A, STONE_A, STONE_B, STONE_C][(h >> 11) % 4])
			if (h >> 14) % 23 == 0: _add(list, Rect2(((h >> 19) % 6) * 16, 88, 16, 12), at, GRIT)
		d += 17.0
		row += 1

static func palette(road: Color, ground: Color) -> Array:
	return [road.lerp(Color("f0e2a0"), 0.22), road.darkened(0.09), road.lightened(0.2), road.darkened(0.22),
		road.darkened(0.3), road.lightened(0.14), ground, ground.lerp(Color("2c4a30"), 0.55), ground.lerp(Color("d2cc66"), 0.55),
		road, road.lerp(Color("f0e2a0"), 0.3), road.darkened(0.1), road.lerp(Color("dcd4b0"), 0.45)]

# Gambar hanya potongan yang terlihat dan utuh di dalam peta.
# "inner" = warna di dalam alun-alun (null bila tidak ada).
static func draw(w: CanvasItem, layers: Array, road: Color, outer: Color, inner, in_plaza: Callable, grassy: bool, view: Rect2, map: Rect2) -> void:
	var colors := palette(road, outer)
	var plaza: Array = colors if inner == null else palette(road, inner)
	var area := view.grow(48).intersection(map)
	for i in layers.size():
		for piece in layers[i]:
			var dst: Rect2 = piece[0]
			var role: int = piece[2]
			if not area.intersects(dst) or not map.encloses(dst): continue
			if not grassy and (role == BLADE_DARK or role == BLADE_LIGHT): continue
			var set_colors: Array = colors
			if inner != null and role >= GROUND and role <= BLADE_LIGHT and in_plaza.call(dst.get_center()): set_colors = plaza
			w.draw_texture_rect_region(PIECES, dst, piece[1], set_colors[role])
