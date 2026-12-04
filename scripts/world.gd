extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const ENTITY_SCRIPT = preload("res://scripts/attendant.gd")

var player: CharacterBody3D
var entity: CharacterBody3D
var objective_label: Label
var alert_label: Label
var has_brass_key := false
var game_complete := false
var flicker_light: OmniLight3D
var flicker_clock := 0.0
var ambient_player: AudioStreamPlayer

func _ready() -> void:
    randomize()
    process_mode = Node.PROCESS_MODE_PAUSABLE
    _build_environment()
    _build_architecture()
    _build_furniture()
    _build_exit()
    _build_key()
    _build_player()
    _build_entity()
    _build_hud()
    _start_ambience()

func _mat(texture_path: String, tint: Color = Color.WHITE, roughness: float = 1.0) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    if ResourceLoader.exists(texture_path):
        material.albedo_texture = load(texture_path)
    material.albedo_color = tint
    material.roughness = roughness
    material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
    return material

func _plain(color: Color, roughness: float = 0.9, metallic: float = 0.0) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = roughness
    material.metallic = metallic
    return material

func _box(parent: Node3D, pos: Vector3, size: Vector3, material: Material, node_name: String, solid := true) -> Node3D:
    var root := Node3D.new()
    root.name = node_name
    root.position = pos
    parent.add_child(root)
    var mesh_node := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    mesh_node.mesh = mesh
    mesh_node.material_override = material
    root.add_child(mesh_node)
    if solid:
        var body := StaticBody3D.new()
        body.name = "Collision"
        root.add_child(body)
        var collision := CollisionShape3D.new()
        var shape := BoxShape3D.new()
        shape.size = size
        collision.shape = shape
        body.add_child(collision)
    return root

func _build_environment() -> void:
    var world_environment := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_COLOR
    environment.background_color = Color(0.006, 0.008, 0.011)
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.25, 0.27, 0.30)
    environment.ambient_light_energy = 0.28
    environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    environment.fog_enabled = true
    environment.fog_light_color = Color(0.10, 0.11, 0.13)
    environment.fog_density = 0.012
    world_environment.environment = environment
    add_child(world_environment)

    var key_light := OmniLight3D.new()
    key_light.position = Vector3(0, 4.6, 0)
    key_light.light_color = Color(0.70, 0.76, 0.82)
    key_light.light_energy = 1.05
    key_light.omni_range = 15.0
    key_light.shadow_enabled = true
    add_child(key_light)

    flicker_light = OmniLight3D.new()
    flicker_light.position = Vector3(-7.2, 3.5, 6.0)
    flicker_light.light_color = Color(1.0, 0.63, 0.34)
    flicker_light.light_energy = 0.9
    flicker_light.omni_range = 9.0
    flicker_light.shadow_enabled = true
    add_child(flicker_light)

func _build_architecture() -> void:
    var wall := _mat("res://assets/textures/wall_plaster.png", Color(0.78, 0.76, 0.70))
    var floor := _mat("res://assets/textures/floor_concrete.png", Color(0.82, 0.82, 0.80))
    var trim := _plain(Color(0.12, 0.115, 0.105))
    _box(self, Vector3(0, -0.25, 0), Vector3(24, 0.5, 24), floor, "MainFloor")
    _box(self, Vector3(0, 3, -12), Vector3(24, 6, 0.5), wall, "NorthWall")
    _box(self, Vector3(0, 3, 12), Vector3(24, 6, 0.5), wall, "SouthWall")
    _box(self, Vector3(-12, 3, 0), Vector3(0.5, 6, 24), wall, "WestWall")
    _box(self, Vector3(12, 3, 0), Vector3(0.5, 6, 24), wall, "EastWall")
    _box(self, Vector3(0, 5.95, 0), Vector3(24, 0.25, 24), wall, "Ceiling")
    _box(self, Vector3(-4.5, 2.8, -3.5), Vector3(0.30, 5.6, 9.5), wall, "WestPartition")
    _box(self, Vector3(4.5, 2.8, 3.5), Vector3(0.30, 5.6, 9.5), wall, "EastPartition")
    _box(self, Vector3(-8.0, 0.08, 0), Vector3(7.5, 0.16, 0.18), trim, "WestFloorTrim", false)
    _box(self, Vector3(8.0, 0.08, 0), Vector3(7.5, 0.16, 0.18), trim, "EastFloorTrim", false)

    # Ceiling fixtures are deliberately dim; the flashlight remains useful.
    for z in [-7.0, 0.0, 7.0]:
        var fixture := _box(self, Vector3(0, 5.72, z), Vector3(1.2, 0.08, 0.28), _plain(Color(0.20,0.20,0.18),0.55), "CeilingFixture", false)
        var lamp := OmniLight3D.new()
        lamp.position = Vector3(0, -0.2, 0)
        lamp.light_color = Color(0.72, 0.77, 0.82)
        lamp.light_energy = 0.35
        lamp.omni_range = 7.0
        fixture.add_child(lamp)

