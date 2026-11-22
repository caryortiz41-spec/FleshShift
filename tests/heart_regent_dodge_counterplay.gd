extends SceneTree
## Human invulnerability against genuine Heart Regent slam / phase-II pulse.
const BOSS=preload("res://boss.gd")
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
    hero.health=250
    hero.max_health=250
    hero.global_position=Vector2(2290,320)
    hero._facing=-1
    var boss:CharacterBody2D=BOSS.new()
    stage.add_child(boss)
    boss.set_physics_process(false)
    boss.global_position=Vector2(2400,320)
    boss.encounter_active=true
    boss.entrance_complete=true
    boss.visible=true
    boss.health=420
    boss._target=hero
    boss._windup=.5
    var initial_health:float=hero.health
    Input.action_press("dodge")
    hero._physics_process(1.0/60.0)
    Input.action_release("dodge")
    assert(hero._dodge_remaining>0)
    boss._physics_process(.51)
    assert(boss._windup<=0 and boss._slam_flash>0)
    assert(hero.health==initial_health)
    print("HEART REGENT REAL SLAM BLOCKED DURING HUMAN DODGE: PASS")
    hero._physics_process(.33)
    assert(hero._dodge_remaining==0)
    hero._hurt_time=0
    boss._windup=.2
    boss._physics_process(.21)
    assert(hero.health==initial_health-22)
    print("HEART REGENT SLAM DAMAGES HUMAN AFTER DODGE EXPIRES: PASS")
    hero._hurt_time=0
    boss.health=180
    boss.phase=2
    boss._pulse_warning=.2
    hero._dodge_cooldown=0
    Input.action_press("dodge")
    hero._physics_process(1.0/60.0)
    Input.action_release("dodge")
    var hp_before:float=hero.health
    boss._physics_process(.21)
    assert(boss._pulse_warning<=0 and boss._pulse_flash>0)
    assert(hero.health==hp_before)
    print("PHASE-II 250PX HEART PULSE BLOCKED BY DODGE I-FRAMES: PASS")
    hero._physics_process(.34)
    hero._hurt_time=0
    boss._pulse_warning=.17
    boss._physics_process(.18)
    assert(hero.health==hp_before-17)
    print("PHASE-II PULSE DEALS ORIGINAL DAMAGE AFTER DODGE: PASS")
    hero._hurt_time=0
    boss._windup=.16
    var pre_enraged_slam:float=hero.health
    boss._physics_process(.17)
    assert(is_equal_approx(hero.health,pre_enraged_slam-29.0))
    print("PHASE-II ENRAGED SLAM USES ITS ORIGINAL 29 DAMAGE: PASS")
    hero._hurt_time=0
    hero._attack_time=0
    hero.global_position=boss.global_position+Vector2(-68,0)
    hero._facing=1
    var before_boss:float=boss.health
    Input.action_press("attack")
    hero._physics_process(1.0/60.0)
    Input.action_release("attack")
    assert(boss.health<before_boss)
    assert(is_equal_approx(before_boss-boss.health,hero.HUMAN_CHAIN_DAMAGE[0]))
    print("HUMAN MORNING-STAR COUNTERATTACK HITS ACTIVE HEART REGENT: PASS")
    current_scene=null
    stage.queue_free()
    await process_frame
    quit(0)
