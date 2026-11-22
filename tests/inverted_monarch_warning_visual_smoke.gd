extends SceneTree
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://gravity.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var boss:Node2D=stage.monarch
    boss.set_process(false)
    boss.visible=true
    boss.active=true
    boss.entrance_playing=false
    boss.entrance_complete=true
    boss.phase=2
    boss.global_position=Vector2(3800,480)
    stage.player.global_position=Vector2(3650,480)
    var cam:Camera2D=stage.camera
    cam.make_current()
    cam.position_smoothing_enabled=false
    cam.limit_left=-10000
    cam.limit_right=10000
    var folder:String="res://qa/screenshots/inverted_monarch"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
    for kind in [0,1]:
        boss.pattern=kind
        boss.warning=.4
        boss.queue_redraw()
        for frame in range(3):await process_frame
        var img:Image=root.get_viewport().get_texture().get_image()
        assert(img!=null and img.get_width()>300)
        assert(img.save_png(ProjectSettings.globalize_path("%s/pattern_%d.png" % [folder,kind]))==OK)
        print("INVERTED MONARCH WARNING %d GPU RENDER: PASS" % kind)
    quit(0)
