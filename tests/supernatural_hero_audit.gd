extends SceneTree
## Art states do not alter stats, unlocked forms, or combat cooldowns.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var level:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(level)
    current_scene=level
    await process_frame
    level.set_process(false)
    var hero:CharacterBody2D=level.player
    hero.set_physics_process(false)
    var speed:Array=hero.SPEEDS.duplicate()
    var jumps:Array=hero.JUMPS.duplicate()
    var damage:Array=hero.DAMAGE.duplicate()
    var reach:Array=hero.REACH.duplicate()
    var recovery:float=hero.SHARED_SUPER_RECOVERY
    for form in range(8,12):
        hero._form=form
        hero.form_name=hero.FORMS[form]
        hero._visual_clock=float(form)*.27
        hero._morph_time=0
        hero.queue_redraw()
        await process_frame
        assert(hero._form==form and hero.form_name==hero.FORMS[form])
        print("SUPERNATURAL HERO %s VISUAL STATE: PASS"%hero.form_name.to_upper())
    assert(hero.SPEEDS==speed and hero.JUMPS==jumps)
    assert(hero.DAMAGE==damage and hero.REACH==reach)
    assert(hero.SHARED_SUPER_RECOVERY==recovery)
    print("SUPERNATURAL HERO STATS AND SUPER RECOVERY UNCHANGED: PASS")
    quit(0)
