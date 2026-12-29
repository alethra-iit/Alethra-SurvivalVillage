extends Node2D
# Daftar monster, spawn, raid malam, serta simpan/pulihkan.
const Enemy = preload("res://scripts/enemy.gd")
var list = []

func alive():
	return list.filter(func(e): return is_instance_valid(e) and not e.is_queued_for_deletion())

func spawn(kind, p, raid):
	var e = Enemy.new()
	e.setup(kind, p, raid)
	add_child(e)
	list.append(e)
	return e

func clear():
	for e in alive(): e.queue_free()
	list = []

func serialize():
	return alive().map(func(e): return e.serialize())

func restore(saved):
	clear()
	for d in saved:
		if not Game.monsters.has(d.get("k")) or d.get("hp", 0) <= 0: continue
		var e = spawn(d.k, Vector2(d.x, d.y), d.raid)
		e.hp = d.hp
		e.cd = d.cd
		e.home = Vector2(d.hx, d.hy)

func tick(delta, player, world):
	list = alive()
	# Raid sekali per hari; ditandai di save agar tidak hilang atau dobel.
	if Game.night() and int(Game.s.raid_day) != int(Game.s.day):
		Game.s.raid_day = int(Game.s.day)
		Game.msg = "Monster menyerang desa!"
		for i in 2 + int(Game.s.day):
			spawn("goblin", Vector2.from_angle(randf() * TAU) * 600, true)
	Game.s.spawn_timer -= delta
	if Game.s.spawn_timer <= 0 and list.size() < 12:
		Game.s.spawn_timer = 4.0
		var p = Vector2.from_angle(randf() * TAU) * randf_range(520, 750)
		spawn("wolf" if p.x > 0 else "slime", p, false)
	for e in list:
		if not e.is_queued_for_deletion(): e.tick(delta, player, world)
