class_name Art
# Bangunan, pagar, dan properti desa. Semua dibuat lewat kode (aset sendiri), 48 piksel = 1 unit.
static var cache := {}

const WOOD := ["3f2718", "5c3a24", "8d5f36", "bd8a4c", "dcae6a"]
const STONE := ["5a5348", "7d7566", "a39a86", "c4bba2", "ddd5bc"]
const PLASTER := ["9c7f55", "c2a673", "e2cb97", "f1dfb0", "fbeec8"]
const TILE := ["6e2a1e", "953a26", "b8502f", "d46c3c", "e98f52"]
const STRAW := ["7a5420", "a8792c", "cd9c38", "e8bd4e", "f7da7a"]

# kind: [ukuran sprite, collision (lebar, dalam, geser z), radius bayangan]
const KINDS := {
	"house_tile": [Vector2i(192, 184), Vector3(3.2, 1.4, -0.6), 2.0],
	"house_thatch": [Vector2i(192, 184), Vector3(3.2, 1.4, -0.6), 2.0],
	"house_plank": [Vector2i(192, 184), Vector3(3.2, 1.4, -0.6), 2.0],
	"storehouse": [Vector2i(160, 150), Vector3(2.8, 1.3, -0.55), 1.7],
	"windmill": [Vector2i(160, 208), Vector3(1.8, 1.0, -0.3), 1.3],
	"stall": [Vector2i(120, 112), Vector3(2.2, 0.8, -0.2), 1.3],
	"well": [Vector2i(96, 104), Vector3(1.8, 0.8, -0.1), 0.8],
	"fence_h": [Vector2i(48, 48), Vector3(1.0, 0.3, 0.0), 0.3],
	"fence_v": [Vector2i(16, 66), Vector3(0.3, 1.0, 0.0), 0.0], # 0 = tanpa bayangan
	"crate": [Vector2i(44, 48), Vector3(0.8, 0.5, 0.0), 0.5],
	"barrel": [Vector2i(36, 48), Vector3(0.65, 0.5, 0.0), 0.4],
	"hay": [Vector2i(60, 48), Vector3(1.1, 0.6, 0.0), 0.65],
	"woodpile": [Vector2i(68, 44), Vector3(1.3, 0.5, 0.0), 0.7],
	"chest": [Vector2i(48, 44), Vector3(0.9, 0.5, 0.0), 0.5],
	"lamp": [Vector2i(28, 104), Vector3(0.25, 0.25, 0.0), 0.25],
	"banner": [Vector2i(44, 104), Vector3(0.3, 0.3, 0.0), 0.35],
	"sign": [Vector2i(48, 56), Vector3(0.35, 0.3, 0.0), 0.35],
	"rock": [Vector2i(56, 40), Vector3(1.0, 0.6, 0.0), 0.6],
	"flower": [Vector2i(24, 28), Vector3.ZERO, 0.0],
	"stump": [Vector2i(32, 24), Vector3.ZERO, 0.0],
	"rubble": [Vector2i(44, 18), Vector3.ZERO, 0.0],
	"kayu": [Vector2i(32, 22), Vector3.ZERO, 0.0],
	"batu": [Vector2i(28, 22), Vector3.ZERO, 0.0],
	"wortel": [Vector2i(28, 30), Vector3.ZERO, 0.0],
	"pedang": [Vector2i(32, 32), Vector3.ZERO, 0.0],
	"beri": [Vector2i(28, 30), Vector3.ZERO, 0.0],
	"bibitberi": [Vector2i(28, 30), Vector3.ZERO, 0.0],
	"kapak": [Vector2i(32, 32), Vector3.ZERO, 0.0],
	"sekop": [Vector2i(32, 32), Vector3.ZERO, 0.0],
	"beliung": [Vector2i(32, 32), Vector3.ZERO, 0.0],
	"palu": [Vector2i(32, 32), Vector3.ZERO, 0.0],
	"cangkul": [Vector2i(32, 32), Vector3.ZERO, 0.0],
	"penyiram": [Vector2i(32, 32), Vector3.ZERO, 0.0],
}

