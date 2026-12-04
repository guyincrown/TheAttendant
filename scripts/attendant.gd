extends CharacterBody3D

enum State { DORMANT, STALKING, OBSERVING, HUNTING, SEARCHING }
var state := State.DORMANT
var player: CharacterBody3D
var body_root: Node3D
var state_timer := 0.0
var last_known_position := Vector3.ZERO
var speed_stalk := 1.05
var speed_hunt := 2.8

func _ready() -> void:
    _build_model()
    var collision := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.34
    capsule.height = 2.15
    collision.shape = capsule
    collision.position.y = 1.08
    add_child(collision)
    await get_tree().process_frame
    player = get_parent().get_node_or_null("Player") as CharacterBody3D

func _mat(color: Color, rough: float = 0.95) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = rough
    return m

func _part(parent: Node3D, name: String, pos: Vector3, size: Vector3, mat: Material) -> MeshInstance3D:
    var n := MeshInstance3D.new()
    n.name = name
    var mesh := BoxMesh.new()
    mesh.size = size
    n.mesh = mesh
    n.position = pos
    n.material_override = mat
    parent.add_child(n)
    return n

func _build_model() -> void:
    body_root = Node3D.new()
    add_child(body_root)
    var cloth := _mat(Color(0.055,0.062,0.067))
    var shirt := _mat(Color(0.31,0.29,0.25))
    var skin := _mat(Color(0.43,0.39,0.34))
    var dark := _mat(Color(0.012,0.014,0.016))
    _part(body_root,"Coat",Vector3(0,1.13,0),Vector3(0.78,0.95,0.38),cloth)
    _part(body_root,"Collar",Vector3(0,1.68,-0.015),Vector3(0.34,0.22,0.3),shirt)
    _part(body_root,"Head",Vector3(0,1.92,0),Vector3(0.43,0.52,0.39),skin)
    _part(body_root,"FaceShadow",Vector3(0,1.94,-0.202),Vector3(0.31,0.16,0.025),dark)
    _part(body_root,"LeftEye",Vector3(-0.095,2.02,-0.22),Vector3(0.045,0.025,0.018),dark)
    _part(body_root,"RightEye",Vector3(0.095,2.02,-0.22),Vector3(0.045,0.025,0.018),dark)
    _part(body_root,"LeftArm",Vector3(-0.52,1.17,0),Vector3(0.2,1.05,0.22),cloth)
    _part(body_root,"RightArm",Vector3(0.52,1.17,0),Vector3(0.2,1.05,0.22),cloth)
    _part(body_root,"LeftHand",Vector3(-0.52,0.57,0),Vector3(0.16,0.2,0.17),skin)
    _part(body_root,"RightHand",Vector3(0.52,0.57,0),Vector3(0.16,0.2,0.17),skin)
    _part(body_root,"LeftLeg",Vector3(-0.2,0.34,0),Vector3(0.24,0.68,0.27),cloth)
    _part(body_root,"RightLeg",Vector3(0.2,0.34,0),Vector3(0.24,0.68,0.27),cloth)
    # A small brass identification pin is the visual signature.
    _part(body_root,"BrassPin",Vector3(0.19,1.38,-0.205),Vector3(0.075,0.11,0.025),_mat(Color(0.48,0.34,0.13),0.45))

func _physics_process(delta: float) -> void:
    if player == null:
        player = get_parent().get_node_or_null("Player") as CharacterBody3D
        return
    state_timer += delta
    var distance := global_position.distance_to(player.global_position)
    var visible := _can_see_player()
    if visible:
        last_known_position = player.global_position

    if state == State.DORMANT and distance < 13.0:
        state = State.STALKING
    if visible and distance < 8.0:
        state = State.HUNTING
    elif state == State.HUNTING and (not visible or distance > 10.0):
        state = State.SEARCHING
        state_timer = 0.0
    elif state == State.SEARCHING and state_timer > 5.0:
        state = State.STALKING
        state_timer = 0.0
    elif state == State.STALKING and visible and distance < 12.0:
        state = State.OBSERVING
    elif state == State.OBSERVING and (not visible or distance > 13.0):
        state = State.STALKING

    var target := player.global_position
    var move_speed := 0.0
    match state:
        State.STALKING:
            move_speed = speed_stalk
            if distance > 5.5:
                target = player.global_position - (player.global_position - global_position).normalized() * 3.8
        State.HUNTING:
            move_speed = speed_hunt
        State.SEARCHING:
            target = last_known_position
            move_speed = speed_stalk * 0.8
        State.OBSERVING, State.DORMANT:
            move_speed = 0.0

    var flat := target - global_position
    flat.y = 0
    if move_speed > 0.0 and flat.length() > 0.65:
        var dir := flat.normalized()
        velocity.x = dir.x * move_speed
        velocity.z = dir.z * move_speed
        body_root.look_at(Vector3(player.global_position.x, global_position.y + 1.0, player.global_position.z), Vector3.UP)
    else:
        velocity.x = move_toward(velocity.x, 0.0, 4.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, 4.0 * delta)
    velocity.y = 0.0
    move_and_slide()

func _can_see_player() -> bool:
    var from := global_position + Vector3(0,1.65,0)
    var to := player.global_position + Vector3(0,1.2,0)
    var query := PhysicsRayQueryParameters3D.create(from,to)
    query.exclude = [get_rid()]
    var hit := get_world_3d().direct_space_state.intersect_ray(query)
    return hit.is_empty() or hit.get("collider") == player
