extends SceneTree
const QUEEN=preload("res://spore_queen.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    hero.set_script(load("res://player.gd"))
    arena.add_child(hero)
    hero.set_physics_process(false)
    var queen:Node2D=QUEEN.new()
    arena.add_child(queen)
    queen.set_process(false)
    queen.active=true
    queen.target=hero
    queen.global_position=Vector2(3000,480)
    for pattern in [0,1]:
        queen.pattern=pattern
        var radius:float=335 if pattern==0 else 280
        var inside:Vector2=queen.global_position+Vector2(radius-1,0)
        assert(queen.warned_attack_contains(inside))
        assert(not queen.warned_attack_contains(queen.global_position+Vector2(radius,0)))
        if pattern==0:
            assert(queen.warned_attack_contains(queen.global_position+Vector2(0,109)))
            assert(not queen.warned_attack_contains(queen.global_position+Vector2(0,110)))
        hero.health=hero.max_health
        hero._hurt_time=0
        hero.global_position=inside
        queen._attack()
        assert(hero.health<hero.max_health)
        hero.health=hero.max_health
        hero._hurt_time=0
        hero.global_position=queen.global_position+Vector2(radius,0)
        queen._attack()
        assert(hero.health==hero.max_health)
        print("SPORE QUEEN GROUND ATTACK %d BOUNDARIES: PASS" % pattern)
    queen.drop_mark_x=3000
    assert(queen.dive_attack_contains(Vector2(3081,605)))
    assert(not queen.dive_attack_contains(Vector2(3082,480)))
    assert(not queen.dive_attack_contains(Vector2(3000,606)))
    queen.phase=2
    queen.ceiling_mode=true
    queen.position=Vector2(3000,queen.CEILING_Y)
    queen.drop_warning=.01
    queen._ceiling_behavior(.02)
    assert(queen.drop_time>0)
    hero._hurt_time=0
    hero.health=hero.max_health
    hero.global_position=Vector2(3081,481)
    queen._ceiling_behavior(queen.DROP_DURATION+.01)
    assert(hero.health<hero.max_health and queen.floor_recovery>0)
    print("SPORE QUEEN CEILING DIVE COLLISION MATCHES RECTANGULAR WARNING: PASS")
    quit(0)