static func rect(im: Image, x: int, y: int, w: int, h: int, c: String) -> void:
	im.fill_rect(Rect2i(x, y, w, h).intersection(Rect2i(Vector2i.ZERO, im.get_size())), Color(c))

# Balok kayu/batu: sisi kiri-atas terang, kanan-bawah gelap.
static func slab(im: Image, x: int, y: int, w: int, h: int, pal: Array) -> void:
	rect(im, x, y, w, h, pal[2])
	rect(im, x, y, w, 2, pal[3])
	rect(im, x, y, 2, h, pal[3])
	rect(im, x, y + h - 2, w, 2, pal[1])
	rect(im, x + w - 2, y, 2, h, pal[1])

static func oval(im: Image, cx: float, cy: float, rx: float, ry: float, pal: Array) -> void:
	Character.blob(im, Vector2(cx, cy), rx, ry, [pal[1], pal[2], pal[3]])

static func bricks(im: Image, x: int, y: int, w: int, h: int, pal: Array) -> void:
	rect(im, x, y, w, h, pal[1])
	for row in (h + 7) / 8:
		var off := (row % 2) * 7
		for col in range(-1, w / 14 + 1):
			var bx := maxi(x, x + col * 14 + off)
			var bw := mini(x + w, x + col * 14 + off + 13) - bx
			var bh := mini(7, h - row * 8)
			if bw > 2 and bh > 2:
				slab(im, bx, y + row * 8, bw, bh, pal)

# Atap trapesium: genteng, jerami, atau papan.
static func roof(im: Image, top: int, bottom: int, top_half: int, bot_half: int, style: String) -> void:
	var cx := im.get_width() / 2
	var pal: Array = {"tile": TILE, "thatch": STRAW, "plank": WOOD}[style]
	for y in range(top, bottom):
		var half := int(lerpf(top_half, bot_half, float(y - top) / (bottom - top)))
		for x in range(cx - half, cx + half):
			var t := 2
			var k := y - top
			match style:
				"tile":
					var u := posmod(x + (k / 10) * 6, 12)
					t = 3 if u < 5 else 2
					if k % 10 >= 8 - (1 if u in [0, 11] else 0):
						t = 1
				"thatch":
					var n := posmod(hash(Vector2i(x / 2, (k + posmod(x * 7, 11)) / 9)), 5)
					t = 1 + n % 3
					if (k + posmod(x / 3 * 5, 7)) % 22 > 18:
						t = 1
				"plank":
					t = 3 if (x / 11) % 2 == 0 else 2
					if x % 11 == 0 or k % 24 == 0:
						t = 1
			if x < cx - half * 0.55:
				t += 1
			elif x > cx + half * 0.55:
				t -= 1
			if x < cx - half + 3 or x >= cx + half - 3:
				t = 1
			im.set_pixel(x, y, Color(pal[clampi(t, 0, 4)]))
	slab(im, cx - top_half - 3, top - 5, top_half * 2 + 6, 9, pal)
	rect(im, cx - bot_half, bottom, bot_half * 2, 3, pal[0])

static func window(im: Image, x: int, y: int) -> void:
	slab(im, x - 3, y - 3, 30, 30, WOOD)
	rect(im, x, y, 24, 24, "2f4054")
	rect(im, x + 2, y + 2, 8, 8, "9fd0d8")
	rect(im, x + 2, y + 10, 4, 4, "6a9cb0")
	rect(im, x + 11, y, 2, 24, WOOD[2])
	rect(im, x, y + 11, 24, 2, WOOD[2])
	slab(im, x - 5, y + 25, 34, 9, WOOD)
	for i in 6:
		rect(im, x - 2 + i * 5, y + 22 + (i % 2) * 2, 4, 4, ["d8483c", "5f8a37", "f2cc62"][i % 3])

