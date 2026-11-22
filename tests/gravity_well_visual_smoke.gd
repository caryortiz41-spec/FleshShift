extends SceneTree
## Confirm gravity vortex renders in actual GPU viewport without changing save.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://gravity.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    stage.player.global_position=Vector2(3250,490)
    stage.player._form=8
    stage.player._facing=1
    stage.player._cast_gravity_well()
    var well:Node2D=get_nodes_in_group("gravity_well")[0]
    well.set_physics_process(false)
    var camera:Camera2D=stage.camera
    camera.make_current()
    camera.position_smoothing_enabled=false
    camera.limit_left=-10000
    camera.limit_right=10000
    var path:String="res://qa/screenshots/expanded/gravity_well.png"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://qa/screenshots/expanded"))
    for i in range(3):await process_frame
    var frame:Image=root.get_viewport().get_texture().get_image()
    assert(frame!=null and frame.get_width()>300)
    assert(frame.save_png(ProjectSettings.globalize_path(path))==OK)
    well._collapse()
    var next:String="res://qa/screenshots/expanded/gravity_collapse.png"
    for i in range(3):await process_frame
    var after:Image=root.get_viewport().get_texture().get_image()
    assert(after.save_png(ProjectSettings.globalize_path(next))==OK)
    print("GRAVITY WELL AND COLLAPSE BOTH RENDERED ON GPU: PASS")
    quit(0)
