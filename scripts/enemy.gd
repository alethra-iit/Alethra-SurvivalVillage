extends Node2D
# Satu monster. AI: patroli -> kejar -> serang -> kembali.
const Gapura = preload("res://scripts/world/gapura.gd")
const Solid = preload("res://scripts/world/solid.gd")
const Art = preload("res://scripts/enemies/art.gd")
const StrikeFx = preload("res://scripts/enemies/strike_fx.gd")
var strike_fx := StrikeFx.new()
const Nav = preload("res://scripts/enemies/nav.gd")
const Loot = preload("res://scripts/enemies/loot.gd")
const BuildingSystem = preload("res://scripts/building_system.gd")
const Quests = preload("res://scripts/quest/quests.gd")
const Skills = preload("res://scripts/skills/skills.gd")
const Weather = preload("res://scripts/time/weather.gd")
const Areas = preload("res://scripts/areas/areas.gd")
const Arc = preload("res://scripts/story/arc.gd")
const STATES = ["patrol", "chase", "attack", "return"]
var nav = Nav.new()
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
# Tebasan: arah dikunci saat ancang-ancang; swing = sisa animasi ayunan.
const SWING := 0.24
var aim := Vector2.DOWN
var swing := 0.0
# Sisa animasi serangan monster tanpa "arc". Hanya gambar: tidak menahan gerak, tidak disimpan.
var lunge := 0.0
# Bos bergantian memakai dua gerakan serang biasa. Hanya gambar, tidak disimpan.
var alt := false
var next_alt := false
# Arah ke pemain selama dalam jangkauan (nol bila jauh); hanya untuk gambar, tidak disimpan.
var face := Vector2.ZERO
var aggro = 0.0  # dipukul dari jauh: tetap mengejar selama ini
var show_ai = false
var max_hp = 0.0
var hp_mult = 1.0  # monster raid menguat sesuai village level
var atk_mult = 1.0

# Mengatur ulang SEMUA keadaan, karena node bisa bekas monster lain.
func setup(k, at, is_raid):
	kind = k
	d = Game.monsters[k]
	hp_mult = 1.0
	atk_mult = 1.0
	max_hp = float(d.hp)
	hp = max_hp
	position = at
	home = at
	target = at
	raid = is_raid
	active = true
	state = "patrol"
	cd = 0.0
	wait = 0.0
	windup = 0.0
	swing = 0.0
	lunge = 0.0
	alt = false
	next_alt = false
	face = Vector2.ZERO
	aggro = 0.0
	nav.route = []
	queue_redraw()

func scale_power(health: float, attack: float):
	hp_mult = health
	atk_mult = attack
	max_hp = float(d.hp) * hp_mult
	hp = max_hp

func serialize():
	return {"k":kind,"x":position.x,"y":position.y,"hp":hp,"raid":raid,"cd":cd,"hx":home.x,"hy":home.y,"st":state,"ag":aggro,"hm":hp_mult,"am":atk_mult}

func restore(s):
	scale_power(float(s.get("hm", 1.0)), float(s.get("am", 1.0)))
	hp = s.hp
	cd = s.cd
	home = Vector2(s.hx, s.hy)
	target = home
	state = s.get("st", "patrol")
	# Ancang-ancang serangan tidak disimpan; lanjut dari mengejar.
	if state not in STATES or state == "attack": state = "chase"
	aggro = s.get("ag", 0.0)

# Kekuatan efektif: data monster, skala raid, lalu cuaca.
func attack_power() -> float:
	return float(d.atk) * atk_mult * weather_mod("atk")

func sight() -> float:
	return float(d.see) * weather_mod("see")

func speed() -> float:
	return float(d.spd) * weather_mod("spd")

# Cuaca tidak terasa di dalam gua.
func weather_mod(key: String) -> float:
	return 1.0 if Areas.indoor() else Weather.mod(key)

# Apakah titik p terkena serangan. Monster ber-"arc" (derajat) hanya menebas ke depan.
func in_reach(p: Vector2) -> bool:
	var dist := position.distance_to(p)
	if dist > d.range + 8: return false
	if not d.has("arc") or dist < 8.0: return true
	return absf(aim.angle_to(p - position)) <= deg_to_rad(float(d.arc)) / 2.0

# Melukai pemain. Penjaga desa hanya melindungi di desa.
func strike(mult := 1.0) -> void:
	var protection := 0.0
	if not Areas.away():
		var guards = Game.s.residents.filter(func(r): return r.get("profession", "") == "guard" and not r.get("down", false))
		protection = minf(0.4, guards.size() * 0.1)
	Game.s.hp -= Game.damage_taken(attack_power() * mult) * (1.0 - protection) * Skills.rally_guard()

func hurt(n):
	if not active or hp <= 0: return
	hp -= n
	queue_redraw()
	if hp <= 0:
		active = false
		visible = false
		Game.gain(roundi(int(d.xp) * Arc.xp_mult()))
		Loot.give(kind, position)
		Quests.event("kill", kind)
		return
	aggro = 4.0
	if state == "patrol" or (state == "return" and position.distance_to(home) < d.leash * 0.5):
		state = "chase"

