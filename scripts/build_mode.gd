class_name BuildMode
extends Control
# Mode bangun di Desa Utama: geser pratinjau, cek tabrakan dan bahan, lalu pasang.
signal closed
const TYPES := {
	"rumah": {"name": "Rumah", "art": "house_tile", "cost": {"kayu": 20, "batu": 10}},
	"gudang": {"name": "Gudang", "art": "storehouse", "cost": {"kayu": 15, "batu": 6}},
}
const STEP := 0.5 # kisi penempatan
var world: World
var player: Player
var type := "rumah"
var at := Vector3.ZERO
var free := Vector2.ZERO # posisi sebelum dikunci ke kisi
var ghost: Sprite3D
var area: MeshInstance3D
var info := Label.new()
var buttons := {}
var finger := -1
var last := Vector2.ZERO
var moved := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(info)
	info.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	info.offset_top = 70
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info.add_theme_font_size_override("font_size", 28)
	info.add_theme_constant_override("outline_size", 10)
	info.add_theme_color_override("font_outline_color", Color("4a3040"))
	for b: Array in [["rumah", 0, 24], ["gudang", 0, 208], ["batal", 1, -376], ["pasang", 1, -192]]:
		var button := TouchButton.new()
		add_child(button)
		buttons[b[0]] = button
		button.text = b[0].capitalize()
		button.add_theme_font_size_override("font_size", 30)
		button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT if b[1] else Control.PRESET_BOTTOM_LEFT)
		button.offset_left = b[2]
		button.offset_right = b[2] + 168
		button.offset_top = -120
		button.offset_bottom = -24
	buttons.rumah.pressed.connect(choose.bind("rumah"))
	buttons.gudang.pressed.connect(choose.bind("gudang"))
	buttons.batal.pressed.connect(close)
	buttons.pasang.pressed.connect(place)
	hide()

func open(w: World, p: Player) -> void:
	world = w
	player = p
	finger = -1
	ghost = Billboard.sprite(Art.get_tex(TYPES[type].art))
	ghost.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
	ghost.no_depth_test = true
	ghost.render_priority = 2
	world.add_child(ghost)
	area = MeshInstance3D.new()
	area.mesh = PlaneMesh.new()
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	area.material_override = m
	world.add_child(area)
	show()
	get_tree().quit_on_go_back = false
	choose(type)
	move_to(start_spot())

func close() -> void:
	if not visible:
		return
	for b: TouchButton in buttons.values():
		b.release()
	ghost.queue_free()
	area.queue_free()
	finger = -1
	hide()
	get_tree().set_deferred("quit_on_go_back", true)
	closed.emit()

# Titik kosong terdekat di sekitar pemain, agar pratinjau langsung bisa dipakai.
func start_spot() -> Vector2:
	var from := Vector2(player.position.x, player.position.z)
	for ring in range(4, 24):
		for i in 16:
			var p := (from + Vector2.from_angle(i * TAU / 16 - PI / 2) * ring * STEP).snappedf(STEP)
			if problem(p) == "":
				return p
	return from + Vector2(0, -3)

func choose(id: String) -> void:
	type = id
	var tex := Art.get_tex(TYPES[id].art)
	ghost.texture = tex
	ghost.offset = Vector2(0, tex.get_height() / 2.0 - 1.0)
	area.mesh.size = Vector2(footprint(Vector2.ZERO).size)
	for key: String in TYPES:
		buttons[key].self_modulate = Color("ffd27a") if key == id else Color.WHITE
	move_to(free)

func move_to(p: Vector2) -> void:
	free = p.clamp(Vector2(-18, -18), Vector2(18, 18))
	var s := free.snappedf(STEP)
	at = Vector3(s.x, world.terrain.height(s.x, s.y), s.y)
	ghost.position = at
	var c := footprint(s).get_center()
	area.position = Vector3(c.x, at.y + 0.06, c.y)
	refresh()

# Sama dengan tapak collision yang dibuat World.spawn().
func footprint(p: Vector2) -> Rect2:
	var size: Vector3 = Art.KINDS[TYPES[type].art][1]
	var z := minf(size.z, World.FRONT - size.y / 2)
	return Rect2(p.x - size.x / 2, p.y + z - size.y / 2, size.x, size.y)

