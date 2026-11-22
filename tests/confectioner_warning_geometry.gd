extends SceneTree
const CHEF=preload("res://confectioner.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    hero.set_script(load("res://player.gd"))
    arena.add_child(hero)
    hero.set_physics_process(false)
    var chef:Node2D=CHEF.new()
    arena.add_child(chef)
    chef.set_process(false)
    chef.active=true
    chef.visible=true
    chef.global_position=Vector2(450,500)
    chef.target=hero
    chef.marked=Vector2(710,500)
    for phase in [1,2]:
        chef.phase=phase
        for attack in range(3):
            chef.pattern=attack
            var center:Vector2=chef.global_position if attack!=2 else chef.marked
            var reach:float=305.0 if attack==0 else (255.0 if attack==1 else 77.0)
            if attack==0:
                assert(chef.warned_attack_contains(center+Vector2(304,174)))
                assert(not chef.warned_attack_contains(center+Vector2(305,0)))
                assert(not chef.warned_attack_contains(center+Vector2(0,175)))
            else:
                assert(chef.warned_attack_contains(center+Vector2(reach-1,0)))
                assert(not chef.warned_attack_contains(center+Vector2(reach,0)))
            hero.health=hero.max_health
            hero._hurt_time=0
            hero.global_position=center+Vector2(reach-1,0)
            chef._attack()
            assert(hero.health<hero.max_health)
            hero.health=hero.max_health
            hero._hurt_time=0
            hero.global_position=center+Vector2(reach,0)
            chef._attack()
            assert(hero.health==hero.max_health)
            print("CONFECTIONER PHASE %d PATTERN %d EXACT EDGE: PASS" % [phase,attack])
    chef.pattern=2
    chef.marked=Vector2(680,480)
    hero.global_position=chef.marked
    assert(chef.warned_attack_contains(hero.global_position))
    hero.global_position+=Vector2(120,0)
    assert(not chef.warned_attack_contains(hero.global_position))
    print("SUGAR CRASH TARGET MARKER DOES NOT TRACK THE PLAYER: PASS")
    quit(0)
