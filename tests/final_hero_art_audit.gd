extends SceneTree
## Visual-only final four designs must not change the player's combat rules.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    var hero:CharacterBody2D=stage.player
    hero.set_physics_process(false)
    var speeds:Array=hero.SPEEDS.duplicate()
    var jumps:Array=hero.JUMPS.duplicate()
    var damage:Array=hero.DAMAGE.duplicate()
    var reach:Array=hero.REACH.duplicate()
    var recovery:float=hero.SHARED_SUPER_RECOVERY
    var collision:CollisionShape2D=null
    for child in hero.get_children():
        if child is CollisionShape2D:
            collision=child
            break
    assert(collision!=null)
    var shape:Shape2D=collision.shape
    for form in range(12,16):
        hero._form=form
        hero.form_name=hero.FORMS[form]
        hero._visual_clock=float(form)*.6
        hero._morph_time=0
        hero.queue_redraw()
        await process_frame
        assert(hero.form_name==hero.FORMS[form])
        assert(collision.shape==shape)
        print("FINAL HERO %s RENDER STATE AND HITBOX: PASS"%hero.form_name.to_upper())
    assert(hero.SPEEDS==speeds and hero.JUMPS==jumps)
    assert(hero.DAMAGE==damage and hero.REACH==reach)
    print("ALL SIXTEEN HERO MOVEMENT AND COMBAT ARRAYS UNCHANGED: PASS")
    assert(hero.SHARED_SUPER_RECOVERY==recovery)
    print("SHARED SUPER RECOVERY UNCHANGED: PASS")
    quit(0)
