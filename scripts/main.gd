extends Node3D
var world: World
var player: Player
var cam := Camera3D.new()
var stick := Joystick.new()
var title := Label.new()
var fade := ColorRect.new()
var busy := false
var save_timer := 0.0

func _ready() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("9fd3e8")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("fff0dd")
	env.ambient_light_energy = 0.55
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -35, 0)
	sun.light_color = Color("ffe2b8")
	sun.light_energy = 0.75
	add_child(sun)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 11.0
	cam.rotation_degrees.x = -Billboard.PITCH
	add_child(cam)
	var ui := CanvasLayer.new()
	add_child(ui)
	for c: Control in [stick, title, fade]:
		ui.add_child(c)
		c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_constant_override("outline_size", 10)
	title.add_theme_color_override("font_outline_color", Color("4a3040"))
	fade.color = Color(0.1, 0.07, 0.12, 0)
	load_map(State.map, State.pos)

func load_map(id: String, at: Vector2) -> void:
	if world:
		remove_child(world)
		world.queue_free()
	world = World.new()
	add_child(world)
	world.build(id)
	player = Player.new()
	world.add_child(player)
	player.setup(world.terrain, at)
	title.text = world.data.name
	State.map = id
	State.pos = at
	State.save()
	cam.position = cam_target()

func cam_target() -> Vector3:
	return player.position + Vector3(0, 0.8, 0) + cam.basis.z * 30.0

func travel(target: String) -> void:
	busy = true
	stick.reset()
	player.input = Vector2.ZERO
	player.set_physics_process(false)
	var tw := create_tween()
	tw.tween_property(fade, "color:a", 1.0, 0.25)
	await tw.finished
	var back: Vector2 = Maps.DATA[target].portals[State.map]
	load_map(target, back * 0.82)
	tw = create_tween()
	tw.tween_property(fade, "color:a", 0.0, 0.25)
	await tw.finished
	busy = false

func _process(delta: float) -> void:
	cam.position = cam.position.lerp(cam_target(), 1.0 - exp(-8.0 * delta))
	if busy:
		return
	var keys := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	player.input = stick.value if stick.value != Vector2.ZERO else keys
	var p := Vector2(player.position.x, player.position.z)
	State.pos = p
	save_timer += delta
	if save_timer > 3.0:
		save_timer = 0.0
		State.save()
	for target: String in world.data.portals:
		if p.distance_to(world.data.portals[target]) < 1.0:
			travel(target)
			return

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		State.save()
