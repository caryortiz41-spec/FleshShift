extends SceneTree
## Real Human dodge versus all Clockkeeper time attacks and snare in both phases.
const CLOCK=preload("res://last_clockkeeper.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    var hero:CharacterBody2D=stage.player
    hero.set_physics_process(false)
    hero._form=0
    hero.max_health=500
    hero.health=500
    var clockkeeper:Node2D=CLOCK.new()
    stage.add_child(clockkeeper)
    clockkeeper.set_process(false)
    clockkeeper.position=Vector2(3200,320)
    clockkeeper.active=true
    clockkeeper.visible=true
    clockkeeper.target=hero
    for phase in [1,2]:
        clockkeeper.phase=phase
        for pattern in range(3):
            clockkeeper.pattern=pattern
            hero.global_position=clockkeeper.global_position+Vector2(110,0)
            hero._hurt_time=0
            hero.temporal_slow_remaining=0
            hero.temporal_slow_total=0
            hero._dodge_remaining=0
            hero._dodge_cooldown=0
            hero._facing=-1
            var before:float=hero.health
            Input.action_press("dodge")
            hero._physics_process(1.0/60.0)
            Input.action_release("dodge")
            assert(hero._dodge_remaining>0)
            assert(clockkeeper.warned_attack_contains(hero.global_position))
            clockkeeper._attack()
            assert(hero.health==before)
            if pattern==2:assert(hero.temporal_slow_remaining==0.0)
            hero._physics_process(.35)
            assert(hero._dodge_remaining==0)
            hero._hurt_time=0
            hero.global_position=clockkeeper.global_position+Vector2(110,0)
            assert(clockkeeper.warned_attack_contains(hero.global_position))
            clockkeeper._attack()
            if pattern==2:
                assert(hero.temporal_slow_remaining>0.0)
                hero.temporal_slow_remaining=0.0
                hero.temporal_slow_total=0.0
            var expected:int=([27,23,9] if phase==1 else [34,32,13])[pattern]
            assert(is_equal_approx(hero.health,before-expected))
            print("CLOCKKEEPER PHASE %d PATTERN %d DODGE / ORIGINAL %d DAMAGE: PASS" % [phase,pattern,expected])
    current_scene=null
    stage.queue_free()
    await process_frame
    quit(0)
