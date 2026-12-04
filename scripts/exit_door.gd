extends StaticBody3D

var opened := false

func interact(_player: Node) -> void:
    if opened:
        return
    var world := get_tree().current_scene
    if world == null:
        return
    if not world.has_brass_key:
        if world.has_method("set_objective"):
            world.set_objective("The exit is locked. Find the brass key.")
        return
    opened = true
    if world.has_method("unlock_exit"):
        world.unlock_exit()
    var tween := create_tween()
    tween.tween_property(self, "rotation:y", deg_to_rad(-88.0), 1.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
