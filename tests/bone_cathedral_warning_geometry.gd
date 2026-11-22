extends SceneTree
const BONE=preload("res://bone_cathedral.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    hero.set_script(load("res://player.gd"))
    arena.add_child(hero)
    hero.set_physics_process(false)
    var boss:Node2D=BONE.new()
    arena.add_child(boss)
    boss.set_process(false)
    boss.active=true
    boss.target=hero
    boss.global_position=Vector2(500,500)
    boss.marked=Vector2(750,500)
    for phase in [1,2]:
        boss.phase=phase
        for attack in range(3):
            boss.pattern=attack
            var center:Vector2=boss.global_position if attack!=2 else boss.marked
            var edge:float=305.0 if attack==0 else (270.0 if attack==1 else 83.0)
            if attack==0:
                assert(boss.warned_attack_contains(center+Vector2(304,174)))
                assert(not boss.warned_attack_contains(center+Vector2(305,0)))
                assert(not boss.warned_attack_contains(center+Vector2(0,175)))
            else:
                assert(boss.warned_attack_contains(center+Vector2(edge-1,0)))
                assert(not boss.warned_attack_contains(center+Vector2(edge,0)))
            hero._hurt_time=0
            hero.health=hero.max_health
            hero.global_position=center+Vector2(edge-1,0)
            boss._attack()
            assert(hero.health<hero.max_health)
            hero._hurt_time=0
            hero.health=hero.max_health
            hero.global_position=center+Vector2(edge,0)
            boss._attack()
            assert(hero.health==hero.max_health)
            print("BONE CATHEDRAL PHASE %d PATTERN %d WARNING BOUNDARY: PASS" % [phase,attack])
    boss.pattern=2
    boss.marked=Vector2(750,500)
    assert(boss.warned_attack_contains(boss.marked))
    assert(not boss.warned_attack_contains(boss.marked+Vector2(100,0)))
    print("BONE SPIRE MARKER STAYS IN PLACE: PASS")
    quit(0)
