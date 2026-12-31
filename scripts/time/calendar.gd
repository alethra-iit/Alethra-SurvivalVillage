extends RefCounted
# Jam, kalender, dan musim. Semua diturunkan dari s.day, s.t, dan s.cal_start.
# Data: data/calendar.json.

# Jam 0..24. t 0..NIGHT = 06.00-18.00, t NIGHT..1 = 18.00-06.00.
static func hour_at(t: float) -> float:
	var day_h := float(Game.calendar.day_hour)
	var night_h := float(Game.calendar.night_hour)
	if t <= Game.NIGHT: return day_h + t / Game.NIGHT * (night_h - day_h)
	return fposmod(night_h + (t - Game.NIGHT) / (1.0 - Game.NIGHT) * (24.0 - night_h + day_h), 24.0)

# Kebalikan hour_at(), dipakai panel debug dan tes.
static func t_at(hour: float) -> float:
	var day_h := float(Game.calendar.day_hour)
	var night_h := float(Game.calendar.night_hour)
	var since := fposmod(hour - day_h, 24.0)
	var light := night_h - day_h
	if since <= light: return since / light * Game.NIGHT
	return Game.NIGHT + (since - light) / (24.0 - light) * (1.0 - Game.NIGHT)

static func hour() -> float:
	return hour_at(float(Game.s.t))

static func dawn(h: float) -> bool:
	return h >= float(Game.calendar.dawn_hour) and h < float(Game.calendar.day_hour)

static func clock() -> String:
	# Dibulatkan ke 10 menit agar angka di HUD tidak berkedip.
	var minutes := (int(floor(hour() * 60.0 + 0.001)) / 10) * 10
	return "%02d.%02d" % [(minutes / 60) % 24, minutes % 60]

static func part() -> String:
	var h := hour()
	# Subuh hanya pembagian waktu; aturan malam (raid, toko, tidur) tetap sampai 06.00.
	if dawn(h): return "Subuh"
	if Game.night(): return "Malam"
	if h < 9.0: return "Pagi"
	return "Siang" if h < 15.0 else "Sore"

# Hari kalender mulai 1. Save lama mulai kalender dari hari saat dimigrasi.
static func date_day(day := -1) -> int:
	if day < 0: day = int(Game.s.day)
	return maxi(1, day - int(Game.s.cal_start) + 1)

static func length() -> int:
	return int(Game.calendar.days_per_season)

static func season_index(day := -1) -> int:
	return ((date_day(day) - 1) / length()) % Game.calendar.seasons.size()

static func season(day := -1) -> Dictionary:
	return Game.calendar.seasons[season_index(day)]

static func day_of_season(day := -1) -> int:
	return (date_day(day) - 1) % length() + 1

static func year(day := -1) -> int:
	return (date_day(day) - 1) / (length() * Game.calendar.seasons.size()) + 1

static func weekday_index(day := -1) -> int:
	return (date_day(day) - 1) % Game.calendar.weekdays.size()

static func weekday(day := -1) -> String:
	return str(Game.calendar.weekdays[weekday_index(day)])

static func date_text(day := -1) -> String:
	return "%s, %d Musim %s, Tahun %d" % [weekday(day), day_of_season(day), season(day).name, year(day)]
