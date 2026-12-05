extends Node

var cache = {}
var loops = {}

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	for b in ["Ambience", "SFX", "Music"]:
		AudioServer.add_bus()
		var i = AudioServer.bus_count - 1
		AudioServer.set_bus_name(i, b)
		AudioServer.set_bus_send(i, "Master")
	apply_volumes()

func apply_volumes():
	var s = Game.settings
	_vol("Master", s.master)
	_vol("Ambience", s.ambience)
	_vol("SFX", s.sfx)
	_vol("Music", s.music)

func _vol(bus, v):
	var i = AudioServer.get_bus_index(bus)
	if i >= 0: AudioServer.set_bus_volume_db(i, linear_to_db(max(v, 0.0001)))

func snd(n):
	if not cache.has(n):
		cache[n] = load("res://audio/%s.wav" % n)
	return cache[n]

func looped(n):
	var s = snd(n).duplicate()
	s.loop_mode = AudioStreamWAV.LOOP_FORWARD
	s.loop_begin = 0
	s.loop_end = int(s.data.size() / 2)
	return s

func play(n, db = 0.0, bus = "SFX", pitch = 1.0):
	var p = AudioStreamPlayer.new()
	p.stream = snd(n)
	p.volume_db = db
	p.bus = bus
	p.pitch_scale = pitch
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()
	return p

func play3d(n, parent, db = 0.0, pitch = 1.0, maxd = 30.0):
	var p = AudioStreamPlayer3D.new()
	p.stream = snd(n)
	p.volume_db = db
	p.bus = "SFX"
	p.pitch_scale = pitch
	p.max_distance = maxd
	p.unit_size = 4.0
	parent.add_child(p)
	p.finished.connect(p.queue_free)
	p.play()
	return p

func loop(key, n, bus, db):
	if loops.has(key): return loops[key]
	var p = AudioStreamPlayer.new()
	p.stream = looped(n)
	p.bus = bus
	p.volume_db = db
	add_child(p)
	p.play()
	loops[key] = p
	return p

func loop_to(key, db, t = 1.0):
	if not loops.has(key): return
	var tw = create_tween()
	tw.tween_property(loops[key], "volume_db", db, t)

func stop_loop(key):
	if loops.has(key):
		loops[key].queue_free()
		loops.erase(key)

func stop_all():
	for k in loops.keys(): stop_loop(k)
