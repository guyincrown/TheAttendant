extends Node3D

signal progress(p)
signal quit_to_menu
signal restart_checkpoint
signal finished_episode

const LevelS = preload("res://scripts/Level.gd")
const PlayerS = preload("res://scripts/Player.gd")
const EntityS = preload("res://scripts/Entity.gd")
const HudS = preload("res://scripts/HUD.gd")

const CP = {
	"start": [Vector3(6, 0.05, -8.0), PI],
	"reception": [Vector3(6, 0.05, 6.0), 0.0],
	"dorm": [Vector3(6, 0.05, 14.0), 0.0],
	"atrium": [Vector3(26, 0.05, 24.0), PI],
	"sub": [Vector3(-16, -4.35, 17.0), PI / 2.0],
	"tunnel": [Vector3(-30, -4.35, 17.0), PI / 2.0],
}

const GROUND_PATROL = ["CC", "AT", "KT", "RA", "AO", "SL", "EH", "DM", "RC", "LD"]
const BASE_PATROL = ["BC", "SB", "BR", "CS", "GN", "FC"]

var level = null
var player = null
var entity = null
var hud = null
var env = null
var cam_cut = null
var cur_room = ""
var room_t = 0.0
var busy = false
var valve_seq = []
var ev_t = 30.0
var vis_t = 0.0
var dying = false

func setup():
	_make_env()
	level = Node3D.new()
	level.set_script(LevelS)
	add_child(level)
	level.progress.connect(func(p): progress.emit(p))
	await level.build_async()
	player = CharacterBody3D.new()
	player.set_script(PlayerS)
	add_child(player)
	hud = CanvasLayer.new()
	hud.set_script(HudS)
	add_child(hud)
	player.hud = hud
	hud.player = player
	entity = Node3D.new()
	entity.set_script(EntityS)
	entity.level = level
	entity.player = player
	add_child(entity)
	cam_cut = Camera3D.new()
	cam_cut.fov = 70.0
	add_child(cam_cut)
	player.caught.connect(_on_caught)
	entity.chase_started.connect(func(): pass)
	hud.menu_requested.connect(func(): quit_to_menu.emit())
	hud.restart_requested.connect(func(): restart_checkpoint.emit())
	Game.interacted.connect(_on_inter)
	Game.hide_toggle.connect(_on_hide)
	Game.settings_changed.connect(_apply_settings)
	var cp = CP.get(Game.checkpoint, CP["start"])
	player.teleport(cp[0], cp[1])
	if Game.flag("seen_RC"):
		level.doors["gate"].key_id = "story"
	if Game.flag("stalk"):
		_start_stalk()
	Sfx.loop("hum", "amb_hum", "Ambience", -18.0)
	Sfx.loop("wind", "amb_wind", "Ambience", -30.0)
	Sfx.loop("drone", "amb_drone", "Ambience", -26.0)
	Sfx.loop("heart", "heartbeat", "SFX", -60.0)
	Sfx.loop("chase", "chase", "Music", -60.0)
	_apply_settings()

func _make_env():
	var e = Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.01, 0.01, 0.015)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.1, 0.11, 0.16)
	e.ambient_light_energy = 0.5
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.fog_enabled = true
	e.fog_light_color = Color(0.03, 0.035, 0.045)
	e.fog_density = 0.02
	env = WorldEnvironment.new()
	env.environment = e
	add_child(env)

func _apply_settings():
	if env == null: return
	var e = env.environment
	e.adjustment_enabled = true
	e.adjustment_brightness = Game.settings.brightness
	e.glow_enabled = Game.settings.quality >= 2
	e.glow_intensity = 0.6
	if player and player.flash:
		player.flash.shadow_enabled = Game.settings.quality >= 2
	var vp = get_viewport()
	vp.msaa_3d = Viewport.MSAA_DISABLED
	var sc = [0.8, 0.9, 1.0][clampi(int(Game.settings.quality), 0, 2)]
	vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if sc < 1.0 else Viewport.SCALING_3D_MODE_BILINEAR
	vp.fsr_sharpness = 0.3
	vp.scaling_3d_scale = sc

func begin():
	if Game.flag("intro_done"):
		hud.fade.color.a = 1.0
		hud.fade_to(0.0, 1.2)
		if Game.objective != "": hud._on_obj(Game.objective)
		return
	await _intro()

# ------------------------------------------------------------ cutscene helpers
func _cut_begin():
	busy = true
	player.frozen = true
	hud.set_cutscene(true)
	cam_cut.current = true

func _cut_end():
	player.cam.current = true
	player.frozen = false
	hud.set_cutscene(false)
	busy = false

func _wait(t):
	await get_tree().create_timer(t).timeout

func _sub(text, secs = 3.0):
	Game.subtitle.emit(text, secs)

