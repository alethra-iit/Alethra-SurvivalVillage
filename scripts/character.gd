class_name Character
# Karakter 2D: 8 arah digambar sendiri-sendiri (tanpa cermin), cahaya selalu dari kiri atas.
# Arah: 0 bawah, 1 kanan-bawah, 2 kanan, 3 kanan-atas, 4 atas, 5 kiri-atas, 6 kiri, 7 kiri-bawah.
const IDLE_FRAMES := 4
const WALK_FRAMES := 12
const STRIDE := 11.0 # jarak kaki ke depan/belakang dari pinggul
const STEP_LIFT := 4.0 # tinggi kaki saat diayun ke depan
# Lari (mengikuti GIF acuan): 12 frame. Urutan kaki: mendarat di depan, menapak
# mundur, lalu dilipat ke atas dan diayun ke depan. x = depan, y = tinggi telapak.
const RUN_REACH := 1.35 # pengali jangkauan langkah lari
const RUN_FOOT: Array[Vector2] = [Vector2(11, 1), Vector2(7, 0), Vector2(2, 0), Vector2(-3, 0), Vector2(-8, 0), Vector2(-10, 1),
	Vector2(-8, 6), Vector2(-6, 8), Vector2(-3, 11), Vector2(5, 9), Vector2(9, 8), Vector2(11, 5)]
const RUN_BOB: Array[int] = [0, 2, 1, -2, -4, -2] # per langkah; + = badan naik
# Lama satu siklus (dua langkah) pemain pada kecepatan penuh, dalam detik.
const WALK_TIME := 0.83 # sama dengan tempo Pak Darma
const RUN_TIME := 0.56
# Jarak tempuh kaki per siklus (satuan dunia), dipakai NPC yang berjalan pelan.
const WALK_CYCLE := STRIDE * 4.0 / Billboard.PPU
const CHOP_FRAMES := 5
# Koordinat karakter: Vector3(depan, kanan karakter, tinggi) dalam piksel.
# Per frame tebasan: posisi tangan kanan dan arah gagang. Urutan: siap, angkat, puncak, ayun, kena.
const CHOP_HAND := [Vector3(8, 4, 24), Vector3(2, 8, 32), Vector3(-2, 8, 40), Vector3(10, 5, 30), Vector3(12, 0, 21)]
const CHOP_AIM := [Vector3(0.5, 0.2, 0.84), Vector3(-0.3, 0.3, 0.9), Vector3(-0.8, 0.3, 0.5), Vector3(0.75, 0.15, 0.65), Vector3(0.95, -0.25, -0.15)]
const CARRY_HAND := Vector3(5, 10, 24)
const CARRY_AIM := Vector3(-0.5, 0.42, 0.76) # bersandar ke belakang-luar bahu kanan
# Cangkul: kedua tangan, mata menyentuh tanah di depan. Gembor: tangan kanan.
const HOE_HAND := [Vector3(8, 4, 24), Vector3(3, 7, 31), Vector3(0, 7, 38), Vector3(10, 4, 30), Vector3(9, 1, 22)]
const HOE_AIM := [Vector3(0.6, 0.1, 0.7), Vector3(-0.1, 0.2, 0.95), Vector3(-0.6, 0.2, 0.7), Vector3(0.85, 0.1, 0.4), Vector3(0.63, 0, -0.78)]
const CAN_HAND := [Vector3(7, 9, 24), Vector3(10, 7, 27), Vector3(12, 5, 27), Vector3(12, 5, 26), Vector3(9, 8, 24)]
const CAN_TILT: Array[float] = [0.0, 0.3, 0.7, 0.7, 0.1]
static var cache := {}
# Tampilan NPC: warna baju. Kosong = pemain (tidak berubah).
const SHIRT := {"": ["7d2c28", "a93e32", "cf5a42"], "darma": ["2f4a5e", "40677f", "5b8aa0"]}

static func sector(v: Vector2) -> int:
	return posmod(roundi(atan2(v.x, v.y) / (PI / 4.0)), 8)

# tool: "" (kosong), "carry" (bawa kapak), "chop", "hoe", atau "water".
static func get_tex(dir: int, frame: int, walking: bool, tool := "", look := "", running := false) -> ImageTexture:
	var key := "%d_%d_%s_%s_%s_%s" % [dir, frame, walking, tool, look, running]
	if not cache.has(key):
		cache[key] = ImageTexture.create_from_image(draw(dir, frame, walking, tool, look, running))
	return cache[key]

