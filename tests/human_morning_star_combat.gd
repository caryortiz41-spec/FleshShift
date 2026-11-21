extends SceneTree
## Human chain morning star: three rising-reach hits, resets on timeout.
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
    hero._facing=1
    hero._human_combo_step=0
    hero._human_combo_window=0
    hero.global_position=Vector2(300,490)
    var target:=DUMMY.new()
    stage.add_child(target)
    target.global_position=hero.global_position+Vector2(84,0)
    hero._human_morning_star_attack()
    assert(hero._human_last_swing==0 and hero._human_combo_step==1)
    assert(target.hits==1 and is_equal_approx(target.received,18.0))
    hero._human_morning_star_attack()
    assert(hero._human_last_swing==1 and hero._human_combo_step==2)
    assert(target.hits==2 and is_equal_approx(target.received,41.0))
    hero._human_morning_star_attack()
    assert(hero._human_last_swing==2 and hero._human_combo_step==0)
    assert(target.hits==3 and is_equal_approx(target.received,72.0))
    print("MORNING STAR THREE-STRIKE COMBO DAMAGE AND ORDER: PASS")
    target.global_position=hero.global_position+Vector2(133,0)
    hero._human_combo_window=0
    hero._human_morning_star_attack()
    assert(target.hits==3)
    assert(hero._human_last_swing==0)
    hero._human_morning_star_attack()
    assert(target.hits==3)
    hero._human_morning_star_attack()
    assert(target.hits==4)
    print("LONG FINISHER REACH AND COMBO TIMEOUT RESET: PASS")
    target.global_position=hero.global_position+Vector2(-60,0)
    hero._human_combo_window=0
    hero._human_morning_star_attack()
    assert(target.hits==4)
    print("CHAIN STRIKES FACE FORWARD, NO REAR HIT: PASS")
    quit(0)
