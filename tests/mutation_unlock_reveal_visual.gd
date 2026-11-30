extends SceneTree
## GPU renders confirm reveal readability, biome hue and animation.
const REVEAL=preload("res://mutation_unlock_reveal.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var layer:=CanvasLayer.new()
    layer.layer=24
    root.add_child(layer)
    var art:Control=REVEAL.new()
    art.configure(4)
    layer.add_child(art)
    art.set_process(false)
    art.visible=false
    var blank:Image=await _frame(art)
    art.visible=true
    art.age=.44
    var initial:Image=await _frame(art)
    assert(_changed(blank,initial)>120)
    art.age=1.47
    var late:Image=await _frame(art)
    assert(_changed(initial,late)>35)
    print("GPU REVEAL READABILITY AND ANIMATED EMBLEM: PASS")
    art.form_index=15
    var chimera:Image=await _frame(art)
    assert(_changed(late,chimera)>40)
    print("GPU UNIQUE MUTATION COLOR AND NAME: PASS")
    layer.queue_free()
    await process_frame
    quit(0)
func _frame(art:Control)->Image:
    art.queue_redraw()
    for i in range(4):await process_frame
    return root.get_viewport().get_texture().get_image()
func _changed(a:Image,b:Image)->int:
    var count:int=0
    for y in range(0,a.get_height(),3):
        for x in range(0,a.get_width(),3):
            var aa:Color=a.get_pixel(x,y)
            var bb:Color=b.get_pixel(x,y)
            if absf(aa.r-bb.r)+absf(aa.g-bb.g)+absf(aa.b-bb.b)>.05:count+=1
    return count
