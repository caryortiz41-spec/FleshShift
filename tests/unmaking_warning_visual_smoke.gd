extends SceneTree
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://void.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var boss:Node2D=stage.unmaking
    boss.set_process(false)
    boss.visible=true
    boss.active=true
    boss.entrance_playing=false
    boss.entrance_complete=true
    boss.phase=2
    boss.regeneration_used=true
    boss.global_position=Vector2(3410,485)
    stage.player.global_position=Vector2(3190,485)
    var camera:Camera2D=stage.camera
    camera.make_current()
    camera.position_smoothing_enabled=false
    camera.limit_left=-10000
    camera.limit_right=10000
    var folder:String="res://qa/screenshots/unmaking"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
    for kind in range(3):
        boss.pattern=kind
        boss.warning=.37
        boss.marked=boss.global_position+Vector2(-130,0)
        boss.queue_redraw()
        for frame in range(3):await process_frame
        var frame_image:Image=root.get_viewport().get_texture().get_image()
        assert(frame_image!=null and frame_image.get_width()>300)
        assert(frame_image.save_png(ProjectSettings.globalize_path("%s/pattern_%d.png" % [folder,kind]))==OK)
        print("UNMAKING PATTERN %d GPU WARNING: PASS" % kind)
    quit(0)
