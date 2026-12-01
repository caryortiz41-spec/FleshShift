extends SceneTree
## Real GPU captures at Toybox painted-to-expanded world join and final gate.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://toybox.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var scenery:Node2D=stage.get_node_or_null("ToyboxScenery")
    if scenery==null:
        for child in stage.get_children():
            if child.get_script()==preload("res://toybox_scenery.gd"):
                scenery=child
                break
    assert(scenery!=null)
    scenery.set_process(false)
    var camera:Camera2D=null
    for child in stage.get_children():
        if child is Camera2D:camera=child
    for child in stage.player.get_children():
        if child is Camera2D:camera=child
    assert(camera!=null)
    camera.make_current()
    camera.position_smoothing_enabled=false
    camera.limit_left=-10000
    camera.limit_right=10000
    var folder:String="res://qa/screenshots/toybox_composition"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
    for sample in [
        {"label":"painted_opening","x":950.0},
        {"label":"painted_transition","x":2725.0},
        {"label":"haunted_corridor","x":3430.0},
        {"label":"final_gate","x":4030.0}
    ]:
        stage.player.global_position=Vector2(float(sample["x"]),490)
        scenery.clock=1.25
        scenery.ghost_train_active=false
        scenery.queue_redraw()
        camera.reset_smoothing()
        for i in range(3):await process_frame
        var screenshot:Image=root.get_viewport().get_texture().get_image()
        assert(screenshot!=null and screenshot.get_width()>=640)
        assert(screenshot.save_png(ProjectSettings.globalize_path(folder+"/"+String(sample["label"])+".png"))==OK)
        print("TOYBOX GPU REVIEW %s: PASS" % String(sample["label"]).to_upper())
    quit(0)
