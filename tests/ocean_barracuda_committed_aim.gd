extends SceneTree
## Ocean Barracuda must follow the warning ray even if player sidesteps.
const FISH=preload("res://ocean_enemy.gd")
const HERO=preload("res://player.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:CharacterBody2D=HERO.new()
    arena.add_child(hero)
    hero.set_physics_process(false)
    hero.global_position=Vector2(650,350)
    var fish:Node2D=FISH.new()
    fish.kind=FISH.Type.BARRACUDA
    arena.add_child(fish)
    fish.set_process(false)
    fish.global_position=Vector2(450,350)
    fish.center=fish.position
    fish.target=hero
    fish._dart_state=0
    fish._dart_timer=0.0
    fish._process(.016)
    assert(fish._dart_state==1)
    var announced:Vector2=fish._dart_heading
    assert(announced.x>.9 and absf(announced.y)<.1)
    assert(fish._dart_timer>.7)
    # Sidestep to another quadrant before the warning expires.
    hero.global_position=Vector2(300,170)
    fish._process(.36)
    assert(fish._dart_state==1)
    assert(fish._dart_heading.is_equal_approx(announced))
    var start:Vector2=fish.position
    fish._process(.38)
    assert(fish._dart_state==2)
    assert(fish._dart_heading.is_equal_approx(announced))
    assert(fish.position.is_equal_approx(start))
    fish._process(.10)
    assert(fish._dart_heading.is_equal_approx(announced))
    assert(fish.position.x>start.x+70)
    assert(is_equal_approx(fish.position.y,start.y))
    assert(fish._contact_cooldown==0.0)
    print("OCEAN BARRACUDA: WARNED RAY REMAINS COMMITTED THROUGH FAST CHARGE: PASS")
    arena.queue_free()
    await process_frame
    quit(0)
