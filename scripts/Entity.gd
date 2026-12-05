extends Node3D

signal caught_player
signal chase_started
signal chase_ended
signal vanished
signal path_done

var level = null
var player = null
var state = "DORMANT"
var path = []
var model = null
var P = {}
var phase = 0.0
var t = 0.0
var last_seen = Vector3.ZERO
var lost_t = 0.0
var timer = 0.0
var repath_t = 0.0
var sight_t = 0.0
var react = 0.0
var head_goal = 0.0
var head_tick = 0.0
var twitch = 3.0
var facing = Vector3(0, 0, -1)
var drone = null
var aggression = 1.0
var patrol_rooms = []
var heard_pos = null
var spd = 0.0
var running = false
var moving = false
var step_t = 0.0
var observe_t = 0.0
var vis_t = 0.0
var breath_t = 4.0
var script_spd = 1.5
var can_catch = true
var statue_watch = false

func _ready():
	_build()
	drone = AudioStreamPlayer3D.new()
	drone.stream = Sfx.looped("entity_drone")
	drone.bus = "SFX"
	drone.unit_size = 5.0
	drone.max_distance = 40.0
	drone.volume_db = -80.0
	model.add_child(drone)
	drone.play()
	visible = false

# ------------------------------------------------------------ model
func _cm(rb, rt, h):
	var c = CylinderMesh.new()
	c.bottom_radius = rb
	c.top_radius = rt
	c.height = h
	c.radial_segments = 14
	c.rings = 1
	return c

func _sm(r):
	var s = SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = 16
	s.rings = 8
	return s

func _mk(parent, mesh, mat, pos, rot = Vector3.ZERO, scl = Vector3.ONE):
	var mi = MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	mi.scale = scl
	parent.add_child(mi)
	return mi

func _pivot(parent, pos):
	var n = Node3D.new()
	n.position = pos
	parent.add_child(n)
	return n

func _build():
	model = Node3D.new()
	add_child(model)
	var cloth = StandardMaterial3D.new()
	cloth.albedo_texture = load("res://textures/fabric_a.png")
	cloth.albedo_color = Color(0.07, 0.07, 0.085)
	cloth.roughness = 0.95
	cloth.uv1_triplanar = true
	cloth.uv1_scale = Vector3(2.5, 2.5, 2.5)
	cloth.normal_enabled = true
	cloth.normal_texture = load("res://textures/fabric_n.png")
	var skin = StandardMaterial3D.new()
	skin.albedo_color = Color(0.66, 0.66, 0.6)
	skin.roughness = 0.55
	var dark = Tex.flat(Color(0.02, 0.02, 0.02), 0.5)
	var white = Tex.flat(Color(0.75, 0.75, 0.7), 0.8)
	var brass = Tex.flat(Color(0.5, 0.4, 0.15), 0.4, 0.8)
	var facemat = StandardMaterial3D.new()
	facemat.albedo_texture = load("res://textures/face_a.png")
	facemat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
	facemat.roughness = 0.6
	facemat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var hips = _pivot(model, Vector3(0, 0.95, 0))
	P["hips"] = hips
	_mk(hips, _cm(0.36, 0.27, 0.8), cloth, Vector3(0, -0.45, 0))
	for sk in [["L", -1.0], ["R", 1.0]]:
		var sx = sk[1]
		var leg = _pivot(hips, Vector3(sx * 0.1, 0, 0))
		_mk(leg, _cm(0.045, 0.055, 0.92), skin, Vector3(0, -0.46, 0))
		_mk(leg, BoxMesh.new(), dark, Vector3(0, -0.93, -0.06), Vector3.ZERO, Vector3(0.1, 0.07, 0.26))
		P["leg" + sk[0]] = leg
	var spine = _pivot(hips, Vector3.ZERO)
	P["spine"] = spine
	_mk(spine, _cm(0.27, 0.21, 0.92), cloth, Vector3(0, 0.46, 0))
	_mk(spine, _sm(0.16), cloth, Vector3(0, 0.88, 0), Vector3.ZERO, Vector3(1.9, 0.55, 0.9))
	for i in range(6):
		_mk(spine, _sm(0.014), brass, Vector3(0, 0.08 + i * 0.15, -0.252 + i * 0.008))
	_mk(spine, _cm(0.075, 0.075, 0.05), white, Vector3(0, 0.98, 0))
	_mk(spine, _cm(0.04, 0.045, 0.3), skin, Vector3(0, 1.1, 0))
	var hp = _pivot(spine, Vector3(0, 1.22, 0))
	P["head"] = hp
	_mk(hp, _sm(0.125), skin, Vector3(0, 0.19, 0), Vector3.ZERO, Vector3(0.88, 1.4, 1.0))
	var q = QuadMesh.new()
	q.size = Vector2(0.235, 0.3)
	_mk(hp, q, facemat, Vector3(0, 0.185, -0.1275), Vector3(0, PI, 0))
	_mk(hp, _cm(0.128, 0.128, 0.2), cloth, Vector3(0, 0.42, 0))
	_mk(hp, _cm(0.17, 0.17, 0.02), cloth, Vector3(0, 0.325, 0))
	for sk in [["L", -1.0], ["R", 1.0]]:
		var sx = sk[1]
		var arm = _pivot(spine, Vector3(sx * 0.3, 0.86, 0))
		_mk(arm, _cm(0.045, 0.05, 0.52), cloth, Vector3(0, -0.26, 0))
		var el = _pivot(arm, Vector3(0, -0.52, 0))
		_mk(el, _cm(0.04, 0.045, 0.5), cloth, Vector3(0, -0.25, 0))
		_mk(el, _sm(0.04), skin, Vector3(0, -0.56, 0), Vector3.ZERO, Vector3(0.7, 2.3, 0.5))
		P["arm" + sk[0]] = arm
		P["el" + sk[0]] = el

