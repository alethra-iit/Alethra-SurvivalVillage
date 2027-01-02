class_name Wild
extends Node
# Benda alam di luar Desa Utama, memakai aset yang sudah ada. Disebar per chunk
# dari angka acak berbibit posisi (selalu sama), dimuat saat didekati dan
# dilepas saat jauh.
const LOAD := 28.0
const UNLOAD := 40.0
const STEP := 2.7 # jarak kisi sebaran
const VILLAGE := Rect2(-21, -21, 42, 42) # isi desa lama tetap diatur World
# Peluang per petak kisi menurut wilayah (urutan sama dengan data): pohon, pinus, batu, semak.
const DENSITY := [[0.07, 0.0, 0.02, 0.04], [0.06, 0.0, 0.01, 0.03], [0.5, 0.14, 0.05, 0.08],
	[0.4, 0.0, 0.02, 0.1], [0.02, 0.0, 0.06, 0.02], [0.0, 0.22, 0.14, 0.0], [0.0, 0.02, 0.04, 0.0],
	[0.02, 0.0, 0.0, 0.02], [0.02, 0.0, 0.0, 0.02], [0.58, 0.0, 0.04, 0.08], [0.42, 0.2, 0.08, 0.05],
	[0.04, 0.0, 0.0, 0.02], [0.18, 0.0, 0.07, 0.07]]
# Warna pengali gambar pohon/batu/semak di wilayah berkarakter khusus.
const TINT := {2: Color("a08fb4"), 3: Color("b4f2e2"), 10: Color("8d72b4")}
# Lahan untuk kota dan desa nanti: sengaja kosong. [pusat, jari-jari] dalam unit.
const PADS := [[Vector2(-28.5, -68), Vector2(30, 14)], [Vector2(63, -58), Vector2(31, 15)],
	[Vector2(139.5, -53), Vector2(29, 18)], [Vector2(77, -4), Vector2(20, 13)], [Vector2(44, 17.5), Vector2(10, 7)]]
static var tints := {}
var world: World
var loaded := {} # Vector2i -> {decor, blocks, reserved, objects, shades}

static func tinted(tex: Texture2D, color: Color) -> Texture2D:
	if color == Color.WHITE:
		return tex
	var key := [tex, color]
	if not tints.has(key):
		var im := tex.get_image().duplicate() as Image
		for y in im.get_height():
			for x in im.get_width():
				im.set_pixel(x, y, im.get_pixel(x, y) * color)
		tints[key] = ImageTexture.create_from_image(im)
	return tints[key]

# Satu chunk per frame agar tidak tersendat; all = muat semua sekarang.
func stream(p: Vector2, all := false) -> void:
	var dirty := false
	for c: Vector2i in loaded.keys():
		if Terrain.gap(c, p) > UNLOAD:
			unload(c)
			dirty = true
	var lo := Terrain.chunk_of(p - Vector2(LOAD, LOAD))
	var hi := Terrain.chunk_of(p + Vector2(LOAD, LOAD))
	var wanted: Array[Vector2i] = []
	for z in range(lo.y, hi.y + 1):
		for x in range(lo.x, hi.x + 1):
			var c := Vector2i(x, z)
			if Terrain.valid(c) and not loaded.has(c) and Terrain.gap(c, p) < LOAD:
				wanted.append(c)
	wanted.sort_custom(func(a, b): return Terrain.gap(a, p) < Terrain.gap(b, p))
	for c in wanted.slice(0, 99 if all else 1):
		add(c)
		dirty = true
	if dirty:
		world.terrain.shade.refresh()

static func padded(p: Vector2) -> bool:
	return PADS.any(func(a): return ((p - a[0]) / a[1]).length() < 1.0)

