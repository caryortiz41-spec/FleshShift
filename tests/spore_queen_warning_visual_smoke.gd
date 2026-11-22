extends SceneTree
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://spore.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var queen:Node2D=stage.queen
    queen.set_process(false)
    queen.visible=true
    queen.active=true
    queen.entrance_playing=false
    queen.entrance_complete=true
    queen.global_position=Vector2(2930,481)
    stage.player.global_position=Vector2(2830,481)
    var cam:Camera2D=stage.camera
    cam.make_current()
    cam.position_smoothing_enabled=false
    cam.limit_left=-10000
    cam.limit_right=10000
    var folder:String="res://qa/screenshots/spore_queen"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
    for kind in range(3):
        queen.warning=.48 if kind!=2 else 0
        queen.pattern=kind
        queen.phase=2 if kind==2 else 1
        queen.ceiling_mode=(kind==2)
        queen.drop_warning=.55 if kind==2 else 0
        queen.drop_mark_x=queen.global_position.x
        if kind==2:
            queen.position.y=queen.CEILING_Y
            queen.rotation=PI
        else:
            queen.position.y=queen.FLOOR_Y
            queen.rotation=0
        queen.queue_redraw()
        for frame in range(3):await process_frame
        var img:Image=root.get_viewport().get_texture().get_image()
        assert(img!=null and img.get_width()>300)
        assert(img.save_png(ProjectSettings.globalize_path("%s/pattern_%d.png" % [folder,kind]))==OK)
        print("SPORE QUEEN WARNING %d GPU RENDER: PASS" % kind)
    quit(0)
