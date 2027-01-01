extends RefCounted
# Lahan bangunan besar (Rumah, Barak, Stasiun kerja, Kandang, Menara, Gudang): mencegah tumpang tindih dan menata ulang save lama.
const Gapura = preload("res://scripts/world/gapura.gd")
const Solid = preload("res://scripts/world/solid.gd")
const Village = preload("res://scripts/village_system.gd")
const Areas = preload("res://scripts/areas/areas.gd")

static func lot(at: Vector2, k := "house") -> Rect2:
	var f: Rect2 = Solid.FOOT[k]
	return Rect2(f.position + at, f.size).grow(6)

static func art(at: Vector2, k := "house") -> Rect2:
	var a: Rect2 = Solid.BIG_ART[k]
	return Rect2(a.position + at, a.size)

# Petak tanah yang dipakai benda "t" (atap dan bagian gambar yang tinggi tidak dihitung).
# Dipakai pagar dan hiasan desa: can_place menolaknya, jadi keduanya tidak hilang.
static func ground(t: Dictionary) -> Rect2:
	var at := Vector2(t.x, t.y)
	if big(t.k): return lot(at, t.k)
	if t.k == Gapura.ID: return Gapura.ground(t)
	if Game.resources.has(t.k) or Solid.FOOT.has(t.k):
		var f: Rect2 = Solid.FOOT.get(t.k, Solid.DEFAULT)
		return Rect2(f.position + at, f.size)
	return Rect2(at - Vector2(24, 24), Vector2(48, 48))

static func big(k: String) -> bool:
	return Solid.BIG_ART.has(k)

static func campfire_clash(at: Vector2, k := "house") -> bool:
	var fire := Vector2(Game.calendar.campfire[0], Game.calendar.campfire[1])
	return art(at, k).grow(16).has_point(fire)

# Bangunan kecil (dan tembok) tidak boleh diletakkan di atas api unggun.
static func on_campfire(at: Vector2, k: String) -> bool:
	if big(k): return false
	return at.distance_to(Vector2(Game.calendar.campfire[0], Game.calendar.campfire[1])) < 40.0

# Apakah bangunan besar "k" di "at" bertabrakan dengan benda "o"?
static func clash(at: Vector2, o: Dictionary, k := "house") -> bool:
	var p := Vector2(o.x, o.y)
	if big(o.k): return art(at, k).grow(-2).intersects(art(p, o.k))
	# Sumber daya dan tembok boleh dekat, asal tidak masuk ke alas rumah.
	if Game.resources.has(o.k):
		var f: Rect2 = Solid.FOOT.get(o.k, Solid.DEFAULT)
		return lot(at, k).intersects(Rect2(f.position + p, f.size))
	if o.k == Gapura.ID: return lot(at, k).intersects(Gapura.ground(o))
	if Game.buildings.get(o.k, {}).get("segment", false):
		if k in Solid.TOWERS: return at.distance_to(p) < Solid.TOWER_WALL_GAP
		return lot(at, k).intersects(Rect2(p - Vector2(24, 24), Vector2(48, 48)))
	# Bangunan lain dan ladang tidak boleh tertutup atap.
	return art(at, k).intersects(Rect2(p + Vector2(-24, -30), Vector2(48, 56)))

static func covered(p: Vector2, things: Array) -> bool:
	return things.any(func(t): return big(t.k) and lot(Vector2(t.x, t.y), t.k).grow(16).has_point(p))

static func _free(at: Vector2, house: Dictionary, things: Array, with_resources: bool) -> bool:
	# Rumah yang sudah berada di luar area bangun boleh tetap di sekitar tempatnya.
	var limit := maxf(Village.build_half(), maxf(absf(house.x), absf(house.y)) + 200.0)
	if maxf(absf(at.x), absf(at.y)) >= limit or campfire_clash(at, house.k): return false
	for o in things:
		if is_same(o, house) or (not with_resources and Game.resources.has(o.k)): continue
		if clash(at, o, house.k): return false
	return true

# Tempat kosong terdekat; "at" sendiri bila tidak ada.
static func _spot(at: Vector2, house: Dictionary, things: Array) -> Vector2:
	for with_resources in [true, false]:
		for ring in range(1, 41):
			var r := ring * 24.0
			for i in ring * 8:
				var q := (at + Vector2.from_angle(TAU * i / (ring * 8)) * r).round()
				if _free(q, house, things, with_resources): return q
	return at

