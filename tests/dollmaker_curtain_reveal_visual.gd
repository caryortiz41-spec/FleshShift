extends SceneTree
## Actual GPU frames of the haunted marionette theatre and boss descent.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://toybox.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    stage.player.global_position=Vector2(3745,480)
    var boss:CharacterBody2D=stage.dollmaker
    if not is_instance_valid(boss):
        stage._spawn_dollmaker()
        boss=stage.dollmaker
    boss.set_physics_process(false)
    boss.begin_entrance()
    var curtain:Node2D=stage.get_node("DollmakerCurtainReveal")
    curtain.set_process(false)
    var camera:Camera2D=null
    for child in stage.player.get_children():
        if child is Camera2D:camera=child
    assert(camera!=null)
    camera.make_current()
    camera.position_smoothing_enabled=false
    camera.limit_left=-10000
    camera.limit_right=10000
    var dir:String="res://qa/screenshots/dollmaker_curtain_reveal"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
    for sample in [
        {"name":"curtains_open","time":.7},
        {"name":"strings_descend","time":1.75},
        {"name":"porcelain_unfurl","time":2.8},
        {"name":"final_reveal","time":3.45}
    ]:
        boss._advance_entrance(float(sample["time"])-boss.entrance_elapsed)
        curtain._process(0)
        boss.queue_redraw()
        curtain.queue_redraw()
        camera.reset_smoothing()
        for frame in range(3):await process_frame
        var shot:Image=root.get_viewport().get_texture().get_image()
        assert(shot.get_width()>=640)
        assert(shot.save_png(ProjectSettings.globalize_path(dir+"/"+String(sample["name"])+".png"))==OK)
        print("DOLLMAKER CINEMATIC %s GPU: PASS" % String(sample["name"]).to_upper())
    quit(0)
