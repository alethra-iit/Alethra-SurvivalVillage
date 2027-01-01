class_name Player
extends CharacterBody3D
const SPEED := 4.5
var terrain: Terrain
var input := Vector2.ZERO
var sprite: Sprite3D
var ghost: Sprite3D
var shade: MeshInstance3D
var dir := 0
var t := 0.0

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
	sprite = Billboard.sprite(Art.get_tex("hero"))
	add_child(sprite)
	# Siluet samar agar pemain tetap terlihat di balik pohon atau rumah.
	ghost = Billboard.sprite(Art.get_tex("hero"))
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

func _physics_process(delta: float) -> void:
	var v := input.limit_length()
	var before := position
	velocity = Vector3(v.x, 0, v.y) * SPEED
	move_and_slide()
	position.x = clampf(position.x, -19.0, 19.0)
	position.z = clampf(position.z, -19.0, 19.0)
	if terrain.info.water and terrain.height(position.x, position.z) < Terrain.WATER_Y - 0.05:
		position = before
	position.y = terrain.height(position.x, position.z)
	Billboard.place_shadow(shade, terrain, position)
	var frame := 0
	if v.length() > 0.1:
		t += delta * 9.0 * v.length()
		frame = int(t) % 4
		# 8 sektor @45 derajat: 0 bawah, 2 kanan, 4 atas, 6 kiri.
		var sector := posmod(roundi(atan2(v.x, v.y) / (PI / 4.0)), 8)
		dir = sector if sector <= 4 else 8 - sector
		sprite.flip_h = sector > 4
	sprite.texture = Art.get_tex("hero", dir, frame)
	ghost.texture = sprite.texture
	ghost.flip_h = sprite.flip_h
