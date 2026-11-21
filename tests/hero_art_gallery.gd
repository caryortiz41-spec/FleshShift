extends SceneTree
## Render all sixteen redesigned playable forms on the in-game backdrop.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://qa/screenshots"))
    var level:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(level)
    current_scene=level
    await process_frame
    level.set_process(false)
    var hero:CharacterBody2D=level.player
    hero.set_physics_process(false)
    hero.global_position=Vector2(590,500)
    var cam:Camera2D=null
    for child in hero.get_children():
        if child is Camera2D:
            cam=child
            break
    assert(cam!=null)
    cam.position_smoothing_enabled=false
    cam.zoom=Vector2(3.2,3.2)
    cam.position=Vector2(0,-23)
    for form in range(16):
        hero._form=form
        if form==4:hero.parasite_stage=3
        hero.form_name=hero.FORMS[form]
        hero._morph_time=0
        hero._morph_burst_remaining=0
        hero._ready_super_pulse=0
        hero._ready_super_was_available=false
        hero._hurt_time=0
        hero._visual_clock=1.4
        hero._meters[form]=0.0
        hero.charge=0.0
        hero.velocity=Vector2.ZERO
        hero.queue_redraw()
        for frame in range(4):await process_frame
        var screenshot:Image=root.get_viewport().get_texture().get_image()
        var result:Error=screenshot.save_png(ProjectSettings.globalize_path(
            "res://qa/screenshots/hero_%02d.png"%form))
        assert(result==OK)
        print("HERO %s RENDER: PASS"%hero.form_name.to_upper())
    quit(0)
