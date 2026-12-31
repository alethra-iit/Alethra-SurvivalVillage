extends RefCounted
# Pagar kayu runcing hiasan di batas desa (Tahap 4A). Bukan bangunan: tidak masuk save,
# tidak bisa diserang atau dipindah. Berdiri GAP px di luar area bangun, ikut melebar saat
# level desa naik. Tengah tiap sisi (jalan) dan keempat sudut selalu terbuka. Petak yang
# tertimpa bangunan, sumber daya, atau bibit disembunyikan, jadi aturan membangun tetap.
# Tahap 4B: celah tiap sisi diapit gerbang desa (petak pertama tembok batu, dua pilar, daun
# pintu terbuka). Pintunya selalu terbuka; yang padat hanya tembok, pilar, dan daunnya.
const Solid = preload("res://scripts/world/solid.gd")
const Areas = preload("res://scripts/areas/areas.gd")
const Lots = preload("res://scripts/world/lots.gd")
const Village = preload("res://scripts/village_system.gd")

const GAP := 60.0      # jarak garis pagar di luar area bangun
const ROAD := 120.0    # pusat petak pertama dari tengah sisi: celah jalan 192 px
const CORNER := 72.0   # pusat petak terakhir paling jauh segini dari sudut
const HALF := 10.0     # setengah tebal alas, sama dengan tembok kayu
const STONE_HALF := 12.0
const POST_ACROSS := 90.0  # pusat pilar dari tengah sisi mendatar; jalan berkelok sampai ±63 px
const POST_ALONG := 90.0   # idem untuk sisi tegak
const POST := Rect2(-16, -10, 32, 20)  # alas pilar

static func line() -> float:
	return Village.build_half() + GAP

# Semua petak: {at, vertical, start, finish}. start/finish = ujung deret.
# Petak "stone" = tembok batu pengapit gerbang. Pilar dan daun pintu punya "gate" (sel di
# village_gate.png) dan "box" (alas relatif terhadap "at"); daun juga punya "post".
static func pieces() -> Array:
	var h := line()
	var count := int((h - CORNER - ROAD) / 48.0) + 1
	var out := []
	for side in [-1.0, 1.0]:
		for way in [-1.0, 1.0]:
			for i in count:
				var t: float = way * (ROAD + 48.0 * i)
				var low: bool = (way > 0 and i == 0) or (way < 0 and i == count - 1)
				var high: bool = (way > 0 and i == count - 1) or (way < 0 and i == 0)
				out.append({"at":Vector2(t, side * h), "vertical":false, "start":low, "finish":high, "stone":i == 0})
				out.append({"at":Vector2(side * h, t), "vertical":true, "start":low, "finish":high, "stone":i == 0})
	return out + _gates(h)

static func _gates(h: float) -> Array:
	var out := []
	for side in [-1.0, 1.0]:
		for way in [-1.0, 1.0]:
			# Sisi atas/bawah: daun terbuka serong, di sisi pilar yang menghadap bukaan.
			var post := {"at":Vector2(way * POST_ACROSS, side * h), "vertical":false, "gate":0, "box":POST}
			out.append(post)
			out.append({"at":post.at, "vertical":false, "gate":1 if way < 0 else 2, "post":post,
				"box":Rect2(12 if way < 0 else -30, 8, 18, 18)})
			# Sisi kiri/kanan: daun tampak depan, menjorok ke luar desa.
			post = {"at":Vector2(side * h, way * POST_ALONG), "vertical":true, "gate":0, "box":POST}
			out.append(post)
			out.append({"at":post.at, "vertical":true, "gate":3 if side > 0 else 4, "post":post,
				"box":Rect2(16 if side > 0 else -40, -2, 24, 8)})
	return out

static func rect(piece: Dictionary) -> Rect2:
	if piece.has("box"): return Rect2(piece.at + piece.box.position, piece.box.size)
	var thick := STONE_HALF if piece.stone else HALF
	var half := Vector2(thick, 24.0) if piece.vertical else Vector2(24.0, thick)
	return Rect2(piece.at - half, half * 2)

# false bila ada benda (atau bibit) di petak ini.
static func shown(piece: Dictionary) -> bool:
	if piece.has("post") and not shown(piece.post): return false  # daun ikut pilarnya
	var area := rect(piece).grow(8)
	for list in [Game.s.things, Game.s.depleted]:
		for t in list:
			var at := Vector2(t.x, t.y)
			if absf(at.x - piece.at.x) > 200.0 or absf(at.y - piece.at.y) > 200.0: continue
			var taken: Rect2
			if Lots.big(t.k): taken = Lots.art(at, t.k).merge(Lots.lot(at, t.k))
			elif Game.resources.has(t.k):
				var foot: Rect2 = Solid.FOOT.get(t.k, Solid.DEFAULT)
				taken = Rect2(foot.position + at, foot.size)
			else: taken = Rect2(at - Vector2(24, 24), Vector2(48, 48))
			if taken.intersects(area): return false
	return true

# Petak yang sedang berdiri. Hanya ada di Desa.
static func standing() -> Array:
	if Areas.away(): return []
	return pieces().filter(shown)

# Petak berdiri yang menyentuh "area".
static func touching(area: Rect2) -> Array:
	if Areas.away(): return []
	# Tolak cepat: dipanggil tiap frame oleh pemain dan monster.
	var h := line()
	var far := area.position.abs().max(area.end.abs())
	if maxf(far.x, far.y) < h - 32.0: return []  # daun pintu menjorok paling jauh 26 px
	return pieces().filter(func(p): return rect(p).intersects(area) and shown(p))

static func hits(area: Rect2) -> bool:
	return not touching(area).is_empty()

# Menabrak petak yang belum ditempati di "here" (yang telanjur di dalam bisa keluar).
static func bumps(here: Rect2, there: Rect2) -> bool:
	return touching(there).any(func(p): return not rect(p).intersects(here))
