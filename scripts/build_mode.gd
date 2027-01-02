class_name BuildMode
extends Control
# Mode bangun di Desa Utama: geser pratinjau, cek tabrakan dan bahan, lalu pasang.
signal closed
const TYPES := {
	"rumah": {"name": "Rumah Genteng", "art": "house_tile", "cost": {"kayu": 20, "batu": 10}},
	"rumah_jerami": {"name": "Rumah Jerami", "art": "house_thatch", "cost": {"kayu": 22, "batu": 6}},
	"rumah_papan": {"name": "Rumah Papan", "art": "house_plank", "cost": {"kayu": 25, "batu": 5}},
	"gudang": {"name": "Gudang", "art": "storehouse", "cost": {"kayu": 15, "batu": 6}},
	"kincir": {"name": "Kincir", "art": "windmill", "cost": {"kayu": 25, "batu": 15}},
	"lapak": {"name": "Lapak", "art": "stall", "cost": {"kayu": 12, "batu": 2}},
	"sumur": {"name": "Sumur", "art": "well", "cost": {"kayu": 6, "batu": 14}},
	"pagar": {"name": "Pagar", "art": "fence_h", "cost": {"kayu": 2}, "decor": true, "turn": "pagar_tegak"},
	"pagar_tegak": {"name": "Pagar", "art": "fence_v", "cost": {"kayu": 2}, "decor": true, "turn": "pagar", "hidden": true},
	"lampu": {"name": "Lampu", "art": "lamp", "cost": {"kayu": 2, "batu": 2}, "decor": true},
	"panji": {"name": "Panji", "art": "banner", "cost": {"kayu": 3}, "decor": true},
	"tong": {"name": "Tong", "art": "barrel", "cost": {"kayu": 3}, "decor": true},
	"peti": {"name": "Peti Kayu", "art": "crate", "cost": {"kayu": 3}, "decor": true},
	"harta": {"name": "Peti Harta", "art": "chest", "cost": {"kayu": 5, "batu": 2}, "decor": true},
	"jerami": {"name": "Jerami", "art": "hay", "cost": {"kayu": 2}, "decor": true},
	"kayubakar": {"name": "Kayu Bakar", "art": "woodpile", "cost": {"kayu": 4}, "decor": true},
	"papan": {"name": "Papan Tanda", "art": "sign", "cost": {"kayu": 2}, "decor": true},
}
const STEP := 0.5 # kisi penempatan
const TAP := 24.0 # jari boleh bergoyang sejauh ini dan tetap dihitung ketuk
var world: World
var player: Player
var stick: Joystick
var type := "rumah"
var at := Vector3.ZERO
var free := Vector2.ZERO # posisi sebelum dikunci ke kisi
var ghost: Sprite3D
var area: MeshInstance3D
var info := Label.new()
var buttons := {}
var menu := BuildMenu.new()
var finger := -1
var last := Vector2.ZERO
var start := Vector2.ZERO # titik awal sentuhan
var moved := 0.0
var picking := false # sedang memilih bangunan yang mau dipindah
var moving: Array = [] # data simpanan bangunan yang sedang diangkat

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(info)
	info.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	info.offset_top = 70
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info.add_theme_font_size_override("font_size", 28)
	info.add_theme_constant_override("outline_size", 10)
	info.add_theme_color_override("font_outline_color", Color("4a3040"))
	for b: Array in [["menu", 1, -744], ["batal", 1, -376], ["pasang", 1, -192], ["putar", 1, -560], ["pindah", 0, 0]]:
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
	# Di dalam popup, tepat di atas tombol Pasang.
	buttons.pindah.set_anchors_preset(Control.PRESET_CENTER)
	buttons.pindah.offset_left = 190
	buttons.pindah.offset_right = 410
	buttons.pindah.offset_top = 152
	buttons.pindah.offset_bottom = 208
	buttons.menu.pressed.connect(show_menu, CONNECT_DEFERRED)
	add_child(menu)
	menu.place_wanted.connect(start_placing)
	menu.closed.connect(close)
	move_child(buttons.pindah, -1) # di atas lapisan gelap popup
	buttons.pindah.pressed.connect(start_picking, CONNECT_DEFERRED)
	buttons.batal.pressed.connect(close)
	buttons.putar.pressed.connect(rotate_piece)
	buttons.pasang.pressed.connect(place)
	hide()

