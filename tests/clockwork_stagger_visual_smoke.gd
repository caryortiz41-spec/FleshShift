extends SceneTree
## GPU smoke captures alert and heavy-hit misfire animation for both clockwork types.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://clockwork.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var subject:Node2D=null
    for foe in get_nodes_in_group("clockwork_enemy"):
        if not foe.numeral_enemy:
            subject=foe
            break
    assert(subject!=null)
    subject.set_process(false)
    subject.global_position=Vector2(3700,490)
    subject.center=subject.position
    stage.player.global_position=Vector2(3575,490)
    var camera:Camera2D=stage.camera
    camera.make_current()
    camera.position_smoothing_enabled=false
    camera.limit_left=-10000
    camera.limit_right=10000
    var folder:String="res://qa/screenshots/clockwork_stagger"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
    for pose in ["warning","misfire"]:
        subject.warning=.48
        subject.misfire_sparks=0
        if pose=="misfire":subject.take_damage(34)
        for i in range(3):await process_frame
        var shot:Image=root.get_viewport().get_texture().get_image()
        assert(shot!=null and shot.get_width()>300)
        assert(shot.save_png(ProjectSettings.globalize_path(folder+"/"+pose+".png"))==OK)
        print("CLOCKWORK %s GPU RENDER: PASS" % pose.to_upper())
    quit(0)
