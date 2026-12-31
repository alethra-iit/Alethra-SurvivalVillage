extends Node2D
# Serangan pemain menurut jenis senjata (data/weapons.json). Busur memakai item "arrow".
const Pool = preload("res://scripts/pool.gd")
const Arrow = preload("res://scripts/combat/arrow.gd")
const Sprites = preload("res://scripts/art/sprites.gd")
var arrows = []
var pull = {}  # tarikan busur yang sedang berjalan: {left, weapon}
var shots = 0  # jumlah panah terlepas (dipakai suara)
var pool = Pool.new(self, func(): return Arrow.new())

func attack(player, enemies):
	if player.swing > 0: return
	var type = Game.Gear.weapon_type()
	var w = Game.weapons[type]
	if type == "bow" and Game.count("arrow") <= 0:
		Game.msg = "Panah habis. Buat di Workbench."
		return
	player.weapon_anim = type
	player.swing_max = w.cooldown / (1.0 + Game.Gear.bonus("attack_speed"))
	player.swing = player.swing_max
	if type == "bow":
		# Panah baru keluar saat animasi melepas tali (lihat tick).
		pull = {"left": player.swing_max * Sprites.BOW_RELEASE, "weapon": w, "player": player}
		return
	for e in enemies.alive():
		var to = e.position - player.position
		var reach = w.range + e.d.size - 13
		if to.length() < reach and (player.face.dot(to.normalized()) > w.arc or to.length() < 20):
			hit(e, w)

func hit(e, w):
	var crit = randf() < Game.Gear.bonus("crit")
	e.hurt(Game.atk() * w.mult * (1.0 + Game.Gear.bonus("dmg")) * (1.5 if crit else 1.0))
	if crit: Game.msg = "Kritis!"

# Bidik bantu: monster terdekat di arah hadap; bila tidak ada, lurus ke depan.
func aim(player, enemies, w) -> Vector2:
	var dir = player.face
	var best = w.range
	for e in enemies.alive():
		var to = e.position - player.position
		if to.length() < best and player.face.dot(to.normalized()) > w.arc:
			best = to.length()
			dir = to.normalized()
	return dir

func release(enemies):
	var d = pull
	pull = {}
	if Game.count("arrow") <= 0: return
	Game.add("arrow", -1)
	shoot(d.player, enemies, d.weapon)
	shots += 1

func shoot(player, enemies, w):
	var a = pool.take()
	a.fire(player.position, aim(player, enemies, w), w)
	arrows.append(a)

func clear():
	for a in arrows: pool.give(a)
	arrows = []
	pull = {}

func tick(delta, enemies):
	if not pull.is_empty():
		pull.left -= delta
	_fly(delta, enemies)
	# Dilepas setelah panah lain bergerak, agar panah baru tampil dulu di dekat busur.
	if not pull.is_empty() and pull.left <= 0: release(enemies)

func _fly(delta, enemies):
	if arrows.is_empty(): return
	var targets = enemies.alive()
	for i in range(arrows.size() - 1, -1, -1):
		var a = arrows[i]
		var from = a.position
		a.position += a.dir * a.weapon.arrow_speed * delta
		a.left -= a.weapon.arrow_speed * delta
		var done = a.left <= 0
		for e in targets:
			# Cek sepanjang lintasan agar panah cepat tidak melompati monster.
			var near = Geometry2D.get_closest_point_to_segment(e.position, from, a.position)
			if e.active and near.distance_to(e.position) < e.d.size + 3:
				hit(e, a.weapon)
				done = true
				break
		if done:
			pool.give(a)
			arrows.remove_at(i)