func open(w: World, p: Player) -> void:
	world = w
	player = p
	at = player.position
	show()
	get_tree().quit_on_go_back = false
	show_menu()

static func is_decor(id: String) -> bool:
	return TYPES[id].get("decor", false)

func show_menu() -> void:
	stop_placing()
	at = player.position
	menu.open()
	buttons.pindah.visible = menu.tab != 1 # tidak ada di tab Alat

func start_placing(id: String) -> void:
	type = id
	menu.hide()
	for c: Control in [info, buttons.menu, buttons.batal, buttons.pasang]:
		c.show()
	buttons.pindah.hide()
	buttons.putar.visible = TYPES[id].has("turn")
	ghost = Billboard.sprite(Art.get_tex(TYPES[type].art))
	ghost.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
	ghost.no_depth_test = true
	ghost.render_priority = 4
	world.add_child(ghost)
	area = MeshInstance3D.new()
	area.mesh = PlaneMesh.new()
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	area.material_override = m
	world.add_child(area)
	choose(type)
	move_to(start_spot())

# Ganti arah benda yang bisa diputar (pagar); tiap arah punya gambar dan collision sendiri.
func rotate_piece() -> void:
	if is_instance_valid(ghost) and TYPES[type].has("turn"):
		choose(TYPES[type].turn)

func close() -> void:
	if not visible:
		return
	stop_placing()
	menu.hide()
	hide()
	get_tree().set_deferred("quit_on_go_back", true)
	closed.emit()

func start_picking() -> void:
	if not visible or not menu.visible:
		return
	menu.hide()
	buttons.pindah.release()
	buttons.pindah.hide()
	picking = true
	finger = -1
	for c: Control in [info, buttons.menu, buttons.batal]:
		c.show()
	info.text = "Ketuk bangunan yang mau dipindah\nGeser untuk melihat sekitar" if not world.placed.is_empty() else "Belum ada bangunan buatanmu"

# Bangunan yang gambarnya kena ketukan; bila bertumpuk, yang paling depan.
func pick(screen: Vector2) -> Dictionary:
	var cam := get_viewport().get_camera_3d()
	var best := {}
	for h: Dictionary in world.placed:
		var tex := Art.get_tex(TYPES[h.entry[0]].art)
		var hit := Rect2()
		for dz: float in Art.PARTS.get(TYPES[h.entry[0]].art, [0.0]):
			var foot: Vector3 = h.body.position + world.part_offset(h.body.position, dz)
			var base := cam.unproject_position(foot)
			var unit := cam.unproject_position(foot + cam.global_basis.x).x - base.x
			var size := tex.get_size() / Billboard.PPU * unit
			var part := Rect2(base - Vector2(size.x / 2, size.y), size)
			hit = part if hit.size == Vector2.ZERO else hit.merge(part)
		if hit.grow(16).has_point(screen) and (best.is_empty() or h.body.position.z > best.body.position.z):
			best = h
	return best

func lift(h: Dictionary) -> void:
	var entry: Array = h.entry
	world.remove_building(h)
	picking = false
	start_placing(entry[0])
	moving = entry
	move_to(Vector2(entry[1], entry[2]))

func stop_placing() -> void:
	picking = false
	# Batal memindah: kembalikan ke tempat semula.
	if not moving.is_empty():
		world.add_building(moving[0], Vector2(moving[1], moving[2]), moving)
		moving = []
	for b: TouchButton in buttons.values():
		b.release()
		b.hide()
	info.hide()
	finger = -1
	if is_instance_valid(ghost):
		ghost.queue_free()
		area.queue_free()
	ghost = null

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
	# Pratinjau benda bersusun: bagian tambahan jadi anak ghost, digambar di belakangnya.
	for c in ghost.get_children():
		c.free()
	for i in range(1, Art.PARTS.get(TYPES[id].art, []).size()):
		var s := Billboard.sprite(tex)
		s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
		s.no_depth_test = true
		s.render_priority = ghost.render_priority - i
		ghost.add_child(s)
	move_to(free)

