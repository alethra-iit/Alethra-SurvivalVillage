extends RefCounted
# Puing per jenis bangunan (tools/make_ruins.py). Digambar di lapisan tanah.
const Solid = preload("res://scripts/world/solid.gd")
const SHEET := preload("res://assets/sprites/ruins.png")
const CELL := Vector2(96, 64)
const ANCHOR := Vector2(48, 40)
const COLS := 4
# Urutan sel = CELLS di tools/make_ruins.py. Akhiran "_v" = tembok/gerbang tegak.
const CELLS := ["house", "barracks", "workbench", "blacksmith", "kitchen", "warehouse", "chicken_coop", "cow_shed",
		"tower", "archer_tower", "chest", "big_chest", "farm", "wall", "stone_wall", "gate",
		"wall_v", "stone_wall_v", "gate_v",
		"deco_barrel", "deco_crate", "deco_fruit", "deco_stack", "deco_stall_veg", "deco_stall_bread",
		"deco_flag_red", "deco_flag_blue", "deco_guardian", "deco_rooster", "deco_mill", "deco_torch", "gapura"]

# Gerbang mengikuti rotasinya. Tembok mengikuti deretnya (tetangga yang sudah hancur ikut
# dihitung); tembok yang berdiri sendiri mengikuti rotasi.
static func vertical(t: Dictionary, things: Array) -> bool:
	if Solid.is_wall(t.k):
		var across := false
		var along := false
		for o in things:
			if is_same(o, t) or not Game.buildings.get(o.k, {}).get("segment", false): continue
			var d := Vector2(o.x - t.x, o.y - t.y).abs()
			if d.distance_to(Vector2(48, 0)) <= 4.0: across = true
			elif d.distance_to(Vector2(0, 48)) <= 4.0: along = true
		if across != along: return along
	return Solid.vertical(t)

static func cell(t: Dictionary, things: Array) -> int:
	var name := str(t.k)
	if (name + "_v") in CELLS and vertical(t, things): name += "_v"
	return CELLS.find(name)

static func paint(c: CanvasItem, t: Dictionary, things: Array) -> void:
	var i := cell(t, things)
	if i < 0: return
	for s in ([-1.0, 1.0] if t.k == "gapura" else [0.0]):
		var p: Vector2 = Vector2(t.x, t.y) + (Vector2(0, 60) if int(t.get("rotation", 0)) % 2 == 1 else Vector2(60, 0)) * s
		c.draw_texture_rect_region(SHEET, Rect2(p - ANCHOR * 2.0, CELL * 2.0),
				Rect2(Vector2(i % COLS, i / COLS) * CELL, CELL))
