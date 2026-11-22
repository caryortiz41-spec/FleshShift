extends SceneTree
## Human dodge versus real Skywhale tidal sweep and pressure pulse, both phases.
const WHALE=preload("res://skywhale.gd")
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
    var whale:Node2D=WHALE.new()
    stage.add_child(whale)
    whale.set_process(false)
    whale.state="fight"
    whale.combat_enabled=true
    whale._target=hero
    for phase in [1,2]:
        whale.phase=phase
        for kind in range(2):
            whale._attack_type=kind
            hero.global_position=whale.CENTER+Vector2(75,0)
            hero._hurt_time=0
            hero._dodge_remaining=0
            hero._dodge_cooldown=0
            hero._facing=-1
            var before:float=hero.health
            Input.action_press("dodge")
            hero._physics_process(1.0/60.0)
            Input.action_release("dodge")
            assert(hero._dodge_remaining>0)
            assert(whale.warned_attack_contains(hero.global_position))
            whale._strike()
            assert(hero.health==before)
            hero._physics_process(.35)
            assert(hero._dodge_remaining==0)
            hero._hurt_time=0
            hero.global_position=whale.CENTER+Vector2(75,0)
            assert(whale.warned_attack_contains(hero.global_position))
            whale._strike()
            var expected:int=([24,20] if phase==1 else [31,27])[kind]
            assert(is_equal_approx(hero.health,before-expected))
            print("SKYWHALE PHASE %d ATTACK %d DODGE / ORIGINAL %d DAMAGE: PASS" % [phase,kind,expected])
    current_scene=null
    stage.queue_free()
    await process_frame
    quit(0)
