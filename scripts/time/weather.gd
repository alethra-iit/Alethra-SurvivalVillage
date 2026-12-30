extends RefCounted
# Cuaca harian: s.weather (hari ini) dan s.forecast (besok). Data: data/weather.json.
const Calendar = preload("res://scripts/time/calendar.gd")

static func id() -> String:
	var w := str(Game.s.get("weather", "cerah"))
	return w if Game.weather.has(w) else "cerah"

static func data() -> Dictionary:
	return Game.weather[id()]

static func mod(key: String) -> float:
	return float(data()[key])

static func raining() -> bool:
	return bool(data().rain)

# Cuaca yang membuat warga berteduh.
static func bad() -> bool:
	return raining() or id() == "salju"

# Pilih cuaca menurut bobot musim pada "day". roll 0..1.
static func pick(day: int, roll: float) -> String:
	var table: Dictionary = Calendar.season(day).weather
	var total := 0.0
	for k in table: total += float(table[k])
	var left := roll * total
	for k in table:
		left -= float(table[k])
		if left < 0: return k
	return table.keys().back()

# Dipanggil tiap pergantian hari (s.day sudah bertambah).
static func next_day() -> void:
	Game.s.weather = str(Game.s.forecast)
	Game.s.forecast = pick(int(Game.s.day) + 1, randf())

# Kali pertumbuhan tanaman menurut musim dan cuaca.
static func crop_factor(crop_id: String) -> float:
	var by_season: Dictionary = Game.crops[crop_id].get("season", {})
	return float(by_season.get(Calendar.season().id, 1.0)) * mod("crop")

# Bobot spawn liar menurut cuaca; baris di data/spawns.json tidak diubah.
static func spawn_table(table: Array) -> Array:
	var extra: Dictionary = data().spawn_weight
	return table.map(func(row):
		var out: Dictionary = row.duplicate()
		out.weight = float(row.weight) * float(extra.get(row.k, 1.0))
		return out)
