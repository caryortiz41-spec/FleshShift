extends SceneTree
## Capture spitter charge and impact cough on the actual Spore stage.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://spore.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var foe:CharacterBody2D=null
    for enemy in get_nodes_in_group("spore_enemy"):
        if enemy.kind==1:
            foe=enemy
            break
    assert(foe!=null)
    foe.set_physics_process(false)
    foe.global_position=Vector2(3550,490)
    stage.player.global_position=Vector2(3420,490)
    var cam:Camera2D=stage.camera
    cam.limit_left=-10000
    cam.limit_right=10000
    cam.position_smoothing_enabled=false
    cam.make_current()
    var folder:String="res://qa/screenshots/spore_spitter"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
    for pose in ["windup","cough"]:
        foe.warning=.47
        foe.forced_cough_time=0.0
        if pose=="cough":foe.take_damage(27)
        for frame in range(3):await process_frame
        var shot:Image=root.get_viewport().get_texture().get_image()
        assert(shot!=null and shot.get_width()>300)
        assert(shot.save_png(ProjectSettings.globalize_path(folder+"/"+pose+".png"))==OK)
        print("SPORE SPITTER %s GPU RENDER: PASS" % pose.to_upper())
    quit(0)