static func prewarm() -> void:
	for d in 8:
		for i in IDLE_FRAMES:
			get_tex(d, i, false)
		for i in WALK_FRAMES:
			get_tex(d, i, true)
		for i in IDLE_FRAMES:
			get_tex(d, i, false, "carry")
		for i in WALK_FRAMES:
			get_tex(d, i, true, "carry")
			get_tex(d, i, true, "", "", true)
			get_tex(d, i, true, "carry", "", true)
		for i in CHOP_FRAMES:
			get_tex(d, i, false, "chop")
			get_tex(d, i, false, "hoe")
			get_tex(d, i, false, "water")

static func draw(dir: int, frame: int, walking: bool, tool := "", look := "", running := false) -> Image:
	var shirt: Array = SHIRT[look]
	# Kanvas dengan kapak diperlebar ke samping dan atas; garis kaki tetap sama.
	var pad := Vector2i(16, 16) if tool != "" else Vector2i.ZERO
	var im := Image.create_empty(48 + pad.x * 2, 72 + pad.y, false, Image.FORMAT_RGBA8)
	var o := Vector2(pad)
	var a := dir * PI / 4.0
	var f := Vector2(sin(a), cos(a)) # x = kanan layar, y = mendekati kamera
	var side := Vector2(f.y, -f.x)
	var phase := TAU * frame / WALK_FRAMES
	# Badan terendah saat dua kaki menapak, tertinggi saat satu kaki melintas.
	var bob := (2 if frame % 6 in [2, 3, 4] else 0) if walking else (1 if tool in ["", "carry"] and (frame == 1 or frame == 2) else 0)
	if running:
		bob = RUN_BOB[frame % 6]
	var y := -bob if walking else bob # idle: napas turun
	var back := running and f.y < -0.9 # lari menjauhi kamera: digambar khusus
	var parts: Array = [] # [kedalaman, jenis, posisi]
	for s: float in [-1.0, 1.0]:
		var foot := side * s * 4.5
		var hand := side * s * 11.0
		var carried := not (tool == "" or (tool in ["carry", "water"] and s > 0.0))
		if walking:
			var u := fposmod(float(frame) / WALK_FRAMES + (0.0 if s > 0.0 else 0.5), 1.0)
			if back: # urutan kaki kiri/kanan mengikuti GIF tampak belakang
				u = fposmod(u + 0.5, 1.0)
			var at := RUN_FOOT[int(u * WALK_FRAMES + 0.5) % WALK_FRAMES] * Vector2(RUN_REACH, 1) if running else foot_path(u) # x = depan, y = tinggi
			parts.append([-10.0 + ground(f, Vector3(at.x * 0.3, -s * 4.0, 0)).y * 0.1, "back_leg" if back else "stride", Vector2.ZERO, s, at])
			if not carried:
				var depth := side.y * s * 6.0 + 0.5
				# Lengan berlawanan dengan kaki di sisi yang sama.
				var w := -cos(TAU * u) if running else -at.x
				if back: # tangan yang maju tertutup badan
					parts.append([-1.0 if w > 0.0 else 0.5, "back_arm", Vector2.ZERO, s, w])
				else:
					parts.append([depth, "pump" if running else "swing", Vector2.ZERO, s, w])
		else:
			parts.append([foot.y * 0.1, "leg", o + Vector2(24 + foot.x, 66 + foot.y * 0.35)])
			if not carried:
				parts.append([side.y * s * 6.0 + 0.5, "arm", o + Vector2(24 + hand.x, 47 + hand.y * 0.4 + y), s])
	parts.append([0.0, "body", o + Vector2(24, 40 + y)])
	if look == "": # ransel hanya milik pemain
		parts.append([-f.y * 4.0, "bag", o + Vector2(24 - f.x * 8.0, 38 + y - f.y * 2.0)])
	var axe_front: Array = []
	var two := tool == "chop" or tool == "hoe" # gagang dipegang dua tangan
	if tool != "":
		var hand: Vector3
		var u := Vector3(1, 0, 0)
		match tool:
			"carry":
				hand = CARRY_HAND
				u = CARRY_AIM.normalized()
			"chop":
				hand = CHOP_HAND[frame]
				u = CHOP_AIM[frame].normalized()
			"hoe":
				hand = HOE_HAND[frame]
				u = HOE_AIM[frame].normalized()
			"water":
				hand = CAN_HAND[frame]
		# Mata kapak tegak lurus gagang, menghadap arah tebasan.
		var b := Vector3(maxf(u.z, 0.25), 0, -u.x) # mata selalu ke depan, ikut arah tebasan
		b = (b - u * b.dot(u)).normalized()
		var base := o + Vector2(24, 66 + y)
		var held := [hand, u, b, f, base, tool, frame]
		var hands: Array = [[hand, -1.0]]
		if two:
			hands.append([hand + u * 5.0, 1.0])
		for g: Array in hands:
			var at: Vector3 = g[0]
			parts.append([ground(f, at).y * 0.5, "arm", project(base, f, at), g[1]])
		var depth := ground(f, hand + u * 15.0).y
		if depth > 1.0:
			axe_front = held
		else:
			parts.append([minf(depth, 0.0) * 0.5 - 0.1, "axe", Vector2.ZERO, held])
	parts.sort_custom(func(p, q): return p[0] < q[0])
	for p: Array in parts:
		var at: Vector2 = p[2]
		match p[1]:
			"leg":
				var hip := o + Vector2(24 + (at.x - o.x - 24) * 0.7, 48 + y)
				for i in 15:
					blob(im, hip.lerp(at, i / 14.0), 3.2, 3.2, ["2f3f5e", "425a80", "5674a0"])
				blob(im, at + Vector2(f.x * 2.0, 1.5 + f.y), 4.2, 3.0, ["3a2418", "5c3a24", "84562f"])
			"stride":
				walk_leg(im, o + Vector2(24, 66), f, p[3], p[4], bob)
			"swing":
				walk_arm(im, o + Vector2(24, 66 + y), f, p[3], p[4], shirt)
			"back_leg":
				back_leg(im, o + Vector2(24, 66), p[3], p[4].y, bob)
			"back_arm":
				back_arm(im, o + Vector2(24, 66 + y), p[3], p[4], shirt)
			"pump":
				run_arm(im, o + Vector2(24, 66 + y), f, p[3], p[4], shirt)
			"arm":
				var shoulder := o + Vector2(24 + (at.x - o.x - 24) * 0.7, 33 + y)
				if tool != "" and (two or p[3] < 0.0):
					shoulder = o + Vector2(24 + side.x * p[3] * 7.5, 33 + y + side.y * p[3] * 2.0)
				for i in 12:
					blob(im, shoulder.lerp(at, i / 12.0), 2.8, 2.8, shirt)
				hand_shape(im, at, f, 1 if at.x - o.x < 24 else -1)
			"axe":
				implement(im, p[3])
			"body":
				blob(im, at, 8.5, 10.5, shirt)
				if look == "darma" and f.y > -0.3: # celemek kulit tukang kayu
					apron(im, at + Vector2(f.x * 4.0, 0), maxf(f.y, 0.5))
				belt(im, at, f, look == "")
			"bag":
				if back: # lebih kecil dan naik, supaya pinggul dan kaki terlihat
					blob(im, at + Vector2(0, -3), 6.0, 7.0, ["4b3021", "7a4c2a", "a26c3a"])
					blob(im, at + Vector2(0, -6), 5.0, 3.0, ["5c3a24", "8d5f36", "bd8a4c"])
					continue
				blob(im, at, 6.0, 7.5, ["4b3021", "7a4c2a", "a26c3a"])
				blob(im, at + Vector2(0, -3), 5.0, 3.0, ["5c3a24", "8d5f36", "bd8a4c"])
	head(im, a, o + Vector2(24, 21 + y), not walking and frame == 3 and tool in ["", "carry"], look)
	if not axe_front.is_empty():
		implement(im, axe_front)
		var grip := project(axe_front[4], f, axe_front[0])
		hand_shape(im, grip, f, 1 if grip.x - o.x < 24 else -1)
		if two:
			hand_shape(im, project(axe_front[4], f, axe_front[0] + axe_front[1] * 5.0), f, 1)
	outline(im)
	return im

