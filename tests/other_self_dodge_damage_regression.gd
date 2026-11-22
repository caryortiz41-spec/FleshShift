extends SceneTree
## Real Human dodge versus all Other Self mirror patterns in both phases.
const SELF=preload("res://other_self.gd")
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
    var reflection:Node2D=SELF.new()
    stage.add_child(reflection)
    reflection.set_process(false)
    reflection.position=Vector2(3200,320)
    reflection.active=true
    reflection.visible=true
    reflection.target=hero
    for phase in [1,2]:
        reflection.phase=phase
        for pattern in range(3):
            reflection.pattern=pattern
            hero.global_position=reflection.global_position+Vector2(110,0)
            reflection.frozen_target=hero.global_position
            hero._hurt_time=0
            hero._dodge_remaining=0
            hero._dodge_cooldown=0
            hero._facing=-1
            var before:float=hero.health
            Input.action_press("dodge")
            hero._physics_process(1.0/60.0)
            Input.action_release("dodge")
            assert(hero._dodge_remaining>0)
            assert(reflection.warned_attack_contains(hero.global_position))
            reflection._attack()
            assert(hero.health==before)
            hero._physics_process(.35)
            assert(hero._dodge_remaining==0)
            hero._hurt_time=0
            hero.global_position=reflection.global_position+Vector2(110,0)
            reflection.frozen_target=hero.global_position
            assert(reflection.warned_attack_contains(hero.global_position))
            reflection._attack()
            var expected:int=([28,24,32] if phase==1 else [36,31,39])[pattern]
            assert(is_equal_approx(hero.health,before-expected))
            print("OTHER SELF PHASE %d PATTERN %d DODGE / ORIGINAL %d DAMAGE: PASS" % [phase,pattern,expected])
    current_scene=null
    stage.queue_free()
    await process_frame
    quit(0)
