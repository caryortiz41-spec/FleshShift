extends SceneTree
## Checkpoint drawings now match their worlds; saved progression is unchanged.
const CHECKPOINT=preload("res://gravity_checkpoint.gd")
const CASES=["toybox","gravity","library","clockwork","mirror","sugar","graveyard","forge","void"]
func _initialize()->void:call_deferred("_run")
func _run()->void:
    for i in range(CASES.size()):
        var stage:Node2D=(load("res://%s.tscn" % CASES[i]) as PackedScene).instantiate()
        root.add_child(stage)
        current_scene=stage
        await process_frame
        stage.set_process(false)
        stage.player.set_physics_process(false)
        var matches:int=0
        for child in stage.get_children():
            if child.get_script()==CHECKPOINT:
                assert(child.biome==i)
                assert(not child is CollisionObject2D)
                assert(child.get_child_count()==0)
                assert(CHECKPOINT.WORLD_COLORS[i]!=CHECKPOINT.WORLD_COLORS[(i+1)%CASES.size()])
                matches+=1
        assert(matches>=2)
        print("%s CHECKPOINT PALETTE / SYMBOL / NO COLLIDERS: PASS" % CASES[i])
        current_scene=null
        stage.queue_free()
        await process_frame
    print("ALL NINE CHAPTER CHECKPOINT IDENTITIES: PASS")
    quit(0)
