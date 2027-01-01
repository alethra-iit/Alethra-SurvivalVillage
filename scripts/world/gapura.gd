extends RefCounted
# Gapura: gerbang lebar. Bukaan 96 px (2x gerbang biasa), total 3 petak. Hanya pilar yang
# padat; daun pintu membuka bila ada orang dan menahan monster seperti gerbang biasa.
# Empat gapura di tepi desa menyimpan "edge" (arah sisi) supaya ikut melebar sampai dipindah.
const Village = preload("res://scripts/village_system.gd")
const ID := "gapura"
const PILLAR := preload("res://assets/sprites/village_gate.png")
const CUT := 16  # baris badan pilar yang dibuang saat vertikal
const POST := 60.0  # pusat pilar dari tengah

static func axis(t: Dictionary) -> Vector2:
	return Vector2.DOWN if int(t.get("rotation", 0)) % 2 == 1 else Vector2.RIGHT

static func ground(t: Dictionary) -> Rect2:
	var half := Vector2(24, 72) if axis(t) == Vector2.DOWN else Vector2(72, 24)
	return Rect2(Vector2(t.x, t.y) - half, half * 2)

static func pillars(t: Dictionary) -> Array:
	var a := axis(t)
	return [-1.0, 1.0].map(func(s): return Rect2(a * s * POST - (Vector2(10, 12) if a == Vector2.DOWN else Vector2(12, 10)),
			Vector2(20, 24) if a == Vector2.DOWN else Vector2(24, 20)))

# Pilar posisi vertikal: badannya dipendekkan supaya pilar bawah tidak menutupi bukaan.
static func short_post(c: CanvasItem, at: Vector2, fade := Color.WHITE) -> void:
	var origin := at + Vector2(-48, -104)
	c.draw_texture_rect_region(PILLAR, Rect2(origin + Vector2(0, CUT * 2), Vector2(96, 60)), Rect2(0, 0, 48, 30), fade)
	c.draw_texture_rect_region(PILLAR, Rect2(origin + Vector2(0, 60 + CUT * 2), Vector2(96, 84 - CUT * 2)),
			Rect2(0, 30 + CUT, 48, 42 - CUT), fade)

# Daun pintu tertutup: sel 5 (mendatar) dan 6 (tegak) dari village_gate.png, satu gaya
# dengan daun yang terbuka.
static func door(c: CanvasItem, t: Dictionary, fade := Color.WHITE) -> void:
	var cell := 6 if axis(t) == Vector2.DOWN else 5
	c.draw_texture_rect_region(PILLAR, Rect2(Vector2(t.x, t.y) - Vector2(48, 104), Vector2(96, 144)),
			Rect2(cell * 48, 0, 48, 72), fade)

static func line() -> float:
	return Village.build_half() + 60.0  # sama dengan Palisade.GAP

static func make(at: Vector2, rotation: int) -> Dictionary:
	return {"k":ID, "x":at.x, "y":at.y, "hp":int(Game.buildings[ID].hp), "g":-1.0, "level":1, "paid":{},
		"rotation":rotation, "under_construction":false, "construction_left":0.0}

static func add_village(things: Array, level := 1) -> void:
	var h := line()
	for dir in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		var t := make(dir * h, 1 if dir.x != 0 else 0)
		t["edge"] = [dir.x, dir.y]
		if not things.any(func(o): return ground(t).has_point(Vector2(o.x, o.y))): things.append(t)

static func follow(things: Array) -> void:
	var h := line()
	for t in things:
		if t.k == ID and t.has("edge"):
			t.x = float(t.edge[0]) * h
			t.y = float(t.edge[1]) * h
