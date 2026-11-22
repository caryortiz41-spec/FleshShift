extends SceneTree
## Capture ordinary stance, a warned attack and a broken shield with Godot GPU.
const ARMOR=preload("res://armored_reliquary.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://toybox.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var guard:CharacterBody2D=stage.get_node("IronReliquary1")
    guard.set_physics_process(false)
    guard.global_position=Vector2(3100,490)
    stage.player.global_position=Vector2(3030,490)
    var cam:Camera2D=null
    for child in stage.player.get_children():
        if child is Camera2D:cam=child
    assert(cam!=null)
    cam.limit_left=-10000
    cam.limit_right=10000
    cam.position_smoothing_enabled=false
    cam.make_current()
    var folder:String="res://qa/screenshots/armored_guard"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
    for pose in ["idle","warning","broken"]:
        guard.warning=0.0
        guard.shield_health=guard.SHIELD_HEALTH
        guard.shield_break_time=0
        if pose=="warning":
            guard.warning=.42
        if pose=="broken":
            guard.receive_signature_hit(1,30,1)
        for tick in range(3):await process_frame
        var shot:Image=root.get_viewport().get_texture().get_image()
        assert(shot!=null and shot.get_width()>200)
        assert(shot.save_png(ProjectSettings.globalize_path(folder+"/"+pose+".png"))==OK)
        print("ARMORED GUARD %s RENDER: PASS" % pose.to_upper())
    quit(0)
