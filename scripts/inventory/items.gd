extends RefCounted
# Aturan item. Data dari data/items.json dan item_meta.json (dimuat oleh Game).
# Save menyimpan jumlah total per item. Kotak (stack) di Tas dihitung dari total itu,
# sehingga tidak ada batas kapasitas dan tidak ada item yang bisa hilang.
const QUICK_N = 4
const SORTS = ["Jenis", "Nama", "Rarity", "Jumlah"]

static func usable(id) -> bool:
	return Game.items.has(id) and Game.items[id].has("use")

# Boleh dipasang di quick slot: konsumsi, alat, benih, dan pupuk.
static func slottable(id) -> bool:
	return usable(id) or (Game.items.has(id) and (Game.items[id].cat in ["alat", "benih"] or id == "fertilizer"))

static func count(id) -> int:
	return int(Game.s.inv.get(id, 0))

static func rarity(id) -> Dictionary:
	return Game.meta.rarities[Game.items[id].rarity]

static func heal_amount(u) -> int:
	return roundi(u.heal * (1.0 + Game.Gear.bonus("heal")))

static func effect_text(id) -> String:
	if not usable(id): return ""
	var u = Game.items[id].use
	var out = []
	if u.has("heal"): out.append("HP +%d" % heal_amount(u))
	if u.has("stamina"): out.append("Tenaga +%d" % u.stamina)
	return ", ".join(out)

# Daftar kotak [{id, n}] setelah filter ("" = semua) dan urutan.
static func stacks(cat := "", rare := "", sort := 0) -> Array:
	var ids = Game.items.keys().filter(func(id):
		var d = Game.items[id]
		return count(id) > 0 and (cat == "" or d.cat == cat) and (rare == "" or d.rarity == rare))
	ids.sort_custom(func(a, b): return _before(a, b, sort))
	var out = []
	for id in ids:
		var left = count(id)
		while left > 0:
			var n = mini(left, int(Game.items[id].stack))
			out.append({"id":id, "n":n})
			left -= n
	return out

static func _before(a, b, sort) -> bool:
	var x = Game.items[a]
	var y = Game.items[b]
	match sort:
		0:  # kategori, lalu urutan di items.json
			var cats = Game.meta.categories.keys()
			if x.cat != y.cat: return cats.find(x.cat) < cats.find(y.cat)
			return Game.items.keys().find(a) < Game.items.keys().find(b)
		2:  # paling langka dulu
			if rarity(a).rank != rarity(b).rank: return rarity(a).rank > rarity(b).rank
		3:  # paling banyak dulu
			if count(a) != count(b): return count(a) > count(b)
	return x.name.naturalnocasecmp_to(y.name) < 0

# Pasang item ke quick slot i. Item yang sama dipindah; pasang ulang di slot sama = lepas.
static func toggle_quick(i, id):
	if not slottable(id): return
	var was = Game.s.quick[i] == id
	for k in QUICK_N:
		if Game.s.quick[k] == id: Game.s.quick[k] = ""
	if not was: Game.s.quick[i] = id

# Satu item dipakai hanya bila ada efeknya.
static func use(id, player) -> bool:
	if not usable(id): return false
	var d = Game.items[id]
	if count(id) <= 0:
		Game.msg = "%s habis" % d.name
		return false
	var u = d.use
	var heals = u.has("heal") and Game.s.hp < Game.max_hp()
	var rests = u.has("stamina") and player.stamina < Game.max_stamina() - 1.0
	if not heals and not rests:
		Game.msg = "HP sudah penuh" if u.has("heal") else "Tenaga sudah penuh"
		return false
	Game.add(id, -1)
	if heals: Game.s.hp = min(Game.max_hp(), Game.s.hp + heal_amount(u))
	if rests: player.stamina = min(Game.max_stamina(), player.stamina + u.stamina)
	Game.msg = "%s dipakai (%s)" % [d.name, effect_text(id)]
	return true
