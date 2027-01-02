class_name Nature
# Aset alam buatan sendiri (pixel art dibuat lewat kode). 48 piksel = 1 unit dunia.
const LEAF := ["2c4a2b", "416a30", "5f8a37", "86a842", "b0c252"]
const PINE := ["1f3d34", "2c5741", "3f7048", "5d8a4c", "86a85a"]
const OUT := Color("2e2a1c")
static var cache := {}

static func blank(w: int, h: int) -> Image:
	return Image.create_empty(w, h, false, Image.FORMAT_RGBA8)

# Satu gugus daun: bayangan di kanan bawah, sorot di kiri atas, tepi bergerigi.
static func clump(im: Image, c: Vector2, r: float, tone: int, pal: Array, rng: RandomNumberGenerator) -> void:
	for y in range(int(c.y - r) - 1, int(c.y + r) + 2):
		for x in range(int(c.x - r) - 1, int(c.x + r) + 2):
			if x < 1 or y < 1 or x >= im.get_width() - 1 or y >= im.get_height() - 1:
				continue
			var d := Vector2(x, y) - c
			if d.length() > r + ((x * 5 + y * 3) % 4) * 0.5 - 0.8:
				continue
			var lit := (-d.x - d.y * 1.4) / r + rng.randf_range(-0.35, 0.35)
			var t := tone + (1 if lit > 0.7 else (-1 if lit < -0.5 else 0))
			im.set_pixel(x, y, Color(pal[clampi(t, 0, pal.size() - 1)]))

# Tajuk bulat: gugus digambar dari atas ke bawah agar berlapis.
static func crown(im: Image, c: Vector2, rad: Vector2, count: int, r: float, pal: Array, rng: RandomNumberGenerator) -> void:
	var pts: Array[Vector2] = []
	for i in count:
		var a := i * 2.39996
		var k := sqrt((i + 0.5) / count)
		pts.append(c + Vector2(cos(a), sin(a)) * k * rad + Vector2(rng.randf_range(-2, 2), rng.randf_range(-2, 2)))
	pts.sort_custom(func(a, b): return a.y < b.y)
	for p in pts:
		var n := (p - c) / rad
		var light := -n.x * 0.6 - n.y
		var tone := 3 if light > 0.65 else (2 if light > -0.1 else 1)
		clump(im, p, r, tone, pal, rng)

static func finish(im: Image, key: String) -> ImageTexture:
	var src := im.duplicate() as Image
	for y in im.get_height():
		for x in im.get_width():
			if src.get_pixel(x, y).a > 0.0:
				continue
			for o: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var q := Vector2i(x, y) + o
				if q.x >= 0 and q.y >= 0 and q.x < im.get_width() and q.y < im.get_height() and src.get_pixelv(q).a > 0.0:
					im.set_pixel(x, y, OUT)
					break
	cache[key] = ImageTexture.create_from_image(im)
	return cache[key]

static func trunk(im: Image, cx: int, top: int, bottom: int) -> void:
	for y in range(top, bottom):
		var half := 7 + maxi(0, y - bottom + 9) * 2 / 3
		for x in range(cx - half, cx + half + 1):
			var c := "8d5f36" if x < cx - 2 else ("6b4429" if x < cx + 4 else "4b3021")
			if (x * 3 + y / 5) % 7 == 0:
				c = "4b3021"
			im.set_pixel(x, y, Color(c))

