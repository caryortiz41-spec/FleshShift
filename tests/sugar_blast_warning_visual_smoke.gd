extends SceneTree
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://sugar.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var candies:Array=get_nodes_in_group("sugar_enemy")
    assert(not candies.is_empty())
    var bomb:Node2D=candies[0]
    bomb.set_process(false)
    bomb.global_position=Vector2(3000,485)
    stage.player.global_position=Vector2(2800,485)
    var cam:Camera2D=stage.camera
    cam.make_current()
    cam.position_smoothing_enabled=false
    cam.limit_left=-10000
    cam.limit_right=10000
    var folder:String="res://qa/screenshots/sugar_blast_warning"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
    for pose in [0,1]:
        bomb.triggered=true
        bomb.warning=.72 if pose==0 else .16
        bomb.queue_redraw()
        for frame in range(3):await process_frame
        var shot:Image=root.get_viewport().get_texture().get_image()
        assert(shot!=null and shot.get_width()>300)
        assert(shot.save_png(ProjectSettings.globalize_path("%s/charge_%d.png" % [folder,pose]))==OK)
        print("GUMDROP FULL BLAST WARNING POSE %d GPU RENDER: PASS" % pose)
    quit(0)
