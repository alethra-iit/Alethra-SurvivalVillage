extends RefCounted
# Bentuk dasar (yang menempel di tanah) tiap benda: dipakai collision dan urutan gambar.
# Semua Rect2 relatif terhadap posisi benda, dalam piksel dunia.

const Trees = preload("res://scripts/world/trees.gd")

# Kaki pemain/warga: sprite 16x20 (x2) berakhir 14 px di bawah posisi.
const FEET := 14.0
const N := 1
const E := 2
const S := 4
const W := 8
const DIRS := {1: Vector2(0, -48), 2: Vector2(48, 0), 4: Vector2(0, 48), 8: Vector2(-48, 0)}
const FOOT := {
	"tree": Rect2(-9, 6, 18, 20), "ancient_tree": Rect2(-13, 8, 26, 22),
	"rock": Rect2(-17, -2, 34, 18), "coal": Rect2(-17, -2, 34, 18), "copper": Rect2(-17, -2, 34, 18),
	"iron": Rect2(-17, -2, 34, 18), "mithril": Rect2(-17, -2, 34, 18), "crystal": Rect2(-16, 2, 32, 16),
	"house": Rect2(-26, -6, 52, 32), "workbench": Rect2(-23, 0, 46, 24), "blacksmith": Rect2(-23, -6, 46, 34),
	"tower": Rect2(-19, 0, 38, 32), "archer_tower": Rect2(-20, 0, 40, 22), "kitchen": Rect2(-26, -6, 52, 32),
	"warehouse": Rect2(-29, -8, 58, 38), "chicken_coop": Rect2(-26, -6, 52, 30), "cow_shed": Rect2(-28, -6, 56, 34),
	"barracks": Rect2(-26, -6, 52, 32),
}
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
	if not is_wall(t.k): return [FOOT.get(t.k, DEFAULT)]
	var h := wall_half(t.k)
	var mask := arms(t, things)
	var out := [Rect2(-h, -h, h * 2, h * 2)]
	if mask & N: out.append(Rect2(-h, -24, h * 2, 24 - h))
	if mask & S: out.append(Rect2(-h, h, h * 2, 24 - h))
	if mask & E: out.append(Rect2(h, -h, 24 - h, h * 2))
	if mask & W: out.append(Rect2(-24, -h, 24 - h, h * 2))
	return out

static func hits(t: Dictionary, area: Rect2, things: Array) -> bool:
	var at := Vector2(t.x, t.y)
	if absf(at.x - area.get_center().x) > 60 or absf(at.y - area.get_center().y) > 60: return false
	for r in rects(t, things):
		if Rect2(r.position + at, r.size).intersects(area): return true
	return false
