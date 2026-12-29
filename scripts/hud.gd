extends Node2D
signal pressed(id)
const BTN = {"attack":["SERANG",-90,-90,55],"dodge":["HINDAR",-210,-60,40],"use":["AKSI",-200,-160,42],
	"build":["BANGUN",-80,-205,40],"craft":["TEMPA",-300,-55,34],"eat":["MAKAN",-300,-135,34],
	"save":["SIMPAN",-250,30,28],"load":["MUAT",-180,30,28],"slot":["SLOT",-110,30,28]}
var stick = Vector2.ZERO
var finger = -1
var origin = Vector2.ZERO

func at(id):
	var v = get_viewport_rect().size
	var b = BTN[id]
	return Vector2(v.x + b[1], b[2] if b[2] > 0 else v.y + b[2])

func _input(e):
	if e is InputEventScreenTouch:
		if e.pressed:
			for id in BTN:
				if e.position.distance_to(at(id)) <= BTN[id][3]:
					pressed.emit(id)
					return
			if e.position.x < get_viewport_rect().size.x / 2:
				finger = e.index
				origin = e.position
		elif e.index == finger:
			finger = -1
			stick = Vector2.ZERO
	elif e is InputEventScreenDrag and e.index == finger:
		stick = (e.position - origin).limit_length(70) / 70

func text(p, t, size = 16):
	draw_string(ThemeDB.fallback_font, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, size)

func _draw():
	var v = get_viewport_rect().size
	var base = origin if finger >= 0 else Vector2(120, v.y - 110)
	draw_circle(base, 70, Color(1,1,1,0.15))
	draw_circle(base + stick * 70, 28, Color(1,1,1,0.4))
	for id in BTN:
		draw_circle(at(id), BTN[id][3], Color(0,0,0,0.45))
		text(at(id) + Vector2(-26, 5), BTN[id][0], 13)
	var m = get_parent().get_parent()
	draw_rect(Rect2(10, 10, 200.0 * clamp(Game.s.hp / float(Game.max_hp()), 0, 1), 14), Color.RED)
	draw_rect(Rect2(10, 28, 2.0 * m.player.stamina, 10), Color.GREEN)
	text(Vector2(10,58), "Lv %d  XP %d  Pedang +%d  Slot %d" % [Game.s.lvl, Game.s.xp, Game.s.sword, Game.slot])
	text(Vector2(10,80), "Kayu %d  Batu %d  Makanan %d  Kulit %d" % [Game.s.inv.wood, Game.s.inv.stone, Game.s.inv.food, Game.s.inv.leather])
	text(Vector2(10,102), "Hari %d %s  Penduduk %d" % [Game.s.day, "MALAM - RAID!" if Game.s.t > 0.65 else "Siang", Game.population()])
	var k = m.world.KINDS[m.world.build]
	if k != "": text(Vector2(10,124), "Bangun %s %s, tekan AKSI" % [k, str(Game.data.buildings[k].cost)])
	text(Vector2(10,146), Game.msg)
