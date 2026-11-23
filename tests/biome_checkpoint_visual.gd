extends SceneTree
## GPU capture of each checkpoint identity, active and inactive.
const CHECKPOINT=preload("res://gravity_checkpoint.gd")
const NAMES=["toybox","gravity","library","clockwork","mirror","sugar","graveyard","forge","void"]
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var camera:=Camera2D.new()
    root.add_child(camera)
    camera.make_current()
    camera.global_position=Vector2.ZERO
    camera.zoom=Vector2(2.4,2.4)
    var marker:Node2D=CHECKPOINT.new()
    root.add_child(marker)
    marker.set_process(false)
    var destination:String="res://qa/screenshots/checkpoint_identity"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(destination))
    var colors:Array[Color]=[]
    for i in range(NAMES.size()):
        marker.biome=i
        marker.activated=false
        marker.clock=0.5
        var dormant:Image=await _frame(marker)
        marker.activated=true
        marker.clock=2.0
        var active:Image=await _frame(marker)
        var changed:int=_difference(dormant,active)
        assert(changed>70)
        assert(active.save_png(ProjectSettings.globalize_path("%s/%s.png" % [destination,NAMES[i]]))==OK)
        colors.append(CHECKPOINT.WORLD_COLORS[i])
        print("%s GPU CHECKPOINT ACTIVATION VISUAL / %d CHANGED PIXELS: PASS" % [NAMES[i],changed])
    for i in range(colors.size()):
        for j in range(i+1,colors.size()):assert(colors[i]!=colors[j])
    marker.queue_free()
    camera.queue_free()
    await process_frame
    print("ALL NINE CHECKPOINT GPU IDENTITIES: PASS")
    quit(0)
func _frame(marker:Node2D)->Image:
    marker.queue_redraw()
    for i in range(4):await process_frame
    return root.get_viewport().get_texture().get_image()
func _difference(a:Image,b:Image)->int:
    var changed:int=0
    for y in range(0,a.get_height(),3):
        for x in range(0,a.get_width(),3):
            var one:Color=a.get_pixel(x,y)
            var two:Color=b.get_pixel(x,y)
            if absf(one.r-two.r)+absf(one.g-two.g)+absf(one.b-two.b)>.08:changed+=1
    return changed
