extends RefCounted
# Ukuran pohon: 0 bibit, 1 kecil, 2 sedang, 3 dewasa. Pohon yang masih tumbuh punya
# "left" (sisa detik sampai dewasa) dan "span" (lama tumbuh). Bibit disimpan di
# "depleted" (tidak bisa ditebang, tidak padat); mulai ukuran kecil masuk "things".
const KINDS := ["tree", "ancient_tree"]
const WILD_SPAN := 1800.0  # pohon muda bawaan hutan tumbuh lebih lambat (30 menit)

static func stage(t: Dictionary) -> int:
	if not t.has("left"): return 3
	var total := float(t.get("span", Game.resources[t.k].respawn))
	return clampi(int((1.0 - float(t.left) / total) * 3.0), 0, 2)

# Bentuk pohon (0 rimbun, 1 cemara, 2 lebar, 3 ramping), tetap per posisi:
# tidak berubah setelah tumbuh lagi atau dimuat.
static func shape(p: Vector2) -> int:
	return absi(hash(Vector2i(p))) % 4

# Pukulan sampai habis: makin kecil pohonnya, makin sedikit kayunya.
static func hp_for(k: String, size: int) -> int:
	var full := int(Game.resources[k].hp)
	return full if size >= 3 else clampi(roundi(full * size / (4.0 if full > 3 else 3.0)), 1, full)

# Memindahkan data pertumbuhan dari entri "depleted" ke pohon yang sudah bisa ditebang.
static func sprouted(t: Dictionary, d: Dictionary) -> Dictionary:
	if float(d.left) > 0.0:
		t.left = float(d.left)
		t.span = float(d.get("span", Game.resources[d.k].respawn))
		t.hp = hp_for(d.k, stage(t))
	return t

# Tumbuh; bekas tebasan tetap dihitung saat ukurannya naik.
static func grow(t: Dictionary, delta: float) -> void:
	var before := stage(t)
	t.left = float(t.left) - delta
	var after := 3 if float(t.left) <= 0.0 else stage(t)
	if after == before: return
	t.hp += hp_for(t.k, after) - hp_for(t.k, before)
	if after == 3:
		t.erase("left")
		t.erase("span")

# Hutan baru berisi campuran ukuran (tetap sama untuk posisi yang sama).
# Pohon Purba tetap dewasa.
static func mix(things: Array, waiting: Array) -> void:
	var rng := RandomNumberGenerator.new()
	for i in range(things.size() - 1, -1, -1):
		var t: Dictionary = things[i]
		if t.k != "tree": continue
		rng.seed = hash("usia %d %d" % [int(t.x), int(t.y)])
		var roll := rng.randf()
		if roll < 0.5: continue
		var size := 2 if roll < 0.72 else (1 if roll < 0.9 else 0)
		t.left = WILD_SPAN * (2.0 - size + rng.randf_range(0.1, 0.9)) / 3.0
		t.span = WILD_SPAN
		t.hp = hp_for(t.k, size)
		if size == 0:
			waiting.append({"k":t.k, "x":t.x, "y":t.y, "left":t.left, "span":t.span})
			things.remove_at(i)
