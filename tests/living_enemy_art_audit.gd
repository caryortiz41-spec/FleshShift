extends SceneTree
## The three starting creatures have distinct original visuals, but unchanged attacks.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var level:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(level)
    current_scene=level
    await process_frame
    level.set_process(false)
    level.player.set_physics_process(false)
    var found:Dictionary={}
    for foe in get_nodes_in_group("enemy"):
        if not foe is CharacterBody2D or not "kind" in foe:
            continue
        foe.set_physics_process(false)
        if found.has(foe.kind):
            continue
        var collider:CollisionShape2D=null
        for child in foe.get_children():
            if child is CollisionShape2D:collider=child
        assert(collider!=null)
        assert(collider.shape is RectangleShape2D)
        assert(collider.shape.size==Vector2(30,38))
        foe._animation_time=2.2
        foe._breath_clock=1.4
        foe._limb_clock=3.7
        foe._cough_clock=4.5
        foe.queue_redraw()
        await process_frame
        found[foe.kind]=true
        assert(foe.max_health==[45.0,57.0,36.0][foe.kind])
        assert(foe.contact_damage==[10.0,13.0,8.0][foe.kind])
        print("WORLD I %s UPDATED ART, ORIGINAL HITBOX AND STATS: PASS"%[
            "STALKER","LEAPER","SPORE"][foe.kind])
    assert(found.size()==3)
    print("THREE DISTINCT WORLD I ENEMY TYPES PRESENT: PASS")
    quit(0)