static func house(im: Image, style: String) -> void:
	# Cerobong di belakang atap.
	bricks(im, 134, 18, 20, 50, STONE)
	slab(im, 131, 14, 26, 8, STONE)
	# Dinding depan + sisi kanan (3/4) yang lebih gelap.
	var wall: Array = WOOD if style == "plank" else PLASTER
	rect(im, 24, 96, 132, 70, wall[2])
	rect(im, 156, 96, 14, 70, wall[0])
	if style == "plank":
		for x in range(24, 156, 11):
			rect(im, x, 96, 2, 70, WOOD[1])
			rect(im, x + 2, 96, 2, 70, WOOD[3])
	else:
		for i in 150:
			rect(im, 26 + posmod(hash(i), 126), 98 + posmod(hash(i * 31), 64), 3, 2, wall[1] if i % 2 else wall[3])
	bricks(im, 24, 166, 132, 16, STONE)
	rect(im, 156, 166, 14, 14, STONE[0])
	for x in [24, 66, 116, 150]:
		slab(im, x, 96, 7, 72, WOOD)
	slab(im, 24, 110, 132, 6, WOOD)
	rect(im, 24, 96, 146, 12, wall[0]) # bayangan teritis
	window(im, 37, 126)
	window(im, 122, 126)
	# Pintu lengkung.
	oval(im, 96, 132, 21, 16, WOOD)
	rect(im, 75, 132, 42, 48, WOOD[1])
	oval(im, 96, 134, 16, 12, ["", "3f2718", "5c3a24", "8d5f36"])
	rect(im, 80, 134, 32, 46, WOOD[2])
	for x in [87, 95, 103]:
		rect(im, x, 126, 2, 54, WOOD[1])
	rect(im, 80, 142, 32, 3, "3a3430")
	rect(im, 80, 166, 32, 3, "3a3430")
	rect(im, 104, 154, 4, 4, "f2cc62")
	slab(im, 72, 178, 48, 6, STONE)
	roof(im, 24, 100, 62, 92, style)
	if style != "plank": # jendela loteng
		slab(im, 82, 60, 28, 28, WOOD)
		rect(im, 87, 66, 18, 17, "2f4054")
		rect(im, 95, 66, 2, 17, WOOD[3])
		roof_cap(im, 96, 46, 62, 22, TILE if style == "tile" else STRAW)

static func storehouse(im: Image) -> void:
	rect(im, 20, 76, 112, 60, WOOD[2])
	rect(im, 132, 76, 12, 60, WOOD[0])
	for x in range(20, 132, 10):
		rect(im, x, 76, 2, 60, WOOD[1])
	bricks(im, 20, 134, 112, 12, STONE)
	rect(im, 132, 134, 12, 11, STONE[0])
	rect(im, 20, 76, 124, 10, WOOD[0])
	# Pintu ganda lebar berpalang silang.
	for x in [46, 77]:
		slab(im, x, 92, 29, 52, WOOD)
		for i in 23:
			rect(im, x + 3 + i, 97 + i * 2, 3, 3, WOOD[4])
			rect(im, x + 25 - i, 97 + i * 2, 3, 3, WOOD[4])
	for x in [20, 125]:
		slab(im, x, 76, 7, 60, WOOD)
	roof(im, 14, 82, 44, 78, "thatch")
	slab(im, 66, 46, 28, 22, WOOD)
	rect(im, 70, 50, 20, 14, "3f2718")

static func roof_cap(im: Image, cx: int, top: int, bottom: int, half: int, pal: Array) -> void:
	for y in range(top, bottom):
		var w := int(half * float(y - top + 2) / (bottom - top + 2))
		rect(im, cx - w, y, w, 1, pal[3])
		rect(im, cx, y, w, 1, pal[1])

