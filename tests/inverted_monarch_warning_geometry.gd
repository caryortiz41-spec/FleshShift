extends SceneTree
const MONARCH=preload("res://inverted_monarch.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    hero.set_script(load("res://player.gd"))
    arena.add_child(hero)
    hero.set_physics_process(false)
    var boss:Node2D=MONARCH.new()
    arena.add_child(boss)
    boss.set_process(false)
    boss.active=true
    boss.target=hero
    boss.global_position=Vector2(500,500)
    for phase in [1,2]:
        boss.phase=phase
        for attack in [0,1]:
            boss.pattern=attack
            var reach:float=330 if attack==0 else 260
            assert(boss.warned_attack_contains(boss.global_position+Vector2(reach-1,0)))
            assert(not boss.warned_attack_contains(boss.global_position+Vector2(reach,0)))
            if attack==0:
                assert(boss.warned_attack_contains(boss.global_position+Vector2(0,139)))
                assert(not boss.warned_attack_contains(boss.global_position+Vector2(0,140)))
            hero.health=hero.max_health
            hero._hurt_time=0
            hero.global_position=boss.global_position+Vector2(reach-1,0)
            boss._attack()
            assert(hero.health<hero.max_health)
            hero.health=hero.max_health
            hero._hurt_time=0
            hero.global_position=boss.global_position+Vector2(reach,0)
            boss._attack()
            assert(hero.health==hero.max_health)
            print("INVERTED MONARCH PHASE %d ATTACK %d EXACT EDGE: PASS" % [phase,attack])
    quit(0)