func tick(delta, player, world):
	cd -= delta
	wait -= delta
	aggro -= delta
	swing = maxf(0.0, swing - delta)
	lunge = maxf(0.0, lunge - delta)
	var dist = position.distance_to(player.position)
	face = position.direction_to(player.position) if dist <= d.range else Vector2.ZERO
	match state:
		"patrol":
			if dist < sight(): state = "chase"
			elif raid: walk(raid_goal(), speed() * delta, world, true)
			else:
				heal(delta)
				patrol(delta, world)
		"chase":
			var lost = dist > sight() * 1.5 and aggro <= 0
			if lost or (not raid and position.distance_to(home) > d.leash):
				state = "patrol" if raid else "return"
				aggro = 0.0
			elif swing > 0.0: pass  # selesaikan ayunan dulu
			elif dist <= d.range:
				if cd <= 0 and player.dodge <= 0:
					state = "attack"
					windup = d.windup
					alt = next_alt and d.has("boss")
					next_alt = not next_alt
					if dist > 0.1: aim = position.direction_to(player.position)
			else: walk(player.position, speed() * delta, world, true)
		"attack":
			windup -= delta
			if windup <= 0:
				if in_reach(player.position) and player.dodge <= 0:
					strike()
				if d.has("arc"): swing = SWING
				else: lunge = SWING
				cd = 1.0
				state = "chase"
		"return":
			# Menembus bangunan agar tidak tersangkut, dan pulih perlahan.
			# Tetap memutari pohon dan batu; bila buntu, menembus agar pasti sampai.
			var back := move_to(position.move_toward(home if flies() else nav.waypoint(position, home), speed() * 1.2 * delta))
			if back.is_equal_approx(position): back = position.move_toward(home, speed() * 1.2 * delta)
			position = back
			heal(delta)
			if position.distance_to(home) < 4: state = "patrol"
	queue_redraw()

# Monster liar yang tidak bertarung pulih 25% HP per detik.
func heal(delta):
	hp = min(max_hp, hp + max_hp * 0.25 * delta)

func patrol(delta, world):
	if position.distance_to(target) < 4 or wait <= 0:
		wait = randf_range(2.0, 4.5)
		target = home + Vector2.from_angle(randf() * TAU) * randf() * d.patrol
	if not walk(target, speed() * 0.45 * delta, world, false): wait = 0.0

# Penyerang mengincar bangunan terdekat. Tembok/gerbang hanya dihancurkan bila
# menghalangi, dan ladang tidak diincar.
func raid_goal() -> Vector2:
	var goal = Vector2.ZERO
	var best = INF
	for t in Areas.things():
		if t.k == "farm" or not Game.buildings.has(t.k) or t.get("ruined", false) or BuildingSystem.is_segment(t.k) or Game.buildings[t.k].get("deco", false): continue
		var at = Vector2(t.x, t.y)
		var d = position.distance_squared_to(at)
		if d < best:
			best = d
			goal = at
	return goal

# Bangunan utuh terdekat yang menghalangi titik p, atau null.
func obstacle(p: Vector2):
	var found = null
	var reach = 28.0
	for t in Areas.things():
		if not Game.buildings.has(t.k) or t.get("ruined", false): continue
		var d = p.distance_to(Vector2(t.x, t.y))
		# Rumah besar menghalangi di seluruh alasnya, bukan hanya di tengah.
		if (Solid.DOORS.has(t.k) or Game.buildings[t.k].get("deco", false)) and Solid.hits(t, Solid.body(p).grow(2), []): d = 0.0
		# Seluruh bukaan gapura tertahan daun pintunya.
		if t.k == Gapura.ID and Gapura.ground(t).grow(-14).intersects(Solid.body(p)): d = 0.0
		if d < reach:
			reach = d
			found = t
	return found

# Bergerak; bangunan yang menghalangi diserang bila "smash". false = terhalang.
func walk(goal, step, world, smash) -> bool:
	var next = position.move_toward(goal if flies() else nav.waypoint(position, goal), step)
	var wall = obstacle(next)
	if wall != null:
		if smash and cd <= 0:
			cd = 1.0
			if BuildingSystem.damage(wall, attack_power()) and Game.s.raid.get("phase", "") == "active":
				Game.s.raid.destroyed = int(Game.s.raid.destroyed) + 1
		return false
	var moved := move_to(next)
	if moved.is_equal_approx(position) and not next.is_equal_approx(position): return false
	position = moved
	return true

func flies() -> bool:
	return d.get("fly", false)

# Posisi setelah mencoba ke "next": bila tertahan, menggeser menyusuri tepinya.
# Penerbang hanya tertahan tebing dan air.
func move_to(next: Vector2) -> Vector2:
	for p in [next, Vector2(next.x, position.y), Vector2(position.x, next.y)]:
		if Areas.terrain(p) and not Areas.terrain(position): continue
		if flies() or not Nav.bumps(position, p): return p
	return position

# Didorong monster lain: tidak boleh sampai masuk benda atau bangunan.
func nudge(offset: Vector2) -> void:
	var next := position + offset
	if obstacle(next) == null: position = move_to(next)

func _init():
	add_child(strike_fx)

func _draw():
	strike_fx.queue_redraw()
	if d != null: Art.paint(self)
