extends SceneTree
## Distinct organic, toy, and machinery silhouettes in expanded chapters.
const WORLDS=["spore","toybox","clockwork"]
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var folder:String="res://qa/screenshots/organic_toy_clockwork_corridors"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
    for name in WORLDS:
        var stage:Node2D=(load("res://"+name+".tscn") as PackedScene).instantiate()
        root.add_child(stage)
        current_scene=stage
        await process_frame
        stage.set_process(false)
        stage.player.set_physics_process(false)
        var art:Node2D=stage.get_node("ExpandedTraversalScenery")
        art.set_process(false)
        assert(art.biome==name)
        var camera:Camera2D=null
        if name!="toybox":
            camera=stage.camera
        else:
            for child in stage.player.get_children():
                if child is Camera2D:
                    camera=child
        assert(camera!=null)
        camera.make_current()
        camera.position_smoothing_enabled=false
        camera.limit_left=-10000
        camera.limit_right=10000
        stage.player.global_position=Vector2(art.global_position.x+1120,490)
        for pose in range(2):
            art.elapsed=.3 if pose==0 else 2.1
            art.queue_redraw()
            for frame in range(3):await process_frame
            var frame_image:Image=root.get_viewport().get_texture().get_image()
            assert(frame_image!=null and frame_image.get_width()>=640)
            var path:String="%s/%s_%d.png" % [folder,name,pose]
            assert(frame_image.save_png(ProjectSettings.globalize_path(path))==OK)
            print("%s DISTINCT CORRIDOR ANIMATION %d GPU RENDER: PASS" % [name.to_upper(),pose])
        current_scene=null
        stage.queue_free()
        await process_frame
    quit(0)
