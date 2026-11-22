extends SceneTree
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://sugar.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var boss:Node2D=stage.confectioner
    boss.set_process(false)
    boss.active=true
    boss.visible=true
    boss.entrance_complete=true
    boss.phase=2
    boss.global_position=Vector2(4900,475)
    stage.player.global_position=Vector2(4700,490)
    var camera:Camera2D=stage.camera
    camera.make_current()
    camera.position_smoothing_enabled=false
    camera.limit_left=-10000
    camera.limit_right=10000
    boss.warning=.48
    boss.take_damage(72)
    assert(boss.shell_crack_time>0)
    for frame in range(3):await process_frame
    var image:Image=root.get_viewport().get_texture().get_image()
    assert(image!=null and image.get_width()>300)
    var path:String="res://qa/screenshots/confectioner/shell_crack.png"
    assert(image.save_png(ProjectSettings.globalize_path(path))==OK)
    print("CONFECTIONER SHELL CRACK GPU FRAME: PASS")
    quit(0)