# Lintasan satu kaki selama satu siklus (u 0..1). Paruh pertama menapak dan
# terdorong ke belakang; paruh kedua terangkat dan diayun ke depan.
static func foot_path(u: float) -> Vector2:
	if u < 0.5:
		return Vector2(STRIDE * (1.0 - u * 4.0), 0.0)
	var w := (u - 0.5) * 2.0
	return Vector2(-STRIDE * cos(PI * w), sin(PI * w) * STEP_LIFT)

# Kaki dua ruas: lutut selalu menekuk ke depan.
const LEG := 11.0 # panjang paha dan betis
static func walk_leg(im: Image, base: Vector2, f: Vector2, s: float, at: Vector2, rise: int) -> void:
	var lat := -s * 4.0 # s > 0 = kaki kiri karakter
	var hip := Vector2(0, 18 + rise)
	var d := at - hip
	var half := minf(d.length() * 0.5, LEG)
	var knee := hip + d * 0.5 + Vector2(-d.y, d.x).normalized() * sqrt(LEG * LEG - half * half)
	# Dilihat dari samping, kaki yang jauh digelapkan agar kedua kaki terbaca.
	var far := ground(f, Vector3(0, lat, 0)).y < -2.0
	var jeans := ["26344f", "344869", "43608a"] if far else ["2f3f5e", "425a80", "5674a0"]
	var shoe := ["2e1c14", "4b3021", "6b452a"] if far else ["3a2418", "5c3a24", "84562f"]
	var h := project_walk(base, f, Vector3(hip.x, lat * 0.8, hip.y))
	var k := project_walk(base, f, Vector3(knee.x, lat, knee.y))
	var foot := project_walk(base, f, Vector3(at.x, lat, at.y))
	for i in 9:
		blob(im, h.lerp(k, i / 8.0), 3.4, 3.4, jeans)
	for i in 9:
		blob(im, k.lerp(foot, i / 8.0), 2.8, 2.8, jeans)
	blob(im, foot + Vector2(f.x * 2.0, 1.0 + f.y), 4.4, 3.0, shoe)

