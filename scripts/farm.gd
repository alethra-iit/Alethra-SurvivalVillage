class_name Farm
extends Node3D
# Ladang wortel di Desa Utama. State.farm["x,z"] = [tahap, waktu_tahap_naik].
# tahap -1 = baru dicangkul, 0..3 = tumbuh (3 matang). Waktu 0 = tanah kering.
const GROW := 30.0 # detik per tahap setelah disiram (jam perangkat)
const RIPE := 3
# Tahap tanaman beri yang ditanam: kering, disiram, berbuah, sudah dipetik.
const DRY := 0
const WATERED := 1
const FRUITING := 2
const PICKED := 3
const BERRY_GROW := 60.0 # detik setelah disiram sampai jadi tanaman beri
static var cache := {}
var world: World
var view: Node3D
var cursor := MeshInstance3D.new()

func _ready() -> void:
	cursor.mesh = plane(mat(soil("cursor")))
	cursor.hide()
	add_child(cursor)
	rebuild()

static func key(t: Vector2i) -> String:
	return "%d,%d" % [t.x, t.y]

static func centre(t: Vector2i) -> Vector3:
	return Vector3(t.x + 0.5, 0, t.y + 0.5)

# Petak di depan kaki pemain.
static func front(at: Vector3, dir: int) -> Vector2i:
	var p := Vector2(at.x, at.z) + Vector2.from_angle(PI / 2 - dir * PI / 4) * 0.7
	return Vector2i(p.floor())

func tillable(t: Vector2i) -> bool:
	var r := Rect2(t.x, t.y, 1, 1).grow(-0.05)
	if world.id != "desa" or absf(t.x + 0.5) > 17.5 or absf(t.y + 0.5) > 17.5:
		return false
	for p: Vector2 in [r.position, r.end, r.get_center(), Vector2(r.position.x, r.end.y), Vector2(r.end.x, r.position.y)]:
		if world.terrain.on_path(p):
			return false
	if world.blocks.any(func(b: Rect2): return r.intersects(b)):
		return false
	# Tempat tumbuh pohon/batu, walau sedang hilang.
	# Yang sudah dicabut sekop tidak menghalangi lagi.
	return not world.gather.list.any(func(o): return r.intersects(o.block) and not world.gather.removed(o))

# Kata kerja tombol Aksi untuk petak ini; "" = tidak ada.
func verb(t: Vector2i) -> String:
	var c = State.farm.get(key(t))
	if world.id != "desa":
		return ""
	if State.plants.has(key(t)):
		return {DRY: "Siram", FRUITING: "Petik"}.get(int(State.plants[key(t)][0]), "")
	if c == null:
		return "Cangkul" if tillable(t) else ""
	if int(c[0]) < 0:
		return "Tanam"
	if int(c[0]) >= RIPE:
		return "Panen"
	return "Siram" if float(c[1]) == 0.0 else ""

# Mengembalikan false jika panen gagal karena tas penuh.
func act(t: Vector2i) -> bool:
	var k := key(t)
	if State.plants.has(k):
		return tend(k, verb(t))
	match verb(t):
		"Cangkul":
			State.farm[k] = [-1, 0]
		"Tanam":
			State.farm[k] = [0, 0]
		"Siram":
			State.farm[k][1] = Gather.now() + GROW
		"Panen":
			if State.bag.add("wortel") > 0:
				return false
			State.farm[k] = [-1, 0]
		_:
			return true
	rebuild()
	State.save()
	return true

func tend(k: String, action: String) -> bool:
	match action:
		"Siram":
			State.plants[k] = [WATERED, Gather.now() + BERRY_GROW]
		"Petik":
			var left := State.bag.add("beri", Gather.FRUIT)
			if left == Gather.FRUIT:
				return false
			State.bag.keep("beri", left)
			State.plants[k] = [PICKED, Gather.now() + Gather.REFRUIT]
		_:
			return true
	rebuild()
	State.save()
	return true

# Bibit beri bisa ditanam di petak kosong atau tanah rumput yang bebas.
func can_plant(t: Vector2i) -> bool:
	if State.plants.has(key(t)):
		return false
	return empty(t) or (not State.farm.has(key(t)) and tillable(t))

func plant(t: Vector2i) -> void:
	if can_plant(t):
		State.farm.erase(key(t))
		State.plants[key(t)] = [DRY, 0]
		rebuild()
		State.save()

# Sekop mencabut tanaman; buah yang belum dipetik ikut jatuh.
func uproot(t: Vector2i) -> void:
	var k := key(t)
	if not State.plants.has(k):
		return
	var items: Array = ["bibitberi"]
	if int(State.plants[k][0]) == FRUITING:
		for i in Gather.FRUIT:
			items.append("beri")
	State.plants.erase(k)
	world.gather.drop(items, centre(t))
	rebuild()

# Petak kosong dikembalikan jadi rumput (cangkul).
func empty(t: Vector2i) -> bool:
	return world.id == "desa" and State.farm.has(key(t)) and int(State.farm[key(t)][0]) < 0

func flatten(t: Vector2i) -> void:
	if empty(t):
		State.farm.erase(key(t))
		rebuild()
		State.save()

