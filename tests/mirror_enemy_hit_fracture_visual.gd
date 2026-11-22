extends SceneTree
## GPU capture of Forge sentry's resting, heavy and crushing hit poses.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://mirror.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var foes:Array=get_nodes_in_group("mirror_enemy")
    assert(not foes.is_empty())
    var sentry:Node2D=foes[0]
    sentry.set_process(false)
    sentry.global_position=Vector2(4100,455)
    sentry.center=sentry.position
    sentry.health=220
    sentry.max_health=220
    sentry.warning=.7
    sentry.mirror_aim=Vector2(4500,450)
    stage.player.global_position=Vector2(3900,490)
    var cam:Camera2D=stage.camera
    cam.make_current()
    cam.position_smoothing_enabled=false
    cam.limit_left=-10000
    cam.limit_right=10000
    var folder:String="res://qa/screenshots/mirror_hit_fracture"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
    for pose in ["idle","heavy","crushing"]:
        sentry.hit_shatter_time=0
        sentry.flash=0
        sentry.warning=0
        if pose!="idle":
            sentry.take_damage(36 if pose=="heavy" else 72)
        sentry.warning=.7
        sentry.queue_redraw()
        cam.reset_smoothing()
        for tick in range(3):await process_frame
        var shot:Image=root.get_viewport().get_texture().get_image()
        assert(shot!=null and shot.get_width()>=640)
        assert(shot.save_png(ProjectSettings.globalize_path(folder+"/"+pose+".png"))==OK)
        print("MIRROR %s HIT POSE GPU RENDER: PASS" % pose.to_upper())
    quit(0)
