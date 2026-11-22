extends SceneTree
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://sugar.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var chef:Node2D=stage.confectioner
    chef.set_process(false)
    chef.active=true
    chef.entrance_playing=false
    chef.entrance_complete=true
    chef.visible=true
    chef.phase=2
    chef.global_position=Vector2(4900,475)
    stage.player.global_position=Vector2(4700,490)
    var camera:Camera2D=stage.camera
    camera.make_current()
    camera.position_smoothing_enabled=false
    camera.limit_left=-10000
    camera.limit_right=10000
    var folder:String="res://qa/screenshots/confectioner"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
    for pattern in range(3):
        chef.pattern=pattern
        chef.warning=.34
        chef.marked=chef.global_position+Vector2(-100,0)
        chef.queue_redraw()
        for tick in range(3):await process_frame
        var shot:Image=root.get_viewport().get_texture().get_image()
        assert(shot!=null and shot.get_width()>300)
        assert(shot.save_png(ProjectSettings.globalize_path("%s/pattern_%d.png" % [folder,pattern]))==OK)
        print("CONFECTIONER PATTERN %d GPU WARNING: PASS" % pattern)
    quit(0)
