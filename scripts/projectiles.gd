extends Node2D
# Reusable arrow nodes; bow ammunition is infinite and has no inventory dependency.
var active: Array = []
var pool: Array = []

func fire(origin: Vector2, direction: Vector2, speed: float, damage: float, max_range: float) -> void:
	var arrow = null
	while not pool.is_empty() and arrow == null:
		var candidate = pool.pop_back()
		if is_instance_valid(candidate): arrow = candidate
	if arrow == null:
		arrow = Node2D.new()
		arrow.set_script(load("res://scripts/arrow_visual.gd"))
		add_child(arrow)
	arrow.position = origin
	arrow.set_meta("velocity", direction.normalized() * speed)
	arrow.set_meta("damage", damage)
	arrow.set_meta("remaining", max_range)
	arrow.set_meta("direction", direction.normalized())
	arrow.visible = true
	arrow.queue_redraw()
	active.append(arrow)

func _process(delta: float) -> void:
	var survivors: Array = []
	for arrow in active:
		if not is_instance_valid(arrow): continue
		var velocity: Vector2 = arrow.get_meta("velocity")
		var step = velocity * delta
		arrow.position += step
		arrow.set_meta("remaining", float(arrow.get_meta("remaining")) - step.length())
		var hit = null
		for enemy in get_parent().enemies.alive():
			if enemy.position.distance_to(arrow.position) < 20.0:
				hit = enemy
				break
		if hit != null:
			hit.hurt(float(arrow.get_meta("damage")))
			_recycle(arrow)
		elif float(arrow.get_meta("remaining")) <= 0.0:
			_recycle(arrow)
		else:
			survivors.append(arrow)
	active = survivors

func _recycle(arrow) -> void:
	arrow.visible = false
	if not pool.has(arrow): pool.append(arrow)

func clear_active() -> void:
	for arrow in active:
		if is_instance_valid(arrow): _recycle(arrow)
	active.clear()
