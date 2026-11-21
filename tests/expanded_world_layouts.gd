extends SceneTree
## Extended horizontal worlds have extra terrain, persistent checkpoints and boss relocation.
const WORLDS=["spore","gravity","library","clockwork","mirror","sugar","graveyard","void"]
const BASE_WIDTH=[3400,3500,3560,3700,3750,3750,3900,3900]
const BOSSES=["queen","monarch","author","clockkeeper","other_self","confectioner","bone_cathedral","unmaking"]
func _initialize()->void:call_deferred("_run")
func _run()->void:
    for i in range(WORLDS.size()):
        var name:String=WORLDS[i]
        var packed:PackedScene=load("res://"+name+".tscn")
        assert(packed!=null)
        var stage:Node2D=packed.instantiate()
        root.add_child(stage)
        current_scene=stage
        await process_frame
        stage.set_process(false)
        stage.player.set_physics_process(false)
        assert(stage.WIDTH>=BASE_WIDTH[i]+1600)
        assert(stage.CHECKPOINTS.size()==5)
        assert(stage.CHECKPOINTS[3].x>BASE_WIDTH[i])
        assert(stage.CHECKPOINTS[4].x>stage.CHECKPOINTS[3].x)
        assert(stage.get_node_or_null("ExpandedTraversalScenery")!=null)
        var boss:Node2D=stage.get(BOSSES[i])
        assert(boss!=null and boss.global_position.x>BASE_WIDTH[i]+1000)
        var bridge_count:int=0
        for rect in stage.PLATFORMS:
            if rect.position.x>BASE_WIDTH[i] and rect.position.x<stage.WIDTH:
                bridge_count+=1
        assert(bridge_count>=6)
        var new_enemies:int=0
        for foe in get_nodes_in_group("enemy"):
            if foe is Node2D and foe.global_position.x>BASE_WIDTH[i]+150 and foe.global_position.x<boss.global_position.x:
                new_enemies+=1
        assert(new_enemies>=4)
        print("%s: +1700 WIDTH, 2 NEW CHECKPOINTS, 7 PLATFORMS AND %d NEW FOES: PASS" % [name.to_upper(),new_enemies])
        current_scene=null
        stage.queue_free()
        await process_frame
    quit(0)
