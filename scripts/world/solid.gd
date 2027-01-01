extends RefCounted
# Bentuk dasar (yang menempel di tanah) tiap benda: dipakai collision dan urutan gambar.
# Semua Rect2 relatif terhadap posisi benda, dalam piksel dunia.

const Gapura = preload("res://scripts/world/gapura.gd")
const Trees = preload("res://scripts/world/trees.gd")

# Kaki pemain/warga: sprite 16x20 (x2) berakhir 14 px di bawah posisi.
const FEET := 14.0
const N := 1
const E := 2
const S := 4
const W := 8
const DIRS := {1: Vector2(0, -48), 2: Vector2(48, 0), 4: Vector2(0, 48), 8: Vector2(-48, 0)}
const FOOT := {
	"deco_barrel": Rect2(-14, -7, 28, 14),
	"deco_crate": Rect2(-16, -7, 32, 14),
	"deco_fruit": Rect2(-16, -7, 32, 14),
	"deco_flag_red": Rect2(-10, -5, 20, 10),
	"deco_flag_blue": Rect2(-10, -5, 20, 10),
	"deco_guardian": Rect2(-30, -10, 60, 20),
	"deco_rooster": Rect2(-18, -8, 36, 16),
	"deco_mill": Rect2(-88, -18, 176, 36),
	"deco_torch": Rect2(-7, -4, 14, 8),
	"deco_stack": Rect2(-24, -8, 48, 16),
	"deco_stall_veg": Rect2(-32, -8, 64, 16),
	"deco_stall_bread": Rect2(-32, -8, 64, 16),
	"big_chest": Rect2(-40, -6, 80, 24),
	"chest": Rect2(-22, -2, 44, 18),
	"tree": Rect2(-9, 6, 18, 20), "ancient_tree": Rect2(-13, 8, 26, 22),
	"rock": Rect2(-17, -2, 34, 18), "coal": Rect2(-17, -2, 34, 18), "copper": Rect2(-17, -2, 34, 18),
	"iron": Rect2(-17, -2, 34, 18), "mithril": Rect2(-17, -2, 34, 18), "crystal": Rect2(-16, 2, 32, 16),
	"house": Rect2(-70, -40, 140, 66), "workbench": Rect2(-70, -36, 140, 62), "blacksmith": Rect2(-70, -36, 140, 68),
	"tower": Rect2(-42, -24, 84, 50), "archer_tower": Rect2(-42, -24, 84, 50), "kitchen": Rect2(-70, -36, 140, 68),
	"warehouse": Rect2(-70, -36, 140, 68), "chicken_coop": Rect2(-70, -32, 140, 66), "cow_shed": Rect2(-70, -38, 140, 72),
	"barracks": Rect2(-70, -36, 140, 62),
}
# Rumah besar (tools/make_house.py): luas gambar tanpa bayangan, dan titik di depan pintu.
const HOUSE_ART := Rect2(-82, -136, 162, 168)
const HOUSE_DOOR := Vector2(-38, 30)
# Barak Pekerja dan rumah desa lain (tools/make_houses.py).
const BARRACKS_ART := Rect2(-92, -120, 186, 156)
const BARRACKS_DOOR := Vector2(0, 30)
# Bengkel / Workbench (tools/make_workshop.py). Muka depannya lebar (pintu di kiri, meja
# kerja di kanan), jadi titik depannya berupa garis: WORKSHOP_DOOR +- DOOR_SPAN ke samping.
const WORKSHOP_ART := Rect2(-92, -120, 188, 160)
const WORKSHOP_DOOR := Vector2(0, 34)
# Kandang Ayam dan Kandang Sapi (tools/make_pens.py). Halaman berpagar, palung, dan bejana
# ikut padat; AKSI bisa dari sepanjang pagar depan.
const COOP_ART := Rect2(-84, -140, 166, 180)
const SHED_ART := Rect2(-94, -132, 184, 174)
const COOP_DOOR := Vector2(0, 42)
const SHED_DOOR := Vector2(0, 42)
# Pandai Besi dan Dapur (tools/make_stations.py). Perabot di depannya ikut padat.
const BLACKSMITH_ART := Rect2(-94, -142, 190, 186)
const KITCHEN_ART := Rect2(-92, -128, 188, 176)
const STATION_DOOR := Vector2(0, 40)
# Perabot yang menonjol di samping alas utama (peti, alat, tong, jerami, sasaran) ikut padat,
# supaya alas utama tetap selebar 140 (tests/smoke_depth.gd). Sengaja tidak selebar gambar:
# dua bangunan yang dipasang serapat mungkin harus tetap menyisakan celah selebar kaki
# pemain (tests/smoke_placement.gd).
const SIDE_EXTRA := {
	"barracks": [Rect2(-80, 4, 10, 22), Rect2(70, 4, 12, 22)],
	"workbench": [Rect2(-80, 4, 10, 22), Rect2(70, 4, 14, 22)],
	"blacksmith": [Rect2(-82, 12, 12, 20), Rect2(70, 12, 14, 20)],
	"kitchen": [Rect2(-82, 12, 12, 20), Rect2(70, 12, 14, 20)],
	"cow_shed": [Rect2(-82, 4, 12, 30), Rect2(70, 4, 8, 30)],
	"archer_tower": [Rect2(42, 4, 10, 22)],
	"warehouse": [Rect2(-82, 4, 12, 28), Rect2(70, 4, 14, 28)],
}
# Meja lapak desa lain dan kota (relatif posisi "stall"). Pedagang berdiri di belakangnya.
const STALL := Rect2(-32, 16, 64, 12)
# Gudang (tools/make_warehouse.py). Pintu ganda di tengah; tong, peti, dan karung ikut padat.
const WAREHOUSE_ART := Rect2(-94, -130, 190, 178)
# Menara dan Menara Pemanah (tools/make_towers.py): tinggi, tetapi alasnya sempit.
const TOWERS := ["tower", "archer_tower"]
const TOWER_ART := Rect2(-54, -208, 110, 242)
const ARCHER_ART := Rect2(-58, -208, 122, 242)
const TOWER_DOOR := Vector2(0, 34)
# Jarak minimum ke tembok/gerbang (sama dengan aturan lama, jadi benteng lama tetap utuh).
const TOWER_WALL_GAP := 52.0
# Titik keluar tembakan: tungku api dan busur pemanah.
const SHOT := {"tower": Vector2(0, -148), "archer_tower": Vector2(16, -118)}
# Bangunan besar yang bisa dipasang: punya lahan sendiri (lots.gd) dan pintu.
const BIG_ART := {"house": HOUSE_ART, "barracks": BARRACKS_ART, "workbench": WORKSHOP_ART,
		"chicken_coop": COOP_ART, "cow_shed": SHED_ART,
		"tower": TOWER_ART, "archer_tower": ARCHER_ART,
		"blacksmith": BLACKSMITH_ART, "kitchen": KITCHEN_ART, "warehouse": WAREHOUSE_ART}
