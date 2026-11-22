extends SceneTree
## GPU smoke: exact pit edges in two differently configured expanded stages.
const CASES=[
    {"scene":"spore","gap":0,"name":"spore"},
    {"scene":"forge","gap":1,"name":"forge"}
]
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var folder:String="res://qa/screenshots/expanded_pit_rims"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
    for c in CASES:
        var stage:Node2D=(load("res://"+c["scene"]+".tscn") as PackedScene).instantiate()
        root.add_child(stage)
        current_scene=stage
        await process_frame
        stage.set_process(false)
        stage.player.set_physics_process(false)
        var art:Node2D=stage.get_node("ExpandedTraversalScenery")
        art.set_process(false)
        var index:int=c["gap"]
        var midpoint:float=art.global_position.x+float(art.gap_lefts[index])+float(art.gap_widths[index])*.5
        var cam:Camera2D=stage.camera
        cam.make_current()
        cam.position_smoothing_enabled=false
        cam.limit_left=-10000
        cam.limit_right=10000
        stage.player.global_position=Vector2(midpoint-190.0,490)
        for state in range(2):
            art.elapsed=.2 if state==0 else 1.9
            art.queue_redraw()
            for frame in range(3):await process_frame
            var img:Image=root.get_viewport().get_texture().get_image()
            assert(img!=null and img.get_width()>=640)
            var path:String="%s/%s_pit_%d.png" % [folder,c["name"],state]
            assert(img.save_png(ProjectSettings.globalize_path(path))==OK)
            print("%s PIT RIM POSE %d GPU RENDER: PASS" % [String(c["name"]).to_upper(),state])
        current_scene=null
        stage.queue_free()
        await process_frame
    quit(0)
