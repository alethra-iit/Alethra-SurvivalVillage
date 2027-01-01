class_name Decor
extends Node3D
# Benda diam digambar berkelompok: satu MultiMesh per tekstur dan satu mesh
# untuk semua bayangan, jadi draw call puluhan, bukan ratusan.
const SHADER := preload("res://scripts/sprite_batch.gdshader")
static var meshes := {} # tekstur -> quad, dipakai ulang antar map
var spots := {} # tekstur -> Array[Vector3]
var shades := SurfaceTool.new()
var shaded := false
const AWAY := Vector3(0, -500, 0) # shader mengabaikan skala, jadi dipindah jauh
var batches := {} # tekstur -> MultiMesh
var count := 0 # jumlah bayangan
var hidden := {}
var arrays: Array
var verts: PackedVector3Array
var shade_mesh := ArrayMesh.new()
var dirty := false

func move(tex: Texture2D, i: int, at: Vector3) -> void:
	batches[tex].set_instance_transform(i, Transform3D(Basis(), at))

func hide_shadow(i: int, off: bool) -> void:
	if off:
		hidden[i] = true
	else:
		hidden.erase(i)
	dirty = true

# Verteks bayangan yang disembunyikan disatukan ke satu titik; draw call tetap.
func refresh_shadows() -> void:
	if not dirty:
		return
	dirty = false
	var v := verts.duplicate()
	var n := v.size() / count
	for i: int in hidden:
		for k in n:
			v[i * n + k] = v[i * n]
	arrays[Mesh.ARRAY_VERTEX] = v
	shade_mesh.clear_surfaces()
	shade_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)

func _init() -> void:
	shades.begin(Mesh.PRIMITIVE_TRIANGLES)

func sprite(tex: Texture2D, at: Vector3) -> int:
	if not spots.has(tex):
		spots[tex] = []
	spots[tex].append(at)
	return spots[tex].size() - 1

func shadow(radius: float, terrain: Terrain, at: Vector3) -> int:
	shaded = true
	Billboard.shadow_quads(shades, Vector2(radius * 2.6, radius * 1.7), terrain, at, Vector3(at.x, 0, at.z))
	count += 1
	return count - 1

# Ukuran dan pivot sama persis dengan Billboard.sprite().
static func quad(tex: Texture2D) -> QuadMesh:
	if not meshes.has(tex):
		var q := QuadMesh.new()
		q.size = tex.get_size() / Billboard.PPU
		q.center_offset = Vector3(0, (tex.get_height() / 2.0 - 1.0) / Billboard.PPU, 0)
		var m := ShaderMaterial.new()
		m.shader = SHADER
		m.set_shader_parameter("tex", tex)
		q.material = m
		meshes[tex] = q
	return meshes[tex]

func commit() -> void:
	for tex: Texture2D in spots:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = quad(tex)
		batches[tex] = mm
		mm.instance_count = spots[tex].size()
		for i in mm.instance_count:
			mm.set_instance_transform(i, Transform3D(Basis(), spots[tex][i]))
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.extra_cull_margin = 5.0 # quad diputar ke kamera di shader
		add_child(mi)
	if shaded:
		var s := MeshInstance3D.new()
		arrays = shades.commit_to_arrays()
		verts = arrays[Mesh.ARRAY_VERTEX]
		shade_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		s.mesh = shade_mesh
		s.material_override = Billboard.shadow_material()
		add_child(s)
