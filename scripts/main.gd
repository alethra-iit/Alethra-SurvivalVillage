extends Node2D
const World = preload("res://scripts/world.gd")
const Player = preload("res://scripts/player.gd")
const Enemy = preload("res://scripts/enemy.gd")
const Hud = preload("res://scripts/hud.gd")
var world = World.new()
var player = Player.new()
var hud = Hud.new()
var enemies = []
var night = CanvasModulate.new()
var timer = 0.0

func _ready():
	for n in [world, player, night]: add_child(n)
	var layer = CanvasLayer.new()
	add_child(layer)
	layer.add_child(hud)
	hud.pressed.connect(act)
	reset()


func reset():
	for e in enemies:
		if is_instance_valid(e): e.queue_free()
	enemies = []
	player.position = Vector2(Game.s.pos[0], Game.s.pos[1])

func spawn(kind, p, raid):
	var e = Enemy.new()
	e.setup(kind, p, raid)
	add_child(e)
	enemies.append(e)

func act(id):
	match id:
		"attack":
			if player.swing > 0: return
			player.swing = 0.25
			for e in enemies:
				if not is_instance_valid(e): continue
				var to = e.position - player.position
				if to.length() < 55 and player.face.dot(to.normalized()) > 0.3:
					e.hurt(Game.atk())
		"dodge": player.roll()
		"use": world.interact(player.position, player.position + player.face * 56)
		"build": world.build = (world.build + 1) % world.KINDS.size()
		"craft":
			if Game.pay({"wood":5,"stone":4 + 4 * int(Game.s.sword)}): Game.s.sword += 1
		"eat":
			if Game.s.hp < Game.max_hp() and Game.pay({"food":1}):
				Game.s.hp = min(Game.max_hp(), Game.s.hp + 30)
		"save":
			Game.s.pos = [player.position.x, player.position.y]
			Game.save_game()
		"load":
			if Game.load_game(): reset()
		"slot": Game.slot = Game.slot % 3 + 1

func _unhandled_key_input(e):
	var keys = {KEY_SPACE:"attack",KEY_K:"dodge",KEY_E:"use",KEY_B:"build",KEY_C:"craft",KEY_F:"eat",KEY_F5:"save",KEY_F9:"load",KEY_TAB:"slot"}
	if e.pressed and not e.echo and keys.has(e.keycode): act(keys[e.keycode])

func _process(delta):
	var input = hud.stick
	if input == Vector2.ZERO:
		input = Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	player.move(delta, input, hud.stick.length() > 0.95 or Input.is_key_pressed(KEY_SHIFT), world)
	var was = Game.s.t
	Game.s.t += delta / 180.0
	if was <= 0.65 and Game.s.t > 0.65:
		Game.msg = "Monster menyerang desa!"
		for i in 2 + int(Game.s.day):
			spawn("goblin", Vector2.from_angle(randf() * TAU) * 600, true)
	if Game.s.t >= 1:
		Game.s.t = 0.0
		Game.s.day += 1
		Game.add("wood", 3 * Game.population())
		Game.add("food", Game.population())
	night.color = Color(0.45,0.45,0.7) if Game.s.t > 0.65 else Color.WHITE
	enemies = enemies.filter(func(e): return is_instance_valid(e) and not e.is_queued_for_deletion())
	timer -= delta
	if timer <= 0 and enemies.size() < 12:
		timer = 4.0
		var p = Vector2.from_angle(randf() * TAU) * randf_range(520, 750)
		spawn("wolf" if p.x > 0 else "slime", p, false)
	for e in enemies:
		if not e.is_queued_for_deletion(): e.tick(delta, player, world)
	world.tick(delta, enemies.filter(func(e): return not e.is_queued_for_deletion()))
	if Game.s.hp <= 0:
		Game.s.hp = Game.max_hp()
		Game.add("wood", -int(Game.s.inv.wood / 4))
		player.position = Vector2(0, 60)
		Game.msg = "Kamu pingsan. Sebagian kayu hilang."
	hud.queue_redraw()
