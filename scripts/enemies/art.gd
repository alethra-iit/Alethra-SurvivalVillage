extends RefCounted
const Sprites = preload("res://scripts/art/sprites.gd")
# Gambar monster lewat kode.
const RiftArt = preload("res://scripts/story/rift_art.gd")
# Posisi garis HP untuk sprite yang lebih tinggi dari sel lama.
const BAR_Y := {"goblin": -30.0, "wolf": -25.0, "skeleton": -26.0,
	"slime": -17.0, "spider": -23.0, "bat": -26.0,
	"stone_golem": -34.0, "crystal_golem": -85.0, "rift_lord": -84.0}
const SHADOW := {"wolf": 9.0, "spider": 10.0, "stone_golem": 9.0, "crystal_golem": 9.0, "orc": 8.0, "slime": 7.0, "goblin": 6.0, "skeleton": 6.0}

static func paint(e):
	var d = e.d
	var r = float(d.size)
	if d.has("arc"):
		_slash(e)
	var m := Sprites.motion(e.get_instance_id(), e.position)
	var tint := Color.WHITE
	if e.kind == "crystal_golem":
		_boss(e, r)
		if e.enraged(): tint = Color("ff9ab8")
	elif e.kind == "rift_lord":
		RiftArt.paint(e)
		if e.enraged(): tint = Color("ff8098")
	_shadow(e, r)
	# Diam di dekat pemain di sela serangan: tetap menghadap pemain.
	if e.state == "chase" and e.face != Vector2.ZERO:
		m = [Sprites.dir_of(e.face), 0]
	if d.has("arc"):
		if e.state == "attack":
			m = [Sprites.dir_of(e.aim), 4 + mini(2, int(3.0 * (1.0 - clampf(e.windup / d.windup, 0, 1))))]
		elif e.swing > 0.0:
			m = [Sprites.dir_of(e.aim), 7 + mini(2, int(3.0 * (1.0 - e.swing / e.SWING)))]
	else:
		m = _strike_frame(e, m)
	Sprites.monster(e, e.kind, r, m[0], m[1], tint)
	e.draw_rect(Rect2(-14, float(BAR_Y.get(e.kind, -r - 9)), 28.0 * max(e.hp, 0) / e.max_hp, 4), Color.RED)
	if e.show_ai:
		e.draw_string(ThemeDB.fallback_font, Vector2(-30, r + 14), e.state, HORIZONTAL_ALIGNMENT_CENTER, 60, 11)
		e.draw_arc(Vector2.ZERO, e.sight(), 0, TAU, 48, Color(1, 1, 0, 0.25), 1)

# Arah dan frame serang untuk monster tanpa "arc": 4-6 ancang-ancang, 7-9 serangan.
# Hantaman boss (slam) dan cincin Penguasa Retakan selalu memakai frame itu. Serangan biasa
# bos bergantian dengan gerakan kedua (10-12 ancang-ancang, 13-15 pukul).
static func _strike_frame(e, m: Array) -> Array:
	var slam = e.get("slam_t")
	var ring = e.get("ring_t")
	if slam != null and slam > 0.0:
		var to: Vector2 = e.slam_at - e.position
		return [Sprites.dir_of(to) if to.length() > 1.0 else m[0], _windup_frame(slam, float(e.d.boss.slam_windup))]
	if ring != null and ring > 0.0:
		return [m[0], _windup_frame(ring, float(e.d.boss.ring_windup))]
	if e.state == "attack":
		return [Sprites.dir_of(e.aim), _windup_frame(e.windup, float(e.d.windup)) + (6 if e.alt else 0)]
	if e.lunge > 0.0:
		var dir: int = Sprites.dir_of(e.face) if e.face != Vector2.ZERO else m[0]
		return [dir, 7 + mini(2, int(3.0 * (1.0 - e.lunge / e.SWING))) + (6 if e.alt else 0)]
	return m

static func _windup_frame(left: float, total: float) -> int:
	return 4 + mini(2, int(3.0 * (1.0 - clampf(left / total, 0, 1))))

# Kilatan tebasan goblin dan skeleton. Area merah sengaja tidak digambar;
# ancang-ancang terbaca dari animasinya. Serigala dan orc: strike_fx.gd.
static func _slash(e) -> void:
	if e.swing <= 0.0 or e.kind in ["wolf", "orc"]: return
	var reach := float(e.d.range) + 8.0
	var mid: float = e.aim.angle()
	var half := deg_to_rad(float(e.d.arc)) / 2.0
	var t: float = 1.0 - e.swing / e.SWING
	var end := mid - half + 2.0 * half * minf(1.0, t * 2.0)
	e.draw_colored_polygon(_crescent(mid - half, maxf(end, mid - half + 0.2), reach - 9.0, reach), Color(1, 0.95, 0.85, 0.8 * (1.0 - t)))

# Bulan sabit: tebal di tengah, runcing di kedua ujung.
static func _crescent(from: float, to: float, inner: float, outer: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in 17: points.append(Vector2.from_angle(lerpf(from, to, i / 16.0)) * outer)
	for i in range(15, 0, -1):
		var r := outer - (outer - inner) * pow(sin(PI * i / 16.0), 0.8)
		points.append(Vector2.from_angle(lerpf(from, to, i / 16.0)) * r)
	return points

# Bayangan di tanah, di bawah kaki sprite (baris 26 dari sel 32). Penerbang: kecil dan pucat.
static func _shadow(e, r: float) -> void:
	var k := maxf(1.75, r * 2.8 / 20.0)
	var wide: float = k * (5.0 if e.flies() else float(SHADOW.get(e.kind, 7.0)))
	e.draw_set_transform(Vector2(0, 10.0 * k), 0.0, Vector2(1.0, 0.45))
	e.draw_circle(Vector2.ZERO, wide, Color(0.04, 0.07, 0.05, 0.22 if e.flies() else 0.35))
	e.draw_set_transform(Vector2.ZERO)

static func _boss(e, _r: float):
	if e.slam_t > 0.0:
		var at: Vector2 = e.slam_at - e.position
		var reach := float(e.d.boss.slam_radius)
		var f := 1.0 - clampf(e.slam_t / float(e.d.boss.slam_windup), 0, 1)
		e.draw_circle(at, reach, Color(1, 0.2, 0.5, 0.15 + 0.25 * f))
		e.draw_arc(at, reach * f, 0, TAU, 32, Color("ff4a9a"), 3)
		e.draw_arc(at, reach, 0, TAU, 32, Color("ff4a9a"), 2)
