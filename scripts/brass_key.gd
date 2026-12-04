extends Area3D

var collected := false

func interact(_player: Node) -> void:
    if collected:
        return
    collected = true
    var world := get_tree().current_scene
    if world and world.has_method("collect_brass_key"):
        world.collect_brass_key()
    queue_free()
