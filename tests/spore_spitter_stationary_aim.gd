extends SceneTree
## The Spore Spitter's fixed warning reticle must not walk into the player.
const SPORE=preload("res://spore_enemy.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    hero.add_to_group("player")
    arena.add_child(hero)
    hero.global_position=Vector2(600,400)
    var spitter:CharacterBody2D=SPORE.new()
    spitter.kind=1
    arena.add_child(spitter)
    spitter.set_physics_process(false)
    spitter.global_position=Vector2(400,400)
    spitter.target=hero
    spitter.cooldown=0.0
    spitter._physics_process(.02)
    assert(is_equal_approx(spitter.warning,.9))
    var aim:Vector2=spitter.aim_position
    assert(aim==hero.global_position)
    # The warning is a genuine pre-shot pause and never walks horizontally.
    spitter._physics_process(.20)
    assert(is_zero_approx(spitter.velocity.x))
    assert(spitter.warning>.0)
    assert(spitter.aim_position==aim)
    hero.global_position=Vector2(750,320)
    spitter._physics_process(.20)
    assert(is_zero_approx(spitter.velocity.x))
    assert(spitter.aim_position==aim)
    spitter._physics_process(.51)
    assert(spitter.warning==0.0)
    assert(spitter.spore_flying)
    assert(is_equal_approx(spitter.spore_velocity.length(),spitter.SPORE_SPEED))
    spitter._physics_process(.03)
    assert(absf(spitter.velocity.x)>0.0)
    print("SPORE SPITTER: 0.9s STATIONARY AIM, COMMITTED SHOT AND PATROL RESUME: PASS")
    arena.queue_free()
    await process_frame
    quit(0)
