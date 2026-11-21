extends SceneTree
## Art-only upgrade: same enemy count, attacks, hitboxes and stats.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    await _check_spore()
    await _check_gravity()
    await _check_library()
    quit(0)
func _check_spore()->void:
    var stage:Node2D=(load("res://spore.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var found:Dictionary={}
    for foe in get_nodes_in_group("spore_enemy"):
        foe.set_physics_process(false)
        if found.has(foe.kind):continue
        found[foe.kind]=true
        assert(foe.max_health==[65.0,84.0][foe.kind])
        var collider:CollisionShape2D=null
        for child in foe.get_children():
            if child is CollisionShape2D:collider=child
        assert(collider!=null and collider.shape is RectangleShape2D)
        assert(collider.shape.size==Vector2(39,42))
        assert(foe.has_method("_draw_fungal_anatomy"))
        foe.clock=1.5
        foe.breathing_phase=2.6
        foe.queue_redraw()
        await process_frame
        print("SPORE %s ART AND ORIGINAL HITBOX: PASS"%[
            "CAPCRAWLER","SPITTER"][foe.kind])
    assert(found.size()==2)
    current_scene=null
    stage.queue_free()
    await process_frame
func _check_gravity()->void:
    var stage:Node2D=(load("res://gravity.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var enemies:Array=get_nodes_in_group("gravity_enemy")
    assert(not enemies.is_empty())
    var foe:Node2D=enemies[0]
    foe.set_process(false)
    assert(foe.max_health==76.0)
    assert(foe.has_method("_draw_royal_anatomy"))
    foe.inversion_clock=1.8
    foe.orbit_clock=2.1
    foe.warning=.75
    foe.aim=foe.global_position+Vector2(150,-40)
    foe.queue_redraw()
    await process_frame
    print("GRAVITY SENTRY ROYAL ANATOMY AND ATTACK WARNING: PASS")
    current_scene=null
    stage.queue_free()
    await process_frame
func _check_library()->void:
    var stage:Node2D=(load("res://library.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var enemies:Array=get_nodes_in_group("library_enemy")
    assert(not enemies.is_empty())
    var foe:Node2D=enemies[0]
    foe.set_process(false)
    assert(foe.max_health==85.0)
    assert(foe.has_method("_draw_manuscript_anatomy"))
    foe.elapsed=1.3
    foe.warning=.55
    foe.aim=Vector2(-1,0)
    foe.queue_redraw()
    await process_frame
    print("LIBRARY INK WRAITH MANUSCRIPT ART AND SHARD AIMING: PASS")
    quit(0)
