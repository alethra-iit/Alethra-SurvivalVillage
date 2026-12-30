extends RefCounted
# Migrasi dan pembersihan data kalender/cuaca di dalam save (v14).
const Weather = preload("res://scripts/time/weather.gd")

# Save lama: kalender mulai 1 Musim Semi pada hari yang sedang berjalan, cuaca cerah.
static func reset(d: Dictionary) -> void:
	d.cal_start = maxi(1, int(_num(d.get("day"), 1)))
	d.weather = "cerah"
	d.forecast = "cerah"

static func clean(d: Dictionary) -> void:
	d.cal_start = int(_num(d.get("cal_start"), 1))
	for key in ["weather", "forecast"]:
		if not (d.get(key) is String and Game.weather.has(d.get(key))): d[key] = "cerah"

static func _num(value, fallback: float) -> float:
	return float(value) if value is float or value is int else fallback
