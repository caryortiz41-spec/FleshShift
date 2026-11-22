extends SceneTree
## Live damage must create noncolliding, temporary visuals even on lethal blows.
const EFFECT=preload("res://combat_impact_fx.gd")
func _initialize()->void:
    call_deferred("_run")
func _run()->void:
    assert(EFFECT.DURATION==.34)
    var specs:Array=[
        ["main","enemy","_hit_flash",12.0],
        ["toybox","enemy","_hit_flash",12.0],
        ["ocean","ocean_enemy","_flash",12.0]
    ]
    for spec in specs:
        var name:String=spec[0]
        var stage:Node2D=(load("res://%s.tscn"%name) as PackedScene).instantiate()
        root.add_child(stage)
        current_scene=stage
        await process_frame
        stage.set_process(false)
        stage.player.set_physics_process(false)
        var targets:Array=get_nodes_in_group(spec[1])
        var expected_script:Script=load("res://%s.gd" % ("enemy" if name=="main" else ("toybox_enemy" if name=="toybox" else "ocean_enemy")))
        var target:Node2D=null
        for candidate in targets:
            if candidate.get_script()==expected_script and candidate.has_method("take_damage"):
                target=candidate
                break
        assert(target!=null)
        if target is CharacterBody2D:
            target.set_physics_process(false)
        else:
            target.set_process(false)
        # Stage startup may have already damaged or despawned a random foe.
        # Reset the selected target to a known living state before checking
        # the impact effect, rather than depending on frame-order luck.
        target.health=100.0
        target.max_health=maxf(target.max_health,100.0)
        var hp:float=target.health
        var px:Vector2=target.global_position
        target.take_damage(spec[3])
        assert(is_equal_approx(target.health,hp-float(spec[3])))
        assert(target.get(spec[2])>0.0)
        var fx:Node2D=_find_fx(stage)
        assert(fx!=null and fx.z_index==12)
        assert(fx.global_position.distance_to(px)<1)
        assert(fx.get_child_count()==0)
        print("%s DAMAGE SPAWNS VISIBLE NONCOLLIDING HIT BURST: PASS"%name.to_upper())
        fx._process(.12)
        assert(fx.elapsed>.11)
        fx.queue_redraw()
        await process_frame
        fx._process(.24)
        await process_frame
        assert(not is_instance_valid(fx))
        print("%s HIT BURST FADES AND SELF-CLEANS: PASS"%name.to_upper())
        current_scene=null
        stage.queue_free()
        await process_frame
    # Standalone death effects survive even when their hit target is removed.
    var anchor:Node2D=Node2D.new()
    root.add_child(anchor)
    var source:Node2D=Node2D.new()
    anchor.add_child(source)
    source.global_position=Vector2(155,113)
    var effect:Node2D=EFFECT.spawn(source,110.0,4.0,Color("fff4d6"))
    source.queue_free()
    await process_frame
    assert(is_instance_valid(effect))
    assert(effect.global_position==Vector2(155,113))
    assert(effect.radius==96.0 and effect.intensity==1.6)
    assert(effect.get_parent()==anchor)
    print("DEATH BURST REMAINS AFTER SOURCE DESPAWNS: PASS")
    anchor.queue_free()
    quit(0)
func _find_fx(stage:Node2D)->Node2D:
    for node in stage.get_children():
        if node.name=="HitImpactFX":
            return node
    return null