func move_to(p: Vector2) -> void:
	free = p.clamp(Vector2(-18, -18), Vector2(18, 18))
	var s := free.snappedf(STEP)
	# Pagar tegak digeser setengah lebarnya ke kiri/kanan garis kisi, agar tepinya rata
	# dengan ujung pagar mendatar di sudut.
	if TYPES[type].art == "fence_v":
		var half: float = Art.KINDS.fence_v[1].x / 2.0
		s.x += half if free.x >= s.x else -half
	at = Vector3(s.x, world.terrain.height(s.x, s.y), s.y)
	ghost.position = at
	for i in ghost.get_child_count():
		ghost.get_child(i).position = world.part_offset(at, Art.PARTS[TYPES[type].art][i + 1])
	var c := footprint(s).get_center()
	area.position = Vector3(c.x, at.y + 0.06, c.y)
	refresh()

# Taruh benda tepat di depan pemain (8 arah), dengan sedikit jarak.
func follow(input: Vector2) -> void:
	var me := Vector2(player.position.x, player.position.z)
	if picking: # belum memilih benda: kamera ikut pemain
		at = player.position
		return
	if not is_instance_valid(ghost):
		return
	var d := Vector2.from_angle(PI / 2 - Character.sector(input) * PI / 4)
	var r := footprint(Vector2.ZERO)
	var reach := absf(d.x) * r.size.x / 2 + absf(d.y) * r.size.y / 2 + 0.8
	move_to(me + d * reach - r.get_center())

# Sama dengan tapak collision yang dibuat World.spawn().
func footprint(p: Vector2) -> Rect2:
	var size: Vector3 = Art.KINDS[TYPES[type].art][1]
	var z := minf(size.z, World.FRONT - size.y / 2)
	return Rect2(p.x - size.x / 2, p.y + z - size.y / 2, size.x, size.y)

# Kosong berarti posisi boleh dipakai.
func problem(p: Vector2) -> String:
	var r := footprint(p)
	var wide := r.grow(-0.01 if is_decor(type) else 0.3) # hiasan boleh berdempetan
	if wide.position.x < -18.5 or wide.position.y < -18.5 or wide.end.x > 18.5 or wide.end.y > 18.5:
		return "Terlalu dekat tepi desa"
	for i in 9:
		for j in 5:
			if world.terrain.on_path(r.position + r.size * Vector2(i / 8.0, j / 4.0)):
				return "Tidak boleh di jalan"
	if wide.intersects(Rect2(player.position.x - 0.3, player.position.z - 0.3, 0.6, 0.6)):
		return "Terlalu dekat dengan pemain"
	# Pagar boleh sedikit bertumpuk agar sudutnya bisa rapat.
	var fence: bool = TYPES[type].has("turn")
	if world.blocks.any(func(b: Rect2): return r.intersection(b).get_area() > 0.05 if fence else wide.intersects(b)):
		return "Menabrak benda lain"
	for k: String in State.farm:
		var xz := k.split(",")
		if r.intersects(Rect2(int(xz[0]), int(xz[1]), 1, 1)):
			return "Tidak boleh di ladang"
	for k: String in State.plants:
		var xz := k.split(",")
		if r.intersects(Rect2(int(xz[0]), int(xz[1]), 1, 1)):
			return "Ada tanaman beri"
	# Pohon/batu yang sedang hilang akan muncul lagi di tempat yang sama.
	if world.gather.list.any(func(o): return wide.intersects(o.block) and not world.gather.removed(o)):
		return "Tempat pohon atau batu tumbuh"
	if world.gather.drops.any(func(d): return wide.has_point(Vector2(d.to.x, d.to.z))):
		return "Ambil dulu item di tanah"
	return ""

