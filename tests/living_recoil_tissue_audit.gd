extends SceneTree
## Recoil trails are zero-physics, directional and end with existing timing.
const ENEMY=preload("res://enemy.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:=Node2D.new()
    root.add_child(stage)
    var player:=CharacterBody2D.new()
    stage.add_child(player)
    player.add_to_group("player")
    player.global_position=Vector2(100,420)
    for creature_kind in range(3):
        var foe:CharacterBody2D=ENEMY.new()
        foe.kind=creature_kind
        stage.add_child(foe)
        foe.set_physics_process(false)
        foe.global_position=Vector2(320,420)
        foe.max_health=200
        foe.health=200
        var begin:Vector2=foe.global_position
        foe.take_damage(35)
        assert(is_equal_approx(foe._recoil_strength,.67))
        assert(foe._recoil_direction==1)
        assert(foe._recoil_time==foe.RECOIL_DURATION)
        assert(foe.global_position==begin)
        assert(foe.get_child_count()==1) # Existing collision, no VFX nodes
        foe.queue_redraw()
        foe._physics_process(.10)
        assert(foe._recoil_time>0)
        foe._physics_process(.24)
        assert(foe._recoil_time==0)
        foe.queue_redraw()
        print("LIVING KIND %d RECOIL TISSUE: ORIGINAL HITBOX, FINITE DRAW TRAIL: PASS" % creature_kind)
        foe.queue_free()
        await process_frame
    quit(0)
