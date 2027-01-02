class_name ShadowMask
# Bayangan semua benda diam dalam satu gambar seluas map, dibaca ground.gdshader.
# Kanal R = bayangan jatuh (hilang di malam hari), G = bayangan kaki (selalu ada).
# Digabung dengan nilai terbesar, jadi pagar yang bertumpuk tidak menjadi belang,
# tanpa draw call tambahan, dan otomatis mengikuti lereng.
const RES := 24 # piksel bayangan per unit
const SIDE := Terrain.HALF * 2 * RES
const LEAN := Vector2(0.55, -0.38) # jatuh bayangan per unit tinggi: kanan, belakang
const CAST := 0.70 # kekuatan bayangan jatuh
const CONTACT := 0.92 # kekuatan bayangan di kaki
const LIFT := 16 # kolom sprite setinggi ini (piksel) dari kaki masih menyentuh tanah
static var cache := {} # tekstur -> {"rect": Rect2i relatif kaki, "data": PackedByteArray}

var stamps: Array = [] # [cetakan, posisi piksel]
var hidden := {}
var data := PackedByteArray()
var image: Image
var texture: ImageTexture
var pending: Array[Rect2i] = [] # daerah yang perlu digambar ulang

func _init() -> void:
	data.resize(SIDE * SIDE * 2)
	image = Image.create_from_data(SIDE, SIDE, false, Image.FORMAT_RG8, data)
	texture = ImageTexture.create_from_image(image)

func add(tex: Texture2D, at: Vector3) -> int:
	var s := stamp(tex)
	var foot := Vector2i(((Vector2(at.x, at.z) + Vector2.ONE * Terrain.HALF) * RES).round())
	stamps.append([s, foot + s.rect.position])
	pending.append(area(stamps.size() - 1))
	return stamps.size() - 1

func hide(i: int, off: bool) -> void:
	if off == hidden.has(i):
		return
	if off:
		hidden[i] = true
	else:
		hidden.erase(i)
	pending.append(area(i))

func area(i: int) -> Rect2i:
	return Rect2i(stamps[i][1], stamps[i][0].rect.size)

func refresh() -> void:
	if pending.is_empty():
		return
	var map := Rect2i(0, 0, SIDE, SIDE)
	# Saat memuat map semua cetakan cukup digambar sekali.
	if pending.size() > 8:
		pending = [map]
	if pending.has(map):
		data.fill(0)
	for r: Rect2i in pending:
		r = r.intersection(map)
		if r != map: # seluruh map sudah dikosongkan di atas
			for y in range(r.position.y, r.end.y):
				for x in range(r.position.x * 2, r.end.x * 2): # 2 byte per piksel
					data[y * SIDE * 2 + x] = 0
		for i in stamps.size():
			if not hidden.has(i):
				paint(i, r)
	pending.clear()
	image.set_data(SIDE, SIDE, false, Image.FORMAT_RG8, data)
	texture.update(image)

func paint(i: int, clip: Rect2i) -> void:
	var box := area(i)
	var r := box.intersection(clip)
	var src: PackedByteArray = stamps[i][0].data
	for y in range(r.position.y, r.end.y):
		var from := ((y - box.position.y) * box.size.x - box.position.x) * 2
		var to := y * SIDE * 2
		for x in range(r.position.x * 2, r.end.x * 2):
			if src[from + x] > data[to + x]:
				data[to + x] = src[from + x]

# Cetakan bayangan dibuat sekali per tekstur dari piksel sprite-nya.
static func stamp(tex: Texture2D) -> Dictionary:
	if cache.has(tex):
		return cache[tex]
	var im := tex.get_image()
	var w := im.get_width()
	var h := im.get_height()
	var ppu := Billboard.PPU
	var tall := h / ppu
	var left := floori((-w / 2.0 / ppu - 0.3) * RES)
	var right := ceili((w / 2.0 / ppu + tall * LEAN.x + 0.3) * RES)
	var back := floori(minf(tall * LEAN.y, -LIFT * 1.41 / ppu - 0.25) * RES) - 6
	var rect := Rect2i(left, back, right - left, 8 - back)
	var cast := PackedFloat32Array()
	var contact := PackedFloat32Array()
	cast.resize(rect.size.x * rect.size.y)
	contact.resize(cast.size())

	# Bayangan jatuh: siluet sprite direbahkan ke tanah.
	for j in rect.size.y:
		var up := (rect.position.y + j + 0.5) / RES / LEAN.y # tinggi sumber (unit)
		if up < 0.0 or up >= tall:
			continue
		for i in rect.size.x:
			var u := (rect.position.x + i + 0.5) / RES - up * LEAN.x
			var px := floori(u * ppu + w / 2.0)
			var py := floori(h - 1.0 - up * ppu)
			if px >= 0 and px < w and py >= 0 and im.get_pixel(px, py).a > 0.5:
				cast[j * rect.size.x + i] = 1.0 - 0.35 * up / tall # memudar ke ujung

	# Bayangan kontak: mengikuti lekuk tepi bawah sprite.
	for px in w:
		var lift := -1
		for k in mini(LIFT, h):
			if im.get_pixel(px, h - 1 - k).a > 0.5:
				lift = k
				break
		if lift < 0:
			continue
		var edge := -maxf(0.0, lift - 1.0) * 1.41 / ppu # posisi tepi bawah di tanah
		var x0 := floori(((px - w / 2.0) / ppu + 0.02) * RES) - rect.position.x
		var x1 := floori(((px + 1 - w / 2.0) / ppu + 0.1) * RES) - rect.position.x
		var strength := 1.0 - 0.4 * lift / LIFT
		for j in range(floori((edge - 0.2) * RES), ceili((edge + 0.12) * RES)):
			for i in range(x0, x1 + 1):
				var n := (j - rect.position.y) * rect.size.x + i
				contact[n] = maxf(contact[n], strength)

	blur(cast, rect.size, 1)
	blur(contact, rect.size, 2)
	var out := PackedByteArray()
	out.resize(cast.size() * 2)
	for n in cast.size():
		out[n * 2] = int(255.0 * cast[n] * CAST)
		out[n * 2 + 1] = int(255.0 * contact[n] * CONTACT)
	cache[tex] = {"rect": rect, "data": out}
	return cache[tex]

static func blur(a: PackedFloat32Array, size: Vector2i, radius: int) -> void:
	for pass_dir: Vector2i in [Vector2i(1, 0), Vector2i(0, 1)]:
		var src := a.duplicate()
		for y in size.y:
			for x in size.x:
				var sum := 0.0
				for k in range(-radius, radius + 1):
					var p := Vector2i(x, y) + pass_dir * k
					if p.x >= 0 and p.y >= 0 and p.x < size.x and p.y < size.y:
						sum += src[p.y * size.x + p.x]
				a[y * size.x + x] = sum / (radius * 2 + 1)
