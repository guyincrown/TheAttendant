extends CharacterBody3D

const WALK_SPEED := 3.25
const DEFAULT_LOOK_SENSITIVITY := 0.0032
const GRAVITY := 18.0

var camera: Camera3D
var pitch := 0.0
var touch_look_id := -1
var flashlight: SpotLight3D
var interaction_ray: RayCast3D
var prompt_label: Label
var mobile_layer: CanvasLayer
var mobile_buttons: Dictionary = {}
var drag_control_index := -1
var drag_control_name := ""
var touch_positions: Dictionary = {}

func _ready() -> void:
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if not OS.has_feature("mobile") else Input.MOUSE_MODE_VISIBLE
    var collision := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.34
    capsule.height = 1.72
    collision.shape = capsule
    collision.position.y = 0.86
    add_child(collision)

    camera = Camera3D.new()
    camera.position = Vector3(0, 1.53, 0)
    camera.fov = 76.0
    camera.current = true
    add_child(camera)

    flashlight = SpotLight3D.new()
    flashlight.light_color = Color(0.82,0.87,1.0)
    flashlight.light_energy = 2.3
    flashlight.spot_range = 17.0
    flashlight.spot_angle = 31.0
    flashlight.shadow_enabled = false
    camera.add_child(flashlight)

    interaction_ray = RayCast3D.new()
    interaction_ray.target_position = Vector3(0,0,-2.7)
    interaction_ray.collide_with_areas = true
    interaction_ray.collide_with_bodies = true
    camera.add_child(interaction_ray)

    _build_prompt()
    if OS.has_feature("mobile"):
        _make_mobile_controls()

func _build_prompt() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    prompt_label = Label.new()
    prompt_label.anchor_left = 0.5
    prompt_label.anchor_right = 0.5
    prompt_label.anchor_top = 0.72
    prompt_label.anchor_bottom = 0.72
    prompt_label.offset_left = -170
    prompt_label.offset_right = 170
    prompt_label.offset_top = 0
    prompt_label.offset_bottom = 34
    prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    prompt_label.add_theme_font_size_override("font_size", 19)
    prompt_label.add_theme_color_override("font_color", Color(0.95,0.89,0.72))
    layer.add_child(prompt_label)

func _make_mobile_controls() -> void:
    mobile_layer = CanvasLayer.new()
    mobile_layer.name = "MobileControls"
    add_child(mobile_layer)
    var screen := get_viewport().get_visible_rect().size
    # Large, visible directional controls on the lower-left side.
    _add_mobile_button("move_forward", Vector2(112, screen.y - 166), "res://assets/ui/control_up.png", 34.0)
    _add_mobile_button("move_left", Vector2(48, screen.y - 102), "res://assets/ui/control_left.png", 34.0)
    _add_mobile_button("move_back", Vector2(112, screen.y - 102), "res://assets/ui/control_down.png", 34.0)
    _add_mobile_button("move_right", Vector2(176, screen.y - 102), "res://assets/ui/control_right.png", 34.0)
    # Action controls sit at the lower-right; the upper-right remains a dedicated look zone.
    _add_mobile_button("interact", Vector2(screen.x - 82, screen.y - 104), "res://assets/ui/control_use.png", 38.0)
    _add_mobile_button("flashlight", Vector2(screen.x - 82, screen.y - 190), "res://assets/ui/control_light.png", 34.0)

func _add_mobile_button(action: String, at: Vector2, texture_path: String, radius: float) -> void:
    var button := TouchScreenButton.new()
    button.action = action
    button.position = Vector2(GameSettings.control_positions.get(action, at))
    button.scale = Vector2.ONE * GameSettings.ui_scale
    button.modulate.a = GameSettings.control_opacity
    mobile_buttons[action] = button
    button.texture_normal = load(texture_path)
    button.texture_pressed = load(texture_path)
    button.shape = CircleShape2D.new()
    button.shape.radius = radius
    button.visibility_mode = TouchScreenButton.VISIBILITY_TOUCHSCREEN_ONLY
    mobile_layer.add_child(button)


func _input(event: InputEvent) -> void:
    var screen := get_viewport().get_visible_rect().size
    if event is InputEventScreenTouch:
        if event.pressed:
            touch_positions[event.index] = event.position
            if GameSettings.customize_controls:
                for action in mobile_buttons:
                    var btn: TouchScreenButton = mobile_buttons[action]
                    if event.position.distance_to(btn.global_position) < 72.0 * GameSettings.ui_scale:
                        drag_control_index = event.index
                        drag_control_name = action
                        return
        else:
            touch_positions.erase(event.index)
            if event.index == drag_control_index:
                GameSettings.control_positions[drag_control_name] = mobile_buttons[drag_control_name].position
                GameSettings.save_settings()
                drag_control_index = -1
                drag_control_name = ""
                return
    elif event is InputEventScreenDrag and event.index == drag_control_index:
        var b: TouchScreenButton = mobile_buttons[drag_control_name]
        b.position += event.relative
        b.position.x = clamp(b.position.x, 40.0, screen.x - 40.0)
        b.position.y = clamp(b.position.y, 40.0, screen.y - 40.0)
        return
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        _look(event.relative)
    elif event is InputEventScreenTouch:
        if event.pressed and event.position.x > screen.x * 0.42 and event.position.y < screen.y * 0.72:
            touch_look_id = event.index
        elif not event.pressed and event.index == touch_look_id:
            touch_look_id = -1
    elif event is InputEventScreenDrag and event.index == touch_look_id:
        _look(event.relative)
    elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    elif event is InputEventMouseButton and event.pressed and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _look(delta: Vector2) -> void:
    rotate_y(-delta.x * GameSettings.look_sensitivity)
    pitch = clamp(pitch - delta.y * GameSettings.look_sensitivity, -1.30, 1.30)
    camera.rotation.x = pitch

func _physics_process(delta: float) -> void:
    var input_vector := Vector2(
        Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
        Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
    ).normalized()
    var direction := (transform.basis * Vector3(input_vector.x,0,input_vector.y)).normalized()
    velocity.x = direction.x * WALK_SPEED
    velocity.z = direction.z * WALK_SPEED
    if not is_on_floor():
        velocity.y -= GRAVITY * delta
    else:
        velocity.y = 0.0
    move_and_slide()

    if Input.is_action_just_pressed("flashlight"):
        flashlight.visible = not flashlight.visible
    if Input.is_action_just_pressed("interact"):
        _try_interact()
    _update_interaction_prompt()

func _update_interaction_prompt() -> void:
    interaction_ray.force_raycast_update()
    if interaction_ray.is_colliding():
        var target := interaction_ray.get_collider()
        if target and target.is_in_group("interactables"):
            prompt_label.text = "[ E / USE ]  INTERACT"
            return
    prompt_label.text = ""

func _try_interact() -> void:
    interaction_ray.force_raycast_update()
    if not interaction_ray.is_colliding():
        return
    var target := interaction_ray.get_collider()
    if target and target.is_in_group("interactables") and target.has_method("interact"):
        target.interact(self)
