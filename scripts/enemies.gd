extends Node2D
# Daftar monster aktif, pool, spawn, raid malam, serta simpan/pulihkan.
const Enemy = preload("res://scripts/enemy.gd")
const Pool = preload("res://scripts/pool.gd")
var list = []
var pool = Pool.new(self, func(): return Enemy.new())
var show_ai = false  # panel debug

# Monster yang mati dikembalikan ke pool di sini (bukan saat dipukul),
# sehingga node tidak dipakai ulang selagi masih diproses.
func sweep():
	for i in range(list.size() - 1, -1, -1):
		if not list[i].active:
			pool.give(list[i])
			list.remove_at(i)

func alive():
	sweep()
	return list.duplicate()

func spawn(kind, p, raid):
	var e = pool.take()
	e.setup(kind, p, raid)
	list.append(e)
	return e

func clear():
	for e in list: e.active = false
	sweep()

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

func tick(delta, player, world):
	sweep()
	var day = int(Game.s.day)
	# Raid sekali per hari; ditandai di save agar tidak hilang atau dobel.
	if Game.night() and int(Game.s.raid_day) != day:
		Game.s.raid_day = day
		Game.msg = "Monster menyerang desa!"
		for i in 2 + day:
			spawn(pick(Game.spawns.raid, day, randf()), Vector2.from_angle(randf() * TAU) * 600, true)
	Game.s.spawn_timer -= delta
	if Game.s.spawn_timer <= 0 and list.size() < Game.spawns.max_wild:
		Game.s.spawn_timer = Game.spawns.interval
		var p = Vector2.from_angle(randf() * TAU) * randf_range(520, 750)
		spawn(pick(Game.spawns.east if p.x > 0 else Game.spawns.west, day, randf()), p, false)
	for e in list:
		e.show_ai = show_ai
		if e.active: e.tick(delta, player, world)
