extends SceneTree
## Actual Human dodge vs. Spore Queen ground attacks and phase-two ceiling dive.
const QUEEN=preload("res://spore_queen.gd")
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
    var queen:Node2D=QUEEN.new()
    stage.add_child(queen)
    queen.set_process(false)
    queen.active=true
    queen.visible=true
    queen.global_position=Vector2(3000,481)
    queen.target=hero
    queen.phase=1
    for pattern in range(2):
        queen.pattern=pattern
        hero.global_position=queen.global_position+Vector2(75,0)
        hero._hurt_time=0
        hero._dodge_remaining=0
        hero._dodge_cooldown=0
        hero._facing=-1
        var before:float=hero.health
        Input.action_press("dodge")
        hero._physics_process(1.0/60.0)
        Input.action_release("dodge")
        assert(hero._dodge_remaining>0)
        assert(queen.warned_attack_contains(hero.global_position))
        queen._attack()
        assert(hero.health==before)
        hero._physics_process(.35)
        assert(hero._dodge_remaining==0)
        hero._hurt_time=0
        hero.global_position=queen.global_position+Vector2(75,0)
        queen._attack()
        var expected:int=[24,20][pattern]
        assert(is_equal_approx(hero.health,before-expected))
        print("SPORE QUEEN GROUND PATTERN %d DODGE / %d DAMAGE: PASS" % [pattern,expected])
    queen.phase=2
    queen.ceiling_mode=true
    queen.position=Vector2(3000,queen.CEILING_Y)
    queen.drop_mark_x=3000
    hero.global_position=Vector2(3050,queen.FLOOR_Y)
    hero._hurt_time=0
    hero._dodge_remaining=0
    hero._dodge_cooldown=0
    hero._facing=-1
    queen.drop_warning=.01
    queen._ceiling_behavior(.02)
    assert(queen.drop_time>0)
    var before_dive:float=hero.health
    Input.action_press("dodge")
    hero._physics_process(1.0/60.0)
    Input.action_release("dodge")
    assert(hero._dodge_remaining>0)
    assert(queen.dive_attack_contains(hero.global_position))
    queen._ceiling_behavior(queen.DROP_DURATION+.01)
    assert(hero.health==before_dive)
    assert(queen.floor_recovery>0)
    queen.floor_recovery=0
    queen.position=Vector2(3000,queen.CEILING_Y)
    queen.drop_warning=.01
    queen._ceiling_behavior(.02)
    hero._physics_process(.35)
    assert(hero._dodge_remaining==0)
    hero._hurt_time=0
    hero.global_position=Vector2(3050,queen.FLOOR_Y)
    queen._ceiling_behavior(queen.DROP_DURATION+.01)
    assert(is_equal_approx(hero.health,before_dive-35.0))
    print("SPORE QUEEN PHASE-TWO CEILING DIVE DODGE / 35 DAMAGE: PASS")
    current_scene=null
    stage.queue_free()
    await process_frame
    quit(0)