static func get_tex(kind: String, v := 0) -> ImageTexture:
	var key := kind + str(v)
	if cache.has(key):
		return cache[key]
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(key)
	var im: Image
	match kind:
		"tree":
			im = blank(112, 144)
			trunk(im, 56, 88, 142)
			var h: int = [60, 58, 63][v]
			crown(im, Vector2(56, h), Vector2(43, [46, 50, 42][v]), 64, 11.0, LEAF, rng)
		"pine":
			im = blank(96, 144)
			trunk(im, 48, 108, 142)
			for i: int in [3, 2, 1, 0]: # tingkat bawah dulu
				var base := 54 + i * 22
				var wide := 17 + i * 8
				for row in 4:
					var half := int(wide * (row + 1) / 4.0)
					for x in range(48 - half, 49 + half, 7):
						var at := Vector2(x, base - 34 + row * 10 + rng.randf_range(-2, 2))
						clump(im, at, 7.0, 3 if x < 42 else (2 if x < 56 else 1), PINE, rng)
				if v == 1: # salju di tepi bawah tiap tingkat
					for x in range(48 - wide + 3, 52, 8):
						clump(im, Vector2(x, base - 7), 4.5, 2, ["b9cbd6", "d5e4ea", "eef6f4", "ffffff"], rng)
		"bush":
			im = blank(60, 44)
			crown(im, Vector2(30, 24), Vector2(20, 11), 18, 8.0, LEAF, rng)
		"berrybush", "berryempty": # daun sama; yang kosong hanya tangkainya
			im = blank(60, 44)
			rng.seed = hash("beri")
			crown(im, Vector2(30, 24), Vector2(20, 11), 18, 8.0, LEAF, rng)
			for p: Vector2i in [Vector2i(17, 22), Vector2i(26, 16), Vector2i(36, 20), Vector2i(44, 26), Vector2i(23, 29), Vector2i(33, 30)]:
				if kind == "berryempty":
					dab(im, p.x + 1, p.y, 1, 3, Color("5c3a24"))
					continue
				dab(im, p.x, p.y, 4, 4, Color("953a26"))
				dab(im, p.x, p.y, 3, 3, Color("d8483c"))
				dab(im, p.x, p.y, 1, 1, Color("ee7a5c"))
		"berrybare": # baru ditanam: ranting gundul
			im = blank(60, 44)
			for end: Vector2 in [Vector2(18, 24), Vector2(25, 17), Vector2(35, 19), Vector2(43, 27)]:
				for i in 13:
					var q := Vector2(30, 40).lerp(end, i / 12.0)
					dab(im, int(q.x), int(q.y), 2, 2, Color("8d5f36"))
				dab(im, int(end.x) - 1, int(end.y) - 2, 4, 3, Color("a8792c"))
		"boxbush":
			im = blank(64, 48)
			for i in 5:
				clump(im, Vector2(11 + i * 10.5, 19 + (i % 2) * 2), 10.0, 2, LEAF, rng)
			for i in 4:
				clump(im, Vector2(16 + i * 10.5, 14), 7.0, 3, LEAF, rng)
			im.fill_rect(Rect2i(3, 27, 58, 18), Color("8d5f36"))
			im.fill_rect(Rect2i(3, 27, 58, 3), Color("bd8a4c"))
			im.fill_rect(Rect2i(3, 37, 58, 1), Color("4b3021"))
			im.fill_rect(Rect2i(3, 42, 58, 3), Color("6b4429"))
			for x in [3, 30, 57]:
				im.fill_rect(Rect2i(x, 27, 4, 19), Color("5c3a24"))
				im.fill_rect(Rect2i(x, 27, 4, 2), Color("bd8a4c"))
	return finish(im, key)

# Rumpun rumput mengikuti warna ground tiap map.
static func tuft(base: Color) -> ImageTexture:
	var key := "tuft" + base.to_html()
	if cache.has(key):
		return cache[key]
	var im := blank(24, 16)
	var blades := [[5, 7, -2], [9, 3, -1], [12, 6, 0], [15, 2, 1], [19, 8, 2]]
	for b: Array in blades:
		for y in range(b[1], 15):
			var x: int = b[0] + int(b[2] * (14 - y) / 8.0)
			im.set_pixel(x, y, base.lightened(0.22) if y < 9 else base.darkened(0.12))
			im.set_pixel(x + 1, y, base.darkened(0.3))
	cache[key] = ImageTexture.create_from_image(im)
	return cache[key]

# --- Tekstur ground: ubin 8x8 unit yang menyambung di semua sisi. ---
const SIZE := 384

static func dab(im: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	for j in h:
		for i in w:
			im.set_pixel(posmod(x + i, SIZE), posmod(y + j, SIZE), c)

static func stone(im: Image, x: int, y: int, rx: int, ry: int, c: Color) -> void:
	for j in range(-ry - 1, ry + 2):
		for i in range(-rx - 1, rx + 2):
			var d := Vector2(float(i) / rx, float(j) / ry).length()
			if d > 1.25:
				continue
			var col := c.darkened(0.2) if d > 1.0 else c
			if d > 1.0 and i + j < 0:
				col = c.lightened(0.12)
			im.set_pixel(posmod(x + i, SIZE), posmod(y + j, SIZE), col)

static func ground(base: Color, road: bool) -> ImageTexture:
	var key := ("road" if road else "ground") + base.to_html()
	if cache.has(key):
		return cache[key]
	var rng := RandomNumberGenerator.new()
	rng.seed = 7 if road else 3
	var im := blank(SIZE, SIZE)
	im.fill(base)
	for i in 2600: # butiran halus
		var c := base.darkened(0.07) if i % 2 == 0 else base.lightened(0.07)
		dab(im, rng.randi() % SIZE, rng.randi() % SIZE, rng.randi_range(2, 4), 2, c)
	if road:
		for i in 150:
			var r := rng.randi_range(3, 10)
			stone(im, rng.randi() % SIZE, rng.randi() % SIZE, r, maxi(2, r * 2 / 3), base.lightened(rng.randf_range(0.02, 0.16)))
	else:
		for i in 240: # helai rumput berbentuk V
			var x := rng.randi() % SIZE
			var y := rng.randi() % SIZE
			var c := base.darkened(0.22) if i % 3 else base.lightened(0.2)
			for k in 3:
				dab(im, x - 2 - k, y - k * 2, 2, 2, c)
				dab(im, x + 2 + k, y - k * 2, 2, 2, c)
			dab(im, x, y - 2, 2, 5, c)
	im.generate_mipmaps()
	cache[key] = ImageTexture.create_from_image(im)
	return cache[key]