# ------------------------------------------------------------ public API
func appear(pos, face_pos):
	global_position = pos
	_face(face_pos - pos)
	state = "OBSERVE"
	observe_t = 0.0
	visible = true
	path = []
	drone.volume_db = -14.0

func vanish():
	state = "DORMANT"
	visible = false
	drone.volume_db = -80.0
	vanished.emit()

func start_patrol(pos):
	global_position = pos
	state = "PATROL"
	visible = true
	timer = 0.5
	path = []
	drone.volume_db = -16.0

func investigate(pos):
	if state == "DORMANT" or state == "SCRIPTED" or state == "CHASE": return
	heard_pos = pos
	state = "INVESTIGATE"
	path = level.path_between(global_position, pos)

func start_chase(pause = 0.9):
	if state == "CHASE": return
	state = "CHASE"
	react = pause
	lost_t = 0.0
	visible = true
	drone.volume_db = -6.0
	Sfx.play("sting", -4)
	player.shake = max(player.shake, 1.0)
	player.flash_glitch = 2.0
	Game.subtitle.emit("[a low, wrong sound. Something has noticed you]", 3.0)
	chase_started.emit()

func script_walk(p, speed = 1.4):
	path = p
	script_spd = speed
	state = "SCRIPTED"

func statue(pos, face_pos):
	global_position = pos
	_face(face_pos - pos)
	state = "STATUE"
	statue_watch = false
	visible = true
	path = []
	drone.volume_db = -14.0

func halt():
	state = "DORMANT"
	path = []
	drone.volume_db = -80.0

func set_visible_force(v):
	visible = v

func _face(dir):
	var d = Vector3(dir.x, 0, dir.z)
	if d.length() < 0.001: return
	facing = d.normalized()
	model.rotation.y = atan2(-facing.x, -facing.z)

# ------------------------------------------------------------ AI
func _process(delta):
	t += delta
	if state == "DORMANT":
		return
	_visibility(delta)
	var was_moving = false
	moving = false
	running = false
	match state:
		"OBSERVE": _observe(delta)
		"PATROL": _patrol(delta)
		"INVESTIGATE": _investigate(delta)
		"CHASE": _chase(delta)
		"SEARCH": _search(delta)
		"SCRIPTED":
			if _follow(delta, script_spd):
				state = "STATUE"
				path_done.emit()
		"STATUE":
			if statue_watch:
				_face_smooth(player.global_position - global_position, delta * 0.4)
	_perceive(delta)
	_animate(delta)
	_sound(delta)
	global_position.y = level.floor_y(global_position)

func _visibility(delta):
	vis_t -= delta
	if vis_t > 0.0: return
	vis_t = 0.2
	var rid = level.room_of(global_position)
	visible = rid != "" and level.rooms.has(rid) and level.rooms[rid].root.visible

