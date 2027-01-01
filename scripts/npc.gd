class_name Npc
extends Node3D
# NPC desa: mondar-mandir di ROUTE, berhenti dan menghadap pemain yang mendekat.
const SPEED := 1.1
const STOP := 1.4 # pemain sedekat ini: berhenti
const TALK := 1.7 # jangkauan tombol Bicara
const REST := 3.0 # detik diam di tiap titik
var terrain: Terrain
var sprite: Sprite3D
var shade: MeshInstance3D
var mark := Label3D.new()
var dir := 0
var t := 0.0
var walking := false
var next := 1
var step := 1
var wait := REST
var placed := false

func setup(ter: Terrain) -> void:
	terrain = ter
	sprite = Billboard.sprite(Character.get_tex(0, 0, false, "", Quest.LOOK))
	add_child(sprite)
	shade = Billboard.shadow(0.45, terrain, Vector3.ZERO)
	shade.top_level = true
	add_child(shade)
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var c := CylinderShape3D.new()
	c.radius = 0.28
	c.height = 1.2
	cs.shape = c
	cs.position.y = 0.6
	body.add_child(cs)
	add_child(body)
	label("%s\n%s" % [Quest.NAME, Quest.JOB], 1.85, 30, Color("fff4d6"))
	mark = label("", 2.65, 70, Color("ffd23c"))
	go(Quest.ROUTE[0])

func label(text: String, y: float, px: int, color: Color) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.position.y = y
	l.font_size = px
	l.pixel_size = 0.01 # terbaca di layar HP
	l.outline_size = 12
	l.modulate = color
	l.outline_modulate = Color("4a3040")
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.render_priority = 3
	l.outline_render_priority = 2
	add_child(l)
	return l

func go(p: Vector2) -> void:
	position = Vector3(p.x, terrain.height(p.x, p.y), p.y)
	Billboard.place_shadow(shade, terrain, position)

func near(player_at: Vector3) -> bool:
	return Vector2(player_at.x - position.x, player_at.z - position.z).length() <= TALK

func update(delta: float, player_at: Vector3) -> void:
	# Saat map dimuat, jangan muncul menimpa pemain (posisi dari save).
	if not placed:
		placed = true
		for i in Quest.ROUTE.size():
			var p := Quest.ROUTE[i]
			go(p)
			next = i + 1 if i + 1 < Quest.ROUTE.size() else i - 1
			step = next - i
			if p.distance_to(Vector2(player_at.x, player_at.z)) > STOP:
				break
	var me := Vector2(position.x, position.z)
	var to_player := Vector2(player_at.x, player_at.z) - me
	var now := false
	if to_player.length() <= STOP:
		dir = Character.sector(to_player)
	elif wait > 0.0:
		wait -= delta
	else:
		var goal := Quest.ROUTE[next]
		dir = Character.sector(goal - me)
		go(me.move_toward(goal, SPEED * delta))
		now = true
		if me.distance_to(goal) <= SPEED * delta:
			wait = REST
			if next + step < 0 or next + step >= Quest.ROUTE.size():
				step = -step
			next += step
	if now != walking:
		walking = now
		t = 0.0
	t += delta * (SPEED * Character.WALK_FRAMES / Character.WALK_CYCLE if walking else 3.0)
	var count := Character.WALK_FRAMES if walking else Character.IDLE_FRAMES
	var tex := Character.get_tex(dir, int(t) % count, walking, "", Quest.LOOK)
	sprite.texture = tex
	sprite.offset = Vector2(0, tex.get_height() / 2.0 - 1.0)
	mark.text = "!" if State.quest == Quest.NEW else ("?" if Quest.ready_to_deliver() else "")
