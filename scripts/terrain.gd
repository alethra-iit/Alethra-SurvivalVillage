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
			var fall := float(WorldData.info.fall_z) - WorldData.z0
			if oz + j >= fall and oz + j < fall + 1 and level > -1.0:
				level = float(WorldData.info.sea)
			# laut diberi petak sedikit ke darat agar ombak bisa naik ke pasir
			if low >= level + (0.12 if level < -1.0 else 0.0):
				continue
			var first := verts.size()
			var river := 1.0 if level > -1.0 else 0.0
			for k in [[0, 0], [1, 0], [0, 1], [1, 1]]:
				var depth: float = level - WorldData.at(ox + i + k[0], oz + j + k[1])
				verts.append(Vector3(c.x * CHUNK + i + k[0], level, c.y * CHUNK + j + k[1]))
				normals.append(Vector3.UP)
				# b = kedalaman bertanda (0,5 = tepat di garis air), untuk tepi laut yang halus
				colors.append(Color(clampf(depth / 2.0, 0.0, 1.0), river, clampf(depth / 2.0 + 0.5, 0.0, 1.0)))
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
	mi.position.y = float(WorldData.info.sea) - 1.0 # jauh di bawah air dangkal agar tidak menyembul di pantai
	add_child(mi)

# Air terjun: bibir tidak rata, jatuhan melengkung, batu, buih, dan percikan.
func add_falls() -> void:
	var z := float(WorldData.info.fall_z)
	var top := float(WorldData.info.river)
	var sea := float(WorldData.info.sea)
	var j := int(z) - WorldData.z0
	var xs: Array[float] = []
	for i in WorldData.nx - 1:
		if WorldData.water[j * WorldData.nx + i] > -1.0 and WorldData.at(i, j) < top:
			xs.append(float(i + WorldData.x0))
	if xs.is_empty():
		return
	var left := xs[0] - 0.8
	var right := xs[-1] + 0.5
	var rng := RandomNumberGenerator.new()
	rng.seed = 62
	var bumps := FastNoiseLite.new()
	bumps.seed = 5
	bumps.frequency = 0.3
	var cols := int((right - left) / 0.25)
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var index := PackedInt32Array()
	const ROWS := 14
	const UPPER := 8
	var uvs := PackedVector2Array()
	var sheet := PackedVector3Array()
	var sheet_col := PackedColorArray()
	for i in cols + 1:
		var u := float(i) / cols
		var x := lerpf(left, right, u)
		# dua lidah air menjorok dan satu celah, agar bibirnya tidak segaris
		var lip := z + 0.3 + 1.5 * exp(-pow((u - 0.28) / 0.15, 2.0)) + 1.1 * exp(-pow((u - 0.76) / 0.11, 2.0)) + bumps.get_noise_1d(x) * 0.9
		var foot := sea + 0.03
		# permukaan sungai dari garis air terjun sampai bibir
		var depth := clampf((top - WorldData.ground(x, z - 0.05)) / 2.0, 0.0, 1.0)
		sheet.append(Vector3(x, top, z))
		sheet_col.append(Color(depth, 1, 0))
		sheet.append(Vector3(x, top, lip - 0.28))
		sheet_col.append(Color(0.35, 1, 0))
		sheet.append(Vector3(x, top, lip))
		sheet_col.append(Color(0.35, 1, 0))
		# satu aliran menerus: arus deras di hulu, lengkung bibir, lalu jatuhan.
		# COLOR.r = jarak jatuh, COLOR.g = penguatan arus; UV = (lintang, panjang aliran)
		var start := lip - 3.8 + bumps.get_noise_1d(x * 3.0 + 90.0) * 1.6
		var path := Vector3.ZERO
		var along := 0.0
		for r in UPPER + ROWS + 1:
			var f := minf(float(r) / UPPER, 1.0)
			var t := maxf(float(r - UPPER) / ROWS, 0.0)
			var p := Vector3(x, top + 0.02, lerpf(start, lip, f))
			if r > UPPER:
				var out := lip + t * (1.5 + bumps.get_noise_1d(x * 2.3 + 40.0) * 0.9)
				p = Vector3(x, lerpf(top + 0.02, foot, pow(t, 2.4)), out)
			if r > 0:
				along += path.distance_to(p)
			path = p
			# tepi kiri/kanan: berkelok, melebar ke bawah, dan membulat ke tebing
			var edge := clampf(minf(x - left, right - x) / 1.4, 0.0, 1.0)
			var side := -1.0 if u < 0.5 else 1.0
			var wavy := bumps.get_noise_2d(float(r) * 0.55, side * 30.0)
			p.x += side * (1.0 - edge) * (wavy * 0.35 + t * 0.25)
			p.z -= (1.0 - edge) * (1.0 - edge) * t * 0.9
			verts.append(p)
			uvs.append(Vector2(x, along - (lip - start))) # 0 tepat di bibir
			colors.append(Color(t, f, edge))
	var n := UPPER + ROWS + 1
	for i in cols:
		for r in n - 1:
			var a := i * n + r
			index.append_array(PackedInt32Array([a, a + n, a + 1, a + n, a + n + 1, a + 1]))
	for v in verts.size():
		normals.append(Vector3.UP)
	var up := PackedVector3Array()
	var tris := PackedInt32Array()
	for v in sheet.size():
		up.append(Vector3.UP)
	for i in cols:
		for r in 2:
			var a := i * 3 + r
			tris.append_array(PackedInt32Array([a, a + 3, a + 1, a + 3, a + 4, a + 1]))
	add_child(mesh_of(sheet, up, tris, sheet_col, water_mat))
	var noise: Texture2D = base.get_shader_parameter("noise_tex")
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://scripts/falls.gdshader")
	mat.set_shader_parameter("noise_tex", noise)
	mat.render_priority = 1 # di atas permukaan air
	var flow := mesh_of(verts, normals, index, colors, mat)
	var data: Array = (flow.mesh as ArrayMesh).surface_get_arrays(0)
	data[Mesh.ARRAY_TEX_UV] = uvs
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data)
	flow.mesh = mesh
	add_child(flow)
	# buih di dasar jatuhan
	var foam := PlaneMesh.new()
	foam.size = Vector2(right - left + 2.5, 5.5)
	var fm := ShaderMaterial.new()
	fm.shader = preload("res://scripts/foam.gdshader")
	fm.set_shader_parameter("noise_tex", noise)
	foam.material = fm
	var fi := MeshInstance3D.new()
	fi.mesh = foam
	fi.position = Vector3((left + right) / 2.0, sea + 0.07, z + 4.9)
	add_child(fi)
	# batu di kolam, di hilir jatuhan dan di luar jalur air agar tidak tertembus
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 10:
		var wall := k % 2 == 0
		var x := left - rng.randf_range(-0.4, 0.5) if wall else right + rng.randf_range(-0.4, 0.5)
		rock(st, rng, Vector3(x, sea, z + rng.randf_range(6.0, 8.5)), rng.randf_range(0.35, 0.85))
	var rm := StandardMaterial3D.new()
	rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rm.vertex_color_use_as_albedo = true
	rm.cull_mode = BaseMaterial3D.CULL_DISABLED
	var ri := MeshInstance3D.new()
	ri.mesh = st.commit()
	ri.material_override = rm
	add_child(ri)
	# percikan
	var drop := QuadMesh.new()
	drop.size = Vector2(0.14, 0.14)
	var dm := StandardMaterial3D.new()
	dm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	dm.albedo_color = Color("eef9ff")
	drop.material = dm
	var spray := CPUParticles3D.new()
	spray.mesh = drop
	spray.amount = 90
	spray.lifetime = 0.9
	spray.preprocess = 1.0
	spray.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	spray.emission_box_extents = Vector3((right - left) / 2.0, 0.1, 0.5)
	spray.direction = Vector3(0, 1, 0.4)
	spray.spread = 35.0
	spray.initial_velocity_min = 1.2
	spray.initial_velocity_max = 3.0
	spray.gravity = Vector3(0, -6, 0)
	spray.scale_amount_min = 0.5
	spray.position = Vector3((left + right) / 2.0, sea + 0.15, z + 3.2)
	add_child(spray)

# Batu bersudut acak; sisi atas lebih terang.
static func rock(st: SurfaceTool, rng: RandomNumberGenerator, at: Vector3, r: float) -> void:
	var ring: Array[Vector3] = []
	var high: Array[Vector3] = []
	for i in 7:
		var a := TAU * i / 7.0
		var d := Vector3(cos(a), 0, sin(a)) * r * rng.randf_range(0.75, 1.25)
		ring.append(at + d + Vector3(0, -0.2, 0))
		high.append(at + d * 0.65 + Vector3(0, r * rng.randf_range(0.5, 0.9), 0))
	var peak := at + Vector3(0, r * 1.05, 0)
	for i in 7:
		var k := (i + 1) % 7
		st.set_color(Color("6f6b63").darkened(0.2 if i % 2 == 0 else 0.0))
		for v: Vector3 in [ring[i], ring[k], high[k], ring[i], high[k], high[i]]:
			st.add_vertex(v)
		st.set_color(Color("a8a294").darkened(0.12 if i % 2 == 0 else 0.0))
		for v: Vector3 in [high[i], high[k], peak]:
			st.add_vertex(v)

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
