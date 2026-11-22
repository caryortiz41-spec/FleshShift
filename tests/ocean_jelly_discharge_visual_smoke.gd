extends SceneTree
## Capture the upper-Ocean jelly before and after an electric volley.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://ocean.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var jelly:Node2D=null
    for foe in get_nodes_in_group("ocean_enemy"):
        if foe.kind==foe.Type.VOLT_JELLY and foe.global_position.y< -2800:
            jelly=foe
            break
    assert(jelly!=null)
    jelly.set_process(false)
    jelly.global_position=Vector2(740,-3500)
    jelly.center=jelly.position
    jelly._bolt_direction=Vector2.RIGHT
    stage.player.global_position=Vector2(555,-3500)
    var camera:Camera2D=stage.camera
    camera.make_current()
    camera.position_smoothing_enabled=false
    camera.limit_left=-10000
    camera.limit_right=10000
    camera.limit_top=-10000
    camera.limit_bottom=10000
    var folder:String="res://qa/screenshots/volt_jelly_discharge"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
    for pose in ["warning","release"]:
        jelly._spark_warning=.45 if pose=="warning" else 0.0
        jelly.electric_release=0.0
        if pose=="release":jelly._fire_electric_pair()
        jelly.queue_redraw()
        for frame in range(3):await process_frame
        var img:Image=root.get_viewport().get_texture().get_image()
        assert(img!=null and img.get_width()>=640)
        assert(img.save_png(ProjectSettings.globalize_path(folder+"/"+pose+".png"))==OK)
        print("UPPER OCEAN JELLY %s GPU RENDER: PASS" % pose.to_upper())
    quit(0)
