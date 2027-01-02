class_name Player
extends CharacterBody3D
const SPEED := 2.2
const RUN_SPEED := 4.0
var terrain: Terrain
var input := Vector2.ZERO
var sprite: Sprite3D
var ghost: Sprite3D
var shade: MeshInstance3D
var dir := 0
var t := 0.0
var walking := false
var sprint := false # permintaan lari dari joystick atau Shift
var running := false
var pace := 1.0 # < 1 saat lapar
var pose := "carry" # pose membawa item, lihat Character.pose()
var chop_t := -1.0 # < 0 = tidak sedang menebang
var chop_impact: Callable
var tool := "chop" # animasi aksi: chop, hoe, water, sword, reach
const CHOP_TIME: Array[float] = [0.07, 0.09, 0.13, 0.05, 0.16]

func setup(ter: Terrain, at: Vector2) -> void:
	terrain = ter
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	var cs := CollisionShape3D.new()
	var c := CylinderShape3D.new()
	c.radius = 0.28
	c.height = 1.2
	cs.shape = c
	cs.position.y = 0.6
	add_child(cs)
	Character.prewarm()
	sprite = Billboard.sprite(Character.get_tex(0, 0, false))
	add_child(sprite)
	# Siluet samar agar pemain tetap terlihat di balik pohon atau rumah.
	ghost = Billboard.sprite(sprite.texture)
	ghost.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
	ghost.no_depth_test = true
	ghost.modulate.a = 0.28
	ghost.render_priority = 1
	add_child(ghost)
	shade = Billboard.shadow(0.45, terrain, Vector3.ZERO)
	shade.top_level = true
	add_child(shade)
	teleport(at)

func teleport(at: Vector2) -> void:
	position = Vector3(at.x, terrain.height(at.x, at.y), at.y)
	Billboard.place_shadow(shade, terrain, position)

# Meluncur di sepanjang penghalang dari sudut berapa pun. Kecepatan sisa
# mengikuti proyeksi, jadi dorongan tegak lurus berarti diam.
func move(motion: Vector3) -> void:
	for i in 4:
		var hit := move_and_collide(motion)
		if hit == null:
			return
		var n := hit.get_normal()
		n.y = 0.0
		if n.is_zero_approx():
			return
		motion = hit.get_remainder().slide(n.normalized())
		motion.y = 0.0
		if motion.length_squared() < 1e-8:
			return

func wet(p: Vector3) -> bool:
	return terrain.info.water and terrain.height(p.x, p.z) < Terrain.WATER_Y - 0.05

# Di tepi air, belokkan gerak menyusuri garis pantai alih-alih berhenti total.
func shore(motion: Vector3) -> Vector3:
	if not wet(position + motion):
		return motion
	for deg: float in [15.0, 30.0, 45.0, 60.0, 75.0]:
		for side: float in [1.0, -1.0]:
			var m := motion.rotated(Vector3.UP, deg_to_rad(deg) * side) * cos(deg_to_rad(deg))
			if not wet(position + m):
				return m
	return Vector3.ZERO

# Menghadap sasaran lalu menyentak ke arahnya.
func swing(to: Vector2) -> void:
	dir = Character.sector(to)
	var step := Vector3(to.x, 0, to.y).normalized() * 0.22
	var tw := sprite.create_tween()
	tw.tween_property(sprite, "position", step, 0.08)
	tw.tween_property(sprite, "position", Vector3.ZERO, 0.15)

# impact dipanggil tepat saat frame mata kapak mengenai sasaran.
func chop(to: Vector2, impact: Callable, with := "chop") -> void:
	tool = with
	dir = Character.sector(to)
	chop_t = 0.0
	chop_impact = impact

func show_frame(tex: Texture2D) -> void:
	for s: Sprite3D in [sprite, ghost]:
		s.texture = tex
		s.offset = Vector2(0, tex.get_height() / 2.0 - 1.0)

func _physics_process(delta: float) -> void:
	if chop_t >= 0.0: # kaki diam selama menebang
		chop_t += delta
		var end := 0.0
		for i in Character.CHOP_FRAMES:
			end += CHOP_TIME[i]
			if chop_t < end:
				show_frame(Character.get_tex(dir, i, false, tool))
				if i == 4 and chop_impact.is_valid():
					chop_impact.call()
					chop_impact = Callable()
				return
		chop_t = -1.0
		walking = false
		running = false
	# Tanpa kecepatan di antaranya: diam, jalan, atau lari, agar tidak slowmo.
	var v := input.normalized() if input.length() > 0.1 else Vector2.ZERO
	var before := position
	var top := RUN_SPEED if sprint else SPEED
	if v != Vector2.ZERO:
		move(shore(Vector3(v.x, 0, v.y) * top * pace * delta))
		position.x = clampf(position.x, -19.0, 19.0)
		position.z = clampf(position.z, -19.0, 19.0)
		if wet(position):
			position = before
		position.y = terrain.height(position.x, position.z)
	if position != before: # bayangan hanya dibentuk ulang saat berpindah
		Billboard.place_shadow(shade, terrain, position)
	# Menabrak dinding = diam, bukan jalan di tempat.
	var moved := Vector2(position.x - before.x, position.z - before.z).length() / delta
	var now := v.length() > 0.1 and moved > 0.3
	if v.length() > 0.1:
		dir = Character.sector(v)
	if now != walking:
		walking = now
		t = 0.0
	running = walking and sprint
	# Tempo langkah tetap sesuai sprite; hanya melambat saat lapar (pace).
	var fps := Character.WALK_FRAMES / (Character.RUN_TIME if running else Character.WALK_TIME)
	t += delta * (fps * pace if walking else 3.0)
	var count := Character.WALK_FRAMES if walking else Character.IDLE_FRAMES
	show_frame(Character.get_tex(dir, int(t) % count, walking, pose, "", running))