# Save lama: rumah, barak, stasiun kerja, kandang, menara, dan gudang dulu kecil. Yang kini menimpa bangunan lain atau api unggun
# digeser ke tempat kosong terdekat; pohon/batu yang tertimpa disisihkan ke daftar tumbuh
# lagi. Data lain tidak berubah. Aman dijalankan berulang kali.
# Mengembalikan jumlah bangunan yang digeser.
static func tidy(state: Dictionary) -> int:
	var moved := 0
	var things: Array = state.things
	# Yang paling baru membesar diperiksa dulu (Gudang, Pandai Besi dan Dapur, menara, kandang, bengkel, lalu barak), jadi bangunan yang
	# sudah tertata tetap diam.
	var bigs: Array = []
	for k in ["warehouse", "kitchen", "blacksmith", "archer_tower", "tower", "cow_shed", "chicken_coop", "workbench", "barracks", "house"]:
		bigs.append_array(things.filter(func(t): return t.k == k))
	for house in bigs:
		var at := Vector2(house.x, house.y)
		var bad := campfire_clash(at, house.k) or things.any(func(o):
			return not is_same(o, house) and not Game.resources.has(o.k) and clash(at, o, house.k))
		if not bad: continue
		var q := _spot(at, house, things)
		if q != at:
			house.x = q.x
			house.y = q.y
			moved += 1
	for house in bigs:
		var at := Vector2(house.x, house.y)
		for i in range(things.size() - 1, -1, -1):
			var o: Dictionary = things[i]
			if not Game.resources.has(o.k) or not clash(at, o, house.k): continue
			state.depleted.append({"k":o.k, "x":o.x, "y":o.y, "left":float(Game.resources[o.k].respawn)})
			things.remove_at(i)
	_free_player(state, bigs)
	_tidy_towns(state)
	return moved

# Pemain yang tersimpan di dekat meja kerja, kandang, atau menara lama bisa kini berada di dalamnya.
static func _free_player(state: Dictionary, bigs: Array) -> void:
	if str(state.get("area", Areas.HOME)) != Areas.HOME or not state.has("pos"): return
	for t in bigs:
		if t.k == "house" or t.get("ruined", false): continue
		# Termasuk perabot samping: yang sudah di dalam salah satu kotak bisa menembus bangunannya.
		for f in Solid.rects(t, []):
			var r := Rect2(f.position + Vector2(t.x, t.y), f.size)
			if r.intersects(Solid.body(Vector2(state.pos[0], state.pos[1]))):
				state.pos = [state.pos[0], r.end.y + 8.0]

# Rumah desa lain juga membesar: sumber daya (atau yang menunggu tumbuh) di bawahnya
# dipindah ke tempat kosong terdekat, dan pemain yang tersimpan di dalamnya dikeluarkan.
static func _tidy_towns(state: Dictionary) -> void:
	for town in Solid.TOWN_HOUSE:
		var foot: Rect2 = Solid.TOWN_HOUSE[town]
		var rects: Array = Game.settlements.list[town].houses.map(
			func(h): return Rect2(foot.position + Vector2(h[0], h[1]), foot.size))
		if town == "karang":  # tungku menonjol: pemain di save lama juga dikeluarkan
			for h in Game.settlements.list[town].houses:
				for extra in Solid.TOWN_EXTRA[town]:
					rects.append(Rect2(extra.position + Vector2(h[0], h[1]), extra.size))
		if str(state.get("area", "")) == town:
			for r in rects:
				if r.grow(10).has_point(Vector2(state.pos[0], state.pos[1])): state.pos = [state.pos[0], r.end.y + 16.0]
		if not state.areas.has(town): continue
		var area: Dictionary = state.areas[town]
		var all: Array = area.things + area.depleted
		for o in all:
			var p := Vector2(o.x, o.y)
			if not Areas.terrain(p, 20.0, town): continue
			for i in range(8, 400):
				var q := (p + Vector2.from_angle(i * 2.4) * (i * 2.0)).round()
				if absf(q.x) > Game.areas[town].half[0] - 70 or absf(q.y) > Game.areas[town].half[1] - 70: continue
				if Areas.terrain(q, 40.0, town) or Areas.near_passage(q, 130.0, town): continue
				if all.any(func(t): return q.distance_to(Vector2(t.x, t.y)) < 62): continue
				o.x = q.x
				o.y = q.y
				break
