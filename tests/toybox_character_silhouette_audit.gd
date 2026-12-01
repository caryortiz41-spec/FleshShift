extends SceneTree
## Doll and soldier costume art is purely drawing, never a physics edit.
const FOE=preload("res://toybox_enemy.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    for variant in [0,1]:
        var actor:CharacterBody2D=FOE.new()
        actor.kind=variant
        arena.add_child(actor)
        actor.set_physics_process(false)
        var start:Vector2=Vector2(240+variant*140,470)
        actor.global_position=start
        var collision_count:int=actor.get_children().filter(func(n):return n is CollisionShape2D).size()
        assert(collision_count==1)
        var max_hp:float=actor.max_health
        actor._windup_clock=1.65
        actor._puppet_clock=2.3
        actor.queue_redraw()
        await process_frame
        assert(actor.global_position==start)
        assert(actor.max_health==max_hp and actor.health==max_hp)
        assert(actor.get_children().filter(func(n):return n is CollisionShape2D).size()==collision_count)
        print("TOYBOX CHARACTER %d: COSTUME PRESERVES HEALTH, POSITION AND HITBOX: PASS" % variant)
    arena.queue_free()
    await process_frame
    quit(0)
