extends SceneTree
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://graveyard.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var boss:Node2D=stage.bone_cathedral
    boss.set_process(false)
    boss.visible=true
    boss.active=true
    boss.entrance_playing=false
    boss.entrance_complete=true
    boss.phase=2
    boss.global_position=Vector2(4900,490)
    stage.player.global_position=Vector2(4730,490)
    var camera:Camera2D=stage.camera
    camera.make_current()
    camera.position_smoothing_enabled=false
    camera.limit_left=-10000
    camera.limit_right=10000
    var folder:String="res://qa/screenshots/bone_cathedral"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
    for kind in range(3):
        boss.pattern=kind
        boss.warning=.4
        boss.marked=boss.global_position+Vector2(-110,0)
        boss.queue_redraw()
        for frame in range(3):await process_frame
        var img:Image=root.get_viewport().get_texture().get_image()
        assert(img!=null and img.get_width()>300)
        assert(img.save_png(ProjectSettings.globalize_path("%s/pattern_%d.png" % [folder,kind]))==OK)
        print("BONE CATHEDRAL PATTERN %d GPU WARNING: PASS" % kind)
    quit(0)
