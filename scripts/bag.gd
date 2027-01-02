class_name Bag
extends RefCounted
# Isi tas: slot tetap, tiap slot kosong (null) atau tumpukan [nama, jumlah].
# Indeks 0..23 slot tas, 24..28 slot cepat 1-5 (bebas), 29 slot senjata.
signal changed
const SIZE := 24
const STACK := 50
const HOTBAR := 6
const ALL := SIZE + HOTBAR
const WEAPON := ALL - 1
const WEAPONS := ["pedang"] # senjata tidak menumpuk
const NAMES := {"kayu": "Kayu", "batu": "Batu", "wortel": "Wortel", "pedang": "Pedang"} # urutan ini dipakai saat merapikan
var slots: Array = []
var extra := {} # item yang tidak muat (dari save lama); masuk sendiri saat ada ruang

func _init() -> void:
	slots.resize(ALL)
	slots[WEAPON] = ["pedang", 1]

static func limit(name: String) -> int:
	return 1 if name in WEAPONS else STACK

# Senjata dipakai hanya jika terpasang di slot senjata.
func armed() -> bool:
	return slots[WEAPON] != null

# Slot tas kosong pertama; slot cepat hanya diisi pemain sendiri.
func free_slot() -> int:
	for i in SIZE:
		if slots[i] == null:
			return i
	return -1

# Isi dari save. Save sebelum Tahap 6 hanya punya "items": {nama: jumlah}.
func read(d: Dictionary) -> void:
	slots.fill(null)
	extra = {}
	var saved = d.get("slots")
	if saved is Array:
		for i in saved.size():
			var s = saved[i]
			if not (s is Array and s.size() == 2 and int(s[1]) > 0):
				continue
			var n := int(s[1])
			var fits: bool = i < ALL and (i != WEAPON or str(s[0]) in WEAPONS)
			var fit := mini(n, limit(str(s[0]))) if fits else 0
			if fit > 0:
				slots[i] = [str(s[0]), fit]
			keep(str(s[0]), n - fit)
		for name: String in d.get("extra", {}):
			keep(name, int(d.extra[name]))
	else:
		for name: String in d.get("items", {}):
			keep(name, int(d["items"][name]))
	# Pedang selalu dimiliki: save sebelum ada slot senjata mendapatkannya di sana.
	if total("pedang") == 0:
		if slots[WEAPON] == null:
			slots[WEAPON] = ["pedang", 1]
		else:
			keep("pedang", 1)
	pour()

func keep(name: String, n: int) -> void:
	if n > 0:
		extra[name] = int(extra.get(name, 0)) + n

# Menambah item; mengembalikan sisa yang tidak muat.
func add(name: String, n := 1) -> int:
	var left := fill(name, n)
	if left != n:
		changed.emit()
	return left

# Isi tumpukan sejenis dulu (tas lalu slot cepat), baru slot tas yang kosong.
func fill(name: String, n: int, top_hotbar := true) -> int:
	for i in (ALL if top_hotbar else SIZE):
		var s = slots[i]
		if n > 0 and s != null and s[0] == name:
			var take := mini(n, limit(name) - s[1])
			s[1] += take
			n -= take
	for i in SIZE:
		if n > 0 and slots[i] == null:
			slots[i] = [name, mini(n, limit(name))]
			n -= slots[i][1]
	return n

func pour() -> void:
	for name: String in extra.keys():
		var left := fill(name, extra[name])
		if left > 0:
			extra[name] = left
		else:
			extra.erase(name)

# Membuang n item: kelebihan dulu, lalu tas dari belakang, terakhir slot cepat.
func take(name: String, n: int) -> void:
	var spare := mini(n, int(extra.get(name, 0)))
	if spare > 0:
		extra[name] -= spare
		n -= spare
		if extra[name] == 0:
			extra.erase(name)
	for i in range(SIZE - 1, -1, -1) + range(ALL - 1, SIZE - 1, -1):
		var s = slots[i]
		if n > 0 and s != null and s[0] == name:
			var used_now := mini(n, s[1])
			s[1] -= used_now
			n -= used_now
			if s[1] == 0:
				slots[i] = null
	pour()
	changed.emit()

func total(name: String) -> int:
	var n := int(extra.get(name, 0))
	for s in slots:
		if s != null and s[0] == name:
			n += s[1]
	return n

func used() -> int:
	return SIZE - slots.slice(0, SIZE).count(null)

# Slot senjata hanya menerima senjata, termasuk saat bertukar tempat.
func can_move(from: int, to: int) -> bool:
	var a = slots[from]
	var b = slots[to]
	if from == to or a == null:
		return false
	if to == WEAPON and not a[0] in WEAPONS:
		return false
	return from != WEAPON or b == null or b[0] in WEAPONS

# Pindah ke slot kosong, gabung jika sejenis, selain itu bertukar tempat.
func move(from: int, to: int) -> void:
	if not can_move(from, to):
		return
	var a = slots[from]
	var b = slots[to]
	if b != null and a[0] == b[0] and b[1] < limit(b[0]):
		var take := mini(a[1], limit(b[0]) - b[1])
		b[1] += take
		a[1] -= take
		if a[1] == 0:
			slots[from] = null
	else:
		slots[from] = b
		slots[to] = a
	pour()
	changed.emit()

func can_split(i: int) -> bool:
	return i >= 0 and slots[i] != null and slots[i][1] > 1 and free_slot() >= 0

# Separuh (dibulatkan ke bawah) pindah ke slot tas kosong pertama.
func split(i: int) -> void:
	if not can_split(i):
		return
	var half: int = slots[i][1] / 2
	slots[free_slot()] = [slots[i][0], half]
	slots[i][1] -= half
	changed.emit()

# Gabungkan tumpukan sejenis di tas dan susun dari slot pertama.
# Slot cepat dan slot senjata tidak ikut diubah.
func tidy() -> void:
	var sums := extra.duplicate()
	for i in SIZE:
		var s = slots[i]
		if s != null:
			sums[s[0]] = int(sums.get(s[0], 0)) + s[1]
		slots[i] = null
	var names: Array = NAMES.keys()
	for name: String in sums:
		if not names.has(name):
			names.append(name)
	extra = {}
	for name: String in names:
		if sums.has(name):
			keep(name, fill(name, sums[name], false))
	changed.emit()
