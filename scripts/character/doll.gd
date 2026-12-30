extends Control
# Pemain di menu Perlengkapan: diam di tempat, sesekali melakukan gerakan acak.
# Aset: tools/make_doll.py (baris 0 = napas, baris lain = gerakan sekali jalan).
const BASE = preload("res://assets/sprites/doll_base.png")
const SHIRT = preload("res://assets/sprites/doll_shirt.png")
const CELL = 128
const FRAMES = 8
const ACTIONS = 5
const FRAME_TIME = 0.16

# static: menu dibangun ulang tiap ketukan, animasi tidak boleh mengulang dari awal.
static var row := 0
static var time := 0.0
static var wait := 2.0
static var previous := 0

func _ready():
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	size = Vector2(CELL, CELL) * 2

func _process(delta):
	advance(delta)
	queue_redraw()

static func advance(delta):
	time += delta
	if row != 0:
		if time >= FRAMES * FRAME_TIME:
			row = 0
			time = 0.0
			wait = randf_range(2.0, 4.5)
		return
	wait -= delta
	if wait <= 0:
		var choices = range(1, ACTIONS)
		choices.erase(previous)
		row = choices.pick_random()
		previous = row
		time = 0.0

func _draw():
	var speed = FRAME_TIME * (1.6 if row == 0 else 1.0)
	var f = int(time / speed) % FRAMES
	var src = Rect2(Vector2(f, row) * CELL, Vector2(CELL, CELL))
	var points := PackedVector2Array()
	for i in 24:
		var a := TAU * i / 24.0
		points.append(Vector2(128 + cos(a) * 52, 222 + sin(a) * 12))
	draw_colored_polygon(points, Color(0.03, 0.05, 0.05, 0.4))
	var dst = Rect2(Vector2.ZERO, size)
	draw_texture_rect_region(BASE, dst, src)
	draw_texture_rect_region(SHIRT, dst, src, Color("3f7ae0"))
