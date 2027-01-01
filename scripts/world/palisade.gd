extends RefCounted
# Pagar kayu runcing hiasan di batas desa (Tahap 4A). Bukan bangunan: tidak masuk save,
# tidak bisa diserang atau dipindah. Berdiri GAP px di luar area bangun, ikut melebar saat
# level desa naik. Tengah tiap sisi (jalan) dan keempat sudut selalu terbuka. Bangunan tidak
# boleh diletakkan di atas petak; petak hanya disembunyikan bila alasnya sudah tertimpa
# (save lama, pagar melebar, sumber daya, atau bibit).
# Tahap 4B: celah tiap sisi diapit gerbang desa (petak pertama tembok batu, dua pilar, daun
# pintu terbuka). Pintunya selalu terbuka; yang padat hanya tembok, pilar, dan daunnya.
const Solid = preload("res://scripts/world/solid.gd")
const Areas = preload("res://scripts/areas/areas.gd")
const Lots = preload("res://scripts/world/lots.gd")
const Village = preload("res://scripts/village_system.gd")

const GAP := 60.0      # jarak garis pagar di luar area bangun
const ROAD := 96.0     # pusat petak pertama: pas menempel di ujung gapura (gapura.gd)
const CORNER := 72.0   # pusat petak terakhir paling jauh segini dari sudut
const HALF := 10.0     # setengah tebal alas, sama dengan tembok kayu
const STONE_HALF := 12.0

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
	return out

static func rect(piece: Dictionary) -> Rect2:
	var thick := STONE_HALF if piece.stone else HALF
	var half := Vector2(thick, 24.0) if piece.vertical else Vector2(24.0, thick)
	return Rect2(piece.at - half, half * 2)

# Apakah benda "t" memakai tanah petak ini?
static func _on(piece: Dictionary, t: Dictionary) -> bool:
	if absf(t.x - piece.at.x) > 200.0 or absf(t.y - piece.at.y) > 200.0: return false
	return Lots.ground(t).intersects(rect(piece).grow(-1 if t.k == "gapura" else 2))

# false bila ada benda (atau bibit) di petak ini.
static func shown(piece: Dictionary) -> bool:
	for list in [Game.s.things, Game.s.depleted]:
		if list.any(func(t): return _on(piece, t)): return false
	return true

# Bangunan "t" yang mau diletakkan akan menghilangkan petak yang sedang berdiri.
static func blocks_build(t: Dictionary) -> bool:
	return standing().any(func(p): return _on(p, t))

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
