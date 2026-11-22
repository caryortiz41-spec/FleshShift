extends SceneTree
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://clockwork.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var boss:Node2D=stage.clockkeeper
    boss.set_process(false)
    boss.visible=true
    boss.active=true
    boss.entrance_playing=false
    boss.entrance_complete=true
    boss.phase=2
    boss.global_position=Vector2(3900,480)
    stage.player.global_position=Vector2(3730,480)
    var cam:Camera2D=stage.camera
    cam.make_current()
    cam.position_smoothing_enabled=false
    cam.limit_left=-10000
    cam.limit_right=10000
    var folder:String="res://qa/screenshots/clockkeeper"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
    for kind in range(3):
        boss.pattern=kind
        boss.warning_duration=1.05 if kind==2 else .62
        boss.warning=boss.warning_duration*.58
        boss.queue_redraw()
        for frame in range(3):await process_frame
        var img:Image=root.get_viewport().get_texture().get_image()
        assert(img!=null and img.get_width()>300)
        assert(img.save_png(ProjectSettings.globalize_path("%s/pattern_%d.png" % [folder,kind]))==OK)
        print("CLOCKKEEPER PATTERN %d GPU WARNING: PASS" % kind)
    quit(0)
