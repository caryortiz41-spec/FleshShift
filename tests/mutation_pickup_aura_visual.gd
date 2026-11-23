extends SceneTree
## Compare actual GPU frames of each transformation pickup's new aura.
const PICKUPS=["parasite","toybox","leviathan","spore","gravity","ink",
    "chrono","mirror","sugar","bone","forge","chimera"]
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var cam:=Camera2D.new()
    root.add_child(cam)
    cam.make_current()
    cam.zoom=Vector2(2.6,2.6)
    var output:String="res://qa/screenshots/mutation_pickups"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output))
    for name in PICKUPS:
        var pickup:Node2D=(load("res://%s_pickup.gd" % name) as Script).new()
        root.add_child(pickup)
        pickup.set_process(false)
        var aura:Node2D=pickup.get_node("MutationAura")
        aura.set_process(false)
        aura.visible=false
        var plain:Image=await _frame(pickup,aura)
        aura.visible=true
        aura.time=.6
        var glowing:Image=await _frame(pickup,aura)
        var changed:int=_difference(plain,glowing)
        assert(changed>35)
        aura.time=2.8
        var shifted:Image=await _frame(pickup,aura)
        assert(_difference(glowing,shifted)>20)
        assert(glowing.save_png(ProjectSettings.globalize_path("%s/%s.png" % [output,name]))==OK)
        print("%s MUTATION PICKUP GPU AURA AND MOVEMENT: PASS" % name.to_upper())
        pickup.queue_free()
        await process_frame
    cam.queue_free()
    await process_frame
    print("ALL TWELVE PICKUP GPU VISUAL TESTS: PASS")
    quit(0)
func _frame(pickup:Node2D,aura:Node2D)->Image:
    pickup.queue_redraw()
    aura.queue_redraw()
    for i in range(4):await process_frame
    return root.get_viewport().get_texture().get_image()
func _difference(a:Image,b:Image)->int:
    var count:int=0
    for y in range(0,a.get_height(),3):
        for x in range(0,a.get_width(),3):
            var first:Color=a.get_pixel(x,y)
            var second:Color=b.get_pixel(x,y)
            if absf(first.r-second.r)+absf(first.g-second.g)+absf(first.b-second.b)>.055:count+=1
    return count
