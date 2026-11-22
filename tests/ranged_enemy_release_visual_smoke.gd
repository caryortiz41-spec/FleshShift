extends SceneTree
## Real GPU screenshots of completed shooter volleys and their release recoil.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var folder:String="res://qa/screenshots/ranged_release"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
    for kind in ["clockwork","library"]:
        var stage:Node2D=(load("res://"+kind+".tscn") as PackedScene).instantiate()
        root.add_child(stage)
        current_scene=stage
        await process_frame
        stage.set_process(false)
        stage.player.set_physics_process(false)
        var foes:Array=get_nodes_in_group(kind+"_enemy")
        assert(not foes.is_empty())
        var enemy:Node2D=foes[0]
        enemy.set_process(false)
        enemy.global_position=Vector2(4320,485)
        enemy.center=enemy.position
        stage.player.global_position=Vector2(4150,485)
        enemy.aim=Vector2.LEFT
        enemy._fire()
        var camera:Camera2D=stage.camera
        camera.make_current()
        camera.position_smoothing_enabled=false
        camera.limit_left=-10000
        camera.limit_right=10000
        for frame in range(3):await process_frame
        var image:Image=root.get_viewport().get_texture().get_image()
        assert(image!=null and image.get_width()>300)
        assert(image.save_png(ProjectSettings.globalize_path(folder+"/"+kind+".png"))==OK)
        print("%s RELEASE RECOIL GPU RENDER: PASS" % kind.to_upper())
        current_scene=null
        stage.queue_free()
        await process_frame
    quit(0)
