class_name World
extends Node3D
var terrain := Terrain.new()
var data: Dictionary

func build(id: String) -> void:
	data = Maps.DATA[id].duplicate()
	data.exits = Maps.exits(id)
	add_child(terrain)
	terrain.build(data)
	for f in data.fixed:
		spawn(f[0], f[1], f[2])
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(id) # penempatan selalu sama di setiap kunjungan
	var used: Array[Vector2] = []
	for kind: String in data.scatter:
		var left: int = data.scatter[kind]
		for attempt in left * 10:
			if left == 0:
				break
			var p := Vector2(rng.randf_range(-19, 19), rng.randf_range(-19, 19))
			var solid := kind in ["tree", "pine", "rock"]
			if terrain.on_path(p) or (data.water and terrain.height(p.x, p.y) < Terrain.WATER_Y + 0.1):
				continue
			if solid and (p.length() < data.get("clear", 9.0) or used.any(func(u): return u.distance_to(p) < 1.6)):
				continue
			if solid:
				used.append(p)
			spawn(kind, p.x, p.y)
			left -= 1
	# Pagar alam di tepi map; hanya terbuka di jalur jalan.
	for i in 27:
		var v := -19.5 + i * 1.5
		for p: Vector2 in [Vector2(v, -19.6), Vector2(v, 19.6), Vector2(-19.6, v), Vector2(19.6, v)]:
			if not terrain.on_path(p) and not (data.water and terrain.height(p.x, p.y) < Terrain.WATER_Y):
				spawn(data.border, p.x, p.y)
	for target: String in data.exits:
		var t: Vector2 = data.exits[target]
		var at := t * 0.86 + Vector2(-t.y, t.x).normalized() * 1.9
		var s := spawn("sign", at.x, at.y)
		var label := Label3D.new()
		label.text = "Ke " + Maps.DATA[target].name
		label.font_size = 48
		label.outline_size = 12
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.position.y = 2.2
		s.add_child(label)

func spawn(kind: String, x: float, z: float) -> Node3D:
	var root := Node3D.new()
	root.position = Vector3(x, terrain.height(x, z), z)
	root.add_child(Billboard.sprite(Art.get_tex(kind)))
	add_child(root)
	var r: float = {"tree": 0.9, "pine": 0.8, "rock": 0.6, "house": 2.0, "sign": 0.4}.get(kind, 0.0)
	if r > 0.0:
		add_child(Billboard.shadow(r, terrain, root.position))
	if kind in ["tree", "pine", "rock", "house", "sign"]:
		var body := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		if kind == "house":
			var b := BoxShape3D.new()
			b.size = Vector3(3.0, 4, 1.4)
			cs.shape = b
			cs.position.z = -0.6
		else:
			var c := CylinderShape3D.new()
			c.radius = 0.5 if kind == "rock" else 0.22
			c.height = 4
			cs.shape = c
		body.add_child(cs)
		root.add_child(body)
	return root
