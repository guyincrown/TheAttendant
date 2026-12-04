extends CharacterBody3D

enum State { DORMANT, STALKING, OBSERVING, HUNTING, SEARCHING }

@export var stalking_speed := 1.0
@export var hunting_speed := 2.65
@export var detection_distance := 13.0
@export var hunt_distance := 7.5

var state := State.DORMANT
var player: CharacterBody3D
var model_root: Node3D
var state_time := 0.0
var search_time := 0.0
var last_known_position := Vector3.ZERO
var body_material: StandardMaterial3D

func _ready() -> void:
    _build_character()
    var collision := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.32
    capsule.height = 2.12
    collision.shape = capsule
    collision.position.y = 1.06
    add_child(collision)
    await get_tree().process_frame
    player = get_parent().get_node_or_null("Player") as CharacterBody3D

func _material(color: Color, roughness := 0.94) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = roughness
    return material

func _mesh(parent: Node3D, label: String, position: Vector3, dimensions: Vector3, material: Material) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    node.name = label
    var mesh := BoxMesh.new()
    mesh.size = dimensions
    node.mesh = mesh
    node.position = position
    node.material_override = material
    parent.add_child(node)
    return node

func _build_character() -> void:
    model_root = Node3D.new()
    add_child(model_root)
    body_material = _material(Color(0.035,0.043,0.049))
    var coat_edge := _material(Color(0.075,0.078,0.078))
    var shirt := _material(Color(0.28,0.26,0.22))
    var skin := _material(Color(0.39,0.36,0.32))
    var face_dark := _material(Color(0.012,0.014,0.016))
    var brass := _material(Color(0.58,0.39,0.12),0.35)
    # Long, narrow torso and deliberately restrained silhouette.
    _mesh(model_root,"LongCoat",Vector3(0,1.13,0),Vector3(0.68,1.12,0.34),body_material)
    _mesh(model_root,"CoatFront",Vector3(0,1.13,-0.18),Vector3(0.12,1.04,0.025),coat_edge)
    _mesh(model_root,"Collar",Vector3(0,1.72,-0.015),Vector3(0.36,0.20,0.29),shirt)
    _mesh(model_root,"Neck",Vector3(0,1.78,0),Vector3(0.17,0.20,0.17),skin)
    _mesh(model_root,"Head",Vector3(0,2.02,0),Vector3(0.39,0.48,0.34),skin)
    _mesh(model_root,"FacePlane",Vector3(0,2.02,-0.176),Vector3(0.30,0.29,0.025),_material(Color(0.27,0.25,0.23)))
    _mesh(model_root,"EyeLeft",Vector3(-0.09,2.08,-0.194),Vector3(0.052,0.026,0.016),face_dark)
    _mesh(model_root,"EyeRight",Vector3(0.09,2.08,-0.194),Vector3(0.052,0.026,0.016),face_dark)
    _mesh(model_root,"MouthLine",Vector3(0,1.94,-0.195),Vector3(0.12,0.012,0.012),face_dark)
    # Slightly extended arms, hands and separated lower coat/legs.
    for side in [-1.0,1.0]:
        _mesh(model_root,"Sleeve",Vector3(side*0.46,1.12,0),Vector3(0.18,1.13,0.20),body_material).rotation.z = side * -0.035
        _mesh(model_root,"Hand",Vector3(side*0.48,0.49,-0.015),Vector3(0.12,0.20,0.13),skin)
        _mesh(model_root,"Trouser",Vector3(side*0.17,0.31,0.015),Vector3(0.20,0.62,0.24),body_material)
        _mesh(model_root,"Shoe",Vector3(side*0.17,0.055,-0.06),Vector3(0.22,0.12,0.34),face_dark)
    _mesh(model_root,"BrassIdentityPin",Vector3(0.17,1.42,-0.198),Vector3(0.065,0.12,0.025),brass)

func _physics_process(delta: float) -> void:
    if player == null:
        player = get_parent().get_node_or_null("Player") as CharacterBody3D
        return

    state_time += delta
    var distance := global_position.distance_to(player.global_position)
    var can_see := _can_see_player()
    if can_see:
        last_known_position = player.global_position

    match state:
        State.DORMANT:
            if distance < detection_distance:
                _change_state(State.STALKING)
        State.STALKING:
            if can_see and distance < hunt_distance:
                _change_state(State.HUNTING)
            elif can_see and distance < 11.0 and state_time > 2.0:
                _change_state(State.OBSERVING)
        State.OBSERVING:
            if distance < hunt_distance and can_see:
                _change_state(State.HUNTING)
            elif not can_see or distance > detection_distance:
                _change_state(State.STALKING)
        State.HUNTING:
            if not can_see or distance > hunt_distance + 2.5:
                _change_state(State.SEARCHING)
        State.SEARCHING:
            search_time += delta
            if can_see and distance < hunt_distance:
                _change_state(State.HUNTING)
            elif search_time > 5.5:
                _change_state(State.STALKING)

    var target := global_position
    var speed := 0.0
    match state:
        State.STALKING:
            speed = stalking_speed
            var away := (global_position - player.global_position).normalized()
            target = player.global_position + away * 5.0
        State.HUNTING:
            speed = hunting_speed
            target = player.global_position
        State.SEARCHING:
            speed = stalking_speed * 0.72
            target = last_known_position
        State.OBSERVING, State.DORMANT:
            speed = 0.0

    var flat := target - global_position
    flat.y = 0.0
    if speed > 0.0 and flat.length() > 0.55:
        var direction := flat.normalized()
        velocity.x = direction.x * speed
        velocity.z = direction.z * speed
        model_root.look_at(Vector3(player.global_position.x, global_position.y + 1.0, player.global_position.z), Vector3.UP)
    else:
        velocity.x = move_toward(velocity.x, 0.0, 3.5 * delta)
        velocity.z = move_toward(velocity.z, 0.0, 3.5 * delta)
        if distance < 12.0:
            model_root.look_at(Vector3(player.global_position.x, global_position.y + 1.0, player.global_position.z), Vector3.UP)
    velocity.y = 0.0
    move_and_slide()

func _change_state(next_state: State) -> void:
    state = next_state
    state_time = 0.0
    if next_state == State.SEARCHING:
        search_time = 0.0

func _can_see_player() -> bool:
    var origin := global_position + Vector3(0,1.65,0)
    var target := player.global_position + Vector3(0,1.2,0)
    if origin.distance_to(target) > detection_distance:
        return false
    var query := PhysicsRayQueryParameters3D.create(origin,target)
    query.exclude = [get_rid()]
    var hit := get_world_3d().direct_space_state.intersect_ray(query)
    return hit.is_empty() or hit.get("collider") == player
