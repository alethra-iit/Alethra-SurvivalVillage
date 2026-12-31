extends "res://scripts/enemies/boss.gd"
# Boss terakhir. Warisan Golem Kristal (hantaman di posisi pemain, mengamuk, pengikut),
# ditambah cincin: aman hanya bila menempel pada boss atau berada di luar cincin.
var ring_cd := 7.0
var ring_t := 0.0

func setup(k, at, is_raid):
	super.setup(k, at, is_raid)
	scale_power(Arc.boss_hp_mult(), Arc.boss_atk_mult())

func minion_count() -> int:
	return Arc.boss_minions(int(d.boss.minions))

func in_ring(p: Vector2) -> bool:
	var dist := position.distance_to(p)
	return dist > float(d.boss.ring_inner) and dist < float(d.boss.ring_outer)

func tick(delta, player, world):
	ring_cd -= delta
	if ring_t > 0.0:
		ring_t -= delta
		if ring_t <= 0.0: lunge = SWING
		if ring_t <= 0.0 and in_ring(player.position) and player.dodge <= 0:
			strike(float(d.boss.ring_mult))
		queue_redraw()
		return
	super.tick(delta, player, world)
	if state == "chase" and slam_t <= 0.0 and ring_cd <= 0.0 and position.distance_to(player.position) < sight():
		ring_t = float(d.boss.ring_windup)
		ring_cd = float(d.boss.ring_cd) * (0.7 if enraged() else 1.0)

func _defeated():
	Game.s.arc.slain = true
	Game.s.coins = int(Game.s.coins) + int(d.boss.coins)
	Game.msg = "%s runtuh! Laporkan pada Mbah Surya." % d.name
