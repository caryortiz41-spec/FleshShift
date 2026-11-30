extends SceneTree
## First-time mutation rewards trigger one cosmetic presentation; restores do not.
const PLAYER=preload("res://player.gd")
const REVEAL=preload("res://mutation_unlock_reveal.gd")
const NAMES=["parasite","windup","leviathan","spore","gravity","ink",
    "chrono","mirror","glutton","bone","molten","chimera"]
func _initialize()->void:call_deferred("_run")
func _run()->void:
    for idx in range(NAMES.size()):
        var hero:CharacterBody2D=PLAYER.new()
        root.add_child(hero)
        hero.set_physics_process(false)
        var key:String=NAMES[idx]
        var method:String="unlock_"+key
        var restore:String="restore_"+key
        hero.call(restore)
        assert(hero.get(key+"_unlocked"))
        assert(hero.get_node_or_null("MutationRevealLayer")==null)
        hero.queue_free()
        await process_frame
        hero=PLAYER.new()
        root.add_child(hero)
        hero.set_physics_process(false)
        hero.call(method)
        var layer:CanvasLayer=hero.get_node_or_null("MutationRevealLayer")
        assert(layer!=null)
        assert(layer.layer==24)
        var graphic:Control=layer.get_node("MutationUnlockReveal")
        assert(graphic.get_script()==REVEAL)
        assert(graphic.form_index==idx+4)
        assert(graphic.mouse_filter==Control.MOUSE_FILTER_IGNORE)
        assert(graphic.process_mode==Node.PROCESS_MODE_ALWAYS)
        var first_layer:int=layer.get_instance_id()
        hero.call(method)
        assert(hero.get_node("MutationRevealLayer").get_instance_id()==first_layer)
        graphic._process(.45)
        assert(graphic.age>.4)
        print("%s REVEAL FIRST UNLOCK / NO REPLAY ON RESTORE OR REPEAT: PASS" % key)
        hero.queue_free()
        await process_frame
    print("ALL TWELVE TRANSFORMATION UNLOCK REVEALS: PASS")
    quit(0)
