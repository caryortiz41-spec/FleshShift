extends SceneTree
## Creature art upgrade: existing attack rules and hitboxes must remain intact.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var toy:Node2D=(load("res://toybox.tscn") as PackedScene).instantiate()
    root.add_child(toy)
    current_scene=toy
    await process_frame
    toy.set_process(false)
    toy.player.set_physics_process(false)
    var kinds:Dictionary={}
    for foe in get_nodes_in_group("enemy"):
        if foe is CharacterBody2D and "_windup_clock" in foe:
            foe.set_physics_process(false)
            if kinds.has(foe.kind):continue
            kinds[foe.kind]=true
            assert(foe.max_health==[85.0,60.0][foe.kind])
            var collider:CollisionShape2D=null
            for child in foe.get_children():
                if child is CollisionShape2D:collider=child
            assert(collider!=null and collider.shape is RectangleShape2D)
            assert(collider.shape.size==Vector2(36,48))
            foe._windup_clock=1.6
            foe._puppet_clock=2.3
            foe._spring_recoil=.25
            foe.queue_redraw()
            await process_frame
            print("TOYBOX %s ART, STATS AND HITBOX PRESERVED: PASS"%[
                "TIN SOLDIER","STITCHED DOLL"][foe.kind])
    assert(kinds.size()==2)
    current_scene=null
    toy.queue_free()
    await process_frame
    var ocean:Node2D=(load("res://ocean.tscn") as PackedScene).instantiate()
    root.add_child(ocean)
    current_scene=ocean
    await process_frame
    ocean.set_process(false)
    ocean.player.set_physics_process(false)
    var sea_kinds:Dictionary={}
    for foe in get_nodes_in_group("ocean_enemy"):
        foe.set_process(false)
        if sea_kinds.has(foe.kind):continue
        sea_kinds[foe.kind]=true
        assert(foe.max_health==[62.0,85.0,74.0,105.0][foe.kind])
        assert(foe.has_method("_draw_anatomical_details"))
        foe.fin_clock=1.5
        foe.gill_clock=2.0
        foe.elapsed=1.3
        foe.queue_redraw()
        await process_frame
        print("OCEAN %s ART AND HEALTH PRESERVED: PASS"%[
            "RAZORFIN","VOLT JELLY","BONEFISH","BARRACUDA"][foe.kind])
    assert(sea_kinds.size()==4)
    quit(0)
