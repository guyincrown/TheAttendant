extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const ENTITY_SCRIPT = preload("res://scripts/attendant.gd")

var player
var entity
var status_label: Label

func _ready() -> void:
    _build_environment()
    _build_room()
    _build_props()
    _build_player()
    _build_entity()
    _build_ui()

func _material(texture_path: String, color: Color = Color.WHITE, roughness: float = 1.0) -> StandardMaterial3D:
    var mat := StandardMaterial3D.new()
    mat.albedo_texture = load(texture_path)
    mat.albedo_color = color
    mat.roughness = roughness
    mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
    return mat

func _box(parent: Node3D, pos: Vector3, size: Vector3, mat: Material, name: String = "Mesh") -> MeshInstance3D:
    var mesh_node := MeshInstance3D.new()
    mesh_node.name = name
    var mesh := BoxMesh.new()
    mesh.size = size
    mesh_node.mesh = mesh
    mesh_node.position = pos
    mesh_node.material_override = mat
    parent.add_child(mesh_node)
    var body := StaticBody3D.new()
    body.name = name + "Body"
    mesh_node.add_child(body)
    var shape_node := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    shape_node.shape = shape
    body.add_child(shape_node)
    return mesh_node

func _build_environment() -> void:
    var world_env := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_COLOR
    env.background_color = Color(0.008, 0.009, 0.012)
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.16, 0.17, 0.19)
    env.ambient_light_energy = 0.22
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    world_env.environment = env
    add_child(world_env)

func _build_room() -> void:
    var wall = _material("res://assets/textures/wall_plaster.png", Color(0.8,0.78,0.72))
    var floor = _material("res://assets/textures/floor_concrete.png")
    _box(self, Vector3(0,-0.25,0), Vector3(24,0.5,24), floor, "Floor")
    _box(self, Vector3(0,3,-12), Vector3(24,6,0.5), wall, "BackWall")
    _box(self, Vector3(0,3,12), Vector3(24,6,0.5), wall, "FrontWall")
    _box(self, Vector3(-12,3,0), Vector3(0.5,6,24), wall, "LeftWall")
    _box(self, Vector3(12,3,0), Vector3(0.5,6,24), wall, "RightWall")
    # Dividing walls form a narrow, readable corridor and side rooms.
    _box(self, Vector3(-4,2.8,-3), Vector3(0.35,5.6,10), wall, "PartitionA")
    _box(self, Vector3(4,2.8,3), Vector3(0.35,5.6,10), wall, "PartitionB")
    _box(self, Vector3(0,5.9,0), Vector3(24,0.25,24), wall, "Ceiling")

    var key_light := OmniLight3D.new()
    key_light.position = Vector3(0,4,-1)
    key_light.light_color = Color(0.72,0.77,0.82)
    key_light.light_energy = 1.0
    key_light.omni_range = 13
    key_light.omni_attenuation = 1.5
    add_child(key_light)

    var flicker_light := OmniLight3D.new()
    flicker_light.position = Vector3(-7,3,7)
    flicker_light.light_color = Color(0.72,0.52,0.31)
    flicker_light.light_energy = 0.65
    flicker_light.omni_range = 8
    add_child(flicker_light)

func _build_props() -> void:
    var dark = StandardMaterial3D.new()
    dark.albedo_color = Color(0.12,0.115,0.105)
    dark.roughness = 0.95
    var wood = StandardMaterial3D.new()
    wood.albedo_color = Color(0.19,0.13,0.09)
    wood.roughness = 0.9
    _box(self, Vector3(-8,0.8,-5), Vector3(2.4,1.6,1.1), wood, "OldDesk")
    _box(self, Vector3(8,0.6,5), Vector3(2,1.2,0.8), dark, "Cabinet")
    _box(self, Vector3(7,0.5,-7), Vector3(1.5,1,1.5), wood, "Crate")
    _box(self, Vector3(-8,0.5,7), Vector3(1.4,1,1.4), dark, "CoveredFurniture")

func _build_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Player"
    player.set_script(PLAYER_SCRIPT)
    player.position = Vector3(0,0.1,9)
    add_child(player)

func _build_entity() -> void:
    entity = CharacterBody3D.new()
    entity.name = "TheAttendant"
    entity.set_script(ENTITY_SCRIPT)
    entity.position = Vector3(0,0,-8)
    add_child(entity)

func _build_ui() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var panel := ColorRect.new()
    panel.color = Color(0,0,0,0.35)
    panel.position = Vector2(16,14)
    panel.size = Vector2(520,56)
    layer.add_child(panel)
    status_label = Label.new()
    status_label.position = Vector2(30,26)
    status_label.text = "THE ATTENDANT   •   Find a way out"
    status_label.add_theme_font_size_override("font_size", 20)
    status_label.add_theme_color_override("font_color", Color(0.88,0.86,0.8))
    layer.add_child(status_label)
    var hint := Label.new()
    hint.anchor_left = 0.5
    hint.anchor_top = 1.0
    hint.anchor_right = 0.5
    hint.anchor_bottom = 1.0
    hint.offset_left = -280
    hint.offset_top = -42
    hint.offset_right = 280
    hint.offset_bottom = -12
    hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    hint.text = "WASD / LEFT STICK: MOVE     •     DRAG RIGHT SIDE: LOOK"
    hint.add_theme_color_override("font_color", Color(0.8,0.8,0.76))
    layer.add_child(hint)

func _process(_delta: float) -> void:
    if player and entity:
        var distance := player.global_position.distance_to(entity.global_position)
        if distance < 4.0:
            status_label.text = "THE ATTENDANT   •   IT HAS FOUND YOU"
        elif distance < 8.0:
            status_label.text = "THE ATTENDANT   •   Something is nearby"
        else:
            status_label.text = "THE ATTENDANT   •   Find a way out"
