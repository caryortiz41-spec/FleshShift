extends SceneTree
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://forge.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var smith:Node2D=stage.first_smith
    smith.set_process(false)
    smith.visible=true
    smith.entrance_complete=true
    smith.entrance_playing=false
    smith.active=true
    smith.phase=2
    smith.global_position=Vector2(5250,1280)
    stage.player.global_position=Vector2(5040,1280)
    var camera:Camera2D=stage.camera
    camera.make_current()
    camera.position_smoothing_enabled=false
    camera.limit_left=-10000
    camera.limit_right=10000
    camera.limit_top=-10000
    camera.limit_bottom=10000
    smith.warning=.40
    smith.hammer_interrupt_lockout=0.0
    smith.take_damage(83.0)
    assert(smith.hammer_recoil_time>0.0)
    for frame in range(3):await process_frame
    var shot:Image=root.get_viewport().get_texture().get_image()
    assert(shot!=null and shot.get_width()>300)
    var folder:String="res://qa/screenshots/first_smith"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
    assert(shot.save_png(ProjectSettings.globalize_path(folder+"/hammer_stagger.png"))==OK)
    print("FIRST SMITH INTERRUPTED HAMMER RECOIL GPU RENDER: PASS")
    quit(0)
