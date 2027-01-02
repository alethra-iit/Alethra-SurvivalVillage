class_name StatusUI
extends Control
# Jam dan batang kenyang di kiri atas.
const BAR := Rect2(34, 38, 200, 20)
var shown := ""

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

# Digambar ulang hanya saat tampilannya berubah.
func refresh() -> void:
	var now := "%s|%d|%d|%d|%d" % [Survival.clock(), ceili(State.food), ceili(State.hp), State.level, State.xp]
	if now != shown:
		shown = now
		queue_redraw()

func write(text: String, at: Vector2, px: int) -> void:
	var font := ThemeDB.fallback_font
	draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, 8, Color("4a3040"))
	draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color("fff4d6"))

func _draw() -> void:
	write(Survival.clock(), Vector2(0, 26), 26)
	# Ikon wortel kecil di depan batang.
	draw_texture_rect(Art.get_tex("wortel"), Rect2(-2, 33, 28, 30), false)
	draw_rect(BAR.grow(4), Color("3f2718"))
	draw_rect(BAR, Color("5c3a24"))
	var k := State.food / Survival.FULL
	var color := Color("8fb84a") if State.food > Survival.LOW else Color("e0703a")
	draw_rect(Rect2(BAR.position, Vector2(BAR.size.x * k, BAR.size.y)), color)
	draw_rect(Rect2(BAR.position, Vector2(BAR.size.x * k, 5)), color.lightened(0.3))
	var word := "Kenyang" if State.food > Survival.LOW else ("Lapar" if State.food > 0.0 else "Sangat lapar")
	write(word, Vector2(BAR.end.x + 14, BAR.end.y - 2), 24)
	# HP, level, dan EXP.
	var hp := Rect2(BAR.position + Vector2(0, 32), BAR.size)
	write("HP", Vector2(-2, hp.end.y - 2), 22)
	draw_rect(hp.grow(4), Color("3f2718"))
	draw_rect(hp, Color("5c3a24"))
	draw_rect(Rect2(hp.position, Vector2(hp.size.x * State.hp / Combat.max_hp(), hp.size.y)), Color("cf5a42"))
	write("%d/%d" % [ceili(State.hp), Combat.max_hp()], Vector2(hp.end.x + 14, hp.end.y - 2), 24)
	write("Level %d   EXP %d/%d" % [State.level, State.xp, Combat.need()], Vector2(0, hp.end.y + 32), 24)
