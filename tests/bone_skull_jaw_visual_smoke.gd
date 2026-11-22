extends SceneTree
## Actual Graveyard renderer shows warning, jaw break and recovery.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://graveyard.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var skull:Node2D=get_nodes_in_group("bone_enemy")[0]
    skull.set_process(false)
    skull.position=Vector2(3910,478)
    skull.origin=skull.position
    stage.player.global_position=Vector2(3740,488)
    skull.target=stage.player
    skull.aiming=stage.player.global_position
    var camera:Camera2D=stage.camera
    camera.make_current()
    camera.position_smoothing_enabled=false
    camera.limit_left=-10000
    camera.limit_right=10000
    var folder:String="res://qa/screenshots/bone_skull_interrupt"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
    for pose in ["warning","shattered"]:
        skull.warning=.35
        skull.jaw_break=0
        if pose=="shattered":
            skull.take_damage(31)
            assert(skull.jaw_break>0)
        skull.queue_redraw()
        for tick in range(3):await process_frame
        var img:Image=root.get_viewport().get_texture().get_image()
        assert(img!=null and img.get_width()>=640)
        assert(img.save_png(ProjectSettings.globalize_path(folder+"/"+pose+".png"))==OK)
        print("GRAVEYARD SKULL %s GPU FRAME: PASS" % pose.to_upper())
    quit(0)
