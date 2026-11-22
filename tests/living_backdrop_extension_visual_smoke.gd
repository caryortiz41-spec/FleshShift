extends SceneTree
## Actual GPU capture of the original painting transition and late-world anatomy.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var scene:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(scene)
    current_scene=scene
    await process_frame
    scene.set_process(false)
    scene.player.set_physics_process(false)
    scene.scenery.set_process(false)
    var camera:Camera2D=null
    for node in scene.player.get_children():
        if node is Camera2D:camera=node
    assert(camera!=null)
    camera.position_smoothing_enabled=false
    camera.make_current()
    var folder:String="res://qa/screenshots/living_world_extension"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
    for sample in [
        {"label":"painted_transition","x":2920.0,"t":.5},
        {"label":"extended_membranes","x":3500.0,"t":.7},
        {"label":"boss_approach","x":4070.0,"t":1.4},
        {"label":"boss_approach_breath","x":4070.0,"t":3.0}
    ]:
        scene.player.global_position=Vector2(float(sample["x"]),490)
        scene.scenery._t=float(sample["t"])
        scene.scenery._beat_clock=float(sample["t"])*1.2
        scene.scenery.queue_redraw()
        camera.reset_smoothing()
        for frame in range(3):await process_frame
        var shot:Image=root.get_viewport().get_texture().get_image()
        assert(shot!=null and shot.get_width()>=640)
        var path:String=folder+"/"+String(sample["label"])+".png"
        assert(shot.save_png(ProjectSettings.globalize_path(path))==OK)
        print("LIVING BACKDROP %s GPU RENDER: PASS" % String(sample["label"]).to_upper())
    quit(0)
