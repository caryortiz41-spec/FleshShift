extends SceneTree
## Actual GPU frames of ledge art in the bottom, middle, and upper ascent.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://ocean.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    stage.ocean_world.set_process(false)
    stage.ocean_world.monster_wait=99
    stage.ocean_world.monster_active=false
    stage.camera.position_smoothing_enabled=false
    stage.camera.make_current()
    var folder:String="res://qa/screenshots/ocean_ruined_ledges"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
    for sample in [
        {"label":"seabed_ledge","y":260.0},
        {"label":"midwater_ledge","y":-1260.0},
        {"label":"upper_ascent_ledge","y":-3000.0}
    ]:
        stage.player.global_position=Vector2(630,float(sample["y"]))
        stage.camera.reset_smoothing()
        for frame in range(4):await process_frame
        var screenshot:Image=root.get_viewport().get_texture().get_image()
        assert(screenshot.get_width()>=640)
        assert(screenshot.save_png(ProjectSettings.globalize_path(folder+"/"+String(sample["label"])+".png"))==OK)
        print("OCEAN RUINED LEDGE GPU %s: PASS" % String(sample["label"]).to_upper())
    quit(0)
