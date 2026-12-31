extends Node2D
const Sprites = preload("res://scripts/art/sprites.gd")
const WeaponArt = preload("res://scripts/combat/weapon_art.gd")
var face = Vector2.DOWN
var stamina = 100.0
var swing = 0.0  # sisa jeda serangan
var swing_max = 0.25
var weapon_anim = "fist"
var dodge = 0.0
var step = 0.0
var prev_pos = Vector2.ZERO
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
	# Langkah kecil agar tidak menembus tembok saat menghindar atau frame lambat.
	var steps = maxi(1, ceili(v.length() * delta / 4.0))
	for i in steps:
		for axis in [Vector2(v.x,0), Vector2(0,v.y)]:
			var n = position + axis * delta / steps
			if world.can_move(position, n): position = n
	position = position.clamp(-limit, limit)
	queue_redraw()

func roll():
	if stamina >= 25 and dodge <= 0:
		stamina -= 25
		dodge = 0.2

func _draw():
	var walking = Input.get_vector("ui_left","ui_right","ui_up","ui_down") != Vector2.ZERO or position != prev_pos
	prev_pos = position
	var busy = swing > 0
	var type = weapon_anim if busy else Game.Gear.weapon_type()
	var t: float = clampf(1.0 - swing / swing_max, 0, 1) if busy else 1.0
	var dir: int = Sprites.dir_of(face)
	var f: int = int(step) % Sprites.HUMAN_FRAMES if walking else 0
	var alpha: float = 0.5 if dodge > 0 else 1.0
	var art: String = Game.Gear.weapon_art() if type == Game.Gear.weapon_type() else type
	var behind: bool = face.y < -0.1  # menghadap utara: efek tertutup badan
	if behind: WeaponArt.paint(self, art, face, t)
	if art in Sprites.ARMED or (art == "fist" and t < 1.0): Sprites.hero_armed(self, Vector2.ZERO, dir, f, Game.s.hero, art, t, alpha)  # fist hanya punya frame serang
	else: Sprites.hero(self, Vector2.ZERO, dir, f, Game.s.hero, alpha)
	if not behind: WeaponArt.paint(self, art, face, t)
