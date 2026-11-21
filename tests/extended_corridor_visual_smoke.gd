extends SceneTree
## Real renderer smoke test of newly extended biome sections (not headless).
const STAGES=["main","toybox","spore","gravity","library","clockwork","mirror","sugar","graveyard","forge","void"]
const BASE=[2880,2700,3400,3500,3560,3700,3750,3750,3900,3900,3900]
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var output_dir:String="res://qa/screenshots/expanded"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output_dir))
    for i in range(STAGES.size()):
        var name:String=STAGES[i]
        var stage:Node2D=(load("res://"+name+".tscn") as PackedScene).instantiate()
        root.add_child(stage)
        current_scene=stage
        await process_frame
        stage.set_process(false)
        stage.player.set_physics_process(false)
        var camera:Camera2D=null
        for node in stage.player.get_children():
            if node is Camera2D:
                camera=node
        assert(camera!=null)
        camera.position_smoothing_enabled=false
        camera.limit_left=-10000
        camera.limit_right=10000
        stage.player.global_position=Vector2(BASE[i]+880,490)
        camera.make_current()
        for t in range(3):await process_frame
        var screenshot:Image=root.get_viewport().get_texture().get_image()
        assert(screenshot!=null and screenshot.get_width()>100)
        var filename:String=ProjectSettings.globalize_path("%s/%s.png" % [output_dir,name])
        assert(screenshot.save_png(filename)==OK)
        var colors:Dictionary={}
        for y in range(100,screenshot.get_height()-60,40):
            for x in range(120,screenshot.get_width()-80,50):
                colors[screenshot.get_pixel(x,y).to_rgba32()]=true
        assert(colors.size()>15)
        print("EXTENDED %s: %d sampled colors, SCREENSHOT SAVED: PASS" % [name.to_upper(),colors.size()])
        current_scene=null
        stage.queue_free()
        await process_frame
    quit(0)
