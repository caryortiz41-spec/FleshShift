extends SceneTree
const AUTHOR=preload("res://unwritten_author.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    hero.set_script(load("res://player.gd"))
    arena.add_child(hero)
    hero.set_physics_process(false)
    var boss:Node2D=AUTHOR.new()
    arena.add_child(boss)
    boss.set_process(false)
    boss.active=true
    boss.target=hero
    boss.global_position=Vector2(500,500)
    for phase in [1,2]:
        boss.phase=phase
        for pattern in [0,1]:
            boss.pattern=pattern
            var radius:float=345.0 if pattern==0 else 270.0
            assert(boss.warned_attack_contains(boss.global_position+Vector2(radius-1,0)))
            assert(not boss.warned_attack_contains(boss.global_position+Vector2(radius,0)))
            if pattern==0:
                assert(boss.warned_attack_contains(boss.global_position+Vector2(0,134)))
                assert(not boss.warned_attack_contains(boss.global_position+Vector2(0,135)))
            hero.health=hero.max_health
            hero._hurt_time=0
            hero.global_position=boss.global_position+Vector2(radius-1,0)
            boss._attack()
            assert(hero.health<hero.max_health)
            hero.health=hero.max_health
            hero._hurt_time=0
            hero.global_position=boss.global_position+Vector2(radius,0)
            boss._attack()
            assert(hero.health==hero.max_health)
            print("AUTHOR PHASE %d ATTACK %d HITBOX EDGE: PASS" % [phase,pattern])
    boss.ink_shift_warning=.5
    assert(not boss.can_receive_attack_at(boss.global_position,200,1,true))
    print("AUTHOR REMAINS INVULNERABLE WHILE REWRITING POSITION: PASS")
    quit(0)
