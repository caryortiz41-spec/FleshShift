extends SceneTree
const SELF=preload("res://other_self.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    hero.set_script(load("res://player.gd"))
    arena.add_child(hero)
    hero.set_physics_process(false)
    var boss:Node2D=SELF.new()
    arena.add_child(boss)
    boss.set_process(false)
    boss.active=true
    boss.target=hero
    boss.global_position=Vector2(500,500)
    boss.frozen_target=Vector2(750,500)
    for phase in [1,2]:
        boss.phase=phase
        for pattern in range(3):
            boss.pattern=pattern
            var center:Vector2=boss.global_position if pattern!=2 else boss.frozen_target
            var reach:float=[300.0,245.0,70.0][pattern]
            assert(boss.warned_attack_contains(center+Vector2(reach-1,0)))
            assert(not boss.warned_attack_contains(center+Vector2(reach,0)))
            if pattern==0:
                assert(boss.warned_attack_contains(center+Vector2(0,159)))
                assert(not boss.warned_attack_contains(center+Vector2(0,160)))
            hero.health=hero.max_health
            hero._hurt_time=0
            hero.global_position=center+Vector2(reach-1,0)
            boss._attack()
            assert(hero.health<hero.max_health)
            hero.health=hero.max_health
            hero._hurt_time=0
            hero.global_position=center+Vector2(reach,0)
            boss._attack()
            assert(hero.health==hero.max_health)
            print("OTHER SELF PHASE %d PATTERN %d EDGE: PASS" % [phase,pattern])
    boss.pattern=2
    boss.frozen_target=Vector2(750,500)
    assert(boss.warned_attack_contains(boss.frozen_target))
    assert(not boss.warned_attack_contains(boss.frozen_target+Vector2(90,0)))
    boss.step_warning=.4
    assert(not boss.can_receive_attack_at(boss.global_position,200,1,true))
    print("ECHO TARGET LOCK AND MIRROR STEP IMMUNITY: PASS")
    quit(0)
