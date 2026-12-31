extends RefCounted
const Solid = preload("res://scripts/world/solid.gd")
const Sprites = preload("res://scripts/art/sprites.gd")
# Penduduk berprofesi Penjaga: berjaga di gerbang/menara dan menyerang monster.
# Monster tidak sengaja mengincar penjaga, tetapi melukai penjaga yang menempel.
# Posisi hanya saat berjalan; HP dan status terluka disimpan pada data penduduk.
const Arc = preload("res://scripts/story/arc.gd")
const Skills = preload("res://scripts/skills/skills.gd")
var spots := {}  # indeks penduduk -> Vector2
var cooldown := {}
const Path = preload("res://scripts/world/path.gd")
var path := Path.new()

func reset() -> void:
	spots = {}
	cooldown = {}
	path.reset()

static func max_hp() -> float:
	return float(Game.guards.hp)

static func damage(resident: Dictionary) -> float:
	var base := float(Game.guards.damage) + float(Game.guards.damage_per_village_level) * (int(Game.s.village_level) - 1)
	# Happiness 75 = kekuatan normal.
	return base * (0.5 + float(resident.get("happiness", 75)) / 150.0) \
		* (1.0 + Skills.bonus("guard_dmg") + Arc.total("guard_dmg")) * Skills.rally_power()

static func indices() -> Array:
	return range(Game.s.residents.size()).filter(func(i): return Game.s.residents[i].get("profession", "") == "guard")

# Titik jaga: gerbang dulu, lalu menara; saat raid diurutkan dari arah serangan.
static func posts() -> Array:
	var out := []
	for kind in ["gate", "archer_tower", "tower"]:
		var found := []
		for t in Game.s.things:
			if t.k == kind and not t.get("ruined", false) and not t.get("under_construction", false):
				found.append(Vector2(t.x, t.y))
		if Game.s.raid.has("dir"):
			var from := Vector2.from_angle(float(Game.s.raid.dir)) * 600.0
			found.sort_custom(func(a, b): return a.distance_squared_to(from) < b.distance_squared_to(from))
		out.append_array(found)
	return out

static func post_of(order: int, list: Array) -> Vector2:
	if list.is_empty():
		return Vector2.from_angle(order * TAU / 6.0) * 70.0
	var at: Vector2 = list[order % list.size()]
	# Berdiri di sisi desa dari titik jaga; regu berikutnya bergeser.
	# Menara beralas lebar dan tinggi: penjaga berdiri di sampingnya (atau di depan pintunya
	# bila desa ada di selatan), supaya tidak di dalam alas atau tersembunyi di belakangnya.
	if Game.s.things.any(func(t): return t.k in Solid.TOWERS and Vector2(t.x, t.y) == at):
		var rank := order / list.size()
		if -at.normalized().y > 0.7: return at + Vector2(0, 44.0 + 18.0 * rank)
		return at + Vector2((-1.0 if at.x > 0.0 else 1.0) * (62.0 + 18.0 * rank), 14.0)
	return at - at.normalized() * (34.0 + 18.0 * (order / list.size()))

func tick(delta: float, enemies: Array) -> void:
	var on_duty := indices()
	if on_duty.is_empty(): return
	var cfg: Dictionary = Game.guards
	var list := posts()
	var order := 0
	for i in on_duty:
		var resident: Dictionary = Game.s.residents[i]
		var post := post_of(order, list)
		var fights := order < int(cfg.max_active)
		order += 1
		if not spots.has(i): spots[i] = post
		if resident.get("down", false):
			spots[i] = post
			continue
		var at: Vector2 = spots[i]
		var hp := float(resident.get("hp", max_hp()))
		var target = null
		var best := INF
		var hit := false
		for e in enemies:
			if not e.active: continue
			var d: float = e.position.distance_to(at)
			if d < float(e.d.size) + 22.0:
				hp -= e.attack_power() * float(cfg.damage_taken) * delta
				hit = true
			var watched: bool = e.position.distance_to(post) < float(cfg.watch) or e.position.length() < float(cfg.village_watch)
			if fights and watched and d < best:
				best = d
				target = e
		cooldown[i] = float(cooldown.get(i, 0.0)) - delta
		if target == null:
			spots[i] = path.step(i, at, post, float(cfg.speed) * delta)
		elif best > float(cfg.range):
			spots[i] = path.step(i, at, target.position, float(cfg.speed) * delta)
		elif cooldown[i] <= 0:
			cooldown[i] = float(cfg.cooldown)
			target.hurt(damage(resident))
		if hp <= 0:
			resident["down"] = true
			Game.msg = "%s terluka dan pulih besok pagi" % resident.name
		elif not hit:
			hp = minf(max_hp(), hp + float(cfg.regen) * delta)
		if hp >= max_hp(): resident.erase("hp")
		else: resident["hp"] = maxf(0.0, hp)

func draw_one(w: Node2D, i: int) -> void:
	var resident: Dictionary = Game.s.residents[i]
	var at: Vector2 = spots[i]
	if resident.get("down", false):
		w.draw_rect(Rect2(at + Vector2(-11, -4), Vector2(22, 9)), Color("8a4a4a"))
		w.draw_circle(at + Vector2(14, 0), 5, Color("e9bd8c"))
		return
	var m := Sprites.walk("guard%d" % i, at)
	Sprites.human(w, at, m[0], m[1], Color("e65a5a"), Color("aab4c0"), 1.6)
	w.draw_line(at + Vector2(9, 12), at + Vector2(9, -20), Color("a9713f"), 2)
	w.draw_colored_polygon([at + Vector2(9, -27), at + Vector2(5, -19), at + Vector2(13, -19)], Color("dfe3ea"))

func draw_label(w: Node2D, i: int) -> void:
	var resident: Dictionary = Game.s.residents[i]
	var at: Vector2 = spots[i]
	var font := ThemeDB.fallback_font
	if resident.get("down", false):
		w.draw_string(font, at + Vector2(-60, -30), "%s (terluka)" % resident.name, HORIZONTAL_ALIGNMENT_CENTER, 120, 10, Color("ffb0a0"))
		return
	var hp := float(resident.get("hp", max_hp()))
	if hp < max_hp():
		w.draw_rect(Rect2(at + Vector2(-12, -28), Vector2(24.0 * hp / max_hp(), 3)), Color("5fd17a"))
	w.draw_string(font, at + Vector2(-50, -31), str(resident.name), HORIZONTAL_ALIGNMENT_CENTER, 100, 10, Color.WHITE)
