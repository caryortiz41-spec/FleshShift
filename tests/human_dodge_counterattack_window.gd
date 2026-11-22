extends SceneTree
## Verify real Human dodge timing, invulnerability and counterattack hit logic.
const DUMMY=preload("res://tests/signature_target_dummy.gd")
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
    hero.health=150
    hero.max_health=150
    hero.global_position=Vector2(2100,320)
    hero._facing=1
    var dummy:Node2D=DUMMY.new()
    stage.add_child(dummy)
    dummy.global_position=hero.global_position+Vector2(100,0)
    var starting_hp:float=hero.health
    Input.action_press("dodge")
    hero._physics_process(1.0/60.0)
    Input.action_release("dodge")
    assert(hero._dodge_remaining>0.0)
    assert(hero._dodge_cooldown>hero._dodge_remaining)
    assert(hero.velocity.x>0)
    var first_cooldown:float=hero._dodge_cooldown
    hero.take_damage(25)
    assert(hero.health==starting_hp)
    print("HUMAN DODGE BLOCKS REAL DAMAGE AND PROPELS HERO: PASS")
    hero._physics_process(.12)
    assert(hero._dodge_remaining>0.0)
    hero.take_damage(30)
    assert(hero.health==starting_hp)
    print("DODGE I-FRAMES HOLD DURING ACTIVE DODGE WINDOW: PASS")
    hero._physics_process(.25)
    assert(hero._dodge_remaining==0.0)
    assert(hero._dodge_cooldown>0.0)
    hero.take_damage(18)
    assert(hero.health==starting_hp-18)
    print("DODGE ENDS AND ORDINARY DAMAGE RESUMES: PASS")
    # Attempt a second dodge while still cooling down.
    hero._hurt_time=0
    Input.action_press("dodge")
    hero._physics_process(1.0/60.0)
    Input.action_release("dodge")
    assert(hero._dodge_remaining==0.0)
    assert(hero._dodge_cooldown<first_cooldown)
    print("SHARED DODGE COOLDOWN PREVENTS IMMEDIATE REPEAT: PASS")
    hero._attack_time=0
    hero._hurt_time=0
    hero.global_position=Vector2(2100,320)
    dummy.global_position=Vector2(2175,320)
    hero._facing=1
    Input.action_press("attack")
    hero._physics_process(1.0/60.0)
    Input.action_release("attack")
    assert(dummy.hits==1)
    assert(dummy.received==hero.HUMAN_CHAIN_DAMAGE[0])
    print("HUMAN COUNTERATTACK CONNECTS THROUGH ACTUAL ATTACK INPUT: PASS")
    current_scene=null
    stage.queue_free()
    await process_frame
    quit(0)