# Naikkan tahap yang waktunya sudah lewat; tanah kering lagi.
func update() -> void:
	if world.id != "desa":
		return
	var grown := false
	for c: Array in State.farm.values():
		if float(c[1]) > 0.0 and Gather.now() >= float(c[1]):
			c[0] = mini(int(c[0]) + 1, RIPE)
			c[1] = 0
			grown = true
	for p: Array in State.plants.values():
		if int(p[0]) in [WATERED, PICKED] and Gather.now() >= float(p[1]):
			p[0] = FRUITING
			p[1] = 0
			grown = true
	if grown:
		rebuild()
		State.save()

func point(t: Vector2i, on: bool) -> void:
	cursor.visible = on
	cursor.position = centre(t) + Vector3(0, 0.05, 0)

# Gambar diam lewat MultiMesh/Decor; disusun ulang hanya saat ladang berubah.
func rebuild() -> void:
	if view:
		view.queue_free()
	view = Node3D.new()
	add_child(view)
	if world.id != "desa":
		return
	var ground := {"dry": [], "wet": []}
	var crops := Decor.new()
	view.add_child(crops)
	var used := {}
	for k: String in State.farm:
		var xz := k.split(",")
		var t := Vector2i(int(xz[0]), int(xz[1]))
		var c: Array = State.farm[k]
		used[t] = true
		ground["wet" if float(c[1]) > 0.0 else "dry"].append(centre(t) + Vector3(0, 0.02, 0))
		if int(c[0]) >= 0:
			crops.sprite(crop(int(c[0])), centre(t) + Vector3(0, 0, 0.15))
	for k: String in State.plants:
		var xz := k.split(",")
		var t := Vector2i(int(xz[0]), int(xz[1]))
		var stage := int(State.plants[k][0])
		used[t] = true
		if stage < FRUITING:
			ground["wet" if stage == WATERED else "dry"].append(centre(t) + Vector3(0, 0.02, 0))
		var look: String = ["berrybare", "berrybare", "berrybush", "berryempty"][stage]
		crops.sprite(Art.get_tex(look), centre(t) + Vector3(0, 0, 0.15))
	crops.commit()
	for kind: String in ground:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = plane(mat(soil(kind)))
		mm.instance_count = ground[kind].size()
		for i in mm.instance_count:
			mm.set_instance_transform(i, Transform3D(Basis(), ground[kind][i]))
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		view.add_child(mi)
	# Rumput dan bunga di petak garapan disingkirkan.
	for w: Array in world.weeds:
		if used.has(Vector2i(w[2].floor())):
			world.decor.move(w[0], w[1], Decor.AWAY)

static func plane(m: Material) -> PlaneMesh:
	var p := PlaneMesh.new()
	p.size = Vector2.ONE
	p.material = m
	return p

static func mat(tex: Texture2D) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = tex
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	return m

static func soil(kind: String) -> ImageTexture:
	if not cache.has(kind):
		var im := Image.create_empty(48, 48, false, Image.FORMAT_RGBA8)
		if kind == "cursor":
			for i in range(2, 46, 1):
				if i < 14 or i > 33:
					for e in [2, 3, 44, 45]:
						Art.rect(im, i, e, 1, 1, "fff4d6")
						Art.rect(im, e, i, 1, 1, "fff4d6")
		else:
			var pal: Array = ["4a2c1c", "67422a", "83573a"] if kind == "dry" else ["2c1c18", "40291f", "59392a"]
			for y in 48:
				for x in 48:
					var edge := mini(mini(x, 47 - x), mini(y, 47 - y))
					if edge >= posmod(hash(Vector2i(x / 3, y / 3)), 3):
						var row := y % 12
						var n := 2 if row < 3 else (0 if row > 8 else 1)
						if posmod(hash(Vector2i(x, y)), 11) == 0:
							n = posmod(n + 1, 3)
						im.set_pixel(x, y, Color(pal[n]))
		cache[kind] = ImageTexture.create_from_image(im)
	return cache[kind]

static func crop(stage: int) -> ImageTexture:
	var k := "crop%d" % stage
	if not cache.has(k):
		var im := Image.create_empty(48, 40, false, Image.FORMAT_RGBA8)
		for p: Vector2i in [Vector2i(13, 30), Vector2i(35, 30), Vector2i(24, 37)]:
			if stage == 0: # gundukan benih
				Art.oval(im, p.x, p.y, 5, 3, ["", "83573a", "a26c3a", "bd8a4c"])
				Art.rect(im, p.x - 1, p.y - 2, 2, 2, "f1dfb0")
				continue
			if stage == 3:
				Art.oval(im, p.x, p.y - 2, 5, 4, ["", "b85a18", "e07a22", "f8a63c"])
			var h: int = [0, 7, 12, 14][stage]
			var base := p.y - (5 if stage == 3 else 0)
			for lean in ([-1, 1] if stage == 1 else [-2, -1, 0, 1, 2]):
				for i in h - absi(lean) * 2:
					Art.rect(im, p.x + lean * i / 3, base - i, 2, 1, "5f8a37" if lean > 0 else "86a842")
				Art.rect(im, p.x + lean * (h - absi(lean) * 2) / 3 - 1, base - h + absi(lean) * 2, 3, 3, "b0c252")
		Character.outline(im)
		cache[k] = ImageTexture.create_from_image(im)
	return cache[k]
