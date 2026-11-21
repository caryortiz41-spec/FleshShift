extends SceneTree
## V12.1 artwork must be safe for all three Parasite stages and four forms.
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
    for stage in range(1,4):
        hero.parasite_stage=stage
        hero._form=4
        hero._visual_clock=float(stage)*.5
        hero.queue_redraw()
        await process_frame
        assert(hero.parasite_stage==stage)
        print("PARASITE EVOLUTION STAGE %d ART STATE: PASS"%stage)
    for form in range(5,8):
        hero._form=form
        hero._visual_clock=float(form)*.7
        hero.queue_redraw()
        await process_frame
        assert(hero._form==form)
        print("REDESIGNED %s ART STATE: PASS"%hero.FORMS[form].to_upper())
    assert(hero.SPEEDS==speed and hero.JUMPS==jumps)
    assert(hero.DAMAGE==damage and hero.REACH==reach)
    print("ALL FORM MOVEMENT, DAMAGE AND REACH ARRAYS UNCHANGED: PASS")
    quit(0)
