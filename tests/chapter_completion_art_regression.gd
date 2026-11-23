extends SceneTree
## Exercise every actual completion overlay without changing progression.
const FRAME=preload("res://chapter_completion_art.gd")
const CHAPTERS=["toybox","ocean","spore","gravity","library","clockwork",
    "mirror","sugar","graveyard","forge","void"]
func _initialize()->void:call_deferred("_run")
func _run()->void:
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
    print("ALL 11 CHAPTER COMPLETION PRESENTATIONS: PASS")
    quit(0)
func find_children_recursive(node:Node,name_to_find:String)->Array[Node]:
    var found:Array[Node]=[]
    for child in node.get_children():
        if child.name==name_to_find:found.append(child)
        found.append_array(find_children_recursive(child,name_to_find))
    return found
