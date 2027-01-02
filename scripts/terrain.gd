class_name Terrain
extends Node3D
const HALF := 20
const N := HALF * 2 + 1
const WATER_Y := -0.35
var h := PackedFloat32Array()
var info: Dictionary
var shade := ShadowMask.new() # bayangan benda diam
var ground: ShaderMaterial
static var noise_tex: ImageTexture

func build(data: Dictionary) -> void:
	info = data
	var noise := FastNoiseLite.new()
	noise.seed = hash(data.name)
	noise.frequency = 0.07
	h.resize(N * N)
	for j in N:
		for i in N:
			var p := Vector2(i - HALF, j - HALF)
			var y: float = noise.get_noise_2d(p.x, p.y) * data.amp
			y *= smoothstep(6.0, 12.0, p.length())
			if data.water:
				y = lerpf(y, -1.4, smoothstep(6.0, 12.0, -p.x))
			h[j * N + i] = y
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in N - 1:
		for i in N - 1:
			for c in [[0, 0], [1, 0], [0, 1], [1, 0], [1, 1], [0, 1]]:
				var x: int = i + c[0]
				var z: int = j + c[1]
				var p := Vector2(x - HALF, z - HALF)
				st.add_vertex(Vector3(p.x, h[z * N + x], p.y))
	st.index()
	st.generate_normals()
	var mat := ground_material(data)
	ground = mat
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	add_child(mi)
	if data.water:
		var w := MeshInstance3D.new()
		var plane := PlaneMesh.new()
		plane.size = Vector2(HALF * 2, HALF * 2)
		var wm := StandardMaterial3D.new()
		wm.albedo_color = Color(0.25, 0.65, 0.85, 0.8)
		wm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		plane.material = wm
		w.mesh = plane
		w.position.y = WATER_Y
		add_child(w)

func ground_material(data: Dictionary) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://scripts/ground.gdshader")
	mat.set_shader_parameter("grass_tex", Nature.ground(Color(data.grass), false))
	mat.set_shader_parameter("road_tex", Nature.ground(Color(data.get("road", "cbb27c")), true))
	if noise_tex == null:
		var n := FastNoiseLite.new()
		n.seed = 11
		n.frequency = 0.04
		noise_tex = ImageTexture.create_from_image(n.get_seamless_image(128, 128))
	mat.set_shader_parameter("noise_tex", noise_tex)
	mat.set_shader_parameter("shadow_tex", shade.texture)
	mat.set_shader_parameter("map_half", float(HALF))
	var ends := PackedVector2Array(data.exits.values())
	mat.set_shader_parameter("road_count", ends.size())
	ends.resize(4)
	mat.set_shader_parameter("ends", ends)
	return mat

func on_path(p: Vector2) -> bool:
	for t: Vector2 in info.exits.values():
		if Geometry2D.get_closest_point_to_segment(p, Vector2.ZERO, t).distance_to(p) < 1.2:
			return true
	return false

func set_shadows(strength: float) -> void:
	ground.set_shader_parameter("shadow_strength", strength)

# Interpolasi mengikuti segitiga mesh, jadi kaki sprite tepat di permukaan.
func height(x: float, z: float) -> float:
	var gx := clampf(x + HALF, 0, N - 1.001)
	var gz := clampf(z + HALF, 0, N - 1.001)
	var i := int(gx)
	var j := int(gz)
	var fx := gx - i
	var fz := gz - j
	var a := h[j * N + i]
	var b := h[j * N + i + 1]
	var c := h[(j + 1) * N + i]
	var d := h[(j + 1) * N + i + 1]
	if fx + fz <= 1.0:
		return a + (b - a) * fx + (c - a) * fz
	return d + (c - d) * (1.0 - fx) + (b - d) * (1.0 - fz)
