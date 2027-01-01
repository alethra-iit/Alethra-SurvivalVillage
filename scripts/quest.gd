class_name Quest
# Data NPC dan satu quest antar bahan. Status disimpan di State.quest.
enum { NEW, ACTIVE, DONE }
const NAME := "Pak Darma"
const JOB := "Tukang Kayu"
const LOOK := "darma" # tampilan di scripts/character.gd
const NEED := {"kayu": 10, "batu": 5}
const REWARD := {"wortel": 5}
# Rute mondar-mandir, sengaja di jalan desa: di sana tidak bisa dibangun atau dicangkul.
const ROUTE: Array[Vector2] = [Vector2(3.0, 0.3), Vector2(5.2, -0.4), Vector2(7.4, 0.3)]

static func ready_to_deliver() -> bool:
	return State.quest == ACTIVE and NEED.keys().all(func(k): return State.bag.total(k) >= NEED[k])

static func progress() -> String:
	return ", ".join(NEED.keys().map(func(k): return "%s %d/%d" % [Bag.NAMES[k], mini(State.bag.total(k), NEED[k]), NEED[k]]))

static func tracker() -> String:
	if State.quest != ACTIVE:
		return ""
	if ready_to_deliver():
		return "Tugas: bahan lengkap, temui %s di Desa Utama" % NAME
	return "Tugas: antar ke %s (%s)" % [NAME, progress()]

# Halaman dialog dan tulisan tombol utama pada halaman terakhir ("" = tidak ada).
static func talk() -> Dictionary:
	if State.quest == NEW:
		return {"action": "Terima", "pages": [
			"Halo! Saya Darma, tukang kayu di desa ini.",
			"Atap lapak di dekat sini mulai bocor, padahal pinggang saya sedang tidak kuat menebang.",
			"Bisa antarkan 10 kayu dan 5 batu? Nanti saya beri 5 wortel."]}
	if ready_to_deliver():
		return {"action": "Serahkan", "pages": ["Wah, bahannya sudah lengkap! Boleh saya terima sekarang?"]}
	if State.quest == ACTIVE:
		return {"action": "", "pages": ["Bahannya belum cukup: %s." % progress(),
			"Cari pohon dan batu di pinggir desa atau di jalan setapak."]}
	return {"action": "", "pages": ["Terima kasih sudah mengantar bahannya. Lapak itu sekarang aman dari hujan."]}

# Menjalankan tombol utama; mengembalikan pesan singkat untuk pemain.
static func act() -> String:
	var message := ""
	if State.quest == NEW:
		State.quest = ACTIVE
		message = "Tugas baru: antar 10 kayu dan 5 batu"
	elif ready_to_deliver():
		for k: String in NEED:
			State.bag.take(k, NEED[k])
		# Tas penuh: hadiah disimpan di "extra" dan masuk sendiri saat ada ruang.
		for k: String in REWARD:
			State.bag.keep(k, State.bag.add(k, REWARD[k]))
		State.quest = DONE
		message = "Tugas selesai! Wortel +%d" % REWARD.wortel
	State.save()
	return message
