extends SceneTree
## Three phase-two First Smith attacks rendered in the actual Underforge.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://forge.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var boss:Node2D=stage.first_smith
    boss.set_process(false)
    boss.active=true
    boss.entrance_complete=true
    boss.entrance_playing=false
    boss.visible=true
    boss.phase=2
    boss.phase_transition_locked=false
    boss.global_position=Vector2(5250,1280)
    stage.player.global_position=Vector2(5050,1280)
    var camera:Camera2D=stage.camera
    camera.make_current()
    camera.position_smoothing_enabled=false
    camera.limit_left=-10000
    camera.limit_right=10000
    camera.limit_top=-10000
    camera.limit_bottom=10000
    var folder:String="res://qa/screenshots/first_smith"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
    for pattern in range(3):
        boss.pattern=pattern
        boss.warning=.38
        boss.marked=boss.global_position+Vector2(-110,0)
        boss.queue_redraw()
        for frame in range(3):await process_frame
        var shot:Image=root.get_viewport().get_texture().get_image()
        assert(shot!=null and shot.get_width()>300)
        assert(shot.save_png(ProjectSettings.globalize_path("%s/pattern_%d.png" % [folder,pattern]))==OK)
        print("FIRST SMITH PATTERN %d GPU RENDER: PASS" % pattern)
    quit(0)
