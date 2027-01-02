class_name Monster
extends Node3D
# Monster (Lendir Hutan dan Jamur Liar): berkeliaran, mengejar, menyerang setelah ancang-ancang, lalu pulang.
const WINDUP := 0.5
const PAUSE := 1.4
static var cache := {}
static var jamur_sheet: Image
var kind := ""
var info: Dictionary
var lunge := 0.0 # > 0 = sedang menyeruduk
var aim := Vector2.ZERO
var struck := false
var world: World
var home: Vector2
var key := ""
var hp := 0
var sprite: Sprite3D
var ghost: Sprite3D # siluet samar agar terlihat di balik pohon
var shade: MeshInstance3D
var bar := Label3D.new()
var dir := 0
var t := 0.0
var goal: Vector2
var rest := 1.0
var windup := -1.0
var cooldown := 0.0
var dead := false

func setup(w: World, i: int) -> void:
	world = w
	kind = Combat.SPOTS[i][0]
	info = Combat.KINDS[kind]
	home = w.free_spot(Combat.SPOTS[i][1])
	key = "m%d" % i
	sprite = Billboard.sprite(frame_tex(0, 0))
	add_child(sprite)
	ghost = Billboard.sprite(sprite.texture)
	ghost.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
	ghost.no_depth_test = true
	ghost.modulate.a = 0.35
	ghost.render_priority = 1
	ghost.visible = false
	add_child(ghost)
	shade = Billboard.shadow(info.shadow, w.terrain, Vector3.ZERO)
	shade.top_level = true
	add_child(shade)
	bar.position.y = info.bar
	bar.font_size = 28
	bar.pixel_size = 0.01
	bar.outline_size = 10
	bar.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	bar.no_depth_test = true
	add_child(bar)
	revive()
	if State.gone.get(Combat.MAP, {}).get(key, 0.0) > Gather.now():
		set_dead(true)

func revive() -> void:
	hp = info.hp
	lunge = 0.0
	goal = home
	windup = -1.0
	place(home)
	set_dead(false)

func set_dead(v: bool) -> void:
	dead = v
	visible = not v
	shade.visible = not v

func flat() -> Vector2:
	return Vector2(position.x, position.z)

func place(p: Vector2) -> void:
	position = Vector3(p.x, world.terrain.height(p.x, p.y), p.y)
	Billboard.place_shadow(shade, world.terrain, position)

func step(to: Vector2, speed: float, delta: float) -> void:
	var from := flat()
	var next := from.move_toward(to, speed * delta)
	# Meluncur di sepanjang penghalang: coba lurus, lalu per sumbu.
	for p: Vector2 in [next, Vector2(next.x, from.y), Vector2(from.x, next.y)]:
		if p != from and not world.covered(world.blocks, p, 0.25):
			place(p.clamp(Vector2(-18.5, -18.5), Vector2(18.5, 18.5)))
			return
	goal = from

# Mengembalikan true jika mati.
func hit(n: int, from: Vector2) -> bool:
	hp -= n
	windup = -1.0
	lunge = 0.0
	cooldown = 0.6
	Combat.popup(world, position, str(n), Color("fff4d6"))
	step(flat() + (flat() - from).normalized(), 0.4, 1.0)
	sprite.modulate = Color(3, 3, 3)
	sprite.create_tween().tween_property(sprite, "modulate", Color.WHITE, 0.25)
	if hp > 0:
		return false
	set_dead(true)
	State.gone.get_or_add(Combat.MAP, {})[key] = Gather.now() + info.respawn
	return true

