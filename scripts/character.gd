class_name Character
# Karakter 2D: 8 arah digambar sendiri-sendiri (tanpa cermin), cahaya selalu dari kiri atas.
# Arah: 0 bawah, 1 kanan-bawah, 2 kanan, 3 kanan-atas, 4 atas, 5 kiri-atas, 6 kiri, 7 kiri-bawah.
const IDLE_FRAMES := 4
const WALK_FRAMES := 6
static var cache := {}

static func sector(v: Vector2) -> int:
	return posmod(roundi(atan2(v.x, v.y) / (PI / 4.0)), 8)

static func get_tex(dir: int, frame: int, walking: bool) -> ImageTexture:
	var key := "%d_%d_%s" % [dir, frame, walking]
	if not cache.has(key):
		cache[key] = ImageTexture.create_from_image(draw(dir, frame, walking))
	return cache[key]

static func prewarm() -> void:
	for d in 8:
		for i in IDLE_FRAMES:
			get_tex(d, i, false)
		for i in WALK_FRAMES:
			get_tex(d, i, true)

static func draw(dir: int, frame: int, walking: bool) -> Image:
	var im := Image.create_empty(48, 72, false, Image.FORMAT_RGBA8)
	var a := dir * PI / 4.0
	var f := Vector2(sin(a), cos(a)) # x = kanan layar, y = mendekati kamera
	var side := Vector2(f.y, -f.x)
	var phase := TAU * frame / WALK_FRAMES
	var swing := sin(phase) if walking else 0.0
	var bob := int(round(absf(cos(phase)) * 2.0)) if walking else (1 if frame == 1 or frame == 2 else 0)
	var y := -bob if walking else bob # idle: napas turun
	var parts: Array = [] # [kedalaman, jenis, posisi]
	for s: float in [-1.0, 1.0]:
		var step := swing * s
		var foot := side * s * 4.5 + f * step * 7.0
		var lift := maxf(0.0, cos(phase) * s) * 4.0 if walking else 0.0
		parts.append([foot.y * 0.1, "leg", Vector2(24 + foot.x, 66 + foot.y * 0.35 - lift)])
		var hand := side * s * 11.0 - f * step * 6.0
		parts.append([side.y * s * 6.0 - f.y * step + 0.5, "arm", Vector2(24 + hand.x, 47 + hand.y * 0.4 + y)])
	parts.append([0.0, "body", Vector2(24, 40 + y)])
	parts.append([-f.y * 4.0, "bag", Vector2(24 - f.x * 8.0, 38 + y - f.y * 2.0)])
	parts.sort_custom(func(p, q): return p[0] < q[0])
	for p: Array in parts:
		var at: Vector2 = p[2]
		match p[1]:
			"leg":
				var hip := Vector2(24 + (at.x - 24) * 0.7, 48 + y)
				for i in 15:
					blob(im, hip.lerp(at, i / 14.0), 3.2, 3.2, ["2f3f5e", "425a80", "5674a0"])
				blob(im, at + Vector2(f.x * 2.0, 1.5 + f.y), 4.2, 3.0, ["3a2418", "5c3a24", "84562f"])
			"arm":
				var shoulder := Vector2(24 + (at.x - 24) * 0.7, 33 + y)
				for i in 12:
					blob(im, shoulder.lerp(at, i / 12.0), 2.8, 2.8, ["7d2c28", "a93e32", "cf5a42"])
				hand_shape(im, at, f)
			"body":
				blob(im, at, 8.5, 10.5, ["7d2c28", "a93e32", "cf5a42"])
				for x in range(-7, 8):
					put(im, int(at.x) + x, int(at.y) + 6, "5c3a24")
					put(im, int(at.x) + x, int(at.y) + 8, "3a2418")
				if f.y > 0.3:
					blob(im, at + Vector2(f.x * 6.0, 7.5), 2.0, 2.0, ["b08428", "e0b23c", "f8d86a"])
			"bag":
				blob(im, at, 6.0, 7.5, ["4b3021", "7a4c2a", "a26c3a"])
				blob(im, at + Vector2(0, -3), 5.0, 3.0, ["5c3a24", "8d5f36", "bd8a4c"])
	head(im, a, Vector2(24, 21 + y), not walking and frame == 3)
	outline(im)
	return im

# Telapak memanjang: pergelangan, ibu jari di sisi dalam, ujung jari mengecil.
static func hand_shape(im: Image, at: Vector2, f: Vector2) -> void:
	var x := int(round(at.x))
	var y := int(round(at.y)) - 1
	var inward := 1 if x < 24 else -1
	if absf(f.y) < 0.1: # tampak samping: ibu jari menghadap depan
		inward = int(signf(f.x))
	var rows := [[-1, 1], [-2, 1], [-2, 1], [-2, 1], [-1, 1], [-1, 0]]
	for j in rows.size():
		for i in range(rows[j][0], rows[j][1] + 1):
			var dx: int = i if inward > 0 else -i - 1
			put(im, x + dx, y + j, "f8c99a" if dx < 0 and j < 3 else ("b9774f" if dx > 0 or j > 3 else "e3a474"))
	var thumb := x + (2 if inward > 0 else -3)
	put(im, thumb, y + 1, "e3a474")
	put(im, thumb, y + 2, "b9774f")
	put(im, x - (1 if inward < 0 else 0), y + 4, "b9774f") # celah jari

