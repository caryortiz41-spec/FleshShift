extends SceneTree
const AURA=preload("res://mutation_pickup_aura.gd")
const PICKUPS=["parasite","toybox","leviathan","spore","gravity","ink",
    "chrono","mirror","sugar","bone","forge","chimera"]
func _initialize()->void:call_deferred("_run")
func _run()->void:
    for i in range(PICKUPS.size()):
        var pickup:Node2D=(load("res://%s_pickup.gd" % PICKUPS[i]) as Script).new()
        root.add_child(pickup)
        pickup.set_process(false)
        var aura:Node2D=pickup.get_node("MutationAura")
        aura.set_process(false)
        assert(aura.get_script()==AURA)
        assert(aura.kind==i)
        assert(aura.z_index==-1 and aura.get_child_count()==0)
        assert(not aura is CollisionObject2D)
        aura._process(.25)
        assert(is_equal_approx(aura.time,.25))
        pickup.queue_free()
        await process_frame
        print("%s PICKUP AURA / COSMETIC ONLY: PASS" % PICKUPS[i])
    print("ALL TWELVE MUTATION PICKUP AURAS: PASS")
    quit(0)
