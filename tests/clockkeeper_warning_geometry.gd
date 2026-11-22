extends SceneTree
const CLOCK=preload("res://last_clockkeeper.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    hero.set_script(load("res://player.gd"))
    arena.add_child(hero)
    hero.set_physics_process(false)
    var boss:Node2D=CLOCK.new()
    arena.add_child(boss)
    boss.set_process(false)
    boss.active=true
    boss.target=hero
    boss.global_position=Vector2(500,500)
    for phase in [1,2]:
        boss.phase=phase
        for pattern in range(3):
            boss.pattern=pattern
            var reach:float=[310.0,245.0,365.0][pattern]
            assert(boss.warned_attack_contains(boss.global_position+Vector2(reach-1,0)))
            assert(not boss.warned_attack_contains(boss.global_position+Vector2(reach,0)))
            if pattern==0:
                assert(boss.warned_attack_contains(boss.global_position+Vector2(0,164)))
                assert(not boss.warned_attack_contains(boss.global_position+Vector2(0,165)))
            hero.health=hero.max_health
            hero._hurt_time=0
            hero.temporal_slow_remaining=0
            hero.global_position=boss.global_position+Vector2(reach-1,0)
            boss._attack()
            assert(hero.health<hero.max_health)
            if pattern==2:
                assert(hero.temporal_slow_remaining>0)
                assert(boss.snare_impact_flash>0)
            hero.health=hero.max_health
            hero._hurt_time=0
            hero.temporal_slow_remaining=0
            hero.global_position=boss.global_position+Vector2(reach,0)
            boss._attack()
            assert(hero.health==hero.max_health)
            assert(hero.temporal_slow_remaining==0)
            print("CLOCKKEEPER PHASE %d ATTACK %d BOUNDARY: PASS" % [phase,pattern])
    quit(0)
