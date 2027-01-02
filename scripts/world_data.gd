class_name WorldData
# Data terrain seluruh dunia, dipanggang oleh tools/build_world.py ke folder data/.
# Satu sampel per unit; koordinat global, Desa Utama di (0, 0), utara = -z.
static var info: Dictionary
static var h: PackedFloat32Array
static var water: PackedFloat32Array
static var color: PackedByteArray
static var mask: PackedByteArray # R jarak jalan (0..8), G pasir, B batu, A wilayah
static var x0 := 0
static var z0 := 0
static var nx := 0
static var nz := 0

static func load_all() -> void:
	if nx > 0:
		return
	info = JSON.parse_string(FileAccess.get_file_as_string("res://data/world.json"))
	h = FileAccess.get_file_as_bytes("res://data/height.bin").to_float32_array()
	water = FileAccess.get_file_as_bytes("res://data/water.bin").to_float32_array()
	color = FileAccess.get_file_as_bytes("res://data/color.bin")
	mask = FileAccess.get_file_as_bytes("res://data/mask.bin")
	x0 = int(info.x0)
	z0 = int(info.z0)
	nx = int(info.nx)
	nz = int(info.nz)

static func at(i: int, j: int) -> float:
	return h[clampi(j, 0, nz - 1) * nx + clampi(i, 0, nx - 1)]

static func nearest(x: float, z: float) -> int:
	return clampi(roundi(z) - z0, 0, nz - 1) * nx + clampi(roundi(x) - x0, 0, nx - 1)

# Interpolasi mengikuti segitiga mesh, jadi kaki sprite tepat di permukaan.
static func ground(x: float, z: float) -> float:
	var gx := clampf(x - x0, 0, nx - 1.001)
	var gz := clampf(z - z0, 0, nz - 1.001)
	var i := int(gx)
	var j := int(gz)
	var fx := gx - i
	var fz := gz - j
	var b := h[j * nx + i + 1]
	var c := h[(j + 1) * nx + i]
	if fx + fz <= 1.0:
		var a := h[j * nx + i]
		return a + (b - a) * fx + (c - a) * fz
	var d := h[(j + 1) * nx + i + 1]
	return d + (c - d) * (1.0 - fx) + (b - d) * (1.0 - fz)

static func road_dist(p: Vector2) -> float:
	return mask[nearest(p.x, p.y) * 4] / 255.0 * 8.0

static func region(p: Vector2) -> int:
	return mask[nearest(p.x, p.y) * 4 + 3]

static func region_name(p: Vector2) -> String:
	return info.regions[region(p)]

# Jembatan yang dipijak di titik p, atau [] jika tidak ada.
static func bridge(p: Vector2) -> Array:
	for b: Array in info.bridges:
		var a := Vector2(b[0], b[1])
		var e := Vector2(b[2], b[3]) - a
		var t := (p - a).dot(e) / e.length_squared()
		if t >= 0.0 and t <= 1.0 and absf(e.normalized().cross(p - a)) <= float(b[4]) - 0.2:
			return b
	return []

# Tinggi pijakan: dek jembatan bila di atas jembatan.
static func height(x: float, z: float) -> float:
	var y := ground(x, z)
	var b := bridge(Vector2(x, z))
	return y if b.is_empty() else maxf(y, float(b[5]) + 0.08)

static func is_water(p: Vector2) -> bool:
	return bridge(p).is_empty() and ground(p.x, p.y) < water[nearest(p.x, p.y)] - 0.12

static func steepness(p: Vector2) -> float:
	const E := 0.4
	return Vector2(ground(p.x + E, p.y) - ground(p.x - E, p.y), ground(p.x, p.y + E) - ground(p.x, p.y - E)).length() / (E * 2.0)

# Boleh dipijak: bukan air, bukan tebing curam, bukan puncak gunung.
static func walkable(p: Vector2) -> bool:
	if not bridge(p).is_empty():
		return true
	return not is_water(p) and steepness(p) < 0.9 and ground(p.x, p.y) < 7.0
