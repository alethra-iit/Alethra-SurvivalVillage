class_name Decor
extends Node3D
# Benda diam digambar berkelompok: satu MultiMesh per tekstur, jadi draw call puluhan, bukan ratusan.
const SHADER := preload("res://scripts/sprite_batch.gdshader")
static var meshes := {} # tekstur -> quad, dipakai ulang antar map
var spots := {} # tekstur -> Array[Vector3]
const AWAY := Vector3(0, -500, 0) # shader mengabaikan skala, jadi dipindah jauh
var batches := {} # tekstur -> MultiMesh
var shade: ShadowField # milik terrain, dipakai bersama semua Decor

func move(tex: Texture2D, i: int, at: Vector3) -> void:
	batches[tex].set_instance_transform(i, Transform3D(Basis(), at))

func hide_shadow(i: int, off: bool) -> void:
	if i >= 0: # pohon tidak punya bayangan
		shade.hide(i, off)

func refresh_shadows() -> void:
	if shade:
		shade.refresh()

func sprite(tex: Texture2D, at: Vector3) -> int:
	if not spots.has(tex):
		spots[tex] = []
	spots[tex].append(at)
	return spots[tex].size() - 1

# Bayangan dibentuk dari siluet sprite, lihat shadow_mask.gd.
func shadow(tex: Texture2D, terrain: Terrain, at: Vector3) -> int:
	shade = terrain.shade
	return shade.add(tex, at)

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
	refresh_shadows()
