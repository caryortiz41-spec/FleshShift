extends SceneTree
## Skywhale warning screenshots from Ocean vertical boss arena.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://ocean.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var whale:Node2D=stage.skywhale
    whale.set_process(false)
    whale.state="fight"
    whale.combat_enabled=true
    whale._breach_scale=1.0
    whale._breach_alpha=1.0
    whale.phase=2
    stage.player.global_position=whale.CENTER+Vector2(-220,70)
    var camera:Camera2D=null
    for child in stage.player.get_children():
        if child is Camera2D:camera=child
    assert(camera!=null)
    camera.make_current()
    camera.position_smoothing_enabled=false
    camera.limit_left=-10000
    camera.limit_right=10000
    camera.limit_top=-10000
    camera.limit_bottom=10000
    var folder:String="res://qa/screenshots/skywhale_warnings"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
    for kind in range(2):
        whale._attack_type=kind
        whale._windup=.40
        whale.queue_redraw()
        for frame in range(3):await process_frame
        var shot:Image=root.get_viewport().get_texture().get_image()
        assert(shot!=null and shot.get_width()>300)
        assert(shot.save_png(ProjectSettings.globalize_path("%s/attack_%d.png" % [folder,kind]))==OK)
        print("SKYWHALE ATTACK %d GPU WARNING: PASS" % kind)
    quit(0)
