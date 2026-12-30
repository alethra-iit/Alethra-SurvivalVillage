extends Node2D
const WeaponArt = preload("res://scripts/combat/weapon_art.gd")
var face = Vector2.DOWN
var stamina = 100.0
var swing = 0.0  # sisa jeda serangan
var swing_max = 0.25
var weapon_anim = "fist"
var dodge = 0.0
var step = 0.0
var camera = Camera2D.new()
var limit = Vector2(1180, 780)

func _ready():
	set_bounds(Vector2(1200, 800))
	add_child(camera)

# Batas kamera dan gerak mengikuti ukuran wilayah.
func set_bounds(half: Vector2):
	limit = half - Vector2(20, 20)
	camera.limit_left = int(-half.x)
	camera.limit_right = int(half.x)
	camera.limit_top = int(-half.y)
	camera.limit_bottom = int(half.y)

func move(delta, input, run, world):
	swing -= delta
	dodge -= delta
	var boost = 1.0 + Game.Gear.bonus("speed")
	var speed = 130.0 * boost
	if input.length() > 0.2:
		face = Vector2.from_angle(snappedf(input.angle(), PI / 4))
		if run and stamina > 1:
			speed = 210.0 * boost
			stamina -= 25 * delta
		step += delta * speed / 12
	else:
		input = Vector2.ZERO
	stamina = min(Game.max_stamina(), stamina + (10 + Game.Gear.bonus("regen")) * delta)
	var v = input.limit_length(1) * speed
	if dodge > 0: v = face * 420
	for axis in [Vector2(v.x,0), Vector2(0,v.y)]:
		var n = position + axis * delta
		if not world.blocked(n) or world.blocked(position): position = n
	position = position.clamp(-limit, limit)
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
	var busy = swing > 0
	var type = weapon_anim if busy else Game.Gear.weapon_type()
	WeaponArt.paint(self, type, clampf(1.0 - swing / swing_max, 0, 1) if busy else 1.0)