func add(c: Vector2i) -> void:
	var w := world
	# World.spawn() menulis ke decor/blocks/reserved: pinjamkan milik chunk ini.
	var village_decor := w.decor
	var first_block := w.blocks.size()
	var first_reserved := w.reserved.size()
	var first_object := w.gather.list.size()
	var first_shade := w.terrain.shade.count()
	var decor := Decor.new()
	w.add_child(decor)
	w.decor = decor
	var r := Terrain.rect_of(c)
	var rng := RandomNumberGenerator.new()
	var lo := Vector2i((r.position / STEP).ceil())
	var hi := Vector2i((r.end / STEP).ceil())
	for j in range(lo.y, hi.y):
		for i in range(lo.x, hi.x):
			rng.seed = hash("%d:%d" % [i, j])
			var p := Vector2(i, j) * STEP + Vector2(rng.randf_range(-0.9, 0.9), rng.randf_range(-0.9, 0.9))
			scatter(p, rng)
			scatter_small(p + Vector2(1.35, 1.35), rng)
	for s: Array in WorldData.info.signs:
		var p := Vector2(s[1], s[2])
		if r.has_point(p):
			var body := w.spawn("sign", p.x, p.y)
			var label := Label3D.new()
			label.text = "Ke " + s[0]
			label.font_size = 48
			label.outline_size = 12
			label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			label.position.y = 2.2
			body.add_child(label)
	decor.commit()
	w.gather.restore_from(first_object)
	loaded[c] = {"decor": decor, "blocks": w.blocks.slice(first_block), "reserved": w.reserved.slice(first_reserved),
		"objects": w.gather.list.slice(first_object), "shades": range(first_shade, w.terrain.shade.count())}
	w.decor = village_decor

func unload(c: Vector2i) -> void:
	var e: Dictionary = loaded[c]
	loaded.erase(c)
	e.decor.queue_free() # collision dan papan ikut di dalamnya
	for b: Rect2 in e.blocks:
		world.blocks.erase(b)
	for b: Rect2 in e.reserved:
		world.reserved.erase(b)
	var gone := {}
	for o: Dictionary in e.objects:
		gone[o.key] = true
	world.gather.list = world.gather.list.filter(func(o): return not gone.has(o.key))
	for i: int in e.shades:
		world.terrain.shade.remove(i)

# Boleh ditumbuhi: di darat, di luar desa, jalan, jembatan, dan lahan kota.
static func open(p: Vector2, road: float) -> bool:
	return not VILLAGE.has_point(p) and WorldData.road_dist(p) > road and WorldData.ground(p.x, p.y) > WorldData.water[WorldData.nearest(p.x, p.y)] + 0.25 \
		and WorldData.bridge(p).is_empty()

func scatter(p: Vector2, rng: RandomNumberGenerator) -> void:
	var roll := rng.randf()
	if not open(p, 2.1) or padded(p) or Combat.near_spot(p):
		return
	var region := WorldData.region(p)
	var d: Array = DENSITY[region]
	# Di padang terbuka pohon mengelompok, bukan merata.
	var clump := 1.0
	if region in [0, 1]:
		clump = 3.5 if hash(Vector2i((p / 11.0).floor())) % 4 == 0 else 0.25
	var steep := WorldData.steepness(p)
	var acc := 0.0
	var kinds := ["tree", "pine", "rock", "bush"]
	for k in 4:
		acc += d[k] * (clump if k < 2 else 1.0)
		if roll >= acc:
			continue
		var kind: String = kinds[k]
		if steep > 0.9 and kind != "rock" and kind != "pine":
			return
		if steep > 2.0:
			return
		if kind == "bush" and posmod(int(p.x * 5.0 + p.y * 3.0), 3) == 0:
			kind = "berrybush"
		world.spawn(kind, p.x, p.y, true, TINT.get(region, Color.WHITE))
		return

func scatter_small(p: Vector2, rng: RandomNumberGenerator) -> void:
	var roll := rng.randf()
	if not open(p, 1.6) or WorldData.steepness(p) > 0.6:
		return
	var region := WorldData.region(p)
	if region in [4, 6] or WorldData.mask[WorldData.nearest(p.x, p.y) * 4 + 2] > 100:
		return
	if roll < 0.35:
		world.spawn("grass", p.x, p.y, false, TINT.get(region, Color.WHITE))
	elif roll < (0.55 if region == 3 else 0.42):
		world.spawn("flower", p.x, p.y)
