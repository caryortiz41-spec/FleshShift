extends SceneTree
## GPU capture of the actual Living World victory screen and decorative motion.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    stage._had_boss=false
    stage.progress["boss_defeated"]=true
    stage._open_world_complete()
    assert(paused)
    var art:Control=stage.world_complete_screen.get_node("ChapterCompletionArt")
    art.set_process(false)
    art.elapsed=.2
    var first:Image=await _capture(art)
    art.elapsed=2.1
    var second:Image=await _capture(art)
    var changed:int=0
    for y in range(0,first.get_height(),3):
        for x in range(0,first.get_width(),3):
            var a:Color=first.get_pixel(x,y)
            var b:Color=second.get_pixel(x,y)
            if absf(a.r-b.r)+absf(a.g-b.g)+absf(a.b-b.b)>.045:changed+=1
    assert(changed>55)
    print("LIVING WORLD COMPLETION GPU DECORATIVE MOTION: PASS (%d PIXELS)" % changed)
    paused=false
    current_scene=null
    stage.queue_free()
    await process_frame
    quit(0)
func _capture(art:Control)->Image:
    art.queue_redraw()
    for i in range(4):await process_frame
    return root.get_viewport().get_texture().get_image()
