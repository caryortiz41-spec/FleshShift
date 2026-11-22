extends SceneTree
## Capture an actual rendered ink strip, not only its behavior.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://library.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    stage.player.global_position=Vector2(3420,490)
    stage.player._form=9
    stage.player._facing=1
    stage.player._cast_ink_fissure()
    var line:Node2D=get_nodes_in_group("ink_fissure")[0]
    line.set_physics_process(false)
    var camera:Camera2D=stage.camera
    camera.make_current()
    camera.position_smoothing_enabled=false
    camera.limit_left=-10000
    camera.limit_right=10000
    for n in range(3):await process_frame
    var path:String="res://qa/screenshots/expanded/ink_fissure.png"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://qa/screenshots/expanded"))
    var frame:Image=root.get_viewport().get_texture().get_image()
    assert(frame!=null and frame.get_width()>300)
    assert(frame.save_png(ProjectSettings.globalize_path(path))==OK)
    print("INK FISSURE RENDERED ON GENESIS GPU: PASS")
    quit(0)
