extends "res://scripts/enemy.gd"
# Golem Kristal: serangan dasar, hantaman area berpenanda, dan mengamuk di bawah 50% HP.
# Angka di data/monsters.json ("boss"). Tidak masuk object pool.
var slam_cd := 3.0
var slam_t := 0.0
var slam_at := Vector2.ZERO
# Ledakan di area hantaman setelah mendarat. Hanya gambar, tidak disimpan.
const BURST := 0.55
var burst_t := 0.0
var burst_at := Vector2.ZERO
var summoned := false
var minion_request := 0  # dibaca enemies.gd

func enraged() -> bool:
	return hp < max_hp * float(d.boss.enrage)

func speed() -> float:
	return super.speed() * (1.35 if enraged() else 1.0)

func serialize():
	var out = super.serialize()
	out.sm = summoned
	return out

func restore(saved):
	super.restore(saved)
	summoned = saved.get("sm", false) == true

func tick(delta, player, world):
	slam_cd -= delta
	burst_t = maxf(0.0, burst_t - delta)
	if slam_t > 0.0:
		# Berdiri diam selama menghantam; pemain bisa keluar dari lingkaran.
		slam_t -= delta
		if slam_t <= 0.0:
			lunge = SWING
			burst_t = BURST
			burst_at = slam_at
			if state != "attack": alt = false  # hantaman selalu memakai gerakan pertama
		if slam_t <= 0.0 and player.position.distance_to(slam_at) < float(d.boss.slam_radius) and player.dodge <= 0:
			strike(float(d.boss.slam_mult))
		queue_redraw()
		return
	super.tick(delta, player, world)
	if state == "chase" and slam_cd <= 0.0 and position.distance_to(player.position) < sight():
		slam_at = player.position
		slam_t = float(d.boss.slam_windup)
		slam_cd = float(d.boss.slam_cd) * (0.65 if enraged() else 1.0)
	if enraged() and not summoned:
		summoned = true
		minion_request = minion_count()
		Game.msg = "%s mengamuk dan memanggil bantuan!" % d.name
	elif hp >= max_hp:
		summoned = false

func hurt(n):
	var was_alive: bool = active and hp > 0
	super.hurt(n)
	if was_alive and hp <= 0:
		_defeated()

func minion_count() -> int:
	return int(d.boss.minions)

func _defeated():
	Game.s.boss.kills = int(Game.s.boss.kills) + 1
	Game.s.boss.ready_day = int(Game.s.day) + int(d.boss.respawn_days)
	Game.s.coins = int(Game.s.coins) + 100
	Game.msg = "%s dikalahkan! +100 koin dan Jantung Kristal" % d.name
