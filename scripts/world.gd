class_name World
extends Node3D
var terrain := Terrain.new()
var data: Dictionary
var blocks: Array[Rect2] = [] # tapak collision, untuk mencari tempat kosong
# Petak yang dipesan saat menyebar pohon/batu/bunga. Sengaja terpisah dari
# collision agar menggeser tapak tidak mengubah tata letak lama.
var reserved: Array[Rect2] = []
var decor := Decor.new()
# Tepi selatan collision sedikit di depan garis kaki sprite.
const FRONT := 0.08
var id := ""
var gather := Gather.new()

func build(map_id: String) -> void:
	id = map_id
	gather.world = self
	add_child(gather)
	data = Maps.DATA[id].duplicate()
	data.exits = Maps.exits(id)
	add_child(terrain)
	terrain.build(data)
	add_child(decor)
	for f in data.fixed:
		spawn(f[0], f[1], f[2])
	for f in data.get("fences", []):
		var a: Vector2 = f[0]
		var b: Vector2 = f[1]
		var flat := is_equal_approx(a.y, b.y)
		var gap := 1.0 if flat else 0.34
		for i in int(a.distance_to(b) / gap) + (0 if flat else 1):
			var p := a.move_toward(b, i * gap + (0.5 if flat else 0.0))
			spawn("fence_h" if flat else "fence_v", p.x, p.y)
	var built := reserved.duplicate()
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
			if not covered(built, p, 0.5):
				spawn(kind, p.x, p.y, solid)
			left -= 1
	# Semak memakai acak terpisah, jadi posisi pohon dan batu lama tidak bergeser.
	for f in data.get("boxes", []):
		spawn("boxbush", f.x, f.y)
	var brng := RandomNumberGenerator.new()
	brng.seed = hash(id + "semak")
	var left: int = data.get("bush", 0)
	for attempt in left * 10:
		if left == 0:
			break
		var p := Vector2(brng.randf_range(-18, 18), brng.randf_range(-18, 18))
		if near_path(p) or (data.water and terrain.height(p.x, p.y) < Terrain.WATER_Y + 0.1):
			continue
		if used.any(func(u): return u.distance_to(p) < 1.4) or data.fixed.any(func(f): return Vector2(f[1], f[2]).distance_to(p) < 3.0):
			continue
		if data.get("boxes", []).any(func(b): return b.distance_to(p) < 1.8):
			continue
		used.append(p)
		if not covered(built, p, 0.7):
			spawn("bush", p.x, p.y)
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
	decor.commit()
	gather.restore()

func near_path(p: Vector2) -> bool:
	for o: Vector2 in [Vector2.ZERO, Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
		if terrain.on_path(p + o):
			return true
	return false

func covered(list: Array, p: Vector2, margin: float) -> bool:
	return list.any(func(r: Rect2): return r.grow(margin).has_point(p))

# Posisi simpanan lama bisa kini tertimpa pagar/properti: geser ke titik kosong terdekat.
func free_spot(p: Vector2) -> Vector2:
	if not covered(blocks, p, 0.3):
		return p
	for ring in range(1, 30):
		for i in 16:
			var q := p + Vector2.from_angle(i * TAU / 16) * ring * 0.25
			if not covered(blocks, q, 0.3):
				return q
	return p

# Mengembalikan node hanya untuk benda padat; gambar dan bayangan masuk ke decor.
func spawn(kind: String, x: float, z: float, harvest := false) -> Node3D:
	var at := Vector3(x, terrain.height(x, z), z)
	# Variasi dipilih dari posisi, bukan dari acak penempatan.
	var v := 0
	if kind == "tree":
		v = posmod(int(x * 7.0 + z * 13.0), 3)
	elif kind == "pine":
		v = 1 if data.name in ["Tanjakan Gunung", "Pegunungan Salju"] else 0
	var tex: Texture2D = Nature.tuft(Color(data.grass)) if kind == "grass" else Art.get_tex(kind, v)
	var index := decor.sprite(tex, at)
	var shade := -1
	var info: Array = Art.KINDS.get(kind, [])
	var r: float = info[2] if info else {"tree": 1.1, "pine": 0.9, "bush": 0.5, "boxbush": 0.65}.get(kind, 0.0)
	if r > 0.0:
		shade = decor.shadow(r, terrain, at)
	# size: lebar, dalam, geser z
	var size := Vector3.ZERO
	if info:
		size = info[1]
	elif kind == "boxbush":
		size = Vector3(1.2, 0.45, 0)
	var radius: float = {"tree": 0.22, "pine": 0.22, "bush": 0.3, "rock": 0.45}.get(kind, 0.0)
	if radius == 0.0 and size.x <= 0.0:
		return null
	var old_radius := 0.5 if kind == "rock" else radius
	var old := Vector3(old_radius * 2, old_radius * 2, 0) if old_radius > 0.0 else size
	reserved.append(Rect2(x - old.x / 2, z + old.z - old.y / 2, old.x, old.y))
	var cs := CollisionShape3D.new()
	if radius > 0.0:
		var c := CylinderShape3D.new()
		c.radius = radius
		c.height = 4
		cs.shape = c
		size = Vector3(radius * 2, radius * 2, 0)
	else:
		var b := BoxShape3D.new()
		b.size = Vector3(size.x, 4, size.y)
		cs.shape = b
	cs.position.z = minf(size.z, FRONT - size.y / 2)
	blocks.append(Rect2(x - size.x / 2, z + cs.position.z - size.y / 2, size.x, size.y))
	var body := StaticBody3D.new()
	body.position = at
	body.add_child(cs)
	add_child(body)
	if harvest:
		gather.add(kind, at, tex, index, shade, body)
	return body