static func head(im: Image, a: float, c: Vector2, blink: bool) -> void:
	var skin := ["b9774f", "e3a474", "f8c99a"]
	var hair := ["3f2418", "5f3620", "84502c"]
	var f := Vector2(sin(a), cos(a))
	var cx := int(c.x)
	var cy := int(c.y)
	# Leher: bagian atasnya teduh karena tertutup dagu.
	for py in range(cy + 5, cy + 11):
		for i in range(-3, 3):
			put(im, cx + i, py, skin[0] if py < cy + 9 or i > 0 else skin[1])
	# Bentuk kepala: tengkorak membulat, rahang mengecil ke dagu yang maju searah hadap.
	var jaw := [8.4, 7.7, 6.8, 5.6, 4.2, 2.6] # setengah lebar baris 3..8
	var fringe := [0, 1, 2, 0, 1, 0, 2, 1]
	for dy in range(-9, 9):
		var w: float = sqrt(81.0 - dy * dy) if dy < 3 else jaw[dy - 3]
		var mid := c.x + f.x * maxi(0, dy - 2) * 0.5
		for px in range(int(floor(mid - w)), int(ceil(mid + w)) + 1):
			var u := (px - mid) / maxf(w, 1.0)
			if absf(u) > 1.05:
				continue
			var facing := u * f.x + sqrt(maxf(0.0, 1.0 - u * u)) * f.y
			var lit := -u - dy / 9.0
			if facing > (0.1 if absf(f.y) < 0.1 else 0.4) and dy > -4 + fringe[posmod(px, 8)]:
				put(im, px, cy + dy, skin[2] if lit > 0.5 else (skin[0] if lit < -1.1 or dy == 8 else skin[1]))
			elif dy < 5 + posmod(px, 3): # tepi bawah rambut bergerigi
				var strand := posmod(px * 2 + dy, 7) == 0
				put(im, px, cy + dy, hair[2] if lit > 0.6 and not strand else (hair[0] if lit < -0.5 or strand else hair[1]))
	# Telinga.
	for s: float in [-PI / 2, PI / 2]:
		var e := a + s
		if cos(e) > -0.3:
			var ex := int(round(c.x + sin(e) * 8.6 - f.x * 1.5))
			for j in range(0, 4):
				put(im, ex, cy + j, skin[1])
				put(im, ex + (1 if sin(e) > 0 else -1), cy + j, skin[1] if j in [1, 2] else skin[0])
			put(im, ex, cy + 2, skin[0])
	for s: float in [-0.46, 0.46]:
		var e := a + s
		if cos(e) > 0.25:
			var x := int(round(c.x + sin(e) * 7.5))
			for j in ([1] if blink else [0, 1, 2]):
				put(im, x, int(c.y) + 1 + j, "2e1c20")
			if not blink:
				put(im, x, int(c.y) + 1, "6a4a50")
	# Topi jerami dengan pita merah.
	var straw := ["a8792c", "d6a63e", "f2cc62"]
	blob(im, c + Vector2(0, -6), 12.5, 3.8, straw)
	blob(im, c + Vector2(0, -9), 7.0, 5.0, straw)
	for x in range(-6, 7):
		put(im, int(c.x) + x, int(c.y) - 7, "a93e32")

static func put(im: Image, x: int, y: int, c: String) -> void:
	if x >= 0 and y >= 0 and x < im.get_width() and y < im.get_height():
		im.set_pixel(x, y, Color(c))

static func blob(im: Image, c: Vector2, rx: float, ry: float, pal: Array) -> void:
	for y in range(int(c.y - ry), int(c.y + ry) + 2):
		for x in range(int(c.x - rx), int(c.x + rx) + 2):
			var n := Vector2((x - c.x) / rx, (y - c.y) / ry)
			if n.length_squared() <= 1.0:
				var lit := -n.x - n.y
				put(im, x, y, pal[2] if lit > 0.6 else (pal[0] if lit < -0.6 else pal[1]))

static func outline(im: Image) -> void:
	var src := im.duplicate() as Image
	for y in im.get_height():
		for x in im.get_width():
			if src.get_pixel(x, y).a > 0.0:
				continue
			for o: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var q := Vector2i(x, y) + o
				if q.x >= 0 and q.y >= 0 and q.x < im.get_width() and q.y < im.get_height() and src.get_pixelv(q).a > 0.0:
					im.set_pixel(x, y, Color("3a2420"))
					break
