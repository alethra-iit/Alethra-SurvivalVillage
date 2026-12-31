extends Control
# Pemain di menu Perlengkapan: diam di tempat, sesekali melakukan gerakan acak.
# Aset: tools/make_villagers_doll.py (baris 0 = napas, baris lain = gerakan sekali jalan).
const BASE = preload("res://assets/sprites/chars/doll_base.png")
const SKIN = preload("res://assets/sprites/chars/doll_skin.png")
const PANTS = preload("res://assets/sprites/chars/doll_pants.png")
const SHIRT = preload("res://assets/sprites/chars/doll_shirt.png")
const HAIR = [preload("res://assets/sprites/chars/doll_hair0.png"), preload("res://assets/sprites/chars/doll_hair1.png"),
	preload("res://assets/sprites/chars/doll_hair2.png"), preload("res://assets/sprites/chars/doll_hair3.png"), preload("res://assets/sprites/chars/doll_hair4.png")]
const Hero = preload("res://scripts/character/hero.gd")
const CELL = 96
const SCALE = 3
# Titik telapak di sel (47.5, 88) jatuh di tengah bayangan (128, 222).
const ORIGIN = Vector2(-15, -42)
const FRAMES = 8
const ACTIONS = 5
const FRAME_TIME = 0.16

# static: menu dibangun ulang tiap ketukan, animasi tidak boleh mengulang dari awal.
static var row := 0
static var time := 0.0
static var wait := 2.0
static var previous := 0

var look := {}  # pratinjau di Buat Karakter; kosong = penampilan permainan berjalan

func _ready():
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	size = Vector2(256, 256)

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
	var dst = Rect2(ORIGIN, Vector2(CELL, CELL) * SCALE)
	draw_texture_rect_region(BASE, dst, src)
	var worn: Dictionary = Game.s.hero if look.is_empty() else look
	draw_texture_rect_region(SKIN, dst, src, Hero.color(worn, "skin"))
	draw_texture_rect_region(PANTS, dst, src, Hero.color(worn, "pants"))
	draw_texture_rect_region(SHIRT, dst, src, Hero.color(worn, "shirt"))
	if int(worn.style) < HAIR.size(): draw_texture_rect_region(HAIR[int(worn.style)], dst, src, Hero.color(worn, "hair"))