func _cp(name):
	Game.save_game(name)
	Game.notify.emit("Checkpoint saved")

func _intro():
	_cut_begin()
	hud.fade.color.a = 1.0
	cam_cut.global_position = Vector3(6, 1.7, -9.3)
	cam_cut.look_at(Vector3(6, 2.1, -1.0))
	Sfx.loop_to("wind", -8.0, 2.0)
	await hud.show_card("VESPER HOLLOW\nCARE INSTITUTE\nclosed 2003", 2.4).finished
	await hud.show_card("Demolition begins Monday, 07:00.", 2.0).finished
	hud.fade_to(0.0, 2.0)
	var tw = create_tween()
	tw.tween_property(cam_cut, "global_position", Vector3(6, 1.62, -3.4), 9.0).set_trans(Tween.TRANS_SINE)
	_sub("Nora: Ledger, Volume Nine.", 3.0)
	await _wait(3.2)
	_sub("Nora: Anything with Daniel's name on it.", 3.2)
	await _wait(3.4)
	_sub("Nora: Then out. Before the crews come.", 3.0)
	await tw.finished
	Game.read_note("n_order")
	while hud.note_panel.visible:
		await get_tree().process_frame
	player.teleport(Vector3(6, 0.05, -3.4), PI)
	_cut_end()
	Game.set_flag("intro_done")
	Game.set_objective("Go inside.")
	_sub("Left stick: walk. Drag the right side: look. Tap to use things. Push the stick all the way to run.", 7.0)
	Game.save_game("start")

func _slam():
	busy = true
	Game.set_flag("seen_RC")
	await _wait(1.0)
	var gate = level.doors["gate"]
	gate.key_id = "story"
	player.shake = 1.0
	level.flicker_room("RC", 1.4)
	gate.slam_shut()
	player.turn_to(gate.gdata.center + Vector3(0, 1.4, 0), 0.7)
	_sub("[The door slams. A lock turns on its own.]", 3.0)
	await _wait(1.8)
	Sfx.play("door_locked", -4)
	await _wait(1.2)
	_sub("Nora: Fine. Another way out, then.", 3.0)
	Game.set_objective("Find a way out of Reception. Check the desk.")
	_cp("reception")
	busy = false

func _sighting(pos, delay = 1.5, room = ""):
	await _wait(delay)
	if entity.state != "DORMANT" and entity.state != "OBSERVE": return
	if room != "": level.flicker_room(room, 0.7)
	entity.appear(pos, player.global_position)
	_sub("[Someone is standing very still. Watching.]", 3.0)

func _start_stalk():
	Game.set_flag("stalk")
	entity.patrol_rooms = GROUND_PATROL.duplicate()
	var far = "KT" if level.room_of(player.global_position) != "KT" else "AT"
	entity.start_patrol(level.room_center(far))

# ------------------------------------------------------------ room events
func _on_room(rid):
	level.update_visibility(rid)
	Sfx.loop_to("wind", -8.0 if (rid == "FP") else (-22.0 if rid == "RC" else -34.0), 1.5)
	Sfx.loop_to("drone", -12.0 if level.rooms[rid].def.y < -1.0 else -26.0, 2.0)
	var seen = "seen_" + rid
	var first = not Game.flag(seen)
	Game.set_flag(seen)
	if not first: return
	match rid:
		"RC":
			_slam()
		"CC":
			if not busy: _sighting(Vector3(38.6, 0, 5.0), 1.8, "CC")
		"RA":
			_sub("[Footsteps. Slow. Somewhere in the building.]", 3.5)
			_start_stalk()
		"AT":
			_cp("atrium")
			_sighting(Vector3(26, 0, 37.6), 1.2, "AT")
		"DM":
			_cp("dorm")
		"CH":
			_chapel()
		"SB":
			_cp("sub")
			_sub("Nora: It's colder down here. And I can hear it breathing.", 3.5)
			entity.patrol_rooms = BASE_PATROL.duplicate()
			entity.halt()
			entity.start_patrol(level.room_center("FC"))
			Game.set_flag("stalk")
		"BC":
			if not Game.flag("power_on"):
				level.flicker_room("BC", 1.0)
				_sub("[The lights out here are dying.]", 3.0)
		"SG":
			_gallery_enter()

func _chapel():
	Game.set_flag("chapel_done")
	for L in level.lights["CH"]:
		if L.omni_range > 8.0: L.set_base(0.12)
	Sfx.play("bell", -4)
	_sub("[A bell tolls. Once. Then the lights go.]", 3.0)
	await _wait(3.0)
	entity.appear(Vector3(59.0, 0, 30.0), player.global_position)
	await _wait(4.5)
	if entity.state == "OBSERVE" or entity.state == "DORMANT":
		entity.start_chase(1.4)

