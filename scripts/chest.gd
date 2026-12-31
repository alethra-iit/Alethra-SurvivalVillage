extends RefCounted
# Peti penyimpanan. Isi disimpan di data bangunan ("store": [{id, n}]), jadi ikut
# pindah dan ikut tersimpan di save.
const Items = preload("res://scripts/inventory/items.gd")
const TEX = preload("res://assets/sprites/chest.png")
const BIG_TEX = preload("res://assets/sprites/big_chest.png")
const KINDS := {"chest": {"slots": 16, "cols": 4, "cell": 60}, "big_chest": {"slots": 36, "cols": 6, "cell": 50}}
const HOMES := [Vector2(-214, -148), Vector2(-158, -148)]
static var opened = null  # peti yang sedang terbuka

static func paint(c: CanvasItem, p: Vector2, open: bool, tint := Color.WHITE, kind := "chest") -> void:
	var tex: Texture2D = BIG_TEX if kind == "big_chest" else TEX
	var size := Vector2(tex.get_width() / 2.0, tex.get_height())
	c.draw_texture_rect_region(tex, Rect2(p - Vector2(size.x, size.y * 2 - 18), size * 2),
		Rect2(Vector2(size.x if open else 0.0, 0), size), tint)

# Dua peti desa (dulu hiasan). Dilewati bila tempatnya sudah terisi.
static func add_village(things: Array) -> void:
	for p in HOMES:
		if not things.any(func(t): return p.distance_to(Vector2(t.x, t.y)) < 52.0):
			things.append({"k":"chest", "x":p.x, "y":p.y, "hp":80, "g":-1.0, "level":1, "paid":{},
				"rotation":0, "under_construction":false, "construction_left":0.0, "store":[]})

static func store(t: Dictionary) -> Array:
	if not t.get("store") is Array: t["store"] = []
	return t.store

# Memasukkan sebanyak yang muat; mengembalikan jumlah yang masuk.
static func put(t: Dictionary, id: String, n: int) -> int:
	var list := store(t)
	var left := n
	var size := int(Game.items[id].stack)
	for s in list:
		if s.id != id: continue
		var add := clampi(size - int(s.n), 0, left)
		s.n = int(s.n) + add
		left -= add
	while left > 0 and list.size() < int(KINDS[t.k].slots):
		var add := mini(size, left)
		list.append({"id":id, "n":add})
		left -= add
	return n - left

static func deposit(t: Dictionary, id: String) -> void:
	var moved := put(t, id, Items.count(id))
	if moved > 0: Game.add(id, -moved)
	Game.msg = "%d %s disimpan" % [moved, Game.items[id].name] if moved > 0 else "Peti penuh"

# Pindahkan satu kotak ke Tas; sisa yang tidak muat tetap di peti.
static func take(t: Dictionary, i: int) -> void:
	var list := store(t)
	if i < 0 or i >= list.size(): return
	var s: Dictionary = list[i]
	var got: int = Game.add(s.id, int(s.n))
	if got <= 0: return
	Game.msg = "%d %s dipindahkan ke tas" % [got, Game.items[s.id].name]
	s.n = int(s.n) - got
	if s.n <= 0: list.remove_at(i)

# Gabungkan kotak sejenis lalu urutkan (0 Jenis, 1 Nama, 2 Rarity, 3 Jumlah).
static func sort(t: Dictionary, mode: int) -> void:
	var total := {}
	for s in store(t): total[s.id] = int(total.get(s.id, 0)) + int(s.n)
	var ids := total.keys()
	ids.sort_custom(func(a, b):
		if mode == 3 and total[a] != total[b]: return total[a] > total[b]
		return Items._before(a, b, 1 if mode == 3 else mode))
	t.store = []
	for id in ids: put(t, id, total[id])

# Banyak kotak sekaligus. stacks: [{id, n}] dari Tas.
static func deposit_many(t: Dictionary, stacks: Array) -> void:
	var sum := 0
	var full := false
	for s in stacks:
		var moved := put(t, s.id, mini(int(s.n), Items.count(s.id)))
		if moved > 0: Game.add(s.id, -moved)
		sum += moved
		if moved < int(s.n): full = true
	Game.msg = "%d barang disimpan%s" % [sum, "; peti penuh" if full else ""]

# Dari indeks terbesar, supaya indeks lain tidak bergeser saat kotak kosong dibuang.
static func take_many(t: Dictionary, indexes: Array) -> void:
	var order := indexes.duplicate()
	order.sort()
	order.reverse()
	var before := 0
	for s in store(t): before += int(s.n)
	for i in order: take(t, i)
	for s in store(t): before -= int(s.n)
	if before > 0: Game.msg = "%d barang dipindahkan ke tas" % before
