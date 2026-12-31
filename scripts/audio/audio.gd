extends Node
# Suara dan efek dipicu dari PERUBAHAN keadaan; aturan gameplay tidak disentuh.
const Settings = preload("res://scripts/settings.gd")
const SFX = ["attack", "hit", "hurt", "pickup", "level", "cast", "click"]
var main
var streams := {}
var voices: Array = []
var music := AudioStreamPlayer.new()
var track := ""
var forced := ""  # dipakai panel debug
var seen = null
var prev := {}
var foes := {}
# Headless (tes) tanpa perangkat suara: jangan memutar agar tidak ada sisa saat keluar.
var silent := DisplayServer.get_name() == "headless"
var background := false  # aplikasi diminimalkan atau kehilangan fokus

func _ready():
	process_mode = PROCESS_MODE_ALWAYS
	for n in SFX: streams[n] = load("res://assets/audio/%s.wav" % n)
	for n in ["day", "night"]:
		var s: AudioStreamWAV = load("res://assets/audio/%s.wav" % n)
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_end = int(s.get_length() * s.mix_rate)
		streams[n] = s
	for i in 6:
		voices.append(AudioStreamPlayer.new())
		add_child(voices[i])
	add_child(music)
	get_tree().node_added.connect(func(n): if n is Button: n.pressed.connect(play.bind("click")))

func play(n: String):
	if silent or Settings.sfx <= 0: return
	for v in voices:
		if not v.playing:
			v.stream = streams[n]
			v.volume_db = linear_to_db(Settings.sfx / 100.0)
			v.play()
			return

func _process(_delta):
	var want := forced if forced != "" else ("night" if Game.night() else "day")
	if want != track:
		track = want
		music.stream = streams[want]
		if not silent: music.play()
	music.volume_db = linear_to_db(maxf(0.0001, Settings.music / 100.0))
	_pause_music()
	var p = main.player
	var now := {"hp": float(Game.s.hp), "lvl": int(Game.s.lvl), "inv": Game.inventory_used(), "swing": p.swing, "shots": main.combat.shots,
		"mp": float(Game.s.mp), "area": str(Game.s.area)}
	# Muat/ganti wilayah: hanya catat, jangan bunyikan.
	var fresh: bool = not is_same(seen, Game.s) or prev.get("area") != now.area
	if fresh: foes.clear()
	else:
		# Busur berbunyi saat panah lepas, senjata lain saat diayun.
		if now.shots > prev.shots or (now.swing > prev.swing + 0.05 and p.weapon_anim != "bow"): play("attack")
		if now.hp < prev.hp - 0.5:
			play("hurt")
			main.fx.add("spark", p.position, 0.4, 14, Color("ff5040"))
		if now.lvl > prev.lvl:
			play("level")
			main.fx.add("ring", p.position, 0.8, 60, Color("ffd94a"))
		if now.inv > prev.inv:
			play("pickup")
			main.fx.add("spark", p.position, 0.45, 18, Color("fff1a8"))
		if now.mp < prev.mp - 1: play("cast")
	seen = Game.s
	prev = now
	var alive := {}
	for e in main.enemies.list:
		if e.active: alive[e] = [e.hp, e.position]
		if foes.has(e) and e.hp < foes[e][0]: _struck(e, foes[e][1])
	# Korban serangan jarak dekat sudah keluar dari daftar sebelum frame ini.
	for e in foes:
		if is_instance_valid(e) and e.hp <= 0 and e not in main.enemies.list: _struck(e, foes[e][1])
	foes = alive

func _struck(e, at: Vector2) -> void:
	play("hit")
	main.fx.add("hit", at, 0.2, 12)
	if e.hp <= 0: main.fx.add("spark", at, 0.6, 30, Color(e.d.col))

# Musik berhenti saat di latar belakang atau volumenya nol (hemat baterai).
func _pause_music() -> void:
	var want: bool = background or Settings.music <= 0
	if music.stream_paused != want: music.stream_paused = want

func _notification(what):
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		background = true
		_pause_music()
	elif what == NOTIFICATION_APPLICATION_RESUMED or what == NOTIFICATION_APPLICATION_FOCUS_IN:
		background = false
		_pause_music()

# Lepas semua pemutaran saat keluar agar tidak ada resource tertinggal.
func _exit_tree():
	for v in voices + [music]:
		v.stop()
		v.stream = null
