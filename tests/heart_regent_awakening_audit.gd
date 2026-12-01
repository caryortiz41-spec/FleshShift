extends SceneTree
## World-space entrance art is cosmetic and disappears after the reveal.
const FX=preload("res://heart_regent_entrance_fx.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var scene:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(scene)
    current_scene=scene
    await process_frame
    scene.set_process(false)
    scene.player.set_physics_process(false)
    var bosses:Array=get_nodes_in_group("boss")
    if bosses.is_empty():
        scene._spawn_boss(Vector2(4225,467))
        bosses=get_nodes_in_group("boss")
    assert(bosses.size()==1)
    var boss:CharacterBody2D=bosses[0]
    boss.set_physics_process(false)
    boss.begin_entrance()
    var fx:Node2D=scene.get_node_or_null("HeartRegentAwakening")
    assert(fx!=null and fx.get_script()==FX)
    assert(not fx is CollisionObject2D and fx.get_child_count()==0)
    assert(fx.z_index<0 and fx.global_position==boss._home_position)
    assert(boss.collision_layer==0 and boss.collision_mask==0)
    var hero:CharacterBody2D=scene.player
    var original:Vector2=hero.global_position
    for time in [.5,.9,1.1,.7]:
        boss._advance_entrance(time)
        fx._process(.1)
        assert(not fx.is_queued_for_deletion())
        if boss.entrance_playing:
            assert(is_equal_approx(fx.elapsed,boss.entrance_elapsed))
        else:
            assert(fx.elapsed>=boss.ENTRANCE_DURATION-.02)
        assert(fx.global_position==boss._home_position)
    assert(boss.entrance_complete and not boss.entrance_playing)
    assert(boss.scale==Vector2.ONE and boss.rotation==0.0)
    assert(boss.collision_layer==boss._base_collision_layer)
    assert(hero.global_position==original)
    print("HEART REGENT AWAKENING: WORLD-LOCKED COSMETIC FX, COLLISION SAFETY: PASS")
    fx._process(.7)
    assert(fx.is_queued_for_deletion())
    print("HEART REGENT AWAKENING: INTRO ENDS AND FX CLEANS UP: PASS")
    quit(0)
