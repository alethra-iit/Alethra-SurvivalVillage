extends Node2D
# Satu monster. AI: patroli -> kejar -> serang -> kembali.
const Art = preload("res://scripts/enemies/art.gd")
const Loot = preload("res://scripts/enemies/loot.gd")
const STATES = ["patrol", "chase", "attack", "return"]
var d
var kind = ""
var hp = 0.0
var home = Vector2.ZERO
var raid = false
var cd = 0.0
var active = false
var state = "patrol"
var target = Vector2.ZERO  # tujuan patroli
var wait = 0.0
var windup = 0.0
var aggro = 0.0  # dipukul dari jauh: tetap mengejar selama ini
var show_ai = false

# Mengatur ulang SEMUA keadaan, karena node bisa bekas monster lain.
func setup(k, at, is_raid):
	kind = k
	d = Game.monsters[k]
	hp = d.hp
	position = at
	home = at
	target = at
	raid = is_raid
	active = true
	state = "patrol"
	cd = 0.0
	wait = 0.0
	windup = 0.0
	aggro = 0.0
	queue_redraw()

func serialize():
	return {"k":kind,"x":position.x,"y":position.y,"hp":hp,"raid":raid,"cd":cd,"hx":home.x,"hy":home.y,"st":state,"ag":aggro}

func restore(s):
	hp = s.hp
	cd = s.cd
	home = Vector2(s.hx, s.hy)
	target = home
	state = s.get("st", "patrol")
	# Ancang-ancang serangan tidak disimpan; lanjut dari mengejar.
	if state not in STATES or state == "attack": state = "chase"
	aggro = s.get("ag", 0.0)

func hurt(n):
	if not active or hp <= 0: return
	hp -= n
	queue_redraw()
	if hp <= 0:
		active = false
		visible = false
		Game.gain(int(d.xp))
		Loot.give(kind)
		return
	aggro = 4.0
	if state == "patrol" or (state == "return" and position.distance_to(home) < d.leash * 0.5):
		state = "chase"

func tick(delta, player, world):
	cd -= delta
	wait -= delta
	aggro -= delta
	var dist = position.distance_to(player.position)
	match state:
		"patrol":
			if dist < d.see: state = "chase"
			elif raid: walk(Vector2.ZERO, d.spd * delta, world, true)
			else:
				heal(delta)
				patrol(delta, world)
		"chase":
			var lost = dist > d.see * 1.5 and aggro <= 0
			if lost or (not raid and position.distance_to(home) > d.leash):
				state = "patrol" if raid else "return"
				aggro = 0.0
			elif dist <= d.range:
				if cd <= 0 and player.dodge <= 0:
					state = "attack"
					windup = d.windup
			else: walk(player.position, d.spd * delta, world, true)
		"attack":
			windup -= delta
			if windup <= 0:
				if dist <= d.range + 8 and player.dodge <= 0:
					var guards = Game.s.residents.filter(func(r): return r.get("profession", "") == "guard")
					var protection = minf(0.4, guards.size() * 0.1)
					Game.s.hp -= Game.damage_taken(d.atk) * (1.0 - protection)
				cd = 1.0
				state = "chase"
		"return":
			# Menembus bangunan agar tidak tersangkut, dan pulih perlahan.
			position = position.move_toward(home, d.spd * 1.2 * delta)
			heal(delta)
			if position.distance_to(home) < 4: state = "patrol"
	queue_redraw()

# Monster liar yang tidak bertarung pulih 25% HP per detik.
func heal(delta):
	hp = min(float(d.hp), hp + d.hp * 0.25 * delta)

func patrol(delta, world):
	if position.distance_to(target) < 4 or wait <= 0:
		wait = randf_range(2.0, 4.5)
		target = home + Vector2.from_angle(randf() * TAU) * randf() * d.patrol
	if not walk(target, d.spd * 0.45 * delta, world, false): wait = 0.0

# Bergerak; bangunan yang menghalangi diserang bila "smash". false = terhalang.
func walk(goal, step, world, smash) -> bool:
	var next = position.move_toward(goal, step)
	var wall = world.nearest(next, 28)
	if wall != null and Game.buildings.has(wall.k):
		if smash and cd <= 0:
			cd = 1.0
			wall.hp -= d.atk
			if wall.hp <= 0: Game.s.things.erase(wall)
		return false
	position = next
	return true

func _draw():
	if d != null: Art.paint(self)
