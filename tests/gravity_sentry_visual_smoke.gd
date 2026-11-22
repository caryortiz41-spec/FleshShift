extends SceneTree
## Capture a sentry charging and having its orbital charge shattered.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://gravity.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var foe:Node2D=get_nodes_in_group("gravity_enemy")[0]
    foe.set_process(false)
    foe.global_position=Vector2(3550,430)
    foe.center=foe.position
    stage.player.global_position=Vector2(3400,490)
    var camera:Camera2D=stage.camera
    camera.limit_left=-10000
    camera.limit_right=10000
    camera.position_smoothing_enabled=false
    camera.make_current()
    var folder:String="res://qa/screenshots/gravity_sentry"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
    for state in ["charging","disrupted"]:
        foe.warning=.52
        foe.orbital_shards=0.0
        foe.disrupt_time=0.0
        if state=="disrupted":foe.take_damage(35.0)
        for frame in range(3):await process_frame
        var shot:Image=root.get_viewport().get_texture().get_image()
        assert(shot!=null and shot.get_width()>300)
        assert(shot.save_png(ProjectSettings.globalize_path(folder+"/"+state+".png"))==OK)
        print("GRAVITY SENTRY %s RENDER: PASS" % state.to_upper())
    quit(0)
