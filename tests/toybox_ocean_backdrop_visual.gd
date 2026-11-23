extends SceneTree
## Render transition, final nursery corridor and bottom of the Ocean route.
const TOY=preload("res://toybox_scenery.gd")
const OCEAN=preload("res://ocean_world.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var camera:=Camera2D.new()
    root.add_child(camera)
    camera.make_current()
    camera.position_smoothing_enabled=false
    var dir:String="res://qa/screenshots/backdrop_continuations"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
    for config in [
        [TOY,"toybox_transition",2750.0,225.0],
        [TOY,"toybox_boss_approach",3890.0,225.0],
        [OCEAN,"ocean_bottom_transition",640.0,-330.0],
        [OCEAN,"ocean_seabed",640.0,300.0]
    ]:
        var world:Node2D=(config[0] as Script).new()
        root.add_child(world)
        world.set_process(false)
        camera.global_position=Vector2(config[2],config[3])
        world.queue_redraw()
        for frame in range(5):await process_frame
        var screenshot:Image=root.get_viewport().get_texture().get_image()
        assert(screenshot.get_width()==1152 and screenshot.get_height()==648)
        var palette:Dictionary={}
        for y in range(64,580,36):
            for x in range(55,1080,42):
                palette[screenshot.get_pixel(x,y).to_rgba32()]=true
        assert(palette.size()>20)
        assert(screenshot.save_png(ProjectSettings.globalize_path(dir+"/"+config[1]+".png"))==OK)
        print("%s GPU ART COVERAGE / %d DISTINCT SAMPLED COLORS: PASS" % [String(config[1]).to_upper(),palette.size()])
        world.queue_free()
        await process_frame
    camera.queue_free()
    await process_frame
    quit(0)
