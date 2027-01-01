extends Node3D
var world: World
var player: Player
var cam := Camera3D.new()
var stick := Joystick.new()
var title := Label.new()
var fade := ColorRect.new()
var cam_button := Button.new()
var env := Environment.new()
const FOV := 40.0
var busy := false
var save_timer := 0.0

func _ready() -> void:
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
	cam.size = 11.0
	cam.fov = FOV
	cam.rotation_degrees.x = -Billboard.PITCH
	add_child(cam)
	var ui := CanvasLayer.new()
	add_child(ui)
	for c: Control in [stick, title, fade]:
		ui.add_child(c)
		c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(cam_button)
	cam_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	cam_button.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	cam_button.position += Vector2(-24, 20)
	cam_button.custom_minimum_size = Vector2(240, 64)
	cam_button.focus_mode = Control.FOCUS_NONE
	cam_button.add_theme_font_size_override("font_size", 24)
	cam_button.pressed.connect(toggle_camera)
	apply_camera()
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
	# Warna latar senada rumput agar tepi dunia tidak mencolok.
	env.background_color = Color(world.data.grass).darkened(0.3)
	State.map = id
	State.pos = at
	State.save()
	cam.position = cam_target()

func apply_camera() -> void:
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE if State.perspective else Camera3D.PROJECTION_ORTHOGONAL
	cam_button.text = "Kamera: Perspektif" if State.perspective else "Kamera: Lama"

func toggle_camera() -> void:
	State.perspective = not State.perspective
	apply_camera()
	cam.position = cam_target()
	State.save()

func cam_target() -> Vector3:
	# Kamera berhenti di tepi map agar area kosong tidak terlihat.
	var view := get_viewport().get_visible_rect().size
	var limit := maxf(0.0, Terrain.HALF - cam.size * view.x / view.y / 2.0)
	var focus := player.position + Vector3(0, 0.8, 0)
	focus.x = clampf(focus.x, -limit, limit)
	# Perspektif melihat lebih jauh ke atas layar daripada ke bawah.
	focus.z = clampf(focus.z, -8.0, 14.0) if State.perspective else clampf(focus.z, -12.0, 12.0)
	# Jarak perspektif dibuat agar ukuran karakter sama dengan kamera lama.
	var distance := cam.size / 2.0 / tan(deg_to_rad(FOV / 2.0)) if State.perspective else 30.0
	return focus + cam.basis.z * distance

# Keluar di tepi kanan berarti masuk dari tepi kiri map sebelah, di jalur yang sama.
func travel(target: String) -> void:
	busy = true
	player.input = Vector2.ZERO
	player.set_physics_process(false)
	var tw := create_tween()
	tw.tween_property(fade, "color:a", 1.0, 0.25)
	await tw.finished
	var step := Vector2(Maps.DATA[target].cell - Maps.DATA[State.map].cell)
	var side := Vector2(absf(step.y), absf(step.x))
	var lane := clampf(Vector2(player.position.x, player.position.z).dot(side), -1.0, 1.0)
	load_map(target, -step * 17.5 + side * lane)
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
	for target: String in world.data.exits:
		var out: Vector2 = world.data.exits[target].normalized()
		if p.dot(out) > 18.5 and absf(p.cross(out)) < 2.0:
			travel(target)
			return

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		State.save()
