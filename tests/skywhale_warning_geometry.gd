extends SceneTree
## Both Skywhale attack types have accurate safe boundaries in either phase.
const WHALE=preload("res://skywhale.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var root_node:=Node2D.new()
    root.add_child(root_node)
    var hero:=CharacterBody2D.new()
    hero.set_script(load("res://player.gd"))
    root_node.add_child(hero)
    hero.set_physics_process(false)
    var whale:Node2D=WHALE.new()
    root_node.add_child(whale)
    whale.set_process(false)
    whale.state="fight"
    whale.combat_enabled=true
    whale._target=hero
    for phase in [1,2]:
        whale.phase=phase
        for kind in [0,1]:
            whale._attack_type=kind
            var center:Vector2=whale.CENTER
            if kind==0:
                assert(whale.warned_attack_contains(center+Vector2(489,87)))
                assert(not whale.warned_attack_contains(center+Vector2(490,0)))
                assert(not whale.warned_attack_contains(center+Vector2(0,88)))
            else:
                var radius:float=230 if phase==1 else 295
                assert(whale.warned_attack_contains(center+Vector2(radius-1,0)))
                assert(not whale.warned_attack_contains(center+Vector2(radius,0)))
            hero.health=hero.max_health
            hero._hurt_time=0
            hero.global_position=center+Vector2(0,87) if kind==0 else center+Vector2(229 if phase==1 else 294,0)
            whale._strike()
            assert(hero.health<hero.max_health)
            hero.health=hero.max_health
            hero._hurt_time=0
            hero.global_position=center+Vector2(0,88) if kind==0 else center+Vector2(230 if phase==1 else 295,0)
            whale._strike()
            assert(hero.health==hero.max_health)
            print("SKYWHALE PHASE %d ATTACK %d BOUNDARIES: PASS" % [phase,kind])
    quit(0)
