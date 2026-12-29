extends RefCounted

# Atribut dasar karakter. Bonus perlengkapan dihitung terpisah oleh equipment.gd.
const BASE_VALUE = 5
const POINTS_PER_LEVEL = 3
const DEFINITIONS = [
	{"id":"strength", "name":"Kekuatan", "short":"STR", "desc":"+2 serangan per poin di atas nilai dasar."},
	{"id":"vitality", "name":"Vitalitas", "short":"VIT", "desc":"+8 HP maksimum per poin di atas nilai dasar."},
	{"id":"agility", "name":"Kelincahan", "short":"AGI", "desc":"+2,5% kecepatan gerak per poin di atas nilai dasar."},
	{"id":"endurance", "name":"Ketahanan", "short":"END", "desc":"+5 stamina maksimum dan +0,5 regenerasi/detik per poin."},
	{"id":"intelligence", "name":"Kecerdasan", "short":"INT", "desc":"+3% XP yang diperoleh per poin di atas nilai dasar."},
	{"id":"luck", "name":"Keberuntungan", "short":"LCK", "desc":"+1% peluang serangan kritis per poin di atas nilai dasar."}
]

static func defaults() -> Dictionary:
	var values = {}
	for d in DEFINITIONS:
		values[d.id] = BASE_VALUE
	return values

static func sanitize(raw) -> Dictionary:
	var out = defaults()
	if raw is Dictionary:
		for d in DEFINITIONS:
			if raw.has(d.id):
				out[d.id] = clampi(int(raw[d.id]), BASE_VALUE, 999)
	return out

static func definition(id: String) -> Dictionary:
	for d in DEFINITIONS:
		if d.id == id:
			return d
	return {}
