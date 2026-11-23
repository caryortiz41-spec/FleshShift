extends SceneTree
## Live GPU validation of palette and motion on the chapter-end overlay.
const ART=preload("res://chapter_completion_art.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var bg:=ColorRect.new()
    bg.color=Color("111522")
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.add_child(bg)
    var art:Control=ART.new()
    art.configure(1)
    bg.add_child(art)
    var plain:Image=await _frame(art,false)
    var first:Image=await _frame(art,true)
    assert(_changed(plain,first)>75)
    art.elapsed=1.9
    var later:Image=await _frame(art,true)
    assert(_changed(first,later)>22)
    print("CHAPTER COMPLETION FRAME GPU VISIBILITY AND ANIMATION: PASS")
    art.chapter=10
    var forge:Image=await _frame(art,true)
    assert(_changed(first,forge)>35)
    print("CHAPTER COMPLETION PALETTE VARIATION GPU: PASS")
    bg.queue_free()
    await process_frame
    quit(0)
func _frame(node:Control,show:bool)->Image:
    node.visible=show
    node.queue_redraw()
    for i in range(4):await process_frame
    return root.get_viewport().get_texture().get_image()
func _changed(a:Image,b:Image)->int:
    var n:int=0
    for y in range(0,a.get_height(),3):
        for x in range(0,a.get_width(),3):
            var av:Color=a.get_pixel(x,y)
            var bv:Color=b.get_pixel(x,y)
            if absf(av.r-bv.r)+absf(av.g-bv.g)+absf(av.b-bv.b)>.06:n+=1
    return n