const DOORS := {"house": HOUSE_DOOR, "barracks": BARRACKS_DOOR, "workbench": WORKSHOP_DOOR,
		"chicken_coop": COOP_DOOR, "cow_shed": SHED_DOOR,
		"tower": TOWER_DOOR, "archer_tower": TOWER_DOOR,
		"blacksmith": STATION_DOOR, "kitchen": STATION_DOOR, "warehouse": STATION_DOOR}
# Panjang garis depan ke kiri dan kanan dari tengah bangunan.
const DOOR_SPAN := {"house": 46.0, "barracks": 46.0, "workbench": 46.0, "chicken_coop": 46.0, "cow_shed": 46.0,
		"tower": 30.0, "archer_tower": 30.0,
		"blacksmith": 46.0, "kitchen": 46.0, "warehouse": 46.0}
# Alas rumah permukiman. Wilayah yang tidak terdaftar (Kota Raja) masih rumah lama.
const TOWN_HOUSE := {"tirta": Rect2(-44, -36, 132, 62), "karang": Rect2(-60, -36, 152, 62)}
# Benda tipis di samping rumah (jemuran ikan Tirta): hanya garis kaki tiangnya yang padat.
# Karang: tungku lebur yang menonjol di kiri rumah.
const TOWN_EXTRA := {"tirta": [Rect2(-90, 18, 46, 8)], "karang": [Rect2(-90, -6, 32, 32)]}
const TOWN_HOUSE_OLD := Rect2(-34, -14, 68, 46)

static func town_foot(town: String) -> Rect2:
	return TOWN_HOUSE.get(town, TOWN_HOUSE_OLD)
# Pohon dewasa: hanya batangnya yang padat (lebar mengikuti gambar batang). Batas bawah
# sama dengan FOOT, jadi urutan depan/belakang tidak berubah. Urutan = Trees.shape().
# Rimbun (contoh Tahap 2A) lebih pendek; yang lain setinggi FOOT.tree supaya deret
# rapat tetap tidak bercelah bagi navigasi monster (tests/smoke_monster.gd).
const TRUNKS := [Rect2(-9, 14, 18, 12), Rect2(-7, 6, 14, 20), Rect2(-11, 6, 22, 20), Rect2(-6, 6, 12, 20)]
const TRUNK_ANCIENT := Rect2(-13, 16, 26, 14)
const DEFAULT := Rect2(-16, -4, 32, 22)
# Pohon muda (kecil, sedang) lebih sempit; alasnya sejajar dengan pohon dewasa.
const YOUNG := {
	"tree": [Rect2(-5, 16, 10, 10), Rect2(-7, 11, 14, 15)],
	"ancient_tree": [Rect2(-7, 18, 14, 12), Rect2(-10, 13, 20, 17)],
}
# Menara istana Kota Raja (hanya pemandangan, tetap padat).
const PALACE := [Rect2(-168, -310, 56, 40), Rect2(112, -310, 56, 40)]

