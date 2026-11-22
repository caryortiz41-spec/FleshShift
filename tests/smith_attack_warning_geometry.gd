extends SceneTree
## Smith pattern shapes match the hit geometry in either phase, including boundaries.
const SMITH=preload("res://first_smith.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    hero.set_script(load("res://player.gd"))
    arena.add_child(hero)
    hero.set_physics_process(false)
    var smith:Node2D=SMITH.new()
    arena.add_child(smith)
    smith.set_process(false)
    smith.global_position=Vector2(400,500)
    smith.active=true
    smith.visible=true
    smith.target=hero
    smith.marked=Vector2(650,500)
    for phase in [1,2]:
        smith.phase=phase
        for attack in range(3):
            smith.pattern=attack
            var middle:Vector2=smith.global_position if attack!=2 else smith.marked
            var reach:float=320.0 if attack==0 else (280.0 if attack==1 else 85.0)
            if attack==0:
                assert(smith.warned_attack_contains(middle+Vector2(319,184)))
                assert(not smith.warned_attack_contains(middle+Vector2(320,0)))
                assert(not smith.warned_attack_contains(middle+Vector2(0,185)))
                assert(not smith.warned_attack_contains(middle+Vector2(321,186)))
            else:
                assert(smith.warned_attack_contains(middle+Vector2(reach-1,0)))
                assert(not smith.warned_attack_contains(middle+Vector2(reach,0)))
                assert(not smith.warned_attack_contains(middle+Vector2(reach+1,0)))
            hero.health=hero.max_health
            hero._hurt_time=0
            hero.global_position=middle+Vector2(reach-1,0)
            smith._attack()
            assert(hero.health<hero.max_health)
            hero.health=hero.max_health
            hero._hurt_time=0
            hero.global_position=middle+Vector2(reach,0)
            smith._attack()
            assert(hero.health==hero.max_health)
            print("FIRST SMITH PHASE %d PATTERN %d EDGE GEOMETRY: PASS" % [phase,attack])
    # Marked strike locks in at warning start, without tracking a moving player.
    smith.pattern=2
    smith.marked=Vector2(640,480)
    hero.global_position=Vector2(640,480)
    assert(smith.warned_attack_contains(hero.global_position))
    hero.global_position+=Vector2(120,0)
    assert(not smith.warned_attack_contains(hero.global_position))
    print("STAR HAMMER WARNING LOCKS ITS ORIGINAL TARGET: PASS")
    quit(0)
