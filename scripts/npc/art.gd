extends RefCounted
const Sprites = preload("res://scripts/art/sprites.gd")
# Gambar NPC di dunia dan potretnya di layar dialog.

static func body(c: CanvasItem, d: Dictionary, p: Vector2, k := 1.0, dir := 2, f := 0) -> void:
	Sprites.human(c, p, dir, f, Color(d.color), null, 1.8 * k)
	var s := 1.8 * k
	Sprites.frame(c, Sprites.look_texture(d.look), p + Vector2(0, -3) * s, dir, f, Vector2(16, 20), s)

static func paint(w: Node2D, d: Dictionary, p: Vector2) -> void:
	var m := Sprites.motion("npc" + str(d.name), p)
	body(w, d, p, 1.0, m[0], m[1])

# mark: "?" siap dilaporkan, "!" ada misi baru, "" tidak ada.
static func label(w: Node2D, d: Dictionary, p: Vector2, mark: String) -> void:
	var font := ThemeDB.fallback_font
	w.draw_string(font, p + Vector2(-60, 28), str(d.name), HORIZONTAL_ALIGNMENT_CENTER, 120, 11, Color("fff1c0"))
	if mark != "":
		w.draw_circle(p + Vector2(0, -34), 9, Color("ffd94a") if mark == "?" else Color("ff9a3a"))
		w.draw_string(font, p + Vector2(-10, -29), mark, HORIZONTAL_ALIGNMENT_CENTER, 20, 15, Color.BLACK)

static func portrait(d: Dictionary, size := 72.0) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(size, size)
	c.draw.connect(func(): body(c, d, Vector2(size / 2, size * 0.62), size / 36.0))
	return c