func _build_furniture() -> void:
    var wood := _plain(Color(0.19, 0.13, 0.085))
    var dark_wood := _plain(Color(0.075, 0.068, 0.058))
    var metal := _plain(Color(0.20, 0.21, 0.20), 0.42, 0.55)
    var cloth := _plain(Color(0.16, 0.16, 0.15))
    # Reception desk
    _box(self, Vector3(-8.2, 0.58, -5.0), Vector3(3.0, 1.16, 1.15), wood, "ReceptionDesk")
    _box(self, Vector3(-8.2, 1.19, -5.0), Vector3(3.08, 0.08, 1.22), dark_wood, "DeskTop")
    _box(self, Vector3(-8.2, 1.36, -5.0), Vector3(0.55, 0.22, 0.08), metal, "DeskNameplate", false)
    # Filing cabinets and shelves
    for i in range(3):
        var x := 7.0 + float(i) * 1.25
        _box(self, Vector3(x, 1.0, 7.2), Vector3(0.95, 2.0, 0.85), dark_wood, "FilingCabinet")
        for drawer in range(3):
            _box(self, Vector3(x, 0.38 + float(drawer)*0.62, 6.76), Vector3(0.78, 0.48, 0.035), metal, "DrawerFront", false)
    # Covered shape and waiting chairs
    _box(self, Vector3(-8.0, 0.72, 7.0), Vector3(1.8, 1.45, 1.5), cloth, "CoveredFurniture")
    for x in [-2.4, 2.4]:
        _box(self, Vector3(x, 0.55, 1.2), Vector3(0.75, 0.15, 0.75), wood, "WaitingSeat")
        _box(self, Vector3(x, 1.0, 1.52), Vector3(0.75, 0.9, 0.15), wood, "WaitingBack")
    # Wall-mounted notice board
    _box(self, Vector3(0, 2.2, -11.68), Vector3(2.4, 1.4, 0.08), dark_wood, "NoticeBoard", false)
    _box(self, Vector3(0, 2.2, -11.62), Vector3(2.15, 1.15, 0.025), _plain(Color(0.31,0.29,0.24)), "NoticePaper", false)

func _build_exit() -> void:
    var frame_mat := _plain(Color(0.09,0.085,0.075))
    var door_mat := _plain(Color(0.12,0.105,0.085))
    var handle_mat := _plain(Color(0.20, 0.21, 0.20), 0.42, 0.55)
    _box(self, Vector3(-1.15, 1.45, -11.62), Vector3(0.18, 2.9, 0.5), frame_mat, "ExitFrameLeft")
    _box(self, Vector3(1.15, 1.45, -11.62), Vector3(0.18, 2.9, 0.5), frame_mat, "ExitFrameRight")
    _box(self, Vector3(0, 2.9, -11.62), Vector3(2.3, 0.18, 0.5), frame_mat, "ExitFrameTop")
    var door := StaticBody3D.new()
    door.name = "ExitDoor"
    door.position = Vector3(0, 1.4, -11.55)
    door.add_to_group("interactables")
    door.set_script(load("res://scripts/exit_door.gd"))
    add_child(door)
    var panel := MeshInstance3D.new()
    var panel_mesh := BoxMesh.new()
    panel_mesh.size = Vector3(2.1, 2.75, 0.16)
    panel.mesh = panel_mesh
    panel.material_override = door_mat
    door.add_child(panel)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(2.1, 2.75, 0.16)
    collision.shape = shape
    door.add_child(collision)
    _box(self, Vector3(0.72, 1.4, -11.42), Vector3(0.08, 0.28, 0.08), handle_mat, "DoorHandle", false)

