extends SceneTree
## Slow-frame lunges still bite across their swept path, never beyond it.
const CUPCAKE=preload("res://sugar_cupcake.gd")
const PLAYER=preload("res://player.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:CharacterBody2D=PLAYER.new()
    arena.add_child(hero)
    hero.set_physics_process(false)
    var cake:Node2D=CUPCAKE.new()
    arena.add_child(cake)
    cake.set_process(false)
    cake.global_position=Vector2(400,450)
    cake.base_position=cake.position
    cake.target=hero
    hero.global_position=Vector2(450,450)
    hero._hurt_time=0.0
    cake.lunge_direction=1.0
    cake.lunge_time=.36
    cake._process(.36)
    assert(cake.devouring and cake.has_bitten)
    assert(hero.transport_locked and hero.health==0)
    print("CUPCAKE: FAST SWEEP DOES NOT TUNNEL PAST HERO: PASS")
    cake.queue_free()
    await process_frame
    hero.finish_cupcake_death()
    hero.set_physics_process(false)
    hero._hurt_time=0.0
    hero.global_position=Vector2(505,600)
    var miss:Node2D=CUPCAKE.new()
    arena.add_child(miss)
    miss.set_process(false)
    miss.global_position=Vector2(400,450)
    miss.target=hero
    miss.lunge_direction=1.0
    miss.lunge_time=.36
    miss._process(.5)
    assert(not miss.devouring)
    assert(is_equal_approx(miss.global_position.x,400.0+265.0*.36))
    print("CUPCAKE: OUTSIDE VERTICAL LANE REMAINS SAFE, DISTANCE CAPPED: PASS")
    miss.queue_free()
    await process_frame
    hero.global_position=Vector2(460,450)
    hero._hurt_time=.3
    var dodged:Node2D=CUPCAKE.new()
    arena.add_child(dodged)
    dodged.set_process(false)
    dodged.global_position=Vector2(400,450)
    dodged.target=hero
    dodged.lunge_direction=1.0
    dodged.lunge_time=.36
    dodged._process(.36)
    assert(not dodged.devouring and dodged.has_bitten)
    print("CUPCAKE: EXISTING INVULNERABILITY PROTECTION RETAINED: PASS")
    arena.queue_free()
    await process_frame
    quit(0)