# Lengan dua ruas, berayun berlawanan dengan kaki di sisi yang sama.
static func walk_arm(im: Image, base: Vector2, f: Vector2, s: float, x: float, shirt: Array) -> void:
	var lat := -s
	var shoulder := project_walk(base, f, Vector3(0, lat * 7.5, 33))
	var elbow := project_walk(base, f, Vector3(x * 0.45 - 1.5, lat * 10.5, 26))
	var hand := project_walk(base, f, Vector3(x * 1.15, lat * 10.5, 21 + maxf(x, 0.0) * 0.4))
	for i in 8:
		blob(im, shoulder.lerp(elbow, i / 7.0), 2.9, 2.9, shirt)
	for i in 8:
		blob(im, elbow.lerp(hand, i / 7.0), 2.5, 2.5, shirt)
	hand_shape(im, hand, f, 1 if hand.x < base.x else -1)

# Lengan lari: siku tetap menekuk. w = 1 tangan di depan dada, -1 di belakang pinggang.
static func run_arm(im: Image, base: Vector2, f: Vector2, s: float, w: float, shirt: Array) -> void:
	var lat := -s
	var k := (w + 1.0) * 0.5
	var shoulder := project_walk(base, f, Vector3(0, lat * 7.5, 33))
	var elbow := project_walk(base, f, Vector3(-8, lat * 11.0, 28).lerp(Vector3(3, lat * 10.5, 25), k))
	var hand := project_walk(base, f, Vector3(-4, lat * 10.5, 21).lerp(Vector3(12, lat * 7.0, 31), k))
	for i in 8:
		blob(im, shoulder.lerp(elbow, i / 7.0), 2.9, 2.9, shirt)
	for i in 8:
		blob(im, elbow.lerp(hand, i / 7.0), 2.5, 2.5, shirt)
	hand_shape(im, hand, f, 1 if hand.x < base.x else -1)

# Lari tampak belakang: kaki lurus dan rapat, yang diayun cukup terangkat.
static func back_leg(im: Image, base: Vector2, s: float, height: float, rise: int) -> void:
	var lat := -s * 4.0
	var hip := base + Vector2(lat * 0.9, -18 - rise)
	var foot := base + Vector2(lat, -height * 0.65)
	for i in 15:
		blob(im, hip.lerp(foot, i / 14.0), 3.2, 3.2, ["2f3f5e", "425a80", "5674a0"])
	blob(im, foot + Vector2(0, 0.5), 3.6, 3.0, ["3a2418", "5c3a24", "84562f"])

