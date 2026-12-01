extends SceneTree
## Toybox-only shrine and theatre decoration preserve save and travel states.
const SHRINE=preload("res://gravity_checkpoint.gd")
const EXIT=preload("res://toybox_exit.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://toybox.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var gates:Node2D=stage.clockwork_gate
    assert(gates.get_script()==EXIT and not gates is CollisionObject2D)
    assert(gates.get_child_count()==0)
    var original:Vector2=stage.player.global_position
    var pos:Vector2=gates.global_position
    gates.set_process(false)
    gates._process(.35)
    gates.set_transport(true,.6)
    assert(gates.transporting and is_equal_approx(gates.transport_amount,.6))
    gates.queue_redraw()
    gates.set_transport(false,0)
    assert(not gates.transporting and gates.global_position==pos)
    assert(stage.player.global_position==original)
    var seen:int=0
    for child in stage.get_children():
        if child.get_script()==SHRINE:
            assert(child.biome==0 and not child is CollisionObject2D)
            assert(child.get_child_count()==0)
            var saved:bool=child.activated
            child.set_process(false)
            child._process(.25)
            assert(child.activated==saved)
            seen+=1
    assert(seen>=2)
    print("TOYBOX SHRINES AND MUSIC-BOX THEATRE: COSMETIC ONLY; SAVE/TRAVEL PRESERVED: PASS")
    quit(0)
