class_name Terrain
extends Node3D
# Ground satu dunia, dibagi chunk 32x32. Mesh dibuat saat pertama kali didekati
# lalu disimpan. Tepi chunk memakai sampel dan normal yang sama, jadi tanpa celah.
const CHUNK := 32
const VIEW := 72.0 # radius mesh yang disiapkan di sekitar kamera
const REF := "86a24a" # warna tekstur rumput; wilayah lain diwarnai dari data
var shade := ShadowField.new() # bayangan benda diam
var chunks := {} # Vector2i -> Node3D
var base := ShaderMaterial.new()
var water_mat := ShaderMaterial.new()
var strength := 1.0

func build() -> void:
	WorldData.load_all()
	var w := WorldData.nx
	var d := WorldData.nz
	base.shader = preload("res://scripts/ground.gdshader")
	base.set_shader_parameter("grass_tex", Nature.ground(Color(REF), false))
	base.set_shader_parameter("road_tex", Nature.ground(Color("cbb27c"), true))
	base.set_shader_parameter("sand_tex", Nature.ground(Color("e3cb8c"), false))
	base.set_shader_parameter("rock_tex", Nature.ground(Color("8d8a7e"), true))
	base.set_shader_parameter("ref_color", Color(REF))
	base.set_shader_parameter("color_tex", ImageTexture.create_from_image(
		Image.create_from_data(w, d, false, Image.FORMAT_RGB8, WorldData.color)))
	base.set_shader_parameter("mask_tex", ImageTexture.create_from_image(
		Image.create_from_data(w, d, false, Image.FORMAT_RGBA8, WorldData.mask)))
	base.set_shader_parameter("data_origin", Vector2(WorldData.x0, WorldData.z0))
	base.set_shader_parameter("data_size", Vector2(w, d))
	var n := FastNoiseLite.new()
	n.seed = 11
	n.frequency = 0.04
	var noise := ImageTexture.create_from_image(n.get_seamless_image(128, 128))
	base.set_shader_parameter("noise_tex", noise)
	water_mat.shader = preload("res://scripts/water.gdshader")
	water_mat.set_shader_parameter("noise_tex", noise)
	add_ocean()
	add_falls()
	for b: Array in WorldData.info.bridges:
		add_child(Bridge.make(b))

static func chunk_of(p: Vector2) -> Vector2i:
	return Vector2i((p / CHUNK).floor())

static func rect_of(c: Vector2i) -> Rect2:
	return Rect2(c * CHUNK, Vector2(CHUNK, CHUNK))

# Jarak titik ke petak chunk (0 jika di dalam).
static func gap(c: Vector2i, p: Vector2) -> float:
	var r := rect_of(c)
	return p.distance_to(p.clamp(r.position, r.end))

static func valid(c: Vector2i) -> bool:
	return Rect2(WorldData.x0, WorldData.z0, WorldData.nx - 1, WorldData.nz - 1).encloses(rect_of(c))

# Siapkan mesh di sekitar titik; limit = maksimum chunk baru pada pemanggilan ini.
func stream(p: Vector2, limit := 999) -> void:
	var lo := chunk_of(p - Vector2(VIEW, VIEW))
	var hi := chunk_of(p + Vector2(VIEW, VIEW))
	var wanted: Array[Vector2i] = []
	for z in range(lo.y, hi.y + 1):
		for x in range(lo.x, hi.x + 1):
			var c := Vector2i(x, z)
			if valid(c) and not chunks.has(c) and gap(c, p) < VIEW:
				wanted.append(c)
	wanted.sort_custom(func(a, b): return gap(a, p) < gap(b, p))
	for c in wanted.slice(0, limit):
		add_chunk(c)

func add_chunk(c: Vector2i) -> void:
	var node := Node3D.new()
	add_child(node)
	chunks[c] = node
	var ox := c.x * CHUNK - WorldData.x0
	var oz := c.y * CHUNK - WorldData.z0
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var index := PackedInt32Array()
	var top := -100.0
	for j in CHUNK + 1:
		for i in CHUNK + 1:
			var x := ox + i
			var z := oz + j
			var y := WorldData.at(x, z)
			top = maxf(top, y)
			verts.append(Vector3(c.x * CHUNK + i, y, c.y * CHUNK + j))
			normals.append(Vector3(WorldData.at(x - 1, z) - WorldData.at(x + 1, z), 2.0,
				WorldData.at(x, z - 1) - WorldData.at(x, z + 1)).normalized())
	for j in CHUNK:
		for i in CHUNK:
			var a := j * (CHUNK + 1) + i
			index.append_array(PackedInt32Array([a, a + 1, a + CHUNK + 1, a + 1, a + CHUNK + 2, a + CHUNK + 1]))
	# Chunk yang seluruhnya dasar laut tidak perlu mesh ground.
	if top > float(WorldData.info.sea) - 1.0:
		var mat := base.duplicate() as ShaderMaterial
		mat.set_shader_parameter("shadow_strength", strength)
		shade.watch(c, mat)
		node.add_child(mesh_of(verts, normals, index, PackedColorArray(), mat))
	add_water(c, node, ox, oz)

