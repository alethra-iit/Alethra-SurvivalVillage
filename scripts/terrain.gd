class_name Terrain
extends Node3D
const HALF := 20
const N := HALF * 2 + 1
const WATER_Y := -0.35
var h := PackedFloat32Array()
var info: Dictionary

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
				var col := Color(data.grass)
				col = col.darkened((noise.get_noise_2d(x * 9.0, z * 9.0) + 0.5) * 0.14)
				if on_path(p):
					col = Color("c9a06a")
				st.set_color(col)
				st.add_vertex(Vector3(p.x, h[z * N + x], p.y))
	st.index()
	st.generate_normals()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.roughness = 1.0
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

func on_path(p: Vector2) -> bool:
	for t: Vector2 in info.portals.values():
		if Geometry2D.get_closest_point_to_segment(p, Vector2.ZERO, t).distance_to(p) < 1.2:
			return true
	return false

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