func _follow(delta, speed):
	if path.size() == 0: return true
	var tgt = path[0]
	var d = Vector3(tgt.x - global_position.x, 0, tgt.z - global_position.z)
	if d.length() < 0.25:
		path.pop_front()
		return path.size() == 0
	var step = d.normalized() * speed * delta
	if step.length() > d.length(): step = d
	global_position += step
	_face_smooth(d, delta)
	moving = true
	running = speed > 3.0
	spd = speed
	for dr in level.door_near(global_position, 1.7):
		dr.npc_open(global_position)
	return false

func _face_smooth(d, delta):
	var want = atan2(-d.x, -d.z)
	model.rotation.y = lerp_angle(model.rotation.y, want, min(1.0, delta * 6.0))
	facing = Vector3(-sin(model.rotation.y), 0, -cos(model.rotation.y))

func _observe(delta):
	observe_t += delta
	var to = player.global_position - global_position
	_face_smooth(to, delta * 0.5)
	var d = Vector2(to.x, to.z).length()
	if d < 8.0 or observe_t > 9.0:
		vanish()

func _patrol(delta):
	timer -= delta
	if path.size() == 0:
		if timer > 0.0:
			_scan(delta)
			return
		var rooms = patrol_rooms
		if rooms.size() == 0:
			timer = 2.0
			return
		var rid = rooms[randi() % rooms.size()]
		var tp = level.room_center(rid)
		path = level.path_between(global_position, tp)
		timer = randf_range(2.5, 5.0)
		if path.size() == 0: return
	_follow(delta, 1.3 * aggression)

func _investigate(delta):
	if _follow(delta, 2.0 * aggression):
		state = "SEARCH"
		timer = 5.0

func _search(delta):
	timer -= delta
	_scan(delta)
	if timer <= 0.0:
		state = "PATROL"
		timer = 0.5

func _scan(delta):
	head_tick -= delta
	if head_tick <= 0.0:
		head_tick = randf_range(0.8, 2.2)
		head_goal = randf_range(-1.1, 1.1)

func _chase(delta):
	if react > 0.0:
		react -= delta
		var to = player.global_position - global_position
		_face_smooth(to, delta * 4.0)
		head_goal = 0.0
		return
	var pp = player.global_position
	var flat = Vector2(pp.x - global_position.x, pp.z - global_position.z).length()
	if player.hidden and flat < 9.0 and lost_t > 0.3:
		last_seen = player.global_position
		state = "SEARCH"
		timer = 14.0
		path = []
		chase_ended.emit()
		return
	if sight_t > 0.25:
		last_seen = pp
		lost_t = 0.0
	else:
		lost_t += delta
	if lost_t > 6.0:
		state = "SEARCH"
		timer = 6.0
		path = []
		chase_ended.emit()
		return
	var sp = 3.8 * aggression
	if level.room_of(global_position) == level.room_of(pp) and sight_t > 0.25:
		var d = Vector3(pp.x - global_position.x, 0, pp.z - global_position.z)
		global_position += d.normalized() * sp * delta
		_face_smooth(d, delta)
		moving = true
		running = true
		spd = sp
		for dr in level.door_near(global_position, 1.7):
			dr.npc_open(global_position)
	else:
		repath_t -= delta
		if repath_t <= 0.0 or path.size() == 0:
			repath_t = 0.6
			path = level.path_between(global_position, last_seen)
		_follow(delta, sp)
	if can_catch and flat < 1.15 and not player.hidden and abs(pp.y - global_position.y) < 1.8:
		caught_player.emit()
		player.caught_by_entity()