static func windmill(im: Image) -> void:
	for y in range(80, 204):
		var half := int(lerpf(30, 48, (y - 80) / 124.0))
		rect(im, 80 - half, y, half * 2, 1, STONE[2])
		rect(im, 80 - half, y, half / 2, 1, STONE[3])
		rect(im, 80 + half / 2, y, half / 2, 1, STONE[1])
		if y % 12 == 0:
			rect(im, 80 - half, y, half * 2, 1, STONE[1])
	slab(im, 66, 166, 28, 38, WOOD)
	rect(im, 79, 168, 2, 36, WOOD[1])
	slab(im, 70, 126, 20, 20, WOOD)
	rect(im, 74, 130, 12, 12, "2f4054")
	roof_cap(im, 80, 30, 84, 40, TILE)
	rect(im, 40, 82, 80, 5, TILE[0])
	# Baling-baling diagonal: rangka kayu dan layar kain.
	var hub := Vector2(80, 76)
	for k in 4:
		var d := Vector2.from_angle(PI / 4 + k * PI / 2)
		var n := d.orthogonal()
		for r in range(16, 72):
			for w in range(0, 17):
				var p := hub + d * r + n * w
				var c: String = WOOD[2] if w < 3 or w > 14 or r % 11 < 2 else (PLASTER[4] if w < 9 else PLASTER[2])
				rect(im, int(p.x), int(p.y), 2, 2, c)
		for r in range(0, 72):
			var p := hub + d * r
			rect(im, int(p.x) - 1, int(p.y) - 1, 4, 4, WOOD[1])
	oval(im, 80, 76, 8, 8, WOOD)

static func stall(im: Image) -> void:
	rect(im, 14, 40, 92, 44, "4a2f20")
	for x in [10, 104]:
		slab(im, x, 30, 7, 80, WOOD)
	slab(im, 8, 70, 104, 10, WOOD)
	slab(im, 14, 80, 92, 28, WOOD)
	for x in range(28, 100, 16):
		rect(im, x, 82, 2, 24, WOOD[1])
	var goods := [["a93e32", "d8483c"], ["c77a20", "eea030"], ["4d7a30", "7aa83c"], ["7d4a86", "a86cb0"]]
	for i in 4:
		for j in 5:
			var x := 22 + i * 22 + (j % 3) * 6
			var y := 66 - (j / 3) * 6
			Character.blob(im, Vector2(x, y), 4.5, 4.5, [goods[i][0], goods[i][1], "f8d8a0"])
	for x in range(2, 118):
		var blue := (x / 14) % 2 == 0
		var drop := 40 + int(6 * absf(sin((x - 2) * PI / 14.0)))
		for y in range(8, drop):
			if y < 20 and (x < 2 + (20 - y) or x > 117 - (20 - y)):
				continue
			var c := ("6f9cc0" if y < 36 else "4d759c") if blue else ("f1dfb0" if y < 36 else "c2a673")
			rect(im, x, y, 1, 1, c)

