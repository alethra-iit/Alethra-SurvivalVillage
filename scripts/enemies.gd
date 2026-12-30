extends Node2D
# Daftar monster aktif, pool, spawn liar, serta simpan/pulihkan.
# Aturan raid ada di scripts/defense/raid.gd.
const Enemy = preload("res://scripts/enemy.gd")
const Nav = preload("res://scripts/enemies/nav.gd")
const Boss = preload("res://scripts/enemies/boss.gd")
const Areas = preload("res://scripts/areas/areas.gd")
const Weather = preload("res://scripts/time/weather.gd")
const Pool = preload("res://scripts/pool.gd")
const RiftLord = preload("res://scripts/enemies/rift_lord.gd")
const Arc = preload("res://scripts/story/arc.gd")
var list = []
var pool = Pool.new(self, func(): return Enemy.new())
var show_ai = false  # panel debug

# Monster yang mati dikembalikan ke pool di sini (bukan saat dipukul),
# sehingga node tidak dipakai ulang selagi masih diproses.
func sweep(count := true):
	for i in range(list.size() - 1, -1, -1):
		if not list[i].active:
			if count and list[i].raid and list[i].hp <= 0 and Game.s.raid.get("phase", "") == "active":
				Game.s.raid.killed = int(Game.s.raid.killed) + 1
			if list[i] is Boss: list[i].queue_free()
			else: pool.give(list[i])
			list.remove_at(i)

func alive():
	sweep()
	return list.duplicate()

func spawn(kind, p, raid):
	var e
	if Game.monsters[kind].has("boss"):
		e = RiftLord.new() if Game.monsters[kind].boss.get("final", false) else Boss.new()
		add_child(e)
	else:
		e = pool.take()
	e.setup(kind, p, raid)
	list.append(e)
	return e

func clear():
	for e in list: e.active = false
	# Tidak menghitung korban: dipakai saat memuat save lain.
	sweep(false)

func raiders():
	return alive().filter(func(e): return e.raid)

func despawn_raiders():
	sweep()
	for e in list:
		if e.raid: e.active = false
	sweep(false)

func serialize():
	return alive().map(func(e): return e.serialize())

func restore(saved):
	clear()
	for d in saved:
		if not Game.monsters.has(d.get("k")) or d.get("hp", 0) <= 0: continue
		spawn(d.k, Vector2(d.x, d.y), d.raid).restore(d)

# Pilih jenis menurut bobot dan hari dari data/spawns.json.
static func pick(table: Array, day: int, roll: float) -> String:
	var ok = table.filter(func(t): return day >= t.min_day)
	var left = roll * ok.reduce(func(a, t): return a + t.weight, 0.0)
	for t in ok:
		left -= t.weight
		if left < 0: return t.k
	return ok.back().k

func boss():
	for e in list:
		if e is Boss and e.active: return e
	return null

func tick(delta, player, world):
	sweep()
	var day = int(Game.s.day)
	var area := Areas.data()
	if area.has("boss") and boss() == null and (Arc.boss_waiting() if area.boss.get("story", false) else day >= int(Game.s.boss.ready_day)):
		spawn(area.boss.k, Vector2(area.boss.x, area.boss.y), false)
	Game.s.spawn_timer -= delta
	var limit: int = int(area.max_wild) if Areas.away() else int(Game.spawns.max_wild)
	if Game.s.spawn_timer <= 0 and list.size() < limit:
		if Areas.away(): _spawn_area(area, player, day)
		else: _spawn_village(day)
	for e in list.duplicate():
		e.show_ai = show_ai
		if e.active: e.tick(delta, player, world)
		if e is Boss and e.minion_request > 0:
			for i in e.minion_request:
				spawn(e.d.boss.minion, e.position + Vector2.from_angle(i * TAU / e.minion_request) * 70, false)
			e.minion_request = 0
	separate(delta)

# Monster yang bertumpuk saling mendorong pelan; yang besar lebih sulit digeser.
# Penerbang hanya berdesakan dengan sesama penerbang.
func separate(delta: float) -> void:
	for i in list.size():
		var a = list[i]
		if not a.active: continue
		for j in range(i + 1, list.size()):
			var b = list[j]
			if not b.active or a.flies() != b.flies(): continue
			var gap: float = (float(a.d.size) + float(b.d.size)) * 0.9
			var diff: Vector2 = b.position - a.position
			var dist := diff.length()
			if dist >= gap: continue
			var way := diff / dist if dist > 0.01 else Vector2.from_angle(i * 2.4)
			var push := minf(gap - dist, 60.0 * delta)
			var heavy: float = float(a.d.size) / (float(a.d.size) + float(b.d.size))
			a.nudge(-way * push * (1.0 - heavy))
			b.nudge(way * push * heavy)

func _spawn_village(day: int):
	Game.s.spawn_timer = float(Game.spawns.interval) * Weather.mod("spawn_interval")
	var p = Vector2.from_angle(randf() * TAU) * randf_range(520, 750)
	if blocked_by_nature(p):
		Game.s.spawn_timer = 0.5  # coba lagi di tempat lain
		return
	var table: Array = Weather.spawn_table(Game.spawns.east if p.x > 0 else Game.spawns.west)
	spawn(pick(table, day, randf()), p, false)

func blocked_by_nature(p: Vector2) -> bool:
	return Nav.bumps(Vector2.INF, p)

# Muncul jauh dari pemain, pintu, medan, dan arena boss.
func _spawn_area(area: Dictionary, player, day: int):
	var indoor := Areas.indoor()
	Game.s.spawn_timer = float(area.spawn_interval) * (1.0 if indoor else Weather.mod("spawn_interval"))
	var limit := Areas.half() - Vector2(60, 60)
	for attempt in 20:
		var p := Vector2(randf_range(-limit.x, limit.x), randf_range(-limit.y, limit.y))
		if p.distance_to(player.position) < 420 or Areas.terrain(p, 30) or Areas.near_passage(p, 220) or Areas.in_arena(p) or blocked_by_nature(p): continue
		var table: Array = area.spawns if indoor else Weather.spawn_table(area.spawns)
		spawn(pick(table, day, randf()), p, false)
		return