# Mengembalikan kerusakan yang diberikan ke pemain pada frame ini.
func update(delta: float, player: Vector3) -> int:
	var p := Vector2(player.x, player.z)
	if dead:
		if Gather.now() >= State.gone.get(Combat.MAP, {}).get(key, 0.0) and p.distance_to(home) > 6.0:
			revive()
		return 0
	t += delta
	cooldown -= delta
	var me := flat()
	var d := me.distance_to(p)
	var dealt := 0
	var chasing: bool = d < info.see and p.distance_to(home) < info.leash
	if lunge > 0.0:
		lunge -= delta
		step(me + aim, Combat.LUNGE_SPEED, delta)
		if not struck and flat().distance_to(p) < 0.8:
			struck = true
			dealt = info.damage
	elif windup >= 0.0:
		windup += delta
		if windup >= WINDUP: # sempat menghindar dengan menjauh
			windup = -1.0
			cooldown = PAUSE
			if kind == "jamur": # arah terkunci: bisa dihindari ke samping
				lunge = Combat.LUNGE_TIME
				aim = (p - me).normalized()
				struck = false
			elif d < 1.2:
				dealt = info.damage
	elif chasing:
		dir = Character.sector(p - me)
		if kind == "jamur" and d < 0.8: # mundur agar tidak menimpa pemain
			step(me * 2.0 - p, info.speed, delta)
		elif d > (1.3 if kind == "jamur" else 0.8):
			step(p, info.speed, delta)
		elif cooldown <= 0.0:
			windup = 0.0
	else:
		rest -= delta
		if me.distance_to(goal) > 0.1:
			dir = Character.sector(goal - me)
			step(goal, 0.8, delta)
		elif rest <= 0.0:
			rest = randf_range(2.0, 4.0)
			goal = home + Vector2(randf_range(-1.5, 1.5), randf_range(-1.5, 1.5))
			if me.distance_to(home) < 2.0:
				hp = info.hp
	sprite.texture = frame_tex(dir, int(t * 7.0) % 4)
	# Jamur melompat kecil saat berjalan.
	var hop: float = [0.0, 1.0, 2.0, 1.0][int(t * 7.0) % 4] if kind == "jamur" and windup < 0.0 and lunge <= 0.0 else 0.0
	sprite.offset = Vector2(0, sprite.texture.get_height() / 2.0 - 1.0 + hop)
	ghost.offset = sprite.offset
	ghost.texture = sprite.texture
	ghost.visible = flat().distance_to(p) <= Combat.GHOST_NEAR
	bar.text = "" if hp >= info.hp else "%d/%d" % [hp, info.hp]
	return dealt

func frame_tex(d: int, frame: int) -> ImageTexture:
	if kind != "jamur":
		return get_tex(d, 4 if windup >= 0.0 else frame)
	return mushroom(d, 2 if lunge > 0.0 else (1 if windup >= 0.0 else 0))

# Lembar assets/jamur.png: kolom = arah, baris = diam, ancang-ancang, menyeruduk.
static func mushroom(d: int, row: int) -> ImageTexture:
	var k := 100 + d * 3 + row
	if not cache.has(k):
		if jamur_sheet == null:
			jamur_sheet = (load("res://assets/jamur.png") as Texture2D).get_image()
		cache[k] = ImageTexture.create_from_image(jamur_sheet.get_region(Rect2i(d * 56, row * 56, 56, 56)))
	return cache[k]

# Lendir: 8 arah; frame 0-3 melompat, 4 ancang-ancang serang.
static func get_tex(d: int, frame: int) -> ImageTexture:
	var k := d * 8 + frame
	if cache.has(k):
		return cache[k]
	var im := Image.create_empty(44, 40, false, Image.FORMAT_RGBA8)
	var a := d * PI / 4.0
	var f := Vector2(sin(a), cos(a))
	var squash: float = [0.0, 2.0, 0.0, -2.0, -5.0][frame]
	var lift: float = [0.0, 2.0, 5.0, 2.0, 0.0][frame]
	var rx := 14.0 - squash
	var ry := 11.0 + squash
	var c := Vector2(22, 38 - ry - lift)
	var pal := ["b8502f", "d46c3c", "e98f52"] if frame == 4 else ["3f6e38", "5f9a46", "8fc45a"]
	var tail := c + Vector2(-f.x * rx * 0.8, minf(ry * 0.4 - f.y * 4.0, 38.0 - c.y - 4.0))
	if f.y >= 0.0:
		Character.blob(im, tail, 5.0, 4.0, pal)
	Character.blob(im, c, rx, ry, pal)
	if f.y < 0.0:
		Character.blob(im, tail, 5.0, 4.0, pal)
	Character.blob(im, c + Vector2(-5, -ry * 0.55), 3.0, 2.0, ["e98f52", "f7b07a", "fbeec8"] if frame == 4 else ["8fc45a", "c6e48a", "eef6c4"])
	for s: float in [-0.5, 0.5]:
		if cos(a + s) > 0.1:
			var e := c + Vector2(sin(a + s) * rx * 0.65, 0)
			for y in range(-2, 2 if frame < 4 else 1):
				for x in 2:
					Character.put(im, int(e.x) + x, int(e.y) + y, "2e1c20")
	Character.outline(im)
	cache[k] = ImageTexture.create_from_image(im)
	return cache[k]
