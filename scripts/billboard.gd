class_name Billboard
# Sprite tegak dengan pivot di kaki. Kamera tidak berputar (yaw tetap),
# sehingga depth buffer mengurutkan depan/belakang secara tepat per piksel.
const PPU := 48.0
const PITCH := 45.0

static func sprite(tex: Texture2D) -> Sprite3D:
	var s := Sprite3D.new()
	s.texture = tex
	s.pixel_size = 1.0 / PPU
	s.offset = Vector2(0, tex.get_height() / 2.0 - 1.0)
	s.scale.y = 1.0 / cos(deg_to_rad(PITCH)) # kompensasi kemiringan kamera
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	return s

static var blob: GradientTexture2D

static func shadow(radius: float, terrain: Terrain, at: Vector3) -> MeshInstance3D:
	if blob == null:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.4, 1.0])
		g.colors = PackedColorArray([Color(0.12, 0.08, 0.2, 0.45), Color(0.12, 0.08, 0.2, 0)])
		blob = GradientTexture2D.new()
		blob.gradient = g
		blob.fill = GradientTexture2D.FILL_RADIAL
		blob.fill_from = Vector2(0.5, 0.5)
		blob.fill_to = Vector2(1, 0.5)
	var m := StandardMaterial3D.new()
	m.albedo_texture = blob
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var mi := MeshInstance3D.new()
	mi.material_override = m
	mi.set_meta("size", Vector2(radius * 2.6, radius * 1.7))
	place_shadow(mi, terrain, at)
	return mi

# Bayangan dibentuk mengikuti kontur ground, jadi tidak terpotong di lereng.
static func place_shadow(mi: MeshInstance3D, t: Terrain, at: Vector3) -> void:
	var size: Vector2 = mi.get_meta("size")
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const S := 6
	for j in S:
		for i in S:
			for c: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]:
				var uv := Vector2(i + c.x, j + c.y) / S
				var o := (uv - Vector2(0.5, 0.5)) * size
				st.set_uv(uv)
				st.add_vertex(Vector3(o.x, t.height(at.x + o.x, at.z + o.y) + 0.04, o.y))
	mi.mesh = st.commit()
	mi.position = Vector3(at.x, 0, at.z)
