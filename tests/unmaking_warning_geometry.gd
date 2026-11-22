extends SceneTree
const BOSS=preload("res://unmaking.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    hero.set_script(load("res://player.gd"))
    arena.add_child(hero)
    hero.set_physics_process(false)
    var boss:Node2D=BOSS.new()
    arena.add_child(boss)
    boss.set_process(false)
    boss.active=true
    boss.target=hero
    boss.global_position=Vector2(500,550)
    boss.marked=Vector2(750,550)
    for phase in [1,2]:
        boss.phase=phase
        for attack in range(3):
            boss.pattern=attack
            var center:Vector2=boss.global_position if attack!=2 else boss.marked
            var radius:float=330.0 if attack==0 else (285.0 if attack==1 else 91.0)
            if attack==0:
                assert(boss.warned_attack_contains(center+Vector2(329,194)))
                assert(not boss.warned_attack_contains(center+Vector2(330,0)))
                assert(not boss.warned_attack_contains(center+Vector2(0,195)))
            else:
                assert(boss.warned_attack_contains(center+Vector2(radius-1,0)))
                assert(not boss.warned_attack_contains(center+Vector2(radius,0)))
            hero.health=hero.max_health
            hero._hurt_time=0
            hero.global_position=center+Vector2(radius-1,0)
            boss._attack()
            assert(hero.health<hero.max_health)
            hero.health=hero.max_health
            hero._hurt_time=0
            hero.global_position=center+Vector2(radius,0)
            boss._attack()
            assert(hero.health==hero.max_health)
            print("UNMAKING PHASE %d PATTERN %d EXACT BOUNDARY: PASS" % [phase,attack])
    boss.phase=1
    boss.regeneration_used=false
    boss.regeneration_casting=false
    boss.health=boss.MAX_HEALTH
    boss.take_damage(2000)
    assert(boss.regeneration_casting and boss.health==boss.REGEN_THRESHOLD)
    boss._process(boss.REGEN_TOTAL+.1)
    assert(not boss.regeneration_casting and boss.health==boss.REGEN_TARGET)
    assert(boss.phase==2)
    print("UNMAKING SCRIPTED REGENERATION REMAINS IMMUNE AND ONE-TIME: PASS")
    quit(0)
