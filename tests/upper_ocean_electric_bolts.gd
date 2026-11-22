extends SceneTree
## Upper Ocean bolts must survive old vertical stage bounds yet expire at range.
const BOLT=preload("res://ocean_electric_bolt.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    hero.set_script(load("res://player.gd"))
    arena.add_child(hero)
    hero.set_physics_process(false)
    for y in [-3680.0,-4130.0]:
        var bolt:Node2D=BOLT.new()
        arena.add_child(bolt)
        bolt.set_process(false)
        bolt.global_position=Vector2(640,y)
        bolt.direction=Vector2.RIGHT
        bolt.player=hero
        hero.global_position=Vector2(870,y+8)
        hero._hurt_time=0
        hero.health=hero.max_health
        bolt._process(.12)
        assert(not bolt.is_queued_for_deletion())
        for step in range(8):
            if bolt.is_queued_for_deletion():break
            bolt._process(.12)
        assert(hero.health<hero.max_health)
        assert(bolt.is_queued_for_deletion())
        print("UPPER OCEAN Y%.0f ELECTRIC HIT: PASS" % y)
        bolt.queue_free()
        await process_frame
    var stray:Node2D=BOLT.new()
    arena.add_child(stray)
    stray.set_process(false)
    stray.global_position=Vector2(680,-4050)
    stray.direction=Vector2.RIGHT
    stray.player=hero
    hero.global_position=Vector2(0,800)
    for step in range(30):
        if stray.is_queued_for_deletion():break
        stray._process(.12)
    assert(stray.is_queued_for_deletion())
    assert(stray.traveled>=490.0 or stray.lifetime<=0.0)
    print("MISSED ELECTRIC BOLTS STILL EXPIRE BY RANGE: PASS")
    quit(0)