# Sumur: badan batu bundar, bibir batu tebal, dua tiang, katrol, dan atap genteng.
static func well(im: Image) -> void:
	# Badan silinder: susunan batu melengkung, terang di kiri, gelap di kanan.
	for x in range(18, 78):
		var u := (x + 0.5 - 48.0) / 30.0
		var curve := sqrt(1.0 - u * u)
		var turn := asin(u) # sambungan merapat ke tepi agar terlihat bulat
		var tone := 3 if u < -0.45 else (2 if u < 0.4 else 1)
		for y in range(78, int(93.0 + 10.0 * curve) + 1):
			var k := y - 12 - int(9.0 * curve)
			var row := floori((k - 60) / 8.0)
			var joint := posmod(k - 60, 8) == 0 or posmod(int((turn + row * 0.22) * 40.0), 18) < 2
			var t := tone - 1 if joint else tone
			if y < 82 + int(9.0 * curve):
				t -= 1 # bayangan di bawah bibir
			rect(im, x, y, 1, 1, STONE[clampi(t, 0, 4)])
	# Bibir batu dan lubang berisi air.
	for y in range(65, 91):
		for x in range(15, 81):
			var p := Vector2(x + 0.5 - 48.0, y + 0.5 - 77.0)
			var outer := Vector2(p.x / 33.0, p.y / 12.0).length()
			if outer > 1.0:
				continue
			var inner := Vector2(p.x / 24.0, p.y / 7.5).length()
			var c: String = STONE[3]
			if inner <= 1.0:
				if Vector2(p.x / 24.0, (p.y - 4.0) / 7.5).length() > 1.0:
					c = STONE[0] if p.x > -8 else STONE[1] # dinding dalam belakang
				else:
					c = "2f5068" if p.x + p.y * 2.0 > -6.0 else "4a7890"
			elif posmod(int(atan2(p.y / 12.0, p.x / 33.0) * 30.0), 16) < 1:
				c = STONE[1]
			elif outer > 0.9:
				c = STONE[2] if p.y < 3.0 else STONE[1]
			elif inner < 1.12:
				c = STONE[2]
			elif p.x + p.y < -8.0:
				c = STONE[4]
			rect(im, x, y, 1, 1, c)
	# Dua tiang panjang di samping lingkaran, berdiri di tanah.
	for x in [6, 83]:
		slab(im, x, 30, 7, 63, WOOD)
		slab(im, x - 2, 91, 11, 5, STONE)
	# Poros katrol, engkol, gulungan tali, dan ember.
	slab(im, 11, 38, 74, 6, WOOD)
	slab(im, 41, 36, 14, 10, STRAW)
	for x in [44, 48, 52]:
		rect(im, x, 37, 1, 8, STRAW[1])
	rect(im, 90, 40, 4, 2, "3a3430")
	rect(im, 92, 40, 2, 9, "3a3430")
	rect(im, 47, 46, 2, 14, "d8c69a")
	for i in 5:
		rect(im, 42 + i, 62 - i, 1, 1, "3a3430")
		rect(im, 53 - i, 62 - i, 1, 1, "3a3430")
	slab(im, 41, 62, 14, 12, WOOD)
	rect(im, 41, 65, 14, 2, "4a4844")
	rect(im, 41, 70, 14, 2, "4a4844")
	# Atap genteng, sama gayanya dengan rumah.
	roof(im, 7, 30, 16, 46, "tile")

# Satu pancang pagar dengan ujung runcing.
static func stake(im: Image, x: int, top: int, bottom: int) -> void:
	slab(im, x, top + 5, 9, bottom - top - 5, WOOD)
	for i in 5:
		rect(im, x + 4 - i, top + i, i * 2 + 1, 1, WOOD[3] if i < 3 else WOOD[2])