# Kotak kaki pemain pada posisi p.
static func body(p: Vector2) -> Rect2:
	return Rect2(p + Vector2(-8, 4), Vector2(16, 10))

# Benda yang tidak bisa dilewati pejalan kaki.
static func blocks(t: Dictionary) -> bool:
	var solid: bool = Game.resources[t.k].solid if Game.resources.has(t.k) else t.k != "farm"
	return solid and not t.get("ruined", false) \
			and not Game.buildings.get(t.k, {}).get("passable", false)

static func is_wall(k: String) -> bool:
	return k == "wall" or k == "stone_wall"

static func vertical(t: Dictionary) -> bool:
	return int(t.get("rotation", 0)) % 2 == 1

# Arah sambungan tembok (bit N/E/S/W) berdasarkan tetangga di kisi 48.
static func arms(t: Dictionary, things: Array) -> int:
	var at := Vector2(t.x, t.y)
	var out := 0
	for o in things:
		if o.get("ruined", false) or not Game.buildings.get(o.k, {}).get("segment", false): continue
		var diff := Vector2(o.x, o.y) - at
		if o.k == Gapura.ID:
			# Tembok menempel di ujung gapura (dua petak dari tengahnya).
			for bit in DIRS:
				if diff.distance_to(DIRS[bit] * 2.0) <= 4.0 and vertical(o) == (bit in [N, S]): out |= bit
			continue
		if diff.length_squared() > 50.0 * 50.0 or diff.length_squared() < 1.0: continue
		for bit in DIRS:
			if diff.distance_to(DIRS[bit]) > 4.0: continue
			# Gerbang hanya tersambung searah bukaannya.
			if o.k == "gate" and vertical(o) != (bit in [N, S]): continue
			out |= bit
	if out == 0: return N | S if vertical(t) else E | W
	if out in [N, S]: return N | S
	if out in [E, W]: return E | W
	return out

static func wall_half(k: String) -> float:
	return 12.0 if k == "stone_wall" else 10.0

static func rects(t: Dictionary, things: Array) -> Array:
	if t.has("left") and YOUNG.has(t.k): return [YOUNG[t.k][clampi(Trees.stage(t), 1, 2) - 1]]
	if t.k == "ancient_tree": return [TRUNK_ANCIENT]
	if t.k == "tree": return [TRUNKS[Trees.shape(Vector2(t.x, t.y))]]
	if SIDE_EXTRA.has(t.k) and not t.get("ruined", false): return [FOOT[t.k]] + SIDE_EXTRA[t.k]
	if t.k == Gapura.ID: return Gapura.pillars(t)
	if not is_wall(t.k): return [FOOT.get(t.k, DEFAULT)]
	var h := wall_half(t.k)
	var mask := arms(t, things)
	var out := [Rect2(-h, -h, h * 2, h * 2)]
	if mask & N: out.append(Rect2(-h, -24, h * 2, 24 - h))
	if mask & S: out.append(Rect2(-h, h, h * 2, 24 - h))
	if mask & E: out.append(Rect2(h, -h, 24 - h, h * 2))
	if mask & W: out.append(Rect2(-24, -h, 24 - h, h * 2))
	return out

# Jarak untuk AKSI dan TIDUR. Bangunan besar juga bisa dicapai dari depan pintunya.
static func reach(t: Dictionary, p: Vector2) -> float:
	var at := Vector2(t.x, t.y)
	if not DOORS.has(t.k): return p.distance_to(at)
	var door: Vector2 = at + DOORS[t.k]
	var span: float = DOOR_SPAN.get(t.k, 0.0)
	if span > 0.0: door.x = clampf(p.x, at.x - span, at.x + span)
	return minf(p.distance_to(at), p.distance_to(door))

static func hits(t: Dictionary, area: Rect2, things: Array) -> bool:
	var at := Vector2(t.x, t.y)
	if absf(at.x - area.get_center().x) > 100 or absf(at.y - area.get_center().y) > 90: return false
	for r in rects(t, things):
		if Rect2(r.position + at, r.size).intersects(area): return true
	return false