func _gallery_enter():
	_sub("[Rows and rows of beds. All of them made.]", 3.5)
	Game.set_objective("Find Daniel's bed.")
	entity.halt()
	entity.statue(Vector3(-71.5, -4.4, 18.0), Vector3(-90, -4.4, 18.0))
	entity.can_catch = false
	level.flicker_room("SG", 1.0)

# ------------------------------------------------------------ interactions
func _on_hide(spot):
	if player.hidden: player.exit_hide()
	else: player.enter_hide(spot)

func _on_inter(obj):
	match obj.kind:
		"pickup":
			match obj.id:
				"admissions_key": Game.set_objective("Open the east door. Find the Records key in the Admissions Office.")
				"records_key": Game.set_objective("Open the Records room (south side of the long corridor).")
				"ledger":
					Game.set_objective("Find 3 lost things: a shoe, a bell and a ribbon. Put them on the altar in the Chapel.")
					_sub("Nora: Daniel's name. Ward 3... and why is the last page fresh?", 4.0)
				"shoe", "bell", "ribbon":
					var got = 0
					for k in ["shoe", "bell", "ribbon"]:
						if Game.has_item(k) or Game.flag("placed_" + k): got += 1
					Game.notify.emit("Lost things found: %d of 3" % got)
					if got >= 3 and not Game.flag("altar_done"):
						Game.set_objective("You have all 3. Put them on the altar in the Chapel.")
				"sublevel_key": Game.set_objective("Open the Service Stair (west door of the Dormitory) and go down.")
				"red_fuse", "blue_fuse":
					if Game.has_item("red_fuse") and Game.has_item("blue_fuse"):
						Game.set_objective("Go to the basement. Open the 3 boiler valves, then use the fuse panel in the Generator Room.")
		"container":
			if obj.gdata.get("item", "") != "":
				match obj.gdata.item:
					"records_key": Game.set_objective("Open the Records room (south side of the long corridor).")
					"red_fuse", "blue_fuse":
						if Game.has_item("red_fuse") and Game.has_item("blue_fuse"):
							Game.set_objective("Go to the basement. Open the 3 boiler valves, then use the fuse panel in the Generator Room.")
		"door":
			if obj.id == "d_dm_st" and obj.is_open and not Game.flag("went_down"):
				Game.set_flag("went_down")
				if Game.has_item("red_fuse") and Game.has_item("blue_fuse"):
					Game.set_objective("Open the 3 boiler valves, then use the fuse panel in the Generator Room.")
				else:
					Game.set_objective("Find the red fuse (Staff Lounge) and the blue fuse (Records). Both are upstairs.")
		"altar": _altar()
		"valve": _valve(obj)
		"fuse_panel": _panel()
		"final_card": _finale()

func _altar():
	if Game.flag("altar_done"):
		Game.notify.emit("The altar is quiet.")
		return
	for id in ["shoe", "bell", "ribbon"]:
		if Game.has_item(id):
			Game.remove_item(id)
			Game.set_flag("placed_" + id)
			Sfx.play("pickup", -2, "SFX", 0.7)
	var placed = 0
	for id in ["shoe", "bell", "ribbon"]:
		if Game.flag("placed_" + id): placed += 1
	if placed >= 3:
		Game.set_flag("altar_done")
		Game.add_item("sublevel_key")
		Sfx.play("bell", -2)
		player.shake = 0.8
		Game.notify.emit("Something clicks. A key drops out.")
		Game.set_objective("Open the Service Stair (west door of the Dormitory) and go down.")
		_sub("[The altar opens. A cold key is inside.]", 3.5)
	elif placed > 0:
		Game.notify.emit("%d of 3 things put back." % placed)
	else:
		Game.notify.emit("You have nothing to put here yet.")

func _valve(obj):
	if Game.flag("boiler_ok"):
		Game.notify.emit("The pipes are quiet now.")
		return
	var n = obj.gdata.name
	if valve_seq.has(n):
		Game.notify.emit("That valve is already open.")
		return
	valve_seq.append(n)
	Sfx.play("click", -2, "SFX", 0.7)
	if valve_seq.size() >= 3:
		Game.set_flag("boiler_ok")
		Sfx.play("power_on", -6)
		Game.notify.emit("All three valves open. The boiler is running.")
		Game.set_objective("Use the fuse panel in the Generator Room.")
	else:
		Game.notify.emit("Valve opened (%d of 3)" % valve_seq.size())

