extends SceneTree
## Organic checkpoint and portal frames remain completely cosmetic.
const EXIT=preload("res://world_exit.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var gateway:Node2D=stage.world_exit
    gateway.set_process(false)
    assert(gateway.get_script()==EXIT and gateway.get_child_count()==0)
    assert(not gateway is CollisionObject2D)
    var initial:Vector2=gateway.global_position
    var original_player:Vector2=stage.player.global_position
    gateway._process(.25)
    gateway.set_transport(true,.3)
    gateway.queue_redraw()
    assert(gateway.transport_active and is_equal_approx(gateway.transport_progress,.3))
    assert(gateway.global_position==initial and stage.player.global_position==original_player)
    gateway.set_transport(false)
    assert(not gateway.transport_active)
    assert(gateway.get_child_count()==0)
    var save:int=stage.scenery.active_checkpoint
    stage.scenery._process(.4)
    assert(stage.scenery.active_checkpoint==save)
    print("LIVING ORGANIC PORTAL / CHECKPOINT: NO PHYSICS, TRAVEL OR SAVE MODIFICATIONS: PASS")
    quit(0)