# Lengan di sisi badan; tangan hanya terlihat saat berayun ke belakang.
static func back_arm(im: Image, base: Vector2, s: float, w: float, shirt: Array) -> void:
	var k := (w + 1.0) * 0.5
	var shoulder := base + Vector2(-s * 7.5, -33)
	var elbow := base + Vector2(-s * 10.5, -26.0 - k * 2.0)
	var hand := base + Vector2(-s * lerpf(10.5, 8.0, k), lerpf(-20.0, -28.0, k))
	for i in 8:
		blob(im, shoulder.lerp(elbow, i / 7.0), 2.9, 2.9, shirt)
	for i in 8:
		blob(im, elbow.lerp(hand, i / 7.0), 2.5, 2.5, shirt)
	if w <= 0.0:
		hand_shape(im, hand, Vector2(0, -1), 1 if hand.x < base.x else -1)

static func project_walk(base: Vector2, f: Vector2, p: Vector3) -> Vector2:
	var g := ground(f, p)
	return base + Vector2(g.x, g.y * 0.25 - p.z)

# Telapak memanjang: pergelangan, ibu jari di sisi dalam, ujung jari mengecil.
# Posisi di lantai (x layar, y mendekati kamera). Kanan karakter = (-f.y, f.x).
static func ground(f: Vector2, p: Vector3) -> Vector2:
	return f * p.x + Vector2(-f.y, f.x) * p.y

# Satu proyeksi untuk semua arah: pemendekan gagang dan mata muncul sendiri.
static func project(base: Vector2, f: Vector2, p: Vector3) -> Vector2:
	var g := ground(f, p)
	return base + Vector2(g.x, g.y * 0.5 - p.z)

static func implement(im: Image, held: Array) -> void:
	match held[5]:
		"hoe":
			hoe(im, held)
		"water":
			can(im, held)
		_:
			axe(im, held)

static func hoe(im: Image, held: Array) -> void:
	var hand: Vector3 = held[0]
	var u: Vector3 = held[1]
	var f: Vector2 = held[3]
	var base: Vector2 = held[4]
	for i in range(-5, 20):
		blob(im, project(base, f, hand + u * i), 1.6, 1.6, ["5c3a24", "8d5f36", "bd8a4c"])
	var down := Vector3(u.z, 0, -u.x).normalized() # bilah tegak lurus gagang
	for k in 8:
		for w in range(-5, 6):
			var p := project(base, f, hand + u * 20.0 + down * k + Vector3(0, w * 0.8, 0))
			for dy in 2:
				put(im, int(round(p.x)), int(round(p.y)) + dy, "ddd5bc" if k > 5 else ("a39a86" if w < 2 else "7d7566"))

static func can(im: Image, held: Array) -> void:
	var hand: Vector3 = held[0]
	var f: Vector2 = held[3]
	var base: Vector2 = held[4]
	var tilt: float = CAN_TILT[held[6]]
	var body := hand + Vector3(3, 0, -4)
	var tip := body + Vector3(11, 0, 5 - tilt * 10.0)
	for i in 9:
		blob(im, project(base, f, body.lerp(tip, i / 8.0)), 1.6, 1.6, ["3a5a78", "4d759c", "6f9cc0"])
	blob(im, project(base, f, body), 5.5, 5.0, ["3a5a78", "4d759c", "6f9cc0"])
	blob(im, project(base, f, tip), 2.2, 2.2, ["4d759c", "6f9cc0", "9fd0d8"])
	if tilt > 0.5: # tetes air jatuh ke tanah
		for i in 14:
			var k: float = fposmod(i / 14.0 + held[6] * 0.5, 1.0)
			var d := tip + Vector3(2.0 + k * 7.0, (i % 3 - 1) * 2.5 * k, -k * k * (tip.z - 2.0))
			var p := project(base, f, d)
			for dy in 3:
				put(im, int(round(p.x)), int(round(p.y)) + dy, "9fd0d8" if dy else "eef6f4")

