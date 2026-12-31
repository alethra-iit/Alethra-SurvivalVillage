extends RefCounted
# Pencarian jalur untuk NPC, penjaga, dan warga: memutari benda padat, lewat gerbang.
const Solid = preload("res://scripts/world/solid.gd")
const Areas = preload("res://scripts/areas/areas.gd")
const Palisade = preload("res://scripts/world/palisade.gd")
const Decor = preload("res://scripts/world/decor.gd")
const CELL := 16.0
const CHECK_MS := 200

static var grid := AStarGrid2D.new()
static var version := 0
static var signature := 0
static var checked := -CHECK_MS

var routes := {}  # kunci -> {cell, version, points}

func reset() -> void:
	routes = {}
	checked = -CHECK_MS

static func cell(p: Vector2) -> Vector2i:
	return Vector2i((p / CELL).floor())

static func center(c: Vector2i) -> Vector2:
	return (Vector2(c) + Vector2(0.5, 0.5)) * CELL

# Kisi dibangun ulang hanya bila wilayah atau benda padatnya berubah.
static func refresh() -> void:
	var now := Time.get_ticks_msec()
	if now - checked < CHECK_MS: return
	checked = now
	var things: Array = Areas.things()
	var solids := things.filter(func(t): return Solid.blocks(t))
	var key := [Areas.current()]
	for t in solids: key.append([t.k, t.x, t.y, t.get("rotation", 0)])
	var fence := Palisade.standing()
	for f in fence: key.append(f.at)
	var decor := Decor.standing()
	for d in decor: key.append(d.at)
	if key.hash() == signature: return
	signature = key.hash()
	version += 1
	var half := Areas.half()
	grid.region = Rect2i(cell(-half), cell(half) - cell(-half) + Vector2i.ONE)
	grid.cell_size = Vector2(CELL, CELL)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	grid.fill_solid_region(grid.region, false)
	var palace: bool = Areas.data().get("settlement", "") == "kota"
	for y in range(grid.region.position.y, grid.region.end.y):
		for x in range(grid.region.position.x, grid.region.end.x):
			var p := center(Vector2i(x, y))
			var body := Solid.body(p)
			if Areas.terrain(p) or Areas.sign_hit(body) or (palace and Solid.PALACE.any(func(r): return r.intersects(body))):
				grid.set_point_solid(Vector2i(x, y), true)
	for area in fence.map(Palisade.rect) + decor.map(Decor.rect):
		for y in range(cell(area.position).y - 1, cell(area.end).y + 1):
			for x in range(cell(area.position).x - 1, cell(area.end).x + 1):
				var c := Vector2i(x, y)
				if grid.is_in_boundsv(c) and area.intersects(Solid.body(center(c))): grid.set_point_solid(c, true)
	for t in solids:
		var at := cell(Vector2(t.x, t.y))
		for y in range(at.y - 5, at.y + 6):
			for x in range(at.x - 5, at.x + 6):
				var c := Vector2i(x, y)
				if grid.is_in_boundsv(c) and Solid.hits(t, Solid.body(center(c)), things):
					grid.set_point_solid(c, true)

static func walkable(c: Vector2i) -> bool:
	return grid.is_in_boundsv(c) and not grid.is_point_solid(c)

# Petak kosong terdekat dari titik p.
static func nearest_free(p: Vector2) -> Vector2i:
	var c := cell(p).clamp(grid.region.position, grid.region.end - Vector2i.ONE)
	if walkable(c): return c
	for r in range(1, 12):
		var best := c
		var reach := INF
		for y in range(-r, r + 1):
			for x in range(-r, r + 1):
				var n := c + Vector2i(x, y)
				if walkable(n) and p.distance_to(center(n)) < reach:
					reach = p.distance_to(center(n))
					best = n
		if reach < INF: return best
	return c

# Garis lurus aman hanya bila keempat titik kisi di sekitarnya kosong sepanjang jalan.
static func clear(a: Vector2, b: Vector2) -> bool:
	var n := maxi(1, ceili(a.distance_to(b) / 4.0))
	for i in range(1, n + 1):
		var c := cell(a.lerp(b, float(i) / n) - Vector2(CELL, CELL) / 2)
		for o in [Vector2i.ZERO, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.ONE]:
			if not walkable(c + o): return false
	return true

# Posisi berikutnya dari "at" menuju "goal" sejauh "step" piksel.
func step(key, at: Vector2, goal: Vector2, step_size: float) -> Vector2:
	if at == goal: return at
	refresh()
	var target := cell(goal)
	var r: Dictionary = routes.get(key, {})
	if r.is_empty() or r.cell != target or r.version != version:
		var from := nearest_free(at)
		var points: Array = []
		for c in grid.get_id_path(from, nearest_free(goal), true): points.append(center(c))
		r = {"cell": target, "version": version, "points": points}
		routes[key] = r
	var points: Array = r.points
	# Titik terakhir tepat di tujuan bila tujuannya bisa dipijak.
	if not points.is_empty() and cell(points.back()) == target \
			and clear(points[-2] if points.size() > 1 else at, goal): points[-1] = goal
	while points.size() > 1 and clear(at, points[1]): points.pop_front()
	while step_size > 0 and not points.is_empty():
		var d := at.distance_to(points[0])
		if d > step_size: return at.move_toward(points[0], step_size)
		step_size -= d
		at = points.pop_front()
	# Titik akhir disimpan agar rute tidak dihitung ulang tiap frame.
	if points.is_empty(): points.append(at)
	return at
