extends Node
var data = JSON.parse_string(FileAccess.get_file_as_string("res://data/data.json"))
var s = {}
var slot = 1
var msg = ""

func _ready(): fresh()

func fresh():
	s = {"pos":[0,60],"hp":100,"lvl":1,"xp":0,"sword":0,"day":1,"t":0.1,
		"inv":{"wood":15,"stone":8,"food":3,"leather":0},"things":[]}
	var r = RandomNumberGenerator.new()
	r.seed = 7
	for i in 90:
		var p = Vector2(r.randf_range(-1150,1150), r.randf_range(-750,750))
		if p.length() > 300:
			s.things.append({"k":"tree" if p.x < 200 else "rock","x":p.x,"y":p.y,"hp":3,"g":-1.0})

func max_hp(): return 100 + 12 * (int(s.lvl) - 1)
func atk(): return 10 + 2 * int(s.lvl) + 6 * int(s.sword)
func add(k, n): s.inv[k] = int(s.inv.get(k, 0)) + n

func pay(cost):
	for k in cost:
		if s.inv.get(k, 0) < cost[k]:
			msg = "Bahan kurang: " + k
			return false
	for k in cost: add(k, -int(cost[k]))
	return true

func gain(x):
	s.xp += x
	while s.xp >= int(s.lvl) * 50:
		s.xp -= int(s.lvl) * 50
		s.lvl += 1
		s.hp = max_hp()
		msg = "Naik level!"

func population():
	return s.things.filter(func(t): return t.k == "house").size()

func save_game():
	var f = FileAccess.open("user://slot%d.json" % slot, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(s))
		msg = "Tersimpan di slot %d" % slot

func load_game():
	var path = "user://slot%d.json" % slot
	var d = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
	if d is Dictionary:
		s = d
		msg = "Slot %d dimuat" % slot
		return true
	msg = "Slot %d kosong" % slot
	return false
