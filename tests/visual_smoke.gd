extends SceneTree
## Capture the actual rendered scene for each of the twelve campaign chapters.
## This script never simulates attacks, edits settings, or intentionally saves.
const WORLDS:=["main","toybox","ocean","spore","gravity","library",
    "clockwork","mirror","sugar","graveyard","forge","void"]
func _initialize()->void:
    call_deferred("_run")
func _run()->void:
    var output_dir:String="res://qa/screenshots"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output_dir))
    for world in WORLDS:
        var stage:Node2D=(load("res://%s.tscn" % world) as PackedScene).instantiate()
        root.add_child(stage)
        current_scene=stage
        for frame in range(5):await process_frame
        var shot:Image=root.get_viewport().get_texture().get_image()
        var result:Error=shot.save_png(ProjectSettings.globalize_path("%s/%s.png" % [output_dir,world]))
        assert(result==OK)
        assert(shot.get_width()==1152 and shot.get_height()==648)
        # Ensure the renderer produced a varied picture, not a blank frame.
        var colors:Dictionary={}
        for y in range(70,shot.get_height()-30,55):
            for x in range(50,shot.get_width()-30,70):
                colors[shot.get_pixel(x,y).to_rgba32()]=true
        assert(colors.size()>=12)
        print("SCREENSHOT %s: %dx%d / %d sampled colors" % [
            world,shot.get_width(),shot.get_height(),colors.size()])
        current_scene=null
        stage.queue_free()
        await process_frame
    quit(0)
