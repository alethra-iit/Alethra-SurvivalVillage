extends Node2D
var face = Vector2.DOWN
var stamina = 100.0
var swing = 0.0
var dodge = 0.0
var step = 0.0
var attack_anim = "slash"
var attack_total = 0.0
var attack_elapsed = 0.0

func _ready():
	var c = Camera2D.new()
	c.limit_left = -1200
	c.limit_right = 1200
	c.limit_top = -800
	c.limit_bottom = 800
	add_child(c)

func move(delta, input, run, world):
	swing = maxf(0.0, swing - delta)
	if swing <= 0.0: attack_elapsed = 0.0
	else: attack_elapsed += delta
	dodge -= delta
	var speed = 130.0 * Game.move_speed_multiplier()
	if input.length() > 0.2:
		face = Vector2.from_angle(snappedf(input.angle(), PI / 4))
		if run and stamina > 1:
			speed = 210.0 * Game.move_speed_multiplier()
			stamina -= 25 * delta
		step += delta * speed / 12
	else:
		input = Vector2.ZERO
	stamina = minf(Game.max_stamina(), stamina + Game.stamina_regen() * delta)
	var v = input.limit_length(1) * speed
	if dodge > 0: v = face * 420 * Game.move_speed_multiplier()
	for axis in [Vector2(v.x,0), Vector2(0,v.y)]:
		var n = position + axis * delta
		if not world.blocked(n) or world.blocked(position): position = n
	position = position.clamp(Vector2(-1180,-780), Vector2(1180,780))
	queue_redraw()

func begin_attack(animation: String, duration: float) -> void:
	attack_anim = animation
	attack_total = duration
	attack_elapsed = 0.0
	swing = duration
	queue_redraw()

func roll():
	if stamina >= 25 and dodge <= 0:
		stamina -= 25
		dodge = 0.2

func _draw():
	var leg = sin(step) * 5
	draw_rect(Rect2(-8, 6 + leg, 6, 10), Color("3a2a1a"))
	draw_rect(Rect2(2, 6 - leg, 6, 10), Color("3a2a1a"))
	draw_rect(Rect2(-10, -8, 20, 18), Color("2f66c4", 0.5 if dodge > 0 else 1.0))
	draw_circle(Vector2(0,-14), 9, Color("f0c090"))
	draw_circle(Vector2(0,-14) + face * 6, 2.5, Color.BLACK)
	if swing > 0:
		var progress = 1.0 - swing / maxf(0.01, attack_total)
		match attack_anim:
			"thrust":
				draw_line(face * 10.0, face * 72.0, Color("d8d8d8"), 5.0)
				draw_colored_polygon(PackedVector2Array([face * 82.0, face * 70.0 + face.rotated(0.35) * 8.0, face * 70.0 + face.rotated(-0.35) * 8.0]), Color("c7cbd0"))
			"shoot":
				draw_arc(face * 5.0, 17.0, face.angle() - 1.15, face.angle() + 1.15, 12, Color("9a704b"), 4.0)
			"slash":
				var a = face.angle() - 1.2 + progress * 2.4
				draw_arc(Vector2.ZERO, 38, a - 0.55, a + 0.55, 12, Color.WHITE, 5.0)
