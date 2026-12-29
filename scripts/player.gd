extends Node2D
var face = Vector2.DOWN
var stamina = 100.0
var swing = 0.0
var crit_swing = false
var dodge = 0.0
var step = 0.0

func _ready():
	var c = Camera2D.new()
	c.limit_left = -1200
	c.limit_right = 1200
	c.limit_top = -800
	c.limit_bottom = 800
	add_child(c)

func move(delta, input, run, world):
	var st = Game.stats()
	var max_st = float(st.max_stamina)
	swing -= delta
	if swing <= 0:
		crit_swing = false
	dodge -= delta
	var speed = float(st.walk_spd)
	if input.length() > 0.2:
		face = Vector2.from_angle(snappedf(input.angle(), PI / 4))
		if run and stamina > 1:
			speed = float(st.run_spd)
			stamina -= float(st.run_cost) * delta
		step += delta * speed / 12.0
	else:
		input = Vector2.ZERO
	stamina = clampf(stamina + float(st.stamina_regen) * delta, 0.0, max_st)
	var v = input.limit_length(1) * speed
	if dodge > 0:
		v = face * (420.0 * (float(st.walk_spd) / 130.0))
	for axis in [Vector2(v.x,0), Vector2(0,v.y)]:
		var n = position + axis * delta
		if not world.blocked(n) or world.blocked(position): position = n
	position = position.clamp(Vector2(-1180,-780), Vector2(1180,780))
	queue_redraw()

func roll():
	var cost = float(Game.stats().dodge_cost)
	if stamina >= cost and dodge <= 0:
		stamina -= cost
		dodge = 0.2

static func _gear_col(id: String, fallback: Color) -> Color:
	match id:
		"helm_leather": return Color("9c6232")
		"helm_iron": return Color("8d9aa8")
		"armor_leather": return Color("945a2b")
		"armor_iron": return Color("8896a8")
		"legs_cloth": return Color("4c6f9c")
		"legs_iron": return Color("7e8d9e")
		"boots_leather": return Color("6e4020")
		"boots_swift": return Color("3eb5b5")
		"shield_wood": return Color("946234")
		"shield_iron": return Color("9aaabb")
		"sword_1": return Color("9aa0a8")
		"sword_2": return Color("b8d4e8")
		"sword_3": return Color("80c4ff")
		"sword_4": return Color("d8e6f5")
		"sword_5": return Color("f5c048")
		_: return fallback

static func draw_hero(c: CanvasItem, ctr: Vector2, scale_f: float, eq: Dictionary, dir: Vector2, step_v: float, is_dodge: bool, is_swing: bool, is_crit: bool):
	var alpha = 0.5 if is_dodge else 1.0
	var leg_off = sin(step_v) * 5.0 * scale_f
	var legs_col = _gear_col(str(eq.get("legs", "")), Color("3a2a1a"))
	var feet_id = str(eq.get("feet", ""))
	var body_col = _gear_col(str(eq.get("body", "")), Color("2f66c4"))
	body_col.a = alpha
	c.draw_rect(Rect2(ctr + Vector2(-8 * scale_f, 6 * scale_f + leg_off), Vector2(6 * scale_f, 10 * scale_f)), legs_col)
	c.draw_rect(Rect2(ctr + Vector2(2 * scale_f, 6 * scale_f - leg_off), Vector2(6 * scale_f, 10 * scale_f)), legs_col)
	if feet_id != "":
		var fc = _gear_col(feet_id, Color("6e4020"))
		c.draw_rect(Rect2(ctr + Vector2(-8.5 * scale_f, 12.5 * scale_f + leg_off), Vector2(7 * scale_f, 4 * scale_f)), fc)
		c.draw_rect(Rect2(ctr + Vector2(1.5 * scale_f, 12.5 * scale_f - leg_off), Vector2(7 * scale_f, 4 * scale_f)), fc)
	c.draw_rect(Rect2(ctr + Vector2(-10 * scale_f, -8 * scale_f), Vector2(20 * scale_f, 18 * scale_f)), body_col)
	var oh = str(eq.get("off_hand", ""))
	if oh != "":
		c.draw_rect(Rect2(ctr + Vector2(-15 * scale_f, -4 * scale_f), Vector2(6 * scale_f, 11 * scale_f)), _gear_col(oh, Color("946234")))
	var mh = str(eq.get("main_hand", ""))
	if mh != "":
		c.draw_line(ctr + Vector2(11 * scale_f, 3 * scale_f), ctr + Vector2(13 * scale_f, -15 * scale_f), _gear_col(mh, Color.WHITE), maxf(2.0, 3.0 * scale_f))
	var head_p = ctr + Vector2(0, -14 * scale_f)
	c.draw_circle(head_p, 9 * scale_f, Color("f0c090"))
	var hd = str(eq.get("head", ""))
	if hd != "":
		c.draw_arc(head_p + Vector2(0, -2 * scale_f), 9.5 * scale_f, PI, TAU, 14, _gear_col(hd, Color("8d9aa8")), 5.5 * scale_f)
	c.draw_circle(head_p + dir * (6 * scale_f), maxf(1.5, 2.5 * scale_f), Color.BLACK)
	if is_swing:
		var scol = Color("ffd859") if is_crit else Color.WHITE
		c.draw_arc(ctr, 34 * scale_f, dir.angle() - 1, dir.angle() + 1, 12, scol, (6.5 if is_crit else 5.0) * scale_f)

func _draw():
	draw_hero(self, Vector2.ZERO, 1.0, Game.s.equipment, face, step, dodge > 0, swing > 0, crit_swing)
