extends RefCounted
# Tabrakan dan jalur monster darat terhadap sumber daya padat (pohon, batu, bijih),
# air, tebing, dan pagar hiasan desa. Bangunan sengaja tidak masuk kisi: monster mendatanginya lalu
# menghancurkannya (lihat enemy.gd). Terpisah dari path.gd milik warga.
const Solid = preload("res://scripts/world/solid.gd")
const Areas = preload("res://scripts/areas/areas.gd")
const Trees = preload("res://scripts/world/trees.gd")
const Palisade = preload("res://scripts/world/palisade.gd")
const Decor = preload("res://scripts/world/decor.gd")
const CELL := 16.0
const CHECK_MS := 250

static var grid := AStarGrid2D.new()
static var area := ""
static var version := 0
static var signature := 0
static var checked := -CHECK_MS
static var marked: Array[Vector2i] = []  # petak yang ditutup sumber daya

static func obstacles() -> Array:
	return Areas.things().filter(func(t): return Game.resources.has(t.k) and Solid.blocks(t))

# true bila melangkah ke "to" menabrak sesuatu yang belum ditempati di "from".
static func bumps(from: Vector2, to: Vector2) -> bool:
	var here := Solid.body(from) if from.is_finite() else Rect2()
	var there := Solid.body(to)
	var things: Array = Areas.things()
	for t in things:
		if Game.resources.has(t.k) and Solid.blocks(t) and Solid.hits(t, there, things) \
				and not Solid.hits(t, here, things): return true
	return Palisade.bumps(here, there) or Decor.bumps(here, there)

static func cell(p: Vector2) -> Vector2i:
	return Vector2i((p / CELL).floor())

static func center(c: Vector2i) -> Vector2:
	return (Vector2(c) + Vector2(0.5, 0.5)) * CELL

# Medan dihitung sekali per wilayah; sumber daya diperbarui bila berubah.
static func refresh() -> void:
	var now := Time.get_ticks_msec()
	if area == Areas.current() and now - checked < CHECK_MS: return
	checked = now
	var solids := obstacles()
	var key := []
	for t in solids: key.append([t.k, t.x, t.y, Trees.stage(t) if t.k in Trees.KINDS else 3])
	var fence := Palisade.standing()
	for f in fence: key.append(f.at)
	var decor := Decor.standing()
	for d in decor: key.append(d.at)
	if area == Areas.current() and key.hash() == signature: return
	if area != Areas.current():
		area = Areas.current()
		marked = []
		var half := Areas.half()
		grid.region = Rect2i(cell(-half), cell(half) - cell(-half) + Vector2i.ONE)
		grid.cell_size = Vector2(CELL, CELL)
		grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
		grid.update()
		for y in range(grid.region.position.y, grid.region.end.y):
			for x in range(grid.region.position.x, grid.region.end.x):
				if Areas.terrain(center(Vector2i(x, y))): grid.set_point_solid(Vector2i(x, y))
	signature = key.hash()
	version += 1
	for c in marked: grid.set_point_solid(c, false)
	marked = []
	for box in fence.map(Palisade.rect) + decor.map(Decor.rect):
		for y in range(cell(box.position).y - 1, cell(box.end).y + 1):
			for x in range(cell(box.position).x - 1, cell(box.end).x + 1):
				var c := Vector2i(x, y)
				if walkable(c) and box.intersects(Solid.body(center(c))):
					grid.set_point_solid(c)
					marked.append(c)
	for t in solids:
		var at := cell(Vector2(t.x, t.y))
		for y in range(at.y - 4, at.y + 5):
			for x in range(at.x - 4, at.x + 5):
				var c := Vector2i(x, y)
				if walkable(c) and Solid.hits(t, Solid.body(center(c)), solids):
					grid.set_point_solid(c)
					marked.append(c)

static func walkable(c: Vector2i) -> bool:
	return grid.is_in_boundsv(c) and not grid.is_point_solid(c)

static func nearest_free(p: Vector2) -> Vector2i:
	var c := cell(p).clamp(grid.region.position, grid.region.end - Vector2i.ONE)
	for r in range(0, 10):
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

static func clear(a: Vector2, b: Vector2) -> bool:
	var n := maxi(1, ceili(a.distance_to(b) / 6.0))
	for i in range(1, n + 1):
		var p := a.lerp(b, float(i) / n)
		if not walkable(cell(p)): return false
	return true

var route: Array = []
var route_target := Vector2i.MAX
var route_version := -1

# Titik yang dituju berikutnya: lurus bila aman, selain itu memutar (A*).
func waypoint(at: Vector2, goal: Vector2) -> Vector2:
	refresh()
	if clear(at, goal): return goal
	var target := cell(goal)
	if route.is_empty() or target != route_target or version != route_version:
		route_target = target
		route_version = version
		route = Array(grid.get_id_path(nearest_free(at), nearest_free(goal), true)).map(func(c): return center(c))
	while route.size() > 1 and (at.distance_to(route[0]) < 2.0 or clear(at, route[1])): route.pop_front()
	return route[0] if not route.is_empty() else goal
