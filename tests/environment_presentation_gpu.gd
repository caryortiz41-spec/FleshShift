extends SceneTree
## Real GPU validation that each chapter's atmospheric layer is visible.
const CASES=[
    ["living_world",0],["toybox_scenery",1],["ocean_world",2],
    ["spore_world",3],["gravity_world",4],["library_world",5],
    ["clockwork_world",6],["mirror_world",7],["sugar_world",8],
    ["graveyard_world",9],["forge_world",10],["void_world",11]
]
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var camera:=Camera2D.new()
    root.add_child(camera)
    camera.make_current()
    camera.position_smoothing_enabled=false
    for item in CASES:
        var world:Node2D=(load("res://%s.gd" % item[0]) as Script).new()
        root.add_child(world)
        world.set_process(false)
        var effect:Node2D=world.get_node("AtmosphericPresentation")
        effect.set_process(false)
        camera.global_position=Vector2(600,-3200 if item[0]=="ocean_world" else 170)
        effect._clock=.3
        effect.visible=false
        var plain:Image=await _frame(world,effect)
        effect.visible=true
        var lit:Image=await _frame(world,effect)
        var delta:int=_difference(plain,lit)
        assert(delta>18)
        effect._clock=8.2
        var shifted:Image=await _frame(world,effect)
        var motion:int=_difference(lit,shifted)
        assert(motion>12)
        # Reviewable snapshots stay on Genesis, out of source control.
        var directory:String="res://qa/screenshots/environment_presentation"
        DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory))
        var destination:String=ProjectSettings.globalize_path("%s/%s.png" % [directory,item[0]])
        assert(lit.save_png(destination)==OK)
        print("%s GPU DEPTH %d PIXELS / ATMOSPHERIC MOTION %d PIXELS: PASS" % [item[0],delta,motion])
        world.queue_free()
        await process_frame
    camera.queue_free()
    await process_frame
    print("ALL 12 WORLD GPU ATMOSPHERE LAYERS: PASS")
    quit(0)
func _frame(world:Node2D,effect:Node2D)->Image:
    world.queue_redraw()
    effect.queue_redraw()
    for i in range(4):await process_frame
    return root.get_viewport().get_texture().get_image()
func _difference(a:Image,b:Image)->int:
    var changed:int=0
    for y in range(0,a.get_height(),3):
        for x in range(0,a.get_width(),3):
            var one:Color=a.get_pixel(x,y)
            var two:Color=b.get_pixel(x,y)
            if absf(one.r-two.r)+absf(one.g-two.g)+absf(one.b-two.b)>.035:changed+=1
    return changed
