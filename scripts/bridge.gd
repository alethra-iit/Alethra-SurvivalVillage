class_name Bridge
# Jembatan kayu atau batu dari data dunia: [x0, z0, x1, z1, setengah_lebar, tinggi, batu].
static var mat: StandardMaterial3D

static func make(b: Array) -> Node3D:
	if mat == null:
		mat = StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.vertex_color_use_as_albedo = true
	var a := Vector2(b[0], b[1])
	var e := Vector2(b[2], b[3]) - a
	var length := e.length()
	var half: float = b[4]
	var y: float = b[5] + 0.08
	var stone: bool = int(b[6]) == 1
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pal: Array = ["b9b4a6", "a8a294", "8c877b", "6f6b63"] if stone else ["b9854c", "a6743f", "7d522e", "5c3a24"]
	# Koordinat lokal: x sepanjang jembatan, z melintang.
	var planks := int(length / 0.5)
	for i in planks:
		var w := length / planks
		box(st, Vector3(w * (i + 0.5), -0.09, 0), Vector3(w - 0.04, 0.16, half * 2.0), Color(pal[i % 2]))
	for side: float in [-1.0, 1.0]:
		var z := side * (half - 0.08)
		box(st, Vector3(length / 2.0, -0.25, z), Vector3(length, 0.22, 0.2), Color(pal[3]))
		var rail := 0.34 if stone else 0.46
		var posts := maxi(2, int(length / 1.6))
		for i in posts + 1:
			box(st, Vector3(length * i / posts, rail / 2.0, z), Vector3(0.18, rail + 0.08, 0.18), Color(pal[2]))
		box(st, Vector3(length / 2.0, rail, z), Vector3(length, 0.09 if not stone else 0.2, 0.12 if not stone else 0.22), Color(pal[1]))
		# Tiang penyangga sampai dasar sungai.
		for t: float in [0.3, 0.7]:
			box(st, Vector3(length * t, -0.9, z), Vector3(0.6 if stone else 0.22, 1.4, 0.4 if stone else 0.22), Color(pal[3]))
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.position = Vector3(a.x, y, a.y)
	mi.rotation.y = -e.angle()
	return mi

# Kotak berwarna; sisi atas terang, sisi lain lebih gelap (pengganti lampu).
static func box(st: SurfaceTool, c: Vector3, s: Vector3, color: Color) -> void:
	var h := s / 2.0
	for f: Array in [[Vector3.UP, 0.0], [Vector3.BACK, 0.22], [Vector3.FORWARD, 0.3], [Vector3.LEFT, 0.38], [Vector3.RIGHT, 0.15]]:
		var n: Vector3 = f[0]
		var u := Vector3.RIGHT if absf(n.x) < 0.5 else Vector3.BACK
		var v := n.cross(u)
		var q: Array[Vector3] = []
		for k: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			q.append(c + (n + u * k.x + v * k.y) * h)
		if (q[1] - q[0]).cross(q[2] - q[0]).dot(n) > 0.0:
			q.reverse() # Godot: muka depan searah jarum jam
		st.set_color(color.darkened(f[1]))
		for i in [0, 1, 2, 0, 2, 3]:
			st.add_vertex(q[i])
