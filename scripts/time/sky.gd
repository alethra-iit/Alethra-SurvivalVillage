extends Node2D
# Warna langit menurut jam dan cuaca, serta efek hujan, salju, dan kabut di layar.
const Weather = preload("res://scripts/time/weather.gd")
const Areas = preload("res://scripts/areas/areas.gd")
const Calendar = preload("res://scripts/time/calendar.gd")
const DAY = Color(1, 1, 1)
const SUBUH = Color(0.60, 0.54, 0.78)  # 05.00, biru keunguan
const DAWN = Color(0.84, 0.74, 0.86)  # 06.00, ungu merah muda
const MORNING = Color(1.0, 0.89, 0.74)  # 07.00-08.00, keemasan lembut
const DUSK = Color(1.0, 0.82, 0.66)
const NIGHT = Color(0.45, 0.45, 0.7)
var clock := 0.0
var shown := ""  # efek yang terakhir digambar

static func time_tint(t: float) -> Color:
	var h := Calendar.hour_at(t)
	# Subuh: biru malam (04.00) -> keunguan (05.00) -> warna fajar (06.00).
	if t > Game.NIGHT and Calendar.dawn(h):
		var p := inverse_lerp(float(Game.calendar.dawn_hour), float(Game.calendar.day_hour), h)
		return NIGHT.lerp(SUBUH, p * 2.0) if p < 0.5 else SUBUH.lerp(DAWN, p * 2.0 - 1.0)
	if t > Game.NIGHT: return DUSK.lerp(NIGHT, clampf((t - Game.NIGHT) / 0.02, 0.0, 1.0))
	if t > Game.NIGHT - 0.07: return DAY.lerp(DUSK, (t - Game.NIGHT + 0.07) / 0.07)
	if h < 7.0: return DAWN.lerp(MORNING, clampf(h - 6.0, 0.0, 1.0))
	if h < 9.0: return MORNING.lerp(DAY, clampf(h - 8.0, 0.0, 1.0))
	return DAY

# Dipakai CanvasModulate untuk dunia.
static func tint() -> Color:
	# Gua selalu remang, tidak tergantung jam dan cuaca.
	if Areas.indoor(): return Color(str(Areas.data().tint))
	return time_tint(float(Game.s.t)) * Color(str(Weather.data().tint))

func _process(delta: float) -> void:
	clock += delta
	var fx := "" if Areas.indoor() else str(Weather.data().fx)
	# Cuaca tanpa partikel tidak perlu digambar ulang tiap frame.
	if fx in ["rain", "storm", "snow", "fog"] or fx != shown: queue_redraw()
	shown = fx

func _draw() -> void:
	if Areas.indoor(): return
	var v := get_viewport_rect().size
	match str(Weather.data().fx):
		"rain": _rain(v, 90, 620.0)
		"storm":
			_rain(v, 150, 820.0)
			# Kilat lembut dan jarang agar tidak menyilaukan.
			if fmod(clock, 9.0) < 0.12: draw_rect(Rect2(Vector2.ZERO, v), Color(1, 1, 1, 0.18))
		"snow":
			for i in 80:
				var x := fposmod(i * 137.0 + sin(clock + i) * 24.0, v.x)
				var y := fposmod(i * 83.0 + clock * (45.0 + i % 5 * 9.0), v.y)
				draw_circle(Vector2(x, y), 1.5 + i % 3, Color(1, 1, 1, 0.75))
		"fog":
			draw_rect(Rect2(Vector2.ZERO, v), Color(0.85, 0.87, 0.86, 0.16))
			for i in 6:
				var x := fposmod(i * 260.0 + clock * (8.0 + i * 2.0), v.x + 400.0) - 200.0
				draw_circle(Vector2(x, v.y * (0.15 + 0.14 * i)), 110.0, Color(0.9, 0.92, 0.9, 0.07))

func _rain(v: Vector2, drops: int, fall: float) -> void:
	for i in drops:
		var y := fposmod(i * 89.0 + clock * fall, v.y + 40.0) - 20.0
		var x := fposmod(i * 151.0 - y * 0.25, v.x)
		draw_line(Vector2(x, y), Vector2(x - 4, y + 15), Color(0.75, 0.85, 1.0, 0.45), 1.5)
