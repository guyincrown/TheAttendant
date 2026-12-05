extends CharacterBody3D

signal caught

const WALK = 2.5
const RUN = 4.8
const CROUCH = 1.3

var hud = null
var cam = null
var head = null
var flash = null
var shape = null
var cshape = null
var yaw = 0.0
var pitch = 0.0
var stamina = 1.0
var stam_delay = 0.0
var crouching = false
var sprinting = false
var noise = 0.0
var hidden = false
var hide_spot = null
var hide_yaw = 0.0
var frozen = false
var dead = false
var flash_on = true
var bob = 0.0
var step_acc = 0.0
var shake = 0.0
var target = null
var flash_glitch = 0.0
var speed_now = 0.0

func _ready():
	collision_layer = 8
	collision_mask = 3
	floor_snap_length = 0.5
	floor_max_angle = deg_to_rad(40.0)
	floor_stop_on_slope = true
	shape = CapsuleShape3D.new()
	shape.radius = 0.35
	shape.height = 1.7
	cshape = CollisionShape3D.new()
	cshape.shape = shape
	cshape.position = Vector3(0, 0.85, 0)
	add_child(cshape)
	head = Node3D.new()
	head.position = Vector3(0, 1.6, 0)
	add_child(head)
	cam = Camera3D.new()
	cam.fov = 75.0
	cam.near = 0.05
	cam.far = 70.0
	head.add_child(cam)
	flash = SpotLight3D.new()
	flash.spot_range = 20.0
	flash.spot_angle = 34.0
	flash.spot_angle_attenuation = 1.3
	flash.light_energy = 3.2
	flash.light_color = Color(1.0, 0.94, 0.82)
	flash.shadow_enabled = Game.settings.quality >= 2
	cam.add_child(flash)
	cam.current = true

func _unhandled_input(e):
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and hud:
		hud.look_acc += e.relative * 0.8

func _physics_process(delta):
	if hud == null: return
	if dead or frozen:
		velocity = Vector3.ZERO
		hud.set_prompt("")
		return
	var blocked = hud.blocked
	var look = hud.take_look()
	var sens = lerp(0.0015, 0.0055, Game.settings.sensitivity)
	var inv = -1.0 if Game.settings.invert else 1.0
	if not blocked:
		yaw -= look.x * sens
		pitch = clamp(pitch - look.y * sens * inv, -1.45, 1.45)
		if hidden: yaw = clamp(yaw, hide_yaw - 0.7, hide_yaw + 0.7)
	rotation.y = yaw
	head.rotation.x = pitch
	head.rotation.z = lerp(head.rotation.z, 0.0, 6.0 * delta)
	if shake > 0.0:
		shake = max(0.0, shake - delta * 0.8)
		if Game.settings.shake:
			head.rotation.z = randf_range(-1, 1) * shake * 0.05
			head.rotation.x += randf_range(-1, 1) * shake * 0.02
	_flash(delta)
	_interact()
	if hidden:
		velocity = Vector3.ZERO
		noise = 0.0
		return
	var mv = Vector2.ZERO
	if not blocked:
		mv = hud.joy
		if Input.is_key_pressed(Game.key("forward")): mv.y -= 1
		if Input.is_key_pressed(Game.key("back")): mv.y += 1
		if Input.is_key_pressed(Game.key("left")): mv.x -= 1
		if Input.is_key_pressed(Game.key("right")): mv.x += 1
		mv = mv.limit_length(1.0)
		crouching = hud.crouch_on or Input.is_key_pressed(Game.key("crouch"))
	var want_sprint = (hud.sprint_held or Input.is_key_pressed(Game.key("run"))) and mv.length() > 0.2 and not crouching
	if want_sprint and stamina > 0.04:
		sprinting = true
		stamina = max(0.0, stamina - delta * 0.2)
		stam_delay = 1.2
	else:
		sprinting = false
		if want_sprint and stamina <= 0.04: stam_delay = 1.0
		stam_delay -= delta
		if stam_delay <= 0.0: stamina = min(1.0, stamina + delta * 0.22)
	var spd = CROUCH if crouching else (RUN if sprinting else WALK)
	var dir = Basis(Vector3.UP, yaw) * Vector3(mv.x, 0, mv.y)
	var tv = dir * spd
	velocity.x = lerp(velocity.x, tv.x, 12.0 * delta)
	velocity.z = lerp(velocity.z, tv.z, 12.0 * delta)
	if is_on_floor(): velocity.y = -1.0
	else: velocity.y -= 18.0 * delta
	move_and_slide()
	speed_now = Vector2(velocity.x, velocity.z).length()
	var tn = 0.0
	if speed_now > 0.4:
		tn = 2.5 if crouching else (14.0 if sprinting else 6.5)
	noise = lerp(noise, tn, 8.0 * delta)
	if speed_now > 0.4:
		step_acc += speed_now * delta
		var stride = 2.1 if sprinting else (1.0 if crouching else 1.5)
		if step_acc > stride:
			step_acc = 0.0
			Sfx.play("step%d" % (1 + randi() % 2), -9.0 + (4.0 if sprinting else (-6.0 if crouching else 0.0)), "SFX", randf_range(0.9, 1.1))
		bob += delta * speed_now * 2.6
		if Game.settings.shake:
			cam.position.y = lerp(cam.position.y, sin(bob) * 0.035, 10.0 * delta)
			cam.position.x = lerp(cam.position.x, cos(bob * 0.5) * 0.02, 10.0 * delta)
	else:
		cam.position = cam.position.lerp(Vector3.ZERO, 8.0 * delta)
	var hy = 0.98 if crouching else 1.6
	head.position.y = lerp(head.position.y, hy, 9.0 * delta)
	shape.height = lerp(shape.height, 1.0 if crouching else 1.7, 9.0 * delta)
	cshape.position.y = shape.height / 2.0