func _build_key() -> void:
    var key := Area3D.new()
    key.name = "BrassKey"
    key.position = Vector3(-8.0, 1.42, -5.0)
    key.add_to_group("interactables")
    key.set_script(load("res://scripts/brass_key.gd"))
    add_child(key)
    var mesh_node := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = Vector3(0.13, 0.035, 0.035)
    mesh_node.mesh = mesh
    mesh_node.material_override = _plain(Color(0.70,0.49,0.16),0.3,0.75)
    key.add_child(mesh_node)
    var collision := CollisionShape3D.new()
    var sphere := SphereShape3D.new()
    sphere.radius = 0.65
    collision.shape = sphere
    key.add_child(collision)

func _build_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Player"
    player.set_script(PLAYER_SCRIPT)
    player.position = Vector3(0, 0.08, 9.0)
    add_child(player)

func _build_entity() -> void:
    entity = CharacterBody3D.new()
    entity.name = "TheAttendant"
    entity.set_script(ENTITY_SCRIPT)
    entity.position = Vector3(0, 0.0, -7.0)
    add_child(entity)

func _build_hud() -> void:
    var layer := CanvasLayer.new()
    layer.name = "HUD"
    add_child(layer)
    var panel := ColorRect.new()
    panel.color = Color(0.015,0.018,0.022,0.72)
    panel.position = Vector2(18, 18)
    panel.size = Vector2(520, 82)
    layer.add_child(panel)
    var title := Label.new()
    title.position = Vector2(34, 24)
    title.text = "THE ATTENDANT  /  EPISODE 01"
    title.add_theme_font_size_override("font_size", 17)
    title.add_theme_color_override("font_color", Color(0.72,0.67,0.56))
    layer.add_child(title)
    objective_label = Label.new()
    objective_label.position = Vector2(34, 52)
    objective_label.text = "OBJECTIVE  Find the brass key at reception."
    objective_label.add_theme_font_size_override("font_size", 18)
    objective_label.add_theme_color_override("font_color", Color(0.91,0.89,0.83))
    layer.add_child(objective_label)
    alert_label = Label.new()
    alert_label.anchor_left = 0.5
    alert_label.anchor_right = 0.5
    alert_label.offset_left = -250
    alert_label.offset_right = 250
    alert_label.offset_top = 28
    alert_label.offset_bottom = 58
    alert_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    alert_label.add_theme_font_size_override("font_size", 18)
    alert_label.add_theme_color_override("font_color", Color(0.85,0.32,0.25))
    layer.add_child(alert_label)
    var hint := Label.new()
    hint.anchor_left = 0.5
    hint.anchor_top = 1.0
    hint.anchor_right = 0.5
    hint.anchor_bottom = 1.0
    hint.offset_left = -310
    hint.offset_top = -38
    hint.offset_right = 310
    hint.offset_bottom = -10
    hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    hint.text = "WASD MOVE  •  DRAG TO LOOK  •  E INTERACT  •  F FLASHLIGHT"
    hint.add_theme_color_override("font_color", Color(0.78,0.77,0.72))
    layer.add_child(hint)

func _start_ambience() -> void:
    if ResourceLoader.exists("res://assets/audio/room_tone.wav"):
        ambient_player = AudioStreamPlayer.new()
        ambient_player.stream = load("res://assets/audio/room_tone.wav")
        ambient_player.volume_db = -13.0
        ambient_player.autoplay = true
        add_child(ambient_player)

func set_objective(message: String) -> void:
    if objective_label:
        objective_label.text = "OBJECTIVE  " + message

func collect_brass_key() -> void:
    has_brass_key = true
    set_objective("Return to the north exit and unlock it.")
    alert_label.text = "A LOCK CLICKS SOMEWHERE IN THE BUILDING"
    get_tree().create_timer(3.5).timeout.connect(func(): alert_label.text = "")

func unlock_exit() -> void:
    game_complete = true
    set_objective("EPISODE 01 COMPLETE  —  TO BE CONTINUED")
    alert_label.text = "THE DOOR OPENS. THE HALLWAY BEYOND IS NOT EMPTY."
    if entity:
        entity.set_process(false)
        entity.set_physics_process(false)

func _process(delta: float) -> void:
    flicker_clock += delta
    if flicker_light and fmod(flicker_clock, 5.8) < 0.11:
        flicker_light.light_energy = randf_range(0.15, 0.95)
    if player and entity and not game_complete:
        var distance := player.global_position.distance_to(entity.global_position)
        if distance < 4.0:
            alert_label.text = "IT IS TOO CLOSE"
        elif distance < 7.0:
            alert_label.text = "YOU HEAR SOMETHING BEHIND YOU"
        else:
            alert_label.text = ""
