extends SceneTree
## Organic projectiles obey finite lifetime, not obsolete horizontal map bounds.
const BOLT=preload("res://living_vein_bolt.gd")
const LAUNCHER=preload("res://living_vein_launcher.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    hero.set_script(load("res://player.gd"))
    arena.add_child(hero)
    hero.set_physics_process(false)
    for x in [2850.0,3500.0,4080.0]:
        var shot:Node2D=BOLT.new()
        arena.add_child(shot)
        shot.set_process(false)
        shot.global_position=Vector2(x,480)
        shot.velocity=Vector2.RIGHT*305
        shot.target=hero
        hero.health=hero.max_health
        hero._hurt_time=0.0
        hero.global_position=Vector2(x+255,488)
        shot._process(.1)
        assert(not shot.is_queued_for_deletion())
        for tick in range(9):
            if shot.is_queued_for_deletion():break
            shot._process(.1)
        assert(hero.health<hero.max_health)
        assert(shot.is_queued_for_deletion())
        print("VEIN PULSE AT X%.0f SURVIVES AND HITS: PASS" % x)
        shot.queue_free()
        await process_frame
    var missed:Node2D=BOLT.new()
    arena.add_child(missed)
    missed.set_process(false)
    missed.global_position=Vector2(4100,480)
    missed.velocity=Vector2.RIGHT*305
    missed.target=hero
    hero.global_position=Vector2(-800,-800)
    for tick in range(25):
        if missed.is_queued_for_deletion():break
        missed._process(.1)
    assert(missed.is_queued_for_deletion())
    assert(missed.age>=missed.lifetime)
    print("OFFTARGET VEIN PULSE EXPIRES IN FINITE TIME: PASS")
    # Existing living-world firing choreography remains a three-beat volley.
    var launcher:Node2D=LAUNCHER.new()
    arena.add_child(launcher)
    launcher.set_process(false)
    launcher.global_position=Vector2(3500,527)
    launcher.target=hero
    launcher.aim=Vector2(3750,488)
    launcher._begin_volley()
    for tick in range(3):
        launcher._process(.23)
    assert(launcher.shot_count==3 and launcher.volley_remaining==0)
    var count:int=0
    for child in arena.get_children():
        if child.get_script()==BOLT and not child.is_queued_for_deletion():
            count+=1
    assert(count==3)
    print("THREE-BEAT VEIN LAUNCHER WORKS AT EXPANDED X: PASS")
    quit(0)
