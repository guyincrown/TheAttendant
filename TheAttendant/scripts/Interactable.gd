extends StaticBody3D

var kind = "pickup"
var id = ""
var label = ""
var key_id = ""
var hinge = null
var is_open = false
var busy = false
var normal = Vector3(0, 0, 1)
var ax = "z"
var gdata = {}
var active = true
var used = false

func prompt_text():
	if not active: return ""
	match kind:
		"door":
			return "Close" if is_open else "Open"
		"pickup":
			return "Take " + label
		"note":
			return "Read"
		"hide":
			return "Hide"
		_:
			return label

func interact(player):
	if not active: return
	match kind:
		"door": _door(player.global_position)
		"pickup":
			Game.add_item(id)
			Game.set_flag("picked_" + id)
			Sfx.play("pickup", -2)
			Game.notify.emit("Picked up: " + Game.ITEMS[id][0])
			_disable()
			Game.interacted.emit(self)
		"note":
			Game.read_note(id)
			Sfx.play("click")
			Game.interacted.emit(self)
		"hide":
			Game.hide_toggle.emit(self)
		"container":
			if gdata.has("item") and Game.flag("picked_" + gdata.item): used = true
			if used:
				Game.notify.emit("Empty.")
				return
			used = true
			Game.set_flag("used_" + id)
			Sfx.play("door_open", -8, "SFX", 1.4)
			if gdata.has("item"):
				Game.add_item(gdata.item)
				Game.set_flag("picked_" + gdata.item)
				Game.notify.emit("Found: " + Game.ITEMS[gdata.item][0])
			else:
				Game.notify.emit("Nothing useful.")
			Game.interacted.emit(self)
		_:
			Game.interacted.emit(self)

func _disable():
	active = false
	visible = false
	collision_layer = 0
	for c in get_children():
		if c is CollisionShape3D: c.set_deferred("disabled", true)

func _door(from_pos):
	if busy: return
	if not is_open and key_id != "" and not Game.flag("unlocked_" + id):
		if key_id == "power":
			if Game.flag("power_on"):
				Game.set_flag("unlocked_" + id)
				Game.notify.emit("The electric lock releases.")
			else:
				Game.notify.emit("The lock is electric. There's no power.")
				Sfx.play("door_locked")
				return
		elif key_id == "story":
			Game.notify.emit("It won't open.")
			Sfx.play("door_locked")
			return
		elif Game.has_item(key_id):
			Game.set_flag("unlocked_" + id)
			Game.remove_item(key_id)
			Game.notify.emit("Unlocked.")
			Sfx.play("pickup", -4, "SFX", 0.7)
		else:
			Game.notify.emit("Locked.")
			Sfx.play("door_locked")
			return
	toggle(from_pos)
	Game.interacted.emit(self)

func toggle(from_pos, speed = 0.7):
	if hinge == null: return
	busy = true
	var side = sign((from_pos - gdata.get("center", global_position)).dot(normal))
	if side == 0: side = 1
	var ang = 0.0
	if not is_open:
		ang = side * deg_to_rad(95.0) if ax == "z" else -side * deg_to_rad(95.0)
	is_open = not is_open
	Sfx.play3d("door_open", self, -2, randf_range(0.9, 1.1), 25.0)
	var tw = create_tween()
	tw.tween_property(self, "rotation:y", ang, speed).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(func(): busy = false)

func npc_open(from_pos):
	if hinge != null and not is_open and not busy:
		toggle(from_pos, 0.9)

func slam_shut():
	if hinge == null: return
	is_open = true
	var tw = create_tween()
	tw.tween_property(self, "rotation:y", 0.0, 0.18).set_trans(Tween.TRANS_QUAD)
	tw.tween_callback(func():
		is_open = false
		busy = false
		Sfx.play3d("door_slam", self, 4, 1.0, 50.0))