static func prop(im: Image, kind: String) -> void:
	match kind:
		"fence_h":
			slab(im, 0, 22, 48, 5, WOOD)
			slab(im, 0, 35, 48, 5, WOOD)
			for i in 4:
				stake(im, 1 + i * 12, 8 + (i % 2) * 2, 47)
		"fence_v":
			# Satu petak (1 unit = 34 piksel di layar): tiga pancang utuh berjejer ke belakang.
			for foot in [0, 11, 22]: # turun dari yang paling belakang
				var body := Image.create_empty(16, 44, false, Image.FORMAT_RGBA8)
				stake(body, 3, 2, 43)
				var edged: Image = body.duplicate()
				Character.outline(edged)
				for y in 44:
					for x in 16:
						# Garis tepi di dalam hanya untuk memisahkan dari pancang di belakang.
						var p := Vector2i(x, y + foot)
						if body.get_pixel(x, y).a > 0.0 or (edged.get_pixel(x, y).a > 0.0 and im.get_pixelv(p).a > 0.0):
							im.set_pixelv(p, edged.get_pixel(x, y))
		"crate":
			slab(im, 3, 6, 38, 12, WOOD)
			slab(im, 3, 17, 38, 29, WOOD)
			for i in 23:
				rect(im, 7 + i * 30 / 23, 21 + i, 4, 2, WOOD[3])
			for x in [3, 36]:
				slab(im, x, 17, 5, 29, WOOD)
		"barrel":
			for y in range(8, 46):
				var half := 13 + int(4 * sin((y - 8) * PI / 38.0))
				rect(im, 18 - half, y, half * 2, 1, WOOD[2])
				rect(im, 18 - half, y, 7, 1, WOOD[3])
				rect(im, 18 + half - 7, y, 7, 1, WOOD[1])
				if y in [14, 15, 16, 37, 38, 39]:
					rect(im, 18 - half, y, half * 2, 1, "4a4844")
			for x in [11, 18, 25]:
				rect(im, x, 10, 1, 35, WOOD[1])
			oval(im, 18, 9, 13, 5, WOOD)
		"hay":
			# Bal jerami tampak depan: badan 3D, batang jerami, tepi acak, tali tipis.
			for y in range(10, 45):
				var inset := maxi(0, (22 - y) / 2) + (y * 7) % 3
				rect(im, 4 + inset, y, 52 - inset - maxi(0, (22 - y) / 2) - (y * 5) % 3, 1, STRAW[3] if y < 23 else "c0832c")
			# Batang jerami miring dan saling silang.
			for i in 300:
				var x := 7 + ((i * i * 131 + i * 7919) % 10007) % 43
				var y := 11 + ((i * i * 59 + i * 4271) % 9973) % 32
				var dy: int = [-1, 0, 1, 0, -1][i % 5]
				var c: String = [STRAW[4], STRAW[2], STRAW[4], STRAW[3]][i % 4]
				if y >= 23:
					c = [STRAW[3], STRAW[1], "e0a23a", STRAW[0]][i % 4]
				for k in 3 + i % 3:
					rect(im, x + k, y + dy * (k / 2), 1, 1, c)
			# Bayangan di bawah tepi depan dan di dasar.
			for x in range(7, 53):
				rect(im, x, 23 + (x * 3) % 2, 1, 1, STRAW[1])
				if x % 3 != 0:
					rect(im, x, 43, 1, 2, STRAW[0])
			# Ujung jerami mencuat keluar.
			for i in 9:
				rect(im, 2 + (i * 5) % 3, 22 + i * 5 / 2, 4, 1, STRAW[3 + i % 2])
				rect(im, 54, 23 + i * 5 / 2, 2 + (i * 7) % 4, 1, STRAW[2 + i % 2])
				rect(im, 14 + i * 4, 7 + i % 3, 1, 4, STRAW[3 + i % 2])
				rect(im, 8 + i * 5, 43, 1, 3 + i % 2, STRAW[2])
			# Dua tali tipis yang menjepit jerami.
			for x in [18, 40]:
				var lean := 1 if x < 30 else -1
				for y in range(10, 45):
					var at: int = x + lean * (maxi(0, 22 - y) / 4)
					rect(im, at, y, 2, 1, "7a4a24" if y < 23 else "4e2c16")
		"woodpile":
			for row in 3:
				for i in 4 - row:
					var x := 11 + i * 15 + row * 8
					var y := 35 - row * 12
					oval(im, x, y, 8, 7, WOOD)
					oval(im, x, y, 5, 4, ["", "bd8a4c", "dcae6a", "f1dfb0"])
					rect(im, x - 1, y - 1, 2, 2, WOOD[2])
		"chest":
			oval(im, 24, 18, 21, 12, WOOD)
			slab(im, 3, 18, 42, 24, WOOD)
			rect(im, 3, 20, 42, 3, "3a3430")
			for x in [8, 36]:
				slab(im, x, 8, 5, 34, STONE)
			slab(im, 20, 19, 9, 10, STRAW)
		"lamp":
			slab(im, 11, 24, 6, 76, WOOD)
			slab(im, 7, 96, 14, 7, STONE)
			rect(im, 5, 6, 18, 22, "3a3430")
			rect(im, 8, 10, 12, 15, "f7b83c")
			rect(im, 10, 12, 5, 9, "fff0a8")
			rect(im, 13, 10, 2, 15, "3a3430")
			roof_cap(im, 14, 0, 8, 13, TILE)
		"banner":
			slab(im, 5, 6, 5, 96, WOOD)
			slab(im, 2, 12, 40, 4, WOOD)
			for x in range(12, 40):
				var end := 66 - (9 - absi(x - 26) * 9 / 14)
				rect(im, x, 16, 1, end - 16, "cf4a38" if x < 20 else ("a93e32" if x < 33 else "7d2c28"))
			oval(im, 26, 36, 7, 7, STRAW)
			oval(im, 7, 6, 5, 5, STRAW)
		"sign":
			slab(im, 21, 24, 7, 30, WOOD)
			slab(im, 4, 6, 40, 23, WOOD)
			for y in [12, 20]:
				rect(im, 10, y, 28, 2, WOOD[1])
		"rock":
			oval(im, 28, 26, 26, 12, STONE)
			oval(im, 24, 19, 17, 14, STONE)
			oval(im, 19, 13, 8, 5, ["", "a39a86", "c4bba2", "ddd5bc"])
		"stump":
			slab(im, 8, 8, 17, 14, WOOD)
			rect(im, 5, 19, 23, 3, WOOD[1])
			oval(im, 16, 8, 8, 5, ["", "bd8a4c", "dcae6a", "f1dfb0"])
			rect(im, 15, 7, 3, 2, WOOD[2])
		"rubble":
			for s: Vector3i in [Vector3i(9, 11, 6), Vector3i(22, 13, 4), Vector3i(33, 10, 7)]:
				oval(im, s.x, s.y, s.z, s.z * 0.7, STONE)
		"kayu":
			slab(im, 3, 6, 22, 12, WOOD)
			oval(im, 24, 12, 5, 6, ["", "bd8a4c", "dcae6a", "f1dfb0"])
			rect(im, 23, 11, 2, 2, WOOD[2])
		"batu":
			oval(im, 14, 13, 11, 7, STONE)
			oval(im, 11, 9, 6, 5, STONE)
		"wortel":
			for i in 16:
				var half := 7 - i * 7 / 16
				rect(im, 14 - half, 11 + i, half * 2 + 1, 1, "e07a22")
				rect(im, 14 - half, 11 + i, 3, 1, "f8a63c")
			for x in [8, 13, 18]:
				rect(im, x, 2 if x == 13 else 4, 3, 10, "5f8a37")
		"pedang":
			for i in 17: # bilah miring ke kanan atas
				rect(im, 11 + i, 18 - i, 3, 3, "c4bba2")
				rect(im, 11 + i, 18 - i, 1, 2, "eef6f4")
				rect(im, 13 + i, 20 - i, 1, 1, "7d7566")
			for i in 9: # pelindung tangan, melintang
				rect(im, 6 + i, 15 + i, 3, 3, "e0b23c")
			for i in 6: # gagang
				rect(im, 8 - i, 21 + i, 3, 3, "8d5f36")
			oval(im, 4, 28, 3, 3, STRAW)
		"kapak", "sekop", "beliung", "palu", "cangkul", "penyiram":
			tool_icon(im, kind)
		"beri":
			rect(im, 13, 4, 2, 9, "416a30")
			oval(im, 19, 7, 5, 3, ["", "416a30", "5f8a37", "86a842"])
			for p: Vector2i in [Vector2i(9, 17), Vector2i(19, 17), Vector2i(14, 23)]:
				oval(im, p.x, p.y, 6, 6, ["", "953a26", "d8483c", "ee7a5c"])
		"bibitberi": # tanaman cabutan dengan gumpalan tanah di akarnya
			oval(im, 14, 22, 9, 6, ["", "3f2718", "5c3a24", "8d5f36"])
			rect(im, 13, 9, 2, 10, "5c3a24")
			for p: Vector2i in [Vector2i(9, 11), Vector2i(19, 12), Vector2i(14, 6)]:
				oval(im, p.x, p.y, 5, 4, ["", "416a30", "5f8a37", "86a842"])
		"flower":
			rect(im, 11, 12, 2, 15, "416a30")
			for o: Vector2i in [Vector2i(-5, 0), Vector2i(5, 0), Vector2i(0, -5), Vector2i(0, 5)]:
				oval(im, 12 + o.x, 11 + o.y, 4, 4, ["", "953a26", "d8483c", "ee7a5c"])
			oval(im, 12, 11, 3, 3, STRAW)

