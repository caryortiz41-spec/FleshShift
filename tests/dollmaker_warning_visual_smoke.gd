extends SceneTree
## Capture both Dollmaker warning poses on the Toybox arena.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://toybox.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    if not is_instance_valid(stage.dollmaker):
        stage._spawn_dollmaker()
    var doll:CharacterBody2D=stage.dollmaker
    doll.set_physics_process(false)
    doll.visible=true
    doll.entrance_complete=true
    doll.entrance_playing=false
    doll.encounter_active=true
    doll.phase=2
    doll.global_position=Vector2(2510,464)
    stage.player.global_position=Vector2(2350,464)
    var camera:Camera2D=null
    for child in stage.player.get_children():
        if child is Camera2D:camera=child
    assert(camera!=null)
    camera.make_current()
    camera.position_smoothing_enabled=false
    camera.limit_left=-10000
    camera.limit_right=10000
    var folder:String="res://qa/screenshots/dollmaker_warnings"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
    for kind in range(2):
        doll._attack_kind=kind
        doll._locked_attack_facing=1.0
        doll._warning_timer=.42
        doll.queue_redraw()
        for frame in range(3):await process_frame
        var shot:Image=root.get_viewport().get_texture().get_image()
        assert(shot!=null and shot.get_width()>300)
        assert(shot.save_png(ProjectSettings.globalize_path("%s/attack_%d.png" % [folder,kind]))==OK)
        print("DOLLMAKER WARNING %d GPU RENDER: PASS" % kind)
    quit(0)
