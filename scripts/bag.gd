class_name Bag
extends RefCounted
# Isi tas: slot tetap, tiap slot kosong (null) atau tumpukan [nama, jumlah].
signal changed
const SIZE := 24
const STACK := 50
const NAMES := {"kayu": "Kayu", "batu": "Batu", "wortel": "Wortel"} # urutan ini dipakai saat merapikan
var slots: Array = []
var extra := {} # item yang tidak muat (dari save lama); masuk sendiri saat ada ruang

func _init() -> void:
	slots.resize(SIZE)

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
			var fit := mini(n, STACK) if i < SIZE else 0
			if fit > 0:
				slots[i] = [str(s[0]), fit]
			keep(str(s[0]), n - fit)
		for name: String in d.get("extra", {}):
			keep(name, int(d.extra[name]))
	else:
		for name: String in d.get("items", {}):
			keep(name, int(d["items"][name]))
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

# Isi tumpukan sejenis dulu, baru slot kosong.
func fill(name: String, n: int) -> int:
	for s in slots:
		if n > 0 and s != null and s[0] == name:
			var take := mini(n, STACK - s[1])
			s[1] += take
			n -= take
	for i in SIZE:
		if n > 0 and slots[i] == null:
			slots[i] = [name, mini(n, STACK)]
			n -= slots[i][1]
	return n

func pour() -> void:
	for name: String in extra.keys():
		var left := fill(name, extra[name])
		if left > 0:
			extra[name] = left
		else:
			extra.erase(name)

# Membuang n item: kelebihan dulu, lalu tumpukan dari belakang.
func take(name: String, n: int) -> void:
	var spare := mini(n, int(extra.get(name, 0)))
	if spare > 0:
		extra[name] -= spare
		n -= spare
		if extra[name] == 0:
			extra.erase(name)
	for i in range(SIZE - 1, -1, -1):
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
	return SIZE - slots.count(null)

# Pindah ke slot kosong, gabung jika sejenis, selain itu bertukar tempat.
func move(from: int, to: int) -> void:
	var a = slots[from]
	var b = slots[to]
	if from == to or a == null:
		return
	if b != null and a[0] == b[0] and b[1] < STACK:
		var take := mini(a[1], STACK - b[1])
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
	return i >= 0 and slots[i] != null and slots[i][1] > 1 and slots.has(null)

# Separuh (dibulatkan ke bawah) pindah ke slot kosong pertama.
func split(i: int) -> void:
	if not can_split(i):
		return
	var half: int = slots[i][1] / 2
	slots[slots.find(null)] = [slots[i][0], half]
	slots[i][1] -= half
	changed.emit()

# Gabungkan tumpukan sejenis dan susun dari slot pertama.
func tidy() -> void:
	var names: Array = NAMES.keys()
	for s in slots:
		if s != null and not names.has(s[0]):
			names.append(s[0])
	var sums := {}
	for name: String in names:
		sums[name] = total(name)
	slots.fill(null)
	extra = {}
	for name: String in names:
		keep(name, fill(name, sums[name]))
	changed.emit()