# Ikon alat 32x32: gagang miring ke kanan atas seperti pedang.
# u = jarak sepanjang gagang, v = menyamping (negatif = kiri atas).
static func tool_icon(im: Image, kind: String) -> void:
	if kind == "penyiram":
		rect(im, 9, 9, 11, 2, "7d7566") # pegangan atas
		rect(im, 8, 10, 2, 5, "7d7566")
		rect(im, 19, 10, 2, 5, "7d7566")
		rect(im, 7, 14, 15, 14, "4d759c") # badan
		rect(im, 7, 14, 15, 2, "9fd0d8")
		rect(im, 7, 16, 3, 12, "6f9cc0")
		rect(im, 18, 16, 4, 12, "3a5a78")
		for i in 8: # corong
			rect(im, 21 + i, 21 - i, 2, 3, "6f9cc0")
		rect(im, 27, 10, 4, 7, "9fd0d8")
	for y in (0 if kind == "penyiram" else 32):
		for x in 32:
			var u := ((x - 5) + (27 - y)) * 0.7071
			var v := ((x - 5) - (27 - y)) * 0.7071
			var c := ""
			if u >= 0.0 and u <= (18.0 if kind == "sekop" else 25.0) and absf(v) <= 1.6:
				c = WOOD[3] if v < 0.0 else WOOD[2]
			var metal := false
			match kind:
				"kapak": # satu mata, melebar ke arah tajam
					metal = v >= -9.0 and v <= 2.5 and absf(u - 22.0) <= 2.6 + maxf(0.0, -v - 2.0) * 0.55
				"sekop": # daun meruncing dan pegangan melintang
					metal = u >= 17.0 and u <= 31.0 and absf(v) <= minf(6.0, (31.0 - u) * 0.9)
					if absf(u - 0.5) <= 1.3 and absf(v) <= 4.5:
						c = WOOD[2]
				"beliung": # dua ujung runcing melengkung
					metal = absf(v) <= 12.0 and absf(u - 24.0 + v * v / 22.0) <= 2.6 - absf(v) * 0.14
				"cangkul": # leher tipis dan bilah tegak lurus gagang
					metal = (u >= 23.0 and u <= 26.0 and v >= -6.0 and v <= 1.6) or (u >= 18.0 and u <= 26.0 and v >= -10.0 and v <= -5.0)
				"palu": # kepala balok
					metal = u >= 20.0 and u <= 28.0 and v >= -9.0 and v <= 7.0
			if metal:
				c = STONE[2]
				if (kind == "kapak" and v < -6.5) or (kind == "sekop" and v < -1.0) or (kind == "beliung" and u > 24.0 - v * v / 22.0) or (kind == "palu" and u > 25.5) or (kind == "cangkul" and u > 24.0):
					c = STONE[4]
				elif (kind == "sekop" and v > 2.0) or (kind == "palu" and (u < 22.0 or absf(v + 1.0) > 6.0)):
					c = STONE[1]
			if c != "":
				im.set_pixel(x, y, Color(c))
	# Garis tepi gelap agar terbaca di latar slot.
	var solid := im.duplicate() as Image
	for y in 32:
		for x in 32:
			if solid.get_pixel(x, y).a > 0.0:
				continue
			for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var p := Vector2i(x, y) + d
				if p.x >= 0 and p.x < 32 and p.y >= 0 and p.y < 32 and solid.get_pixel(p.x, p.y).a > 0.0:
					im.set_pixel(x, y, Color(WOOD[0]))
					break

static func get_tex(kind: String, v := 0) -> ImageTexture:
	if kind in ["tree", "pine", "bush", "berrybush", "berryempty", "berrybare", "boxbush"]:
		return Nature.get_tex(kind, v)
	if cache.has(kind):
		return cache[kind]
	var s: Vector2i = KINDS[kind][0]
	var im := Image.create_empty(s.x, s.y, false, Image.FORMAT_RGBA8)
	if kind.begins_with("house_"):
		house(im, kind.trim_prefix("house_"))
	elif kind == "storehouse":
		storehouse(im)
	elif kind == "windmill":
		windmill(im)
	elif kind == "stall":
		stall(im)
	elif kind == "well":
		well(im)
	else:
		prop(im, kind)
	Character.outline(im)
	cache[kind] = ImageTexture.create_from_image(im)
	return cache[kind]
