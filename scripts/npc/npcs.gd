extends RefCounted
# Posisi NPC menurut jadwal, serta gambarnya. Posisi tidak disimpan:
# saat dimuat NPC langsung berada di tempat sesuai jam permainan.
const Quests = preload("res://scripts/quest/quests.gd")
const Art = preload("res://scripts/npc/art.gd")
var spots := {}  # id -> Vector2

static func phase() -> int:
	var out := 0
	for i in Game.npcs.phases.size():
		if float(Game.s.t) >= float(Game.npcs.phases[i].from): out = i
	return out

static func raid_on() -> bool:
	return Game.s.raid.get("phase", "") == "active"

static func activity(id: String) -> String:
	if raid_on(): return "Bersiaga menghadapi raid"
	return str(Game.npcs.people[id].schedule[phase()].act)

static func target(id: String) -> Vector2:
	var d: Dictionary = Game.npcs.people[id]
	if raid_on():
		return Vector2(d.shelter[0], d.shelter[1])
	var spot: Dictionary = d.schedule[phase()]
	return Vector2(spot.x, spot.y)

func reset() -> void:
	spots = {}
	for id in Game.npcs.people: spots[id] = target(id)

func tick(delta: float) -> void:
	for id in Game.npcs.people:
		var goal := target(id)
		spots[id] = spots.get(id, goal).move_toward(goal, float(Game.npcs.speed) * delta)

func at(id: String) -> Vector2:
	return spots.get(id, target(id))

# Id NPC terdekat dalam jangkauan bicara, atau "".
func nearest(p: Vector2) -> String:
	var best := ""
	var reach := float(Game.npcs.talk_range)
	for id in Game.npcs.people:
		var d := p.distance_to(at(id))
		if d < reach:
			reach = d
			best = id
	return best

func draw(w: Node2D) -> void:
	for id in Game.npcs.people:
		Art.paint(w, Game.npcs.people[id], at(id), Quests.marker(id))
