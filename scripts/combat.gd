class_name Combat
# Aturan HP, senjata, monster, EXP, dan level. Angka cukup diubah di sini.
const MAP := "hutan" # kunci save monster (dipertahankan)
const HOME := Vector2(-126, -66) # pusat kawasan monster di Hutan Monster
const BASE_HP := 100
const HP_PER_LEVEL := 10
const SWORD := 10 # Pedang Besi Tua, satu-satunya senjata
const SWORD_PER_LEVEL := 2
const REACH := 1.5
const GHOST_NEAR := 3.5 # siluet monster hanya tampak sedekat ini dengan pemain
const REGEN_WAIT := 6.0 # detik tanpa terkena sebelum HP pulih
const REGEN := 3.0 # HP per detik
const KINDS := {
	"lendir": {"name": "Lendir Hutan", "hp": 30, "damage": 8, "xp": 10, "respawn": 60.0,
		"speed": 1.7, "see": 4.5, "leash": 8.0, "bar": 1.0, "shadow": 0.35},
	"jamur": {"name": "Jamur Liar", "hp": 45, "damage": 12, "xp": 18, "respawn": 90.0,
		"speed": 1.4, "see": 4.5, "leash": 8.0, "bar": 1.3, "shadow": 0.4},
}
const LUNGE_TIME := 0.25 # jamur menyeruduk lurus ke posisi pemain saat ancang-ancang selesai
const LUNGE_SPEED := 4.5
# [jenis, titik] di luar jalan. Urutan jangan diubah: dipakai kunci muncul ulang di save.
const SPOTS := [["lendir", Vector2(-8, 8)], ["lendir", Vector2(6, 7)], ["lendir", Vector2(10, -4)],
	["lendir", Vector2(2, 11)], ["lendir", Vector2(-9, -9)], ["lendir", Vector2(12, 9)],
	["jamur", Vector2(13, -11)], ["jamur", Vector2(-13, 12)], ["jamur", Vector2(8, 15)]]
static var calm := REGEN_WAIT

static func near_spot(p: Vector2) -> bool:
	return SPOTS.any(func(s): return p.distance_to(HOME + s[1]) < 2.0)

static func max_hp() -> int:
	return BASE_HP + (State.level - 1) * HP_PER_LEVEL

static func damage() -> int:
	return SWORD + (State.level - 1) * SWORD_PER_LEVEL

static func need() -> int:
	return State.level * 30

# Mengembalikan true jika naik level (HP penuh lagi).
static func gain(xp: int) -> bool:
	State.xp += xp
	var up := false
	while State.xp >= need():
		State.xp -= need()
		State.level += 1
		up = true
	if up:
		State.hp = max_hp()
	return up

static func hurt(n: int) -> void:
	calm = 0.0
	State.hp = cap(State.hp - n)

static func cap(v: float) -> float:
	return clampf(v, 0.0, max_hp())

static func advance(delta: float) -> void:
	calm += delta
	if calm >= REGEN_WAIT and State.hp > 0.0:
		State.hp = cap(State.hp + REGEN * delta)

static func popup(parent: Node3D, at: Vector3, text: String, color: Color) -> void:
	var l := Label3D.new()
	l.text = text
	l.modulate = color
	l.font_size = 44
	l.pixel_size = 0.01
	l.outline_size = 12
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.position = at + Vector3(0, 1.4, 0)
	parent.add_child(l)
	var tw := l.create_tween()
	tw.tween_property(l, "position:y", l.position.y + 0.7, 0.6)
	tw.tween_callback(l.queue_free)