static func mesh_of(verts: PackedVector3Array, normals: PackedVector3Array, index: PackedInt32Array,
		colors: PackedColorArray, mat: Material) -> MeshInstance3D:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_INDEX] = index
	if not colors.is_empty():
		arrays[Mesh.ARRAY_COLOR] = colors
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	return mi

# Permukaan air hanya di petak yang dasarnya di bawah muka air.
# Warna vertex: r = kedalaman (untuk buih tepi), g = 1 untuk sungai.
func add_water(c: Vector2i, node: Node3D, ox: int, oz: int) -> void:
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var index := PackedInt32Array()
	for j in CHUNK:
		for i in CHUNK:
			var level := -100.0
			var low := 100.0
			for k in [[0, 0], [1, 0], [0, 1], [1, 1]]:
				var x: int = mini(ox + i + k[0], WorldData.nx - 1)
				var z: int = mini(oz + j + k[1], WorldData.nz - 1)
				level = maxf(level, WorldData.water[z * WorldData.nx + x])
				low = minf(low, WorldData.at(x, z))
			if low >= level:
				continue
			var first := verts.size()
			var river := 1.0 if level > -1.0 else 0.0
			for k in [[0, 0], [1, 0], [0, 1], [1, 1]]:
				var depth: float = level - WorldData.at(ox + i + k[0], oz + j + k[1])
				verts.append(Vector3(c.x * CHUNK + i + k[0], level, c.y * CHUNK + j + k[1]))
				normals.append(Vector3.UP)
				colors.append(Color(clampf(depth / 2.0, 0.0, 1.0), river, 0))
			index.append_array(PackedInt32Array([first, first + 1, first + 2, first + 1, first + 3, first + 2]))
	if not verts.is_empty():
		node.add_child(mesh_of(verts, normals, index, colors, water_mat))

# Laut lepas di luar data, sampai cakrawala.
func add_ocean() -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2(1200, 900)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color("3480ba")
	plane.material = m
	var mi := MeshInstance3D.new()
	mi.mesh = plane
	mi.position.y = float(WorldData.info.sea) - 0.06
	add_child(mi)

# Tirai air terjun: di setiap petak sungai pada garis fall_z.
func add_falls() -> void:
	var z := float(WorldData.info.fall_z)
	var top := float(WorldData.info.river)
	var sea := float(WorldData.info.sea)
	var j := int(z) - WorldData.z0
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var index := PackedInt32Array()
	for i in WorldData.nx - 1:
		if WorldData.water[j * WorldData.nx + i] < -1.0 or WorldData.at(i, j) >= top:
			continue
		var x := float(i + WorldData.x0)
		var first := verts.size()
		for k in [[0, 0], [1, 0], [0, 1], [1, 1]]:
			verts.append(Vector3(x + k[0] - 0.5, lerpf(top, sea, k[1]), z + k[1] * 0.35))
			normals.append(Vector3(0, 0, 1))
			colors.append(Color(float(k[1]), 0, 0))
		index.append_array(PackedInt32Array([first, first + 1, first + 2, first + 1, first + 3, first + 2]))
	if not verts.is_empty():
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://scripts/falls.gdshader")
		mat.set_shader_parameter("noise_tex", base.get_shader_parameter("noise_tex"))
		add_child(mesh_of(verts, normals, index, colors, mat))

func on_path(p: Vector2) -> bool:
	return WorldData.road_dist(p) < 1.2

# Jalur desa versi lama (timur dan selatan). Hanya dipakai agar sebaran pohon,
# batu, dan semak desa tidak bergeser dari save lama.
func legacy_path(p: Vector2) -> bool:
	for t: Vector2 in [Vector2(19, 0), Vector2(0, 19)]:
		if Geometry2D.get_closest_point_to_segment(p, Vector2.ZERO, t).distance_to(p) < 1.2:
			return true
	return false

func set_shadows(value: float) -> void:
	if value == strength:
		return
	strength = value
	for mat: ShaderMaterial in shade.materials.values():
		mat.set_shader_parameter("shadow_strength", value)

func height(x: float, z: float) -> float:
	return WorldData.height(x, z)
