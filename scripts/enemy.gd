extends Node2D
var d
var kind = ""
var hp = 0.0
var home = Vector2.ZERO
var raid = false
var cd = 0.0

func setup(k, at, is_raid):
	kind = k
	d = Game.monsters[k]
	hp = d.hp
	position = at
	home = at
	raid = is_raid

func serialize():
	return {"k":kind,"x":position.x,"y":position.y,"hp":hp,"raid":raid,"cd":cd,"hx":home.x,"hy":home.y}

func hurt(n):
	if hp <= 0: return
	hp -= n
	queue_redraw()
	if hp <= 0:
		var st = Game.stats()
		Game.gain(int(d.xp))
		Game.add(d.loot, 2 if randf() < float(st.extra_loot) else 1)
		if d.has("bonus") and d.bonus is Dictionary and randf() < minf(1.0, float(d.bonus.chance) * float(st.drop_mult)):
			Game.add(str(d.bonus.id), 1)
		if d.has("gear") and d.gear is Dictionary and randf() < minf(1.0, float(d.gear.chance) * float(st.drop_mult)):
			Game.add(str(d.gear.id), 1)
		queue_free()

func tick(delta, player, world):
	cd -= delta
	var dist = position.distance_to(player.position)
	var goal = home
	if dist < d.see: goal = player.position
	elif raid: goal = Vector2.ZERO
	var next = position.move_toward(goal, d.spd * delta)
	var wall = world.nearest(next, 28)
	if wall != null and wall.k in ["house","tower","wall","farm"]:
		if cd <= 0:
			cd = 1.0
			wall.hp -= d.atk
			if wall.hp <= 0: Game.s.things.erase(wall)
	elif dist > 22:
		position = next
	if dist < 28 and cd <= 0 and player.dodge <= 0:
		cd = 1.0
		Game.s.hp -= maxi(1, int(d.atk) - Game.def())

func _draw():
	draw_circle(Vector2.ZERO, 13, Color(d.col))
	draw_circle(Vector2(-4,-3), 2, Color.BLACK)
	draw_circle(Vector2(4,-3), 2, Color.BLACK)
	draw_rect(Rect2(-14, -22, 28.0 * max(hp, 0) / d.hp, 4), Color.RED)
