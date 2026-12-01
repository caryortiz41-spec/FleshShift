extends SceneTree
## Four GPU frames of the World I cinematic reveal.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    stage.player.global_position=Vector2(4070,490)
    var bosses:Array=get_nodes_in_group("boss")
    if bosses.is_empty():
        stage._spawn_boss(Vector2(4225,467))
        bosses=get_nodes_in_group("boss")
    var boss:CharacterBody2D=bosses[0]
    boss.set_physics_process(false)
    boss.begin_entrance()
    var fx:Node2D=stage.get_node("HeartRegentAwakening")
    fx.set_process(false)
    var camera:Camera2D=null
    for child in stage.player.get_children():
        if child is Camera2D:camera=child
    assert(camera!=null)
    camera.position_smoothing_enabled=false
    camera.make_current()
    var folder:String="res://qa/screenshots/heart_regent_awakening"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
    for sample in [
        {"label":"first_rupture","time":.65},
        {"label":"unfurling","time":1.55},
        {"label":"rising","time":2.55},
        {"label":"reveal","time":3.15}
    ]:
        boss._advance_entrance(float(sample["time"])-boss.entrance_elapsed)
        fx._process(.03)
        boss.queue_redraw()
        fx.queue_redraw()
        camera.reset_smoothing()
        for frame in range(3):await process_frame
        var shot:Image=root.get_viewport().get_texture().get_image()
        assert(shot!=null and shot.get_width()>=640)
        var path:String=folder+"/"+String(sample["label"])+".png"
        assert(shot.save_png(ProjectSettings.globalize_path(path))==OK)
        print("HEART REGENT AWAKENING %s GPU FRAME: PASS" % String(sample["label"]).to_upper())
    quit(0)