func _panel():
	if Game.flag("power_on"):
		Game.notify.emit("The panel hums.")
		return
	if not Game.flag("boiler_ok"):
		Game.notify.emit("No power to the panel. Open the 3 boiler valves first.")
		return
	if not (Game.has_item("red_fuse") and Game.has_item("blue_fuse")):
		Game.notify.emit("The panel needs two fuses: red and blue.")
		return
	Game.remove_item("red_fuse")
	Game.remove_item("blue_fuse")
	Game.set_flag("power_on")
	Sfx.play("power_on", 2)
	level.set_power(true)
	player.shake = 1.0
	Game.set_objective("Open the Sealed Ward at the end of the tunnel. Stay quiet.")
	_sub("[Power surges through the building. Something heard it.]", 3.5)
	entity.aggression = 1.05
	entity.patrol_rooms = BASE_PATROL.duplicate()
	await _wait(2.0)
	if entity.state == "PATROL" or entity.state == "SEARCH":
		entity.investigate(level.room_center("GN"))
	_cp("tunnel")

func _finale():
	if busy: return
	_cut_begin()
	Sfx.play("sting", 0)
	level.flicker_room("SG", 3.0)
	cam_cut.global_transform = player.cam.global_transform
	var focus = entity.global_position + Vector3(0, 2.2, 0)
	var t1 = cam_cut.global_transform.looking_at(focus, Vector3.UP)
	var q0 = cam_cut.global_transform.basis.get_rotation_quaternion()
	var q1 = t1.basis.get_rotation_quaternion()
	var base_pos = cam_cut.global_position
	var tw = create_tween()
	tw.tween_method(func(w): cam_cut.global_transform = Transform3D(Basis(q0.slerp(q1, w)), base_pos), 0.0, 1.0, 2.0)
	Game.set_flag("episode_done")
	_sub("The card reads: NORA VANCE. ADMITTED TONIGHT.", 4.0)
	await _wait(4.2)
	_sub("Nora: ...Daniel never left. He was never discharged. He was kept.", 4.0)
	entity.statue_watch = true
	await _wait(3.5)
	_sub("Nora: And I walked in on my own.", 3.5)
	var pp = player.global_position
	var ep = entity.global_position
	var dir = (pp - ep)
	dir.y = 0
	entity.script_walk([ep + dir.normalized() * (dir.length() - 1.4)], 0.9)
	var guard = 0.0
	while entity.state == "SCRIPTED" and guard < 14.0:
		guard += get_process_delta_time()
		await get_tree().process_frame
	player.shake = 1.0
	Sfx.play("heartbeat", 0)
	await _wait(1.5)
	for L in level.lights["SG"]: L.set_base(0.0)
	player.flash.visible = false
	Sfx.play("door_slam", 2)
	hud.fade_to(1.0, 0.2)
	await _wait(2.5)
	Sfx.stop_loop("chase")
	await hud.show_card("The Attendant does not hurt you.\nIt only never leaves.", 3.5).finished
	await hud.show_card("THE ATTENDANT\nSEASON 1", 3.0).finished
	await hud.show_card("Daniel's bed is empty.\nYours is made.", 3.5).finished
	Game.delete_save()
	finished_episode.emit()

# ------------------------------------------------------------ death
func _on_caught():
	if dying: return
	dying = true
	Sfx.play("sting", 2)
	Sfx.play("heartbeat", 0)
	hud.fade_to(1.0, 0.9)
	await _wait(1.0)
	var tw = hud.show_death("IT FOUND YOU")
	await tw.finished
	await _wait(1.6)
	restart_checkpoint.emit()

# ------------------------------------------------------------ per frame
func _process(delta):
	if player == null or level == null: return
	Game.playtime += delta
	room_t -= delta
	if room_t <= 0.0:
		room_t = 0.25
		var rid = level.room_of(player.global_position)
		if rid != "" and rid != cur_room:
			cur_room = rid
			_on_room(rid)
	var fear = 0.0
	var chasing = false
	if entity.state != "DORMANT" and entity.visible:
		var d = entity.global_position.distance_to(player.global_position)
		fear = clamp(1.0 - d / 14.0, 0.0, 1.0)
		if entity.state == "CHASE": fear = max(fear, 0.7)
	chasing = entity.state == "CHASE"
	hud.fear = lerp(hud.fear, fear, 2.0 * delta)
	Sfx.loop_to("heart", lerp(-60.0, -3.0, hud.fear * hud.fear), 0.3)
	Sfx.loop_to("chase", -5.0 if chasing else -60.0, 1.0 if chasing else 2.5)
	ev_t -= delta
	if ev_t <= 0.0 and not busy:
		ev_t = randf_range(30.0, 70.0)
		match randi() % 3:
			0:
				Sfx.play("drip", -10)
			1:
				Sfx.play("door_open", -14, "SFX", 0.6)
				_sub("[A door creaks somewhere far away.]", 2.5)
			2:
				Sfx.play("step1", -10, "SFX", 0.6)
				_sub("[Slow footsteps.]", 2.0)
