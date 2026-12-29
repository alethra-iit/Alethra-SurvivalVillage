extends Node2D
# Active entities and inactive reusable instances are kept separately.
const Enemy = preload("res://scripts/enemy.gd")
var list: Array = []
var pool: Array = []
var loot_tables: Dictionary = {}

func _ready() -> void:
	var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://data/loot_tables.json"))
	loot_tables = parsed if parsed is Dictionary else {}

func alive() -> Array:
	return list.filter(func(e): return is_instance_valid(e) and not e.is_queued_for_deletion() and e.visible)

func spawn(kind: String, p: Vector2, raid: bool = false):
	if not Game.monsters.has(kind): return null
	var e = null
	while not pool.is_empty() and e == null:
		var candidate = pool.pop_back()
		if is_instance_valid(candidate): e = candidate
	if e == null:
		e = Enemy.new()
		add_child(e)
	elif e.get_parent() == null:
		add_child(e)
	e.setup(kind, p, raid, self)
	list.append(e)
	return e

func release(e) -> void:
	list.erase(e)
	e.visible = false
	e.set_process(false)
	e.hp = 0.0
	if not pool.has(e): pool.append(e)

func drop_loot(kind: String, _at: Vector2) -> void:
	var entries = loot_tables.get(kind, [])
	for entry in entries:
		if randf() <= float(entry.get("chance", 0.0)):
			var item_id = str(entry.get("item", ""))
			if Game.items.has(item_id):
				var amount = randi_range(int(entry.get("min", 1)), int(entry.get("max", 1)))
				Game.add(item_id, amount)

func clear() -> void:
	for e in alive(): release(e)
	list.clear()

func serialize() -> Array:
	return alive().map(func(e): return e.serialize())

func restore(saved) -> void:
	clear()
	if not (saved is Array): return
	for d in saved:
		if not (d is Dictionary) or not Game.monsters.has(d.get("k")) or float(d.get("hp", 0)) <= 0: continue
		var e = spawn(str(d.k), Vector2(float(d.get("x", 0)), float(d.get("y", 0))), bool(d.get("raid", false)))
		if e == null: continue
		e.hp = float(d.hp)
		e.cd = float(d.get("cd", 0))
		e.home = Vector2(float(d.get("hx", e.position.x)), float(d.get("hy", e.position.y)))
		e.state = str(d.get("state", "patrol"))
		e.patrol_angle = float(d.get("pa", 0))
		e.patrol_timer = float(d.get("pt", 1))
		e.facing = Vector2(float(d.get("fx", 0)), float(d.get("fy", 1))).normalized()

func tick(delta: float, player, world) -> void:
	list = alive()
	if Game.night() and int(Game.s.raid_day) != int(Game.s.day):
		Game.s.raid_day = int(Game.s.day)
		Game.msg = "Monster menyerang desa!"
		for i in 2 + int(Game.s.day):
			spawn("goblin", Vector2.from_angle(randf() * TAU) * 600, true)
	Game.s.spawn_timer -= delta
	if Game.s.spawn_timer <= 0.0 and list.size() < 12:
		Game.s.spawn_timer = 4.0
		var p = Vector2.from_angle(randf() * TAU) * randf_range(520, 750)
		var kinds = ["wolf", "slime", "skeleton", "orc"]
		var kind = "wolf" if p.x > 0 else "slime"
		if randf() < 0.22: kind = "skeleton"
		if randf() < 0.10: kind = "orc"
		spawn(kind, p, false)
	for e in list:
		if is_instance_valid(e) and e.visible and not e.is_queued_for_deletion(): e.tick(delta, player, world)
