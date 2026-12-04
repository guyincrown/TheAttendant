extends CharacterBody3D

const SPEED := 3.4
const LOOK_SENSITIVITY := 0.003
var camera: Camera3D
var pitch := 0.0
var touch_look_id := -1
var last_touch := Vector2.ZERO
var mobile_move := Vector2.ZERO
var flashlight: SpotLight3D

func _ready() -> void:
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if not OS.has_feature("mobile") else Input.MOUSE_MODE_VISIBLE
    var collision := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.36
    capsule.height = 1.7
    collision.shape = capsule
    collision.position.y = 0.85
    add_child(collision)

    camera = Camera3D.new()
    camera.position = Vector3(0,1.52,0)
    camera.fov = 76
    add_child(camera)
    camera.current = true

    flashlight = SpotLight3D.new()
    flashlight.position = Vector3(0,0,0)
    flashlight.rotation = Vector3.ZERO
    flashlight.light_color = Color(0.82,0.87,1.0)
    flashlight.light_energy = 2.2
    flashlight.spot_range = 15
    flashlight.spot_angle = 32
    flashlight.shadow_enabled = false
    camera.add_child(flashlight)

    if OS.has_feature("mobile"):
        _make_mobile_controls()

func _make_mobile_controls() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var names := ["UP","LEFT","DOWN","RIGHT"]
    var actions := ["move_forward","move_left","move_back","move_right"]
    var positions := [Vector2(95,-160),Vector2(25,-95),Vector2(95,-95),Vector2(165,-95)]
    for i in range(names.size()):
        var b := TouchScreenButton.new()
        b.action = actions[i]
        b.position = Vector2(105, get_viewport().get_visible_rect().size.y - 100) + positions[i]
        var shape := CircleShape2D.new()
        shape.radius = 30
        b.shape = shape
        layer.add_child(b)
    var info := Label.new()
    info.text = "MOVE: LEFT CONTROLS     LOOK: DRAG RIGHT SIDE"
    info.position = Vector2(18, get_viewport().get_visible_rect().size.y - 34)
    info.add_theme_font_size_override("font_size", 14)
    layer.add_child(info)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        _look(event.relative)
    elif event is InputEventScreenTouch:
        if event.pressed and event.position.x > get_viewport().get_visible_rect().size.x * 0.42:
            touch_look_id = event.index
            last_touch = event.position
        elif not event.pressed and event.index == touch_look_id:
            touch_look_id = -1
    elif event is InputEventScreenDrag and event.index == touch_look_id:
        _look(event.relative)
    elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _look(delta: Vector2) -> void:
    rotate_y(-delta.x * LOOK_SENSITIVITY)
    pitch = clamp(pitch - delta.y * LOOK_SENSITIVITY, -1.35, 1.35)
    camera.rotation.x = pitch

func _physics_process(_delta: float) -> void:
    var input_vec := Vector2(
        Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
        Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
    )
    input_vec = input_vec.normalized()
    var direction := (transform.basis * Vector3(input_vec.x,0,input_vec.y)).normalized()
    velocity.x = direction.x * SPEED
    velocity.z = direction.z * SPEED
    if not is_on_floor():
        velocity.y -= 18.0 * _delta
    else:
        velocity.y = 0
    move_and_slide()
