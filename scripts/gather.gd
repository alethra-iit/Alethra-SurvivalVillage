class_name Gather
extends Node3D
# Menebang pohon, memecah batu, item jatuh, dan muncul kembali.
const RULES := {
	"tree": {"axe": true, "hits": 3, "item": "kayu", "amount": 3, "wait": 90.0, "left": "stump", "verb": "Tebang"},
	"pine": {"axe": true, "hits": 3, "item": "kayu", "amount": 3, "wait": 90.0, "left": "stump", "verb": "Tebang"},
	"rock": {"hits": 4, "item": "batu", "amount": 2, "wait": 120.0, "left": "rubble", "verb": "Pecah"},
}
const REACH := 1.25 # jarak dari kaki pemain ke pusat objek
const PICK := 1.0
var world: World
var list: Array[Dictionary] = []
var drops: Array[Dictionary] = []
var full := false # ada item di dekat pemain yang tidak muat di tas

static func now() -> float:
	return Time.get_unix_time_from_system()

func add(kind: String, at: Vector3, tex: Texture2D, index: int, shade: int, body: StaticBody3D) -> void:
	var left := Art.get_tex(RULES[kind].left)
	var o := {"kind": kind, "at": at, "key": "%.2f,%.2f" % [at.x, at.z], "tex": tex, "i": index,
		"shade": shade, "body": body, "block": world.blocks.back(), "hits": RULES[kind].hits,
		"left": left, "li": world.decor.sprite(left, at), "gone": false, "shake": 0.0}
	list.append(o)

# Dipanggil setelah decor.commit(): terapkan keadaan dari save.
func restore() -> void:
	var gone: Dictionary = State.gone.get(world.id, {})
	for o in list:
		var until: float = gone.get(o.key, 0.0)
		if until > now():
			set_gone(o, true)
		else:
			gone.erase(o.key)
			world.decor.move(o.left, o.li, Decor.AWAY)
	world.decor.refresh_shadows()
	for d: Array in State.drops.get(world.id, []):
		show_drop(d, Vector3.INF)

func set_gone(o: Dictionary, gone: bool) -> void:
	o.gone = gone
	o.hits = RULES[o.kind].hits
	o.shake = 0.0
	world.decor.move(o.tex, o.i, Decor.AWAY if gone else o.at)
	world.decor.move(o.left, o.li, o.at if gone else Decor.AWAY)
	world.decor.hide_shadow(o.shade, gone)
	o.body.get_child(0).set_deferred("disabled", gone)
	if gone:
		world.blocks.erase(o.block)
	else:
		world.blocks.append(o.block)

static func flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()

func target(from: Vector3) -> Dictionary:
	var best := {}
	var near := REACH
	for o in list:
		var d := flat(from, o.at)
		if not o.gone and d <= near:
			near = d
			best = o
	return best

# Satu pukulan. Mengembalikan true jika objeknya hancur.
func hit(o: Dictionary, from := Vector3.ZERO) -> bool:
	o.hits -= 1
	o.shake = 0.25
	var rule: Dictionary = RULES[o.kind]
	chips(o.at, Color("bd8a4c") if rule.item == "kayu" else Color("c4bba2"))
	if rule.item == "kayu":
		Fallen.frames(o.kind, variant(o), Vector2(o.at.x - from.x, o.at.z - from.z))
	if o.hits > 0:
		return false
	set_gone(o, true)
	world.decor.refresh_shadows()
	State.gone.get_or_add(world.id, {})[o.key] = now() + rule.wait
	# Kayu keluar di tempat tajuk mendarat; batu langsung di tempatnya.
	var wood: bool = rule.item == "kayu"
	var away := Vector2.from_angle(snappedf(Vector2(o.at.x - from.x, o.at.z - from.z).angle(), PI / 4))
	var centre := Vector2(o.at.x, o.at.z) + (away * 1.8 if wood else Vector2.ZERO)
	var source: Vector3 = Vector3(centre.x, world.terrain.height(centre.x, centre.y), centre.y) if wood else o.at
	var fresh: Array = []
	var saved: Array = State.drops.get_or_add(world.id, [])
	for i in rule.amount:
		var k: float = i - (rule.amount - 1) / 2.0
		var p := centre + (away.orthogonal() * k * 0.6 if wood else Vector2.from_angle(PI * 0.5 + k * 1.1) * 0.75)
		p = world.free_spot(p.clamp(Vector2(-19, -19), Vector2(19, 19)))
		if world.data.water and world.terrain.height(p.x, p.y) < Terrain.WATER_Y:
			p = Vector2(o.at.x, o.at.z)
		var d := [rule.item, p.x, p.y]
		saved.append(d)
		fresh.append(d)
	State.save() # sudah tersimpan walau pemain pindah map saat pohon masih rubuh
	var burst := func():
		for d: Array in fresh:
			show_drop(d, source)
	if wood:
		fall(o, away, burst)
	else:
		burst.call()
	return true

