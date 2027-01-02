class_name Gather
extends Node3D
# Menebang pohon, memecah batu, item jatuh, dan muncul kembali.
# Yang dicabut sekop tidak tumbuh lagi (sisa "left"-nya juga tidak digambar).
const FOREVER := 1e12
const FRUIT := 2 # buah per tanaman beri
const REFRUIT := 180.0 # detik sampai tanaman yang dipetik berbuah lagi
const RULES := {
	"tree": {"tool": "kapak", "hits": 3, "item": "kayu", "amount": 3, "wait": 90.0, "left": "stump", "verb": "Tebang"},
	"pine": {"tool": "kapak", "hits": 3, "item": "kayu", "amount": 3, "wait": 90.0, "left": "stump", "verb": "Tebang"},
	"rock": {"tool": "beliung", "hits": 4, "item": "batu", "amount": 2, "wait": 120.0, "left": "rubble", "verb": "Pecah"},
	"bush": {"tool": "sekop", "hits": 2, "item": "kayu", "amount": 1, "wait": FOREVER, "left": "rubble", "verb": "Gali"},
	"berrybush": {"tool": "sekop", "hits": 2, "item": "bibitberi", "amount": 1, "wait": FOREVER, "left": "rubble", "verb": "Gali"},
}
const REACH := 1.25 # jarak dari kaki pemain ke pusat objek
const PICK := 1.0
var world: World
var list: Array[Dictionary] = []
var drops: Array[Dictionary] = []
var full := false # ada item di dekat pemain yang tidak muat di tas

static func now() -> float:
	return Time.get_unix_time_from_system()

func add(kind: String, at: Vector3, tex: Texture2D, index: int, shade: int, body: StaticBody3D,
		v := 0, tint := Color.WHITE) -> void:
	var left := Art.get_tex(RULES[kind].left)
	var o := {"kind": kind, "at": at, "key": "%.2f,%.2f" % [at.x, at.z], "tex": tex, "i": index,
		"shade": shade, "body": body, "d": world.decor, "v": v, "tint": tint, "block": world.blocks.back(), "hits": RULES[kind].hits,
		"left": left, "li": world.decor.sprite(left, at), "gone": false, "shake": 0.0}
	if kind == "berrybush": # gambar kedua: tanaman tanpa buah
		o.bare = Art.get_tex("berryempty")
		o.bi = world.decor.sprite(o.bare, at)
	list.append(o)

# Dipanggil setelah decor.commit(): terapkan keadaan dari save.
func restore_from(first: int) -> void:
	var gone: Dictionary = State.gone.get(world.id, {})
	for o in list.slice(first):
		if RULES[o.kind].tool == "sekop" and gone.has(o.key):
			gone[o.key] = FOREVER
		var until: float = gone.get(o.key, 0.0)
		if until > now():
			set_gone(o, true)
		else:
			gone.erase(o.key)
			draw(o)
	world.terrain.shade.refresh()

func restore_drops() -> void:
	for d: Array in State.drops.get(world.id, []):
		show_drop(d, Vector3.INF)

func removed(o: Dictionary) -> bool:
	return float(State.gone.get(world.id, {}).get(o.key, 0.0)) >= FOREVER

func picked(o: Dictionary) -> bool:
	return State.picked.get(world.id, {}).has(o.key)

# Gambar yang sedang tampil: utuh, tanpa buah, atau sisa (tunggul/puing).
func draw(o: Dictionary, shake := 0.0) -> void:
	var at: Vector3 = o.at + Vector3(shake, 0, 0)
	var bare: bool = o.has("bare") and picked(o)
	o.d.move(o.tex, o.i, Decor.AWAY if o.gone or bare else at)
	if o.has("bare"):
		o.d.move(o.bare, o.bi, at if bare and not o.gone else Decor.AWAY)
	o.d.move(o.left, o.li, o.at if o.gone and not removed(o) else Decor.AWAY)

func set_gone(o: Dictionary, gone: bool) -> void:
	o.gone = gone
	if not gone:
		o.digs = 0
	o.hits = RULES[o.kind].hits
	o.shake = 0.0
	draw(o)
	o.d.hide_shadow(o.shade, gone)
	o.body.get_child(0).set_deferred("disabled", gone)
	if gone:
		world.blocks.erase(o.block)
	else:
		world.blocks.append(o.block)

# Tanaman beri liar berbuah terdekat dalam jangkauan.
func ripe(from: Vector3) -> Dictionary:
	var best := {}
	var near := REACH
	for o in list:
		var d := flat(from, o.at)
		if o.kind == "berrybush" and not o.gone and not picked(o) and d <= near:
			near = d
			best = o
	return best

