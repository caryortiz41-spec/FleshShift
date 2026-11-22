extends SceneTree
## Actual Godot renderer smoke test for Spore Titan's flying pod and cloud.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://spore.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    stage.player.global_position=Vector2(3200,490)
    stage.player._form=7
    stage.player._facing=1
    stage.player._throw_spore_pod()
    var pod:Node2D=get_nodes_in_group("spore_pod")[0]
    pod.set_physics_process(false)
    var camera:Camera2D=stage.camera
    camera.position_smoothing_enabled=false
    camera.limit_left=-10000
    camera.limit_right=10000
    camera.make_current()
    for n in range(3):await process_frame
    var output:String="res://qa/screenshots/expanded"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output))
    var flying:Image=root.get_viewport().get_texture().get_image()
    assert(flying!=null and flying.get_width()>300)
    assert(flying.save_png(ProjectSettings.globalize_path(output+"/spore_pod.png"))==OK)
    pod._burst()
    for n in range(3):await process_frame
    var cloud:Image=root.get_viewport().get_texture().get_image()
    assert(cloud!=null and cloud.get_width()>300)
    assert(cloud.save_png(ProjectSettings.globalize_path(output+"/spore_cloud.png"))==OK)
    print("SPORE POD AND LINGERING CLOUD RENDERED: PASS")
    quit(0)
