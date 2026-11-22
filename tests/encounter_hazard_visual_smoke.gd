extends SceneTree
## Actual GPU capture of a corridor hazard before and during damage.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://spore.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var hazard:Node2D=stage.get_node("ExtendedHazard1")
    hazard.set_process(false)
    stage.player.global_position=hazard.global_position+Vector2(-175,0)
    var cam:Camera2D=stage.camera
    cam.make_current()
    cam.position_smoothing_enabled=false
    cam.limit_left=-10000
    cam.limit_right=10000
    var folder:String="res://qa/screenshots/encounter_hazards"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
    for pose in ["warning","active"]:
        hazard.state=1 if pose=="warning" else 2
        hazard.timer=hazard.WARN_TIME*.38 if pose=="warning" else hazard.ACTIVE_TIME*.8
        hazard.has_hit=false
        hazard.queue_redraw()
        for i in range(3):await process_frame
        var image:Image=root.get_viewport().get_texture().get_image()
        assert(image!=null and image.get_width()>=640)
        assert(image.save_png(ProjectSettings.globalize_path(folder+"/"+pose+".png"))==OK)
        print("SPORE CORRIDOR HAZARD %s GPU RENDER: PASS" % pose.to_upper())
    quit(0)