func _flash(delta):
	if hud.consume("light"):
		flash_on = not flash_on
		Sfx.play("click", -2)
	var on = flash_on and not hidden
	flash_glitch = max(0.0, flash_glitch - delta)
	if flash_glitch > 0.0:
		flash.visible = on and randf() < 0.4
	else:
		flash.visible = on

func _interact():
	var space = get_world_3d().direct_space_state
	var from = cam.global_position
	var to = from + (-cam.global_transform.basis.z) * 2.6
	var q = PhysicsRayQueryParameters3D.create(from, to, 7)
	q.exclude = [get_rid()]
	var hit = space.intersect_ray(q)
	target = null
	if hit and hit.collider and hit.collider.has_method("interact") and hit.collider.active:
		target = hit.collider
	if hidden:
		hud.set_prompt("Leave hiding spot")
		if hud.consume("interact"):
			exit_hide()
		return
	hud.set_prompt(target.prompt_text() if target else "")
	if hud.consume("interact"):
		if target: target.interact(self)

func enter_hide(spot):
	if hidden: return
	hidden = true
	hide_spot = spot
	var face = spot.gdata.get("face", Vector3(0, 0, 1))
	hide_yaw = atan2(-face.x, -face.z)
	yaw = hide_yaw
	pitch = 0.0
	global_position = Vector3(spot.global_position.x, spot.gdata.get("fy", 0.0), spot.global_position.z)
	spot.visible = false
	hud.set_hiding(true)
	cshape.disabled = true
	crouching = false
	head.position.y = 1.5
	Sfx.play("door_open", -6, "SFX", 1.3)

func exit_hide():
	if not hidden: return
	hidden = false
	var face = hide_spot.gdata.get("face", Vector3(0, 0, 1))
	var fy = hide_spot.gdata.get("fy", 0.0)
	global_position = Vector3(hide_spot.global_position.x + face.x * 1.0, fy, hide_spot.global_position.z + face.z * 1.0)
	hide_spot.visible = true
	hud.set_hiding(false)
	cshape.disabled = false
	hide_spot = null
	Sfx.play("door_open", -6, "SFX", 1.2)

func teleport(pos, y):
	global_position = pos
	yaw = y
	pitch = 0.0
	rotation.y = y
	velocity = Vector3.ZERO

func turn_to(pos, t = 1.0):
	var d = pos - cam.global_position
	var ty = atan2(-d.x, -d.z)
	var tp = clamp(atan2(d.y, Vector2(d.x, d.z).length()), -1.2, 1.2)
	var y0 = yaw
	var p0 = pitch
	var tw = create_tween()
	tw.tween_method(func(w):
		yaw = lerp_angle(y0, ty, w)
		pitch = lerp(p0, tp, w), 0.0, 1.0, t).set_trans(Tween.TRANS_SINE)
	return tw

func caught_by_entity():
	if dead: return
	dead = true
	frozen = true
	caught.emit()