func _perceive(delta):
	if state == "OBSERVE" or state == "SCRIPTED" or state == "DORMANT" or state == "STATUE":
		return
	var pp = player.global_position + Vector3(0, 1.3, 0)
	var ep = global_position + Vector3(0, 2.0, 0)
	var d = ep.distance_to(pp)
	var sees = false
	if not player.hidden:
		var maxd = 12.0 * (0.55 if player.crouching else 1.0)
		if player.flash_on: maxd *= 1.2
		if d < maxd:
			var to = Vector3(pp.x - ep.x, 0, pp.z - ep.z)
			if to.length() < 3.0 or facing.dot(to.normalized()) > 0.2 or state == "CHASE":
				var q = PhysicsRayQueryParameters3D.create(ep, pp, 1)
				var hit = get_world_3d().direct_space_state.intersect_ray(q)
				if hit.is_empty(): sees = true
	if sees:
		sight_t = min(3.0, sight_t + delta * (2.5 if d < 7.0 else 1.2))
		head_goal = clamp(_rel_yaw(player.global_position), -1.2, 1.2)
		if sight_t > 0.6 and state != "CHASE":
			start_chase(0.9)
	else:
		sight_t = max(0.0, sight_t - delta * 1.5)
	if state == "PATROL" or state == "SEARCH":
		var flat = Vector2(player.global_position.x - global_position.x, player.global_position.z - global_position.z).length()
		var same = level.room_of(global_position) == level.room_of(player.global_position)
		var radius = player.noise * (1.0 if same else 0.45)
		if not player.hidden and radius > 0.5 and flat < radius:
			investigate(player.global_position)

func _rel_yaw(p):
	var to = p - global_position
	var want = atan2(-to.x, -to.z)
	return wrapf(want - model.rotation.y, -PI, PI)

# ------------------------------------------------------------ animation
func _animate(delta):
	var run_k = 1.0 if running else 0.0
	if moving:
		phase += delta * spd * (2.0 if running else 2.6)
	var amp = lerp(0.32, 0.75, run_k) if moving else 0.0
	var s = sin(phase)
	P["legL"].rotation.x = lerp(P["legL"].rotation.x, s * amp, 12.0 * delta)
	P["legR"].rotation.x = lerp(P["legR"].rotation.x, -s * amp, 12.0 * delta)
	var aa = lerp(0.1, 0.55, run_k) if moving else 0.02 * sin(t * 0.7)
	P["armL"].rotation.x = lerp(P["armL"].rotation.x, -s * aa, 10.0 * delta)
	P["armR"].rotation.x = lerp(P["armR"].rotation.x, s * aa, 10.0 * delta)
	var bend = -0.1 - 0.5 * run_k
	P["elL"].rotation.x = lerp(P["elL"].rotation.x, bend, 8.0 * delta)
	P["elR"].rotation.x = lerp(P["elR"].rotation.x, bend, 8.0 * delta)
	P["spine"].rotation.x = lerp(P["spine"].rotation.x, -0.05 - 0.3 * run_k, 6.0 * delta)
	P["spine"].rotation.z = sin(t * 0.6) * 0.02 + (sin(phase) * 0.04 if moving else 0.0)
	model.position.y = abs(s) * 0.03 if moving else 0.0
	twitch -= delta
	if twitch <= 0.0:
		twitch = randf_range(2.0, 6.0)
		P["head"].rotation.z = randf_range(-0.3, 0.3)
		P["head"].rotation.x = randf_range(-0.15, 0.25)
	P["head"].rotation.z = lerp(P["head"].rotation.z, 0.08 * sin(t * 0.4), 3.0 * delta)
	P["head"].rotation.x = lerp(P["head"].rotation.x, 0.0, 3.0 * delta)
	var hg = head_goal
	if state == "CHASE" and react <= 0.0: hg = clamp(_rel_yaw(player.global_position), -0.6, 0.6)
	P["head"].rotation.y = move_toward(P["head"].rotation.y, hg, delta * (7.0 if state == "CHASE" else 2.2))

func _sound(delta):
	var target_db = -80.0
	match state:
		"OBSERVE": target_db = -12.0
		"PATROL", "INVESTIGATE", "SCRIPTED": target_db = -14.0
		"SEARCH": target_db = -11.0
		"STATUE": target_db = -10.0
		"CHASE": target_db = -3.0
	drone.volume_db = lerp(drone.volume_db, target_db, 3.0 * delta)
	if moving:
		step_t -= delta
		var interval = 0.32 if running else 0.72
		if step_t <= 0.0:
			step_t = interval
			Sfx.play3d("step%d" % (1 + randi() % 2), self, -1.0 if running else -5.0, 0.6 if not running else 0.8, 35.0)
	breath_t -= delta
	if breath_t <= 0.0 and (state == "SEARCH" or state == "CHASE"):
		breath_t = randf_range(4.0, 8.0)
		Sfx.play3d("entity_breath", self, 0.0, randf_range(0.8, 1.0), 25.0)
	elif breath_t <= 0.0:
		breath_t = 3.0
