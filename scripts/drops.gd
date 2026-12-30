extends RefCounted
# Item di tanah. Disimpan di Game.s.drops: {id, n, x, y, area, keep}.
# Diambil otomatis saat pemain mendekat. "keep" (boss) boleh melewati batas gudang.
const Areas = preload("res://scripts/areas/areas.gd")
const Icon = preload("res://scripts/inventory/icon.gd")
const PICK := 34.0
const DELAY := 0.7  # sempat terlihat sebelum diambil
# Dimuat saat dipakai: preload ikut rantai autoload dan gagal sebelum aset diimpor.
static var sheet: Texture2D

static func add(id: String, n: int, at: Vector2, keep := false) -> void:
	var area := Areas.current()
	for d in Game.s.drops:  # tumpuk yang sejenis agar daftar tidak membengkak
		if d.id == id and d.area == area and d.keep == keep and at.distance_to(Vector2(d.x, d.y)) < 30.0:
			d.n = int(d.n) + n
			d.wait = DELAY
			return
	at += Vector2.from_angle(randf() * TAU) * randf_range(6.0, 22.0)
	Game.s.drops.append({"id":id, "n":n, "x":at.x, "y":at.y, "area":area, "keep":keep, "wait":DELAY, "fresh":true})

static func here() -> Array:
	var area := Areas.current()
	return Game.s.drops.filter(func(d): return d.area == area)

# Geser keluar dari pohon/batu/air (mis. jatuhan kelelawar) agar bisa dijangkau.
static func _settle(d: Dictionary, world) -> void:
	var from := Vector2(d.x, d.y)
	var half: Vector2 = Areas.half() - Vector2(24, 24)
	from = from.clamp(-half, half)
	for r in 8:
		for i in 8:
			var p: Vector2 = (from + Vector2.from_angle(i * TAU / 8) * r * 16.0).clamp(-half, half)
			if not world.blocked(p):
				d.x = p.x
				d.y = p.y
				return

static func tick(main, delta: float) -> void:
	var at: Vector2 = main.player.position
	for d in here():
		if d.get("fresh", false):
			_settle(d, main.world)
			d.erase("fresh")
		d.wait = maxf(0.0, float(d.get("wait", 0.0)) - delta)
		if at.distance_to(Vector2(d.x, d.y)) > PICK:
			d.erase("warned")
			continue
		if d.wait > 0.0: continue
		var full: bool = not d.keep and Game.inventory_used() >= Game.storage_capacity()
		if full:
			if not d.get("warned", false): Game.msg = "Gudang penuh; item tetap di tanah"
			d.warned = true
			continue
		var got: int = Game.add(d.id, int(d.n), d.keep)
		if got <= 0: continue
		Game.msg = "+%d %s" % [got, Game.items[d.id].name]
		d.n = int(d.n) - got
		if d.n <= 0: Game.s.drops.erase(d)

# Dipanggil saat memuat save: buang entri rusak.
static func clean(state: Dictionary, items: Dictionary) -> void:
	if not state.get("drops") is Array: state.drops = []
	state.drops = state.drops.filter(func(d): return d is Dictionary and items.has(d.get("id", "")) \
		and int(d.get("n", 0)) > 0 and d.has("x") and d.has("y"))
	for d in state.drops:
		d.n = int(d.n)
		d.area = str(d.get("area", Areas.HOME))
		d.keep = bool(d.get("keep", false))

static func paint(c: CanvasItem, d: Dictionary) -> void:
	var p := Vector2(d.x, d.y)
	var bob := sin(Time.get_ticks_msec() / 260.0 + p.x) * 2.0 - 3.0
	var points := PackedVector2Array()
	for i in 16: points.append(p + Vector2(cos(i * TAU / 16) * 8.0, 8.0 + sin(i * TAU / 16) * 3.0))
	c.draw_colored_polygon(points, Color(0.04, 0.07, 0.05, 0.4))
	if sheet == null: sheet = load("res://assets/sprites/drops.png")
	var region: Rect2 = Icon.region(d.id)
	c.draw_texture_rect_region(sheet, Rect2(p + Vector2(-12, -12 + bob), Vector2(24, 24)), Rect2(region.position * 12 / 32, region.size * 12 / 32))
	if int(d.n) > 1:
		var font := ThemeDB.fallback_font
		c.draw_string_outline(font, p + Vector2(0, 11), "x%d" % d.n, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, 4, Color.BLACK)
		c.draw_string(font, p + Vector2(0, 11), "x%d" % d.n, HORIZONTAL_ALIGNMENT_LEFT, -1, 10)
