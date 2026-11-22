extends SceneTree
## Dollmaker directional lash and falling-string box agree with damaging hits.
const DOLL=preload("res://dollmaker.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    hero.set_script(load("res://player.gd"))
    arena.add_child(hero)
    hero.set_physics_process(false)
    var doll:CharacterBody2D=DOLL.new()
    arena.add_child(doll)
    doll.set_physics_process(false)
    doll.encounter_active=true
    doll.global_position=Vector2(450,500)
    doll._target=hero
    for phase in [1,2]:
        doll.phase=phase
        for facing in [-1.0,1.0]:
            doll._locked_attack_facing=facing
            doll._attack_kind=0
            var along:Vector2=doll.global_position+Vector2(facing*240,90)
            assert(doll.warned_attack_contains(along))
            assert(not doll.warned_attack_contains(doll.global_position+Vector2(facing*250,0)))
            assert(not doll.warned_attack_contains(doll.global_position+Vector2(facing*150,100)))
            assert(not doll.warned_attack_contains(doll.global_position+Vector2(-facing*45,0)))
            hero.health=hero.max_health
            hero._hurt_time=0
            hero.global_position=along
            doll._resolve_attack()
            assert(hero.health<hero.max_health)
            hero.health=hero.max_health
            hero._hurt_time=0
            hero.global_position=doll.global_position+Vector2(-facing*45,0)
            doll._resolve_attack()
            assert(hero.health==hero.max_health)
            print("DOLLMAKER PHASE %d FACING %+d THREAD LASH SAFE REAR: PASS" % [phase,int(facing)])
        doll._attack_kind=1
        assert(doll.warned_attack_contains(doll.global_position+Vector2(154,124)))
        assert(not doll.warned_attack_contains(doll.global_position+Vector2(156,0)))
        assert(not doll.warned_attack_contains(doll.global_position+Vector2(0,125)))
        hero.health=hero.max_health
        hero._hurt_time=0
        hero.global_position=doll.global_position+Vector2(154,124)
        doll._resolve_attack()
        assert(hero.health<hero.max_health)
        print("DOLLMAKER PHASE %d FALLING STRINGS BOUNDARIES: PASS" % phase)
    quit(0)