static func variant(o: Dictionary) -> int:
	for v in (3 if o.kind == "tree" else 2):
		if Art.get_tex(o.kind, v) == o.tex:
			return v
	return 0

# Kartu digeser sepanjang garis pandang ke arah kamera (dan dikecilkan sebanding)
# agar bagian di bawah pangkal tidak terpotong ground tanpa mengubah tampilan.
func pose(s: Sprite3D, base: Vector3, f: Dictionary) -> void:
	var cam := get_viewport().get_camera_3d()
	var pull: float = f.below + 0.2
	var view := base - cam.global_position
	var depth := -view.dot(cam.global_basis.z)
	var k := pull / maxf(depth, pull + 1.0)
	s.texture = f.tex
	s.offset = f.offset
	if cam.projection == Camera3D.PROJECTION_PERSPECTIVE:
		s.position = base - view * k
		s.pixel_size = (1.0 - k) / Billboard.PPU
	else:
		s.position = base + cam.global_basis.z * pull
		s.pixel_size = 1.0 / Billboard.PPU

func fall(o: Dictionary, away: Vector2, done: Callable) -> void:
	var list_f := Fallen.frames(o.kind, variant(o), away)
	var s := Billboard.sprite(o.tex)
	s.position = o.at
	add_child(s)
	var tw := s.create_tween()
	var times := [0.18, 0.16, 0.12, 0.09, 0.08]
	tw.tween_interval(times[0])
	for i in list_f.size():
		tw.tween_callback(pose.bind(s, o.at, list_f[i]))
		tw.tween_interval(times[i + 1])
	tw.tween_callback(func():
		var tip: Vector2 = Vector2(o.at.x, o.at.z) + away * 1.8
		chips(Vector3(tip.x, world.terrain.height(tip.x, tip.y) - 0.4, tip.y), Color("86a842"))
		done.call())
	tw.tween_interval(0.5)
	tw.tween_callback(func(): s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED)
	tw.tween_property(s, "modulate:a", 0.0, 0.35)
	tw.tween_callback(s.queue_free)

func show_drop(d: Array, from: Vector3) -> void:
	var s := Billboard.sprite(Art.get_tex(d[0]))
	var to := Vector3(d[1], world.terrain.height(d[1], d[2]), d[2])
	s.position = to if from == Vector3.INF else from
	add_child(s)
	drops.append({"data": d, "node": s, "from": s.position, "to": to, "t": 1.0 if from == Vector3.INF else 0.0})

func chips(at: Vector3, color: Color) -> void:
	var p := CPUParticles3D.new()
	var m := BoxMesh.new()
	m.size = Vector3.ONE * 0.09
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.material = mat
	p.mesh = m
	p.position = at + Vector3(0, 0.6, 0.2)
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = 8
	p.lifetime = 0.45
	p.direction = Vector3.UP
	p.spread = 70.0
	p.initial_velocity_min = 1.5
	p.initial_velocity_max = 3.0
	add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)

func update(delta: float, player: Vector3) -> void:
	var gone: Dictionary = State.gone.get(world.id, {})
	var back := false
	for o in list:
		if o.gone:
			# Tunggu pemain menyingkir agar tidak terjepit.
			if now() >= gone.get(o.key, 0.0) and flat(player, o.at) > 1.0:
				gone.erase(o.key)
				set_gone(o, false)
				back = true
		elif o.shake > 0.0:
			o.shake = maxf(0.0, o.shake - delta)
			world.decor.move(o.tex, o.i, o.at + Vector3(sin(o.shake * 60.0) * o.shake * 0.35, 0, 0))
	if back:
		world.decor.refresh_shadows()
	full = false
	for i in range(drops.size() - 1, -1, -1):
		var d: Dictionary = drops[i]
		d.t += delta * 2.5
		var s: Sprite3D = d.node
		if d.t < 1.0: # melompat keluar
			s.position = d.from.lerp(d.to, d.t) + Vector3(0, sin(d.t * PI) * 0.8, 0)
			continue
		s.position = d.to + Vector3(0, 0.06 + sin(d.t * 2.0) * 0.06, 0)
		if d.t > 1.4 and flat(player, d.to) < PICK:
			if State.bag.add(d.data[0]) > 0: # tas penuh: item tetap di tanah
				full = true
				continue
			State.drops[world.id].erase(d.data)
			s.queue_free()
			drops.remove_at(i)
			State.save()
