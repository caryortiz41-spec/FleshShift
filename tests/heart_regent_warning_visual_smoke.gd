extends SceneTree
## GPU snapshots of the Heart Regent's different warning rings.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var bosses:Array=get_nodes_in_group("boss")
    if bosses.is_empty():
        stage._spawn_boss(Vector2(2725,467))
        bosses=get_nodes_in_group("boss")
    assert(not bosses.is_empty())
    var boss:CharacterBody2D=bosses[0]
    boss.set_physics_process(false)
    boss.visible=true
    boss.entrance_complete=true
    boss.entrance_playing=false
    boss.encounter_active=true
    boss.phase=2
    boss.global_position=Vector2(2725,467)
    stage.player.global_position=Vector2(2575,467)
    var camera:Camera2D=null
    for child in stage.player.get_children():
        if child is Camera2D:
            camera=child
    assert(camera!=null)
    camera.make_current()
    camera.position_smoothing_enabled=false
    camera.limit_left=-10000
    camera.limit_right=10000
    var folder:String="res://qa/screenshots/heart_regent"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
    for pose in ["rib_slam","heart_pulse"]:
        boss._windup=.35 if pose=="rib_slam" else 0.0
        boss._pulse_warning=.50 if pose=="heart_pulse" else 0.0
        boss.queue_redraw()
        for frame in range(3):await process_frame
        var shot:Image=root.get_viewport().get_texture().get_image()
        assert(shot!=null and shot.get_width()>300)
        assert(shot.save_png(ProjectSettings.globalize_path(folder+"/"+pose+".png"))==OK)
        print("HEART REGENT %s GPU RENDER: PASS" % pose.to_upper())
    quit(0)