func affordable() -> bool:
	if not moving.is_empty():
		return true # memindah tidak memakai bahan
	var cost: Dictionary = TYPES[type].cost
	return cost.keys().all(func(k): return State.bag.total(k) >= cost[k])

func refresh() -> void:
	if menu.visible:
		menu.refresh()
		buttons.pindah.visible = menu.tab != 1
		return
	if not is_instance_valid(ghost):
		return
	var why := problem(Vector2(at.x, at.z))
	var color := Color("7dff7d") if why == "" and affordable() else Color("ff6a5c")
	ghost.modulate = Color(color.lerp(Color.WHITE, 0.4), 0.8)
	for c: Sprite3D in ghost.get_children():
		c.modulate = ghost.modulate
	area.material_override.albedo_color = Color(color, 0.45)
	var cost: Dictionary = TYPES[type].cost
	var parts: Array = cost.keys().map(func(k): return "%s %d/%d" % [Bag.NAMES[k], State.bag.total(k), cost[k]])
	if why == "" and not affordable():
		why = "Bahan kurang"
	info.text = "%s: %s\n%s" % [TYPES[type].name, ", ".join(parts), why if why != "" else "Jalan atau geser layar, lalu tekan Pasang"]
	if not moving.is_empty():
		info.text = "Pindah %s\n%s" % [TYPES[type].name, why if why != "" else "Jalan atau geser layar, lalu tekan Pasang"]
	buttons.pasang.disabled = why != ""
	buttons.pasang.modulate.a = 0.5 if why != "" else 1.0

func place() -> void:
	var p := Vector2(at.x, at.z)
	if not visible or menu.visible or problem(p) != "" or not affordable():
		return
	var entry := moving
	if entry.is_empty():
		for k: String in TYPES[type].cost:
			State.bag.take(k, TYPES[type].cost[k])
		entry = [type, p.x, p.y]
		State.builds.append(entry)
	else:
		entry[0] = type
		entry[1] = p.x
		entry[2] = p.y
		moving = []
	State.save()
	world.add_building(type, p, entry)
	close()

# Titik di ground yang tampak pada posisi layar.
func ground(screen: Vector2) -> Vector2:
	var cam := get_viewport().get_camera_3d()
	var hit = Plane(Vector3.UP, at.y).intersects_ray(cam.project_ray_origin(screen), cam.project_ray_normal(screen))
	return free if hit == null else Vector2(hit.x, hit.z)

# Seret = geser pratinjau (jari tidak menutupinya); ketuk = pindah ke titik itu.
func _input(e: InputEvent) -> void:
	if not visible or menu.visible:
		return
	if e is InputEventScreenTouch:
		if e.pressed and (finger == -1 or finger == e.index):
			if buttons.values().any(func(b): return b.visible and b.get_global_rect().has_point(e.position)):
				return
			if stick.visible and stick.accepts(e.position):
				return # sentuhan joystick bukan untuk menggeser benda
			finger = e.index
			last = e.position
			start = e.position
			moved = 0.0
		elif not e.pressed and e.index == finger:
			finger = -1
			if moved < TAP and not e.canceled:
				if not picking:
					move_to(ground(e.position))
				elif not pick(e.position).is_empty():
					lift(pick(e.position))
	elif e is InputEventScreenDrag and e.index == finger:
		# Jarak terjauh dari titik awal, bukan jumlah semua getaran.
		moved = maxf(moved, e.position.distance_to(start))
		if picking: # geser kamera
			if moved < TAP:
				return
			at -= Vector3(ground(e.position).x - ground(last).x, 0, ground(e.position).y - ground(last).y)
			at = at.clamp(Vector3(-18, -50, -18), Vector3(18, 50, 18))
		else:
			move_to(free + ground(e.position) - ground(last))
		last = e.position

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		close()
	elif what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED]:
		finger = -1