# false = tas penuh, buahnya tetap di tanaman.
func pick(o: Dictionary) -> bool:
	var left := State.bag.add("beri", FRUIT)
	if left == FRUIT:
		return false
	State.bag.keep("beri", left)
	State.picked.get_or_add(world.id, {})[o.key] = now() + REFRUIT
	draw(o)
	State.save()
	return true

# Item jatuh berjajar di sekitar titik asal.
func drop(items: Array, at: Vector3) -> void:
	for i in items.size():
		var k: float = i - (items.size() - 1) / 2.0
		var p := world.free_spot(Vector2(at.x, at.z) + Vector2.from_angle(PI * 0.5 + k * 1.1) * 0.5)
		var d := [items[i], p.x, p.y]
		State.drops.get_or_add(world.id, []).append(d)
		show_drop(d, at)
	State.save()

static func flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()

# tool "" = objek apa pun. Tunggul (pohon yang sudah tumbang) digali dengan sekop.
func target(from: Vector3, tool := "") -> Dictionary:
	var best := {}
	var near := REACH
	for o in list:
		var d := flat(from, o.at)
		var stump: bool = o.gone and tool in ["", "sekop"] and RULES[o.kind].left == "stump" and not removed(o)
		if d <= near and (stump or (not o.gone and (tool == "" or RULES[o.kind].tool == tool))):
			near = d
			best = o
	return best

# Dua galian: tunggul hilang dan memberi 1 kayu. Pohon tetap tumbuh lagi sesuai waktunya.
func dig(o: Dictionary) -> void:
	if not o.gone or removed(o):
		return
	chips(o.at, Color("8d5f36"))
	o.digs = int(o.get("digs", 0)) + 1
	if o.digs < 2:
		return
	State.gone.get_or_add(world.id, {})[o.key] = FOREVER
	draw(o)
	drop(["kayu"], o.at)

# Satu pukulan. Mengembalikan true jika objeknya hancur.
func hit(o: Dictionary, from := Vector3.ZERO) -> bool:
	o.hits -= 1
	o.shake = 0.25
	var rule: Dictionary = RULES[o.kind]
	chips(o.at, Color({"kapak": "bd8a4c", "beliung": "c4bba2", "sekop": "8d5f36"}[rule.tool]))
	if rule.tool == "kapak":
		Fallen.frames(o.kind, variant(o), Vector2(o.at.x - from.x, o.at.z - from.z))
	if o.hits > 0:
		return false
	State.gone.get_or_add(world.id, {})[o.key] = now() + rule.wait
	set_gone(o, true)
	world.terrain.shade.refresh()
	if rule.tool == "sekop":
		var items: Array = [rule.item]
		if o.kind == "berrybush":
			if not picked(o): # buah yang belum dipetik ikut jatuh
				for i in FRUIT:
					items.append("beri")
			State.picked.get(world.id, {}).erase(o.key)
		drop(items, o.at)
		return true
	# Kayu keluar di tempat tajuk mendarat; batu langsung di tempatnya.
	var wood: bool = rule.tool == "kapak"
	var away := Vector2.from_angle(snappedf(Vector2(o.at.x - from.x, o.at.z - from.z).angle(), PI / 4))
	var centre := Vector2(o.at.x, o.at.z) + (away * 1.8 if wood else Vector2.ZERO)
	var source: Vector3 = Vector3(centre.x, world.terrain.height(centre.x, centre.y), centre.y) if wood else o.at
	var fresh: Array = []
	var saved: Array = State.drops.get_or_add(world.id, [])
	for i in rule.amount:
		var k: float = i - (rule.amount - 1) / 2.0
		var p := centre + (away.orthogonal() * k * 0.6 if wood else Vector2.from_angle(PI * 0.5 + k * 1.1) * 0.75)
		p = world.free_spot(p)
		if WorldData.is_water(p):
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
	return o.v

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
	var s := Billboard.sprite(Art.get_tex(o.kind, o.v))
	s.modulate = o.tint # gambar rubuh belum diwarnai: samakan lewat modulate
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
	var fruit: Dictionary = State.picked.get(world.id, {})
	var back := false
	for o in list:
		if o.has("bare") and fruit.has(o.key) and now() >= float(fruit[o.key]):
			fruit.erase(o.key) # berbuah lagi
			draw(o)
		if o.gone:
			# Tunggu pemain menyingkir agar tidak terjepit.
			if now() >= gone.get(o.key, 0.0) and flat(player, o.at) > 1.0:
				gone.erase(o.key)
				set_gone(o, false)
				back = true
		elif o.shake > 0.0:
			o.shake = maxf(0.0, o.shake - delta)
			draw(o, sin(o.shake * 60.0) * o.shake * 0.35)
	if back:
		world.terrain.shade.refresh()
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