static func axe(im: Image, held: Array) -> void:
	var hand: Vector3 = held[0]
	var u: Vector3 = held[1]
	var b: Vector3 = held[2]
	var f: Vector2 = held[3]
	var base: Vector2 = held[4]
	for i in range(-5, 19):
		blob(im, project(base, f, hand + u * i), 1.6, 1.6, ["5c3a24", "8d5f36", "bd8a4c"])
	for i in range(0, 15):
		var k := i * 0.5
		var half := 1.5 + k * k / 12.0
		for j in range(-11, 12):
			var t := j * 0.5
			if absf(t) > half:
				continue
			var c := "ddd5bc" if k > 5.0 else ("a39a86" if t > -1.0 else "7d7566")
			# Tebal searah samping: dari depan/belakang tidak jadi garis tipis.
			var thick := 2.2 * (1.0 - k / 9.0)
			for w: float in [-1.0, -0.5, 0.0, 0.5, 1.0]:
				var p := project(base, f, hand + u * (15.0 + t) + b * k + u.cross(b) * w * thick)
				put(im, int(round(p.x)), int(round(p.y)), c)
				put(im, int(round(p.x)), int(round(p.y)) + 1, c)

static func hand_shape(im: Image, at: Vector2, f: Vector2, inward: int) -> void:
	var x := int(round(at.x))
	var y := int(round(at.y)) - 1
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

static func head(im: Image, a: float, c: Vector2, blink: bool, look := "") -> void:
	var skin := ["b9774f", "e3a474", "f8c99a"]
	var hair := ["3f2418", "5f3620", "84502c"]
	if look == "darma": # beruban
		hair = ["6b6460", "928a82", "bab2a6"]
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
	if look == "darma": # kumis dan ikat kepala, tanpa topi
		if f.y > 0.3:
			for x in range(-3, 4):
				put(im, int(round(c.x + f.x * 5.0)) + x, cy + 5, "5a524e")
				if absi(x) > 1:
					put(im, int(round(c.x + f.x * 5.0)) + x, cy + 6, "5a524e")
		blob(im, c + Vector2(0, -7), 8.5, 3.5, hair)
		for x in range(-8, 9):
			for j in 3:
				put(im, int(c.x) + x, cy - 6 + j, ["cf5a42", "a93e32", "7d2c28"][j])
		return
	# Topi jerami dengan pita merah.
	var straw := ["a8792c", "d6a63e", "f2cc62"]
	blob(im, c + Vector2(0, -6), 12.5, 3.8, straw)
	blob(im, c + Vector2(0, -9), 7.0, 5.0, straw)
	for x in range(-6, 7):
		put(im, int(c.x) + x, int(c.y) - 7, "a93e32")

# Sabuk: satu pita utuh; gesper hanya untuk pemain dan ikut bergeser searah hadap.
static func belt(im: Image, at: Vector2, f: Vector2, buckle: bool) -> void:
	var cx := int(at.x)
	var top := int(at.y) + 5
	for x in range(-7, 8):
		for j in 4:
			var edge := absi(x) > 5 or j == 3
			put(im, cx + x, top + j, "3a2418" if edge else ("6b452a" if j == 0 else "5c3a24"))
	if not buckle: # hanya pemain; bawah baju Pak Darma dibiarkan
		return
	for x in range(-5, 6): # pinggang celana menutup ujung baju di bawah sabuk
		for j in [4, 5]:
			put(im, cx + x, top + j, "344869" if absi(x) > 3 else "425a80")
	if f.y < 0.3:
		return
	var bx := cx + roundi(f.x * 5.0)
	var rows := ["fff0a0", "f8d86a", "e0b23c", "b08428"]
	for j in 4:
		for i in range(-1, 2):
			if not (absi(i) == 1 and (j == 0 or j == 3)):
				put(im, bx + i, top + j, rows[j])

# Celemek: penutup dada kecil dan bagian bawah yang melebar, dengan tali leher.
static func apron(im: Image, at: Vector2, k: float) -> void:
	for j in range(-6, 11):
		var half := roundi((3.0 if j < 0 else 5.5) * k)
		for i in range(-half, half + 1):
			var c := "a26c3a" if absi(i) < half else "7a4c2a"
			put(im, int(at.x) + i, int(at.y) + j, "5c3a24" if j == 0 or j == 10 else c)
	for j in range(-9, -6):
		for s: int in [-1, 1]:
			put(im, int(at.x) + s * roundi(3.0 * k), int(at.y) + j, "5c3a24")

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
