class_name Decor
extends Node3D
# Benda diam digambar berkelompok: satu MultiMesh per tekstur dan satu mesh
# untuk semua bayangan, jadi draw call puluhan, bukan ratusan.
const SHADER := preload("res://scripts/sprite_batch.gdshader")
static var meshes := {} # tekstur -> quad, dipakai ulang antar map
var spots := {} # tekstur -> Array[Vector3]
var shades := SurfaceTool.new()
var shaded := false

func _init() -> void:
	shades.begin(Mesh.PRIMITIVE_TRIANGLES)

func sprite(tex: Texture2D, at: Vector3) -> void:
	if not spots.has(tex):
		spots[tex] = []
	spots[tex].append(at)

func shadow(radius: float, terrain: Terrain, at: Vector3) -> void:
	shaded = true
	Billboard.shadow_quads(shades, Vector2(radius * 2.6, radius * 1.7), terrain, at, Vector3(at.x, 0, at.z))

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
		mm.instance_count = spots[tex].size()
		for i in mm.instance_count:
			mm.set_instance_transform(i, Transform3D(Basis(), spots[tex][i]))
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.extra_cull_margin = 5.0 # quad diputar ke kamera di shader
		add_child(mi)
	if shaded:
		var s := MeshInstance3D.new()
		s.mesh = shades.commit()
		s.material_override = Billboard.shadow_material()
		add_child(s)