# Kosong berarti posisi boleh dipakai.
func problem(p: Vector2) -> String:
	var r := footprint(p)
	var wide := r.grow(0.3)
	if wide.position.x < -18.5 or wide.position.y < -18.5 or wide.end.x > 18.5 or wide.end.y > 18.5:
		return "Terlalu dekat tepi desa"
	for i in 9:
		for j in 5:
			if world.terrain.on_path(r.position + r.size * Vector2(i / 8.0, j / 4.0)):
				return "Tidak boleh di jalan"
	if wide.intersects(Rect2(player.position.x - 0.3, player.position.z - 0.3, 0.6, 0.6)):
		return "Terlalu dekat dengan pemain"
	if world.blocks.any(func(b: Rect2): return wide.intersects(b)):
		return "Menabrak benda lain"
	for k: String in State.farm:
		var xz := k.split(",")
		if r.intersects(Rect2(int(xz[0]), int(xz[1]), 1, 1)):
			return "Tidak boleh di ladang"
	# Pohon/batu yang sedang hilang akan muncul lagi di tempat yang sama.
	if world.gather.list.any(func(o): return wide.intersects(o.block)):
		return "Tempat pohon atau batu tumbuh"
	if world.gather.drops.any(func(d): return wide.has_point(Vector2(d.to.x, d.to.z))):
		return "Ambil dulu item di tanah"
	return ""

func affordable() -> bool:
	var cost: Dictionary = TYPES[type].cost
	return cost.keys().all(func(k): return State.bag.total(k) >= cost[k])

func refresh() -> void:
	var why := problem(Vector2(at.x, at.z))
	var color := Color("7dff7d") if why == "" and affordable() else Color("ff6a5c")
	ghost.modulate = Color(color.lerp(Color.WHITE, 0.4), 0.8)
	area.material_override.albedo_color = Color(color, 0.45)
	var cost: Dictionary = TYPES[type].cost
	var parts: Array = cost.keys().map(func(k): return "%s %d/%d" % [Bag.NAMES[k], State.bag.total(k), cost[k]])
	if why == "" and not affordable():
		why = "Bahan kurang"
	info.text = "%s: %s\n%s" % [TYPES[type].name, ", ".join(parts), why if why != "" else "Geser untuk mengatur, lalu tekan Pasang"]
	buttons.pasang.disabled = why != ""
	buttons.pasang.modulate.a = 0.5 if why != "" else 1.0

func place() -> void:
	var p := Vector2(at.x, at.z)
	if not visible or problem(p) != "" or not affordable():
		return
	for k: String in TYPES[type].cost:
		State.bag.take(k, TYPES[type].cost[k])
	State.builds.append([type, p.x, p.y])
	State.save()
	world.add_building(type, p)
	close()

# Titik di ground yang tampak pada posisi layar.
func ground(screen: Vector2) -> Vector2:
	var cam := get_viewport().get_camera_3d()
	var hit = Plane(Vector3.UP, at.y).intersects_ray(cam.project_ray_origin(screen), cam.project_ray_normal(screen))
	return free if hit == null else Vector2(hit.x, hit.z)

# Seret = geser pratinjau (jari tidak menutupinya); ketuk = pindah ke titik itu.
func _input(e: InputEvent) -> void:
	if not visible:
		return
	if e is InputEventScreenTouch:
		if e.pressed and (finger == -1 or finger == e.index):
			if buttons.values().any(func(b): return b.get_global_rect().has_point(e.position)):
				return
			finger = e.index
			last = e.position
			moved = 0.0
		elif not e.pressed and e.index == finger:
			finger = -1
			if moved < 16.0 and not e.canceled:
				move_to(ground(e.position))
	elif e is InputEventScreenDrag and e.index == finger:
		moved += e.position.distance_to(last)
		move_to(free + ground(e.position) - ground(last))
		last = e.position

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		close()
	elif what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED]:
		finger = -1
