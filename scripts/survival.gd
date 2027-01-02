class_name Survival
# Aturan waktu dan rasa lapar. Keduanya hanya berjalan saat game aktif (bukan jam
# perangkat), jadi menutup game tidak membuat karakter kelaparan.
const DAY_SECONDS := 600.0 # satu hari penuh = 10 menit bermain
const START := 7.0 * 60.0 # save baru dan save lama mulai pukul 07.00
const FULL := 100.0
const EMPTY_AFTER := 1200.0 # kenyang -> kosong dalam 20 menit
const FOOD := {"wortel": 25.0, "beri": 10.0} # makanan -> tambahan kenyang
const LOW := 25.0
const SLOW := 0.7 # kecepatan jalan saat perut kosong; tidak ada hukuman lain
const MAX_STEP := 0.25 # lompatan waktu setelah app dijeda diabaikan

static func advance(delta: float) -> void:
	var d := minf(delta, MAX_STEP)
	State.time += d * 1440.0 / DAY_SECONDS
	State.food = maxf(0.0, State.food - d * FULL / EMPTY_AFTER)

static func day() -> int:
	return int(State.time / 1440.0) + 1

static func hour() -> float:
	return fposmod(State.time, 1440.0) / 60.0

static func phase() -> String:
	var h := hour()
	if h < 5.0 or h >= 19.0:
		return "Malam"
	if h < 11.0:
		return "Pagi"
	return "Siang" if h < 16.0 else "Sore"

static func clock() -> String:
	var m := int(fposmod(State.time, 1440.0))
	return "Hari %d  %02d.%02d  %s" % [day(), m / 60, m % 60, phase()]

static func speed() -> float:
	return SLOW if State.food <= 0.0 else 1.0

# Makan satu buah. "" = berhasil, selain itu alasan gagal.
# from_hand: ambil dari slot terpilih, bukan dari tas.
static func eat(name := "wortel", from_hand := false) -> String:
	if State.food > FULL - 5.0:
		return "Masih kenyang"
	if State.bag.total(name) < 1:
		return "Belum punya %s" % Bag.NAMES[name].to_lower()
	if from_hand:
		State.bag.use_held()
	else:
		State.bag.take(name, 1)
	State.food = minf(FULL, State.food + FOOD[name])
	State.save()
	return ""
