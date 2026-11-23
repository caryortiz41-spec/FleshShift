extends SceneTree
## Exercise every actual completion overlay without changing progression.
const FRAME=preload("res://chapter_completion_art.gd")
const CHAPTERS=["toybox","ocean","spore","gravity","library","clockwork",
    "mirror","sugar","graveyard","forge","void"]
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var intro:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(intro)
    current_scene=intro
    await process_frame
    intro.set_process(false)
    intro.player.set_physics_process(false)
    var world_one:Array[Node]=find_children_recursive(intro.world_complete_screen,"ChapterCompletionArt")
    assert(world_one.size()==1)
    assert(world_one[0].get_script()==FRAME and world_one[0].chapter==0)
    assert(world_one[0].mouse_filter==Control.MOUSE_FILTER_IGNORE)
    intro._had_boss=false
    intro.progress["boss_defeated"]=true
    intro._open_world_complete()
    assert(intro._world_screen_open and paused)
    intro._close_world_complete()
    assert(not paused)
    await process_frame
    await process_frame
    assert(current_scene.scene_file_path=="res://toybox.tscn")
    current_scene.queue_free()
    current_scene=null
    await process_frame
    print("LIVING WORLD COMPLETION FRAME AND NEXT CHAPTER: PASS")
    for i in range(CHAPTERS.size()):
        var stage:Node2D=(load("res://%s.tscn" % CHAPTERS[i]) as PackedScene).instantiate()
        root.add_child(stage)
        current_scene=stage
        await process_frame
        stage.set_process(false)
        stage.player.set_physics_process(false)
        if i==0:stage._show_toybox_complete()
        elif i==1:stage._show_end()
        else:stage._show_end()
        assert(paused)
        var art:Array[Node]=find_children_recursive(stage,"ChapterCompletionArt")
        assert(art.size()==1)
        var layer:Control=art[0]
        assert(layer.get_script()==FRAME)
        assert(layer.chapter==i+1)
        assert(layer.mouse_filter==Control.MOUSE_FILTER_IGNORE)
        assert(layer.process_mode==Node.PROCESS_MODE_ALWAYS)
        assert(layer.get_parent() is ColorRect)
        assert(layer.get_index()+1==layer.get_parent().get_child_count()-1)
        layer._process(.5)
        assert(is_equal_approx(layer.elapsed,.5))
        print("%s COMPLETION FRAME, LAYER ORDER, PAUSE: PASS" % CHAPTERS[i])
        paused=false
        current_scene=null
        stage.queue_free()
        await process_frame
    print("ALL 12 CHAPTER COMPLETION PRESENTATIONS: PASS")
    quit(0)
func find_children_recursive(node:Node,name_to_find:String)->Array[Node]:
    var found:Array[Node]=[]
    for child in node.get_children():
        if child.name==name_to_find:found.append(child)
        found.append_array(find_children_recursive(child,name_to_find))
    return found
