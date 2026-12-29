extends Node2D
var d: Dictionary = {}
var kind = ""
var hp = 0.0
var home = Vector2.ZERO
var raid = false
var cd = 0.0
var state = "patrol"
var patrol_angle = 0.0
var patrol_timer = 0.0
var facing = Vector2.DOWN
var hit_flash = 0.0
var manager

func setup(k: String, at: Vector2, is_raid: bool, owner = null) -> void:
	kind = k
	d = Game.monsters[k]
	hp = float(d.hp)
	position = at
	home = at
	raid = is_raid
	cd = 0.0
	state = "patrol"
	patrol_angle = randf() * TAU
	patrol_timer = randf_range(0.5, 2.0)
	facing = Vector2.from_angle(patrol_angle)
	hit_flash = 0.0
	manager = owner
	visible = true
	set_process(true)
	queue_redraw()

func serialize() -> Dictionary:
	return {"k":kind,"x":position.x,"y":position.y,"hp":hp,"raid":raid,"cd":cd,"hx":home.x,"hy":home.y,
		"state":state,"pa":patrol_angle,"pt":patrol_timer,"fx":facing.x,"fy":facing.y}

func hurt(n: float) -> void:
	if hp <= 0.0: return
	hp -= n
	hit_flash = 0.12
	queue_redraw()
	if hp <= 0.0:
		Game.gain(int(d.get("xp", 0)))
		if manager != null: manager.drop_loot(kind, position)
		if manager != null: manager.release(self)
		else: queue_free()

func _move_toward(goal: Vector2, speed: float, delta: float, world) -> void:
	var offset = goal - position
	if offset.length() > 1.0:
		facing = offset.normalized()
	var next = position.move_toward(goal, speed * delta)
	var wall = world.nearest(next, 28)
	if wall != null and wall.k in ["house", "tower", "wall", "farm"]:
		if cd <= 0.0:
			cd = float(d.get("cooldown", 1.0))
			wall.hp -= float(d.get("atk", 1))
			if wall.hp <= 0.0: Game.s.things.erase(wall)
	else:
		position = next

func tick(delta: float, player, world) -> void:
	cd -= delta
	hit_flash = maxf(0.0, hit_flash - delta)
	var dist = position.distance_to(player.position)
	var see = float(d.get("see", 180))
	var patrol_radius = float(d.get("patrol", 75))
	var attack_range = float(d.get("attack_range", 28))
	var speed = float(d.get("spd", 60))
	if dist <= see:
		state = "chase"
		_move_toward(player.position, speed, delta, world)
		if position.distance_to(player.position) <= attack_range and cd <= 0.0 and player.dodge <= 0.0:
			state = "attack"
			cd = float(d.get("cooldown", 1.0))
			Game.take_damage(float(d.get("atk", 1)))
	elif raid and position.distance_to(Vector2.ZERO) > 35:
		state = "return"
		_move_toward(Vector2.ZERO, speed * 0.9, delta, world)
	else:
		if position.distance_to(home) > patrol_radius * 1.6:
			state = "return"
			_move_toward(home, speed, delta, world)
		else:
			state = "patrol"
			patrol_timer -= delta
			if patrol_timer <= 0.0:
				patrol_angle += randf_range(-1.8, 1.8)
				patrol_timer = randf_range(1.2, 3.2)
			var goal = home + Vector2.from_angle(patrol_angle) * patrol_radius * 0.55
			_move_toward(goal, speed * 0.42, delta, world)
	queue_redraw()

func _draw() -> void:
	var col = Color(str(d.get("col", "999999")))
	if hit_flash > 0.0: col = Color.WHITE
	if kind == "skeleton":
		draw_line(Vector2(-7,-10), Vector2(7,-10), col, 5)
		draw_line(Vector2(-5,-4), Vector2(-5,9), col, 4)
		draw_line(Vector2(5,-4), Vector2(5,9), col, 4)
		draw_circle(Vector2(0,-16), 10, col)
		draw_circle(Vector2(-4,-17), 2, Color.BLACK); draw_circle(Vector2(4,-17), 2, Color.BLACK)
	elif kind == "orc":
		draw_rect(Rect2(-13,-15,26,28), col)
		draw_circle(Vector2(0,-17), 12, col)
		draw_colored_polygon(PackedVector2Array([Vector2(-10,-25),Vector2(-16,-34),Vector2(-5,-28)]), Color("e6d7a8"))
		draw_colored_polygon(PackedVector2Array([Vector2(10,-25),Vector2(16,-34),Vector2(5,-28)]), Color("e6d7a8"))
	else:
		draw_circle(Vector2.ZERO, 13, col)
		draw_circle(Vector2(-4,-3), 2, Color.BLACK); draw_circle(Vector2(4,-3), 2, Color.BLACK)
	draw_rect(Rect2(-15,-29,30,4), Color("482b2b"))
	draw_rect(Rect2(-15,-29,30.0 * clampf(hp / maxf(1.0, float(d.get("hp", 1))), 0.0, 1.0),4), Color("e34d4d"))
