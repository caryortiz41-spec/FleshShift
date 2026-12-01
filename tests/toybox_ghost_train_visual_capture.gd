extends SceneTree
## GPU capture of train in each established height lane.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://toybox.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var art:Node2D=null
    for child in stage.get_children():
        if child.get_script()==preload("res://toybox_scenery.gd"):
            art=child
            break
    assert(art!=null)
    art.set_process(false)
    var camera:Camera2D=null
    for child in stage.get_children():
        if child is Camera2D:camera=child
    if camera==null:
        for child in stage.player.get_children():
            if child is Camera2D:camera=child
    assert(camera!=null)
    camera.make_current()
    camera.position_smoothing_enabled=false
    camera.limit_left=-10000
    camera.limit_right=10000
    var dir:String="res://qa/screenshots/toybox_ghost_train"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
    stage.player.global_position=Vector2(1250,485)
    for lane in range(3):
        art.ghost_train_active=true
        art.ghost_train_x=1100.0
        art.ghost_train_height=art.GHOST_TRAIN_HEIGHTS[lane]
        art.clock=2.2+lane*.37
        art.queue_redraw()
        camera.reset_smoothing()
        for frame in range(3):await process_frame
        var shot:Image=root.get_viewport().get_texture().get_image()
        assert(shot.get_width()>=640)
        assert(shot.save_png(ProjectSettings.globalize_path(dir+"/lane_%d.png"%lane))==OK)
        print("TOYBOX CURSED TRAIN GPU LANE %d: PASS" % lane)
    quit(0)
