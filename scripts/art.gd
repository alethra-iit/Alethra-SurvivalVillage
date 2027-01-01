class_name Art
# Sprite dibuat lewat kode; ganti dengan PNG buatan sendiri kapan saja.
static var cache := {}

static func ell(im: Image, cx: float, cy: float, rx: float, ry: float, c: String) -> void:
	var col := Color(c)
	for y in range(maxi(0, int(cy - ry)), mini(im.get_height(), int(cy + ry) + 1)):
		for x in range(maxi(0, int(cx - rx)), mini(im.get_width(), int(cx + rx) + 1)):
			if pow((x - cx) / rx, 2) + pow((y - cy) / ry, 2) <= 1.0:
				im.set_pixel(x, y, col)

static func box(im: Image, x: int, y: int, w: int, ht: int, c: String) -> void:
	im.fill_rect(Rect2i(x, y, w, ht), Color(c))

static func tri(im: Image, cx: int, top: int, bottom: int, half: int, c: String) -> void:
	for y in range(top, bottom):
		var w := int(half * float(y - top) / (bottom - top))
		box(im, cx - w, y, w * 2 + 1, 1, c)

static func outline(im: Image) -> void:
	var src := im.duplicate() as Image
	for y in range(1, im.get_height() - 1):
		for x in range(1, im.get_width() - 1):
			if src.get_pixel(x, y).a > 0.0:
				continue
			for o: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if src.get_pixel(x + o.x, y + o.y).a > 0.0:
					im.set_pixel(x, y, Color("4a3040"))
					break

static func get_tex(kind: String, dir := 0, frame := 0) -> ImageTexture:
	var key := "%s%d%d" % [kind, dir, frame]
	if cache.has(key):
		return cache[key]
	var s: Vector2i = {"tree": Vector2i(112, 144), "pine": Vector2i(96, 144), "house": Vector2i(192, 176),
		"rock": Vector2i(56, 40), "grass": Vector2i(32, 24), "flower": Vector2i(24, 28),
		"sign": Vector2i(48, 56), "hero": Vector2i(48, 72)}[kind]
	var im := Image.create_empty(s.x, s.y, false, Image.FORMAT_RGBA8)
	match kind:
		"tree":
			box(im, 48, 88, 16, 54, "8a5a3b")
			ell(im, 56, 66, 50, 40, "3f8f4f")
			ell(im, 38, 48, 32, 30, "58ad55")
			ell(im, 72, 40, 34, 32, "68bd5a")
			ell(im, 54, 30, 26, 24, "86d063")
			for p: Vector2i in [Vector2i(30, 62), Vector2i(76, 55), Vector2i(58, 80)]:
				ell(im, p.x, p.y, 5, 5, "ff8a65")
		"pine":
			box(im, 41, 112, 14, 30, "7a5038")
			for i in 3:
				tri(im, 48, 4 + i * 30, 62 + i * 30, 28 + i * 9, "2f7566")
				tri(im, 48, 4 + i * 30, 22 + i * 30, 10 + i * 3, "eef8ff")
		"house":
			box(im, 30, 88, 132, 86, "ffe0ac")
			box(im, 132, 26, 18, 44, "a8665a")
			tri(im, 96, 6, 100, 92, "dd6454")
			box(im, 6, 98, 181, 8, "b84a48")
			box(im, 80, 126, 32, 48, "9a6240")
			ell(im, 105, 150, 3, 3, "ffd45c")
			for x in [40, 124]:
				box(im, x, 122, 28, 26, "8fd8e8")
				box(im, x + 13, 122, 3, 26, "9a6240")
				box(im, x - 3, 148, 34, 6, "ef7f9b")
		"rock":
			ell(im, 28, 26, 26, 13, "8f8fa3")
			ell(im, 24, 20, 17, 14, "aeadbf")
			ell(im, 20, 15, 8, 5, "d0cfdc")
		"grass":
			for i in 5:
				tri(im, 5 + i * 5, 3 + (i % 2) * 6, 23, 3, "5da848")
		"flower":
			box(im, 11, 12, 3, 15, "4d9440")
			for o: Vector2i in [Vector2i(-5, 0), Vector2i(5, 0), Vector2i(0, -5), Vector2i(0, 5)]:
				ell(im, 12 + o.x, 10 + o.y, 4, 4, "ff9ec4")
			ell(im, 12, 10, 3, 3, "ffe066")
		"sign":
			box(im, 21, 24, 7, 30, "8a5a3b")
			box(im, 5, 6, 39, 22, "d79c62")
			tri(im, 24, 10, 24, 9, "ffe6a8")
		"hero":
			var step: int = [0, 4, 0, -4][frame]
			var bob: int = absi(step) / 4
			box(im, 15, 55, 7, 14 + mini(step, 0), "5a4a78")
			box(im, 27, 55, 7, 14 - maxi(step, 0), "5a4a78")
			ell(im, 24, 48 - bob, 13, 14, "e9784f")
			ell(im, 11, 48 + step / 2, 4, 8, "ffcfa0")
			ell(im, 37, 48 - step / 2, 4, 8, "ffcfa0")
			# dir: 0 bawah, 1 serong bawah, 2 samping, 3 serong atas, 4 atas (sisi kiri = cermin)
			ell(im, 24, 24 - bob, 16, 16, "ffcfa0")
			ell(im, [24, 21, 19, 24, 24][dir], 18 - bob, 17, 12, "7a4332")
			if dir == 3:
				ell(im, 21, 24 - bob, 14, 15, "7a4332")
			elif dir == 4:
				ell(im, 24, 24 - bob, 16, 15, "7a4332")
			var eyes: Array = [[17, 31], [23, 35], [29, 37], [37], []][dir]
			for x: int in eyes:
				ell(im, x, 28 - bob, 2, 3, "3a2430")
			ell(im, 24, 11 - bob, 20, 5, "f4c95d")
			ell(im, 24, 7 - bob, 11, 6, "f4c95d")
	outline(im)
	cache[key] = ImageTexture.create_from_image(im)
	return cache[key]
