extends SceneTree
const FEATHER=preload("res://phoenix_feather.gd")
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
    hero.global_position=Vector2(390,350)
    hero._form=3
    hero._facing=1
    hero._launch_phoenix_feathers()
    var feathers:Array=get_nodes_in_group("phoenix_feather")
    assert(feathers.size()==3)
    assert(feathers[0].direction.y<0)
    assert(feathers[1].direction.y==0)
    assert(feathers[2].direction.y>0)
    print("PHOENIX AIRBORNE BASIC LAUNCHES THREE DISTINCT ANGLES: PASS")
    for f in feathers:
        f.set_physics_process(false)
    var dummy:=DUMMY.new()
    stage.add_child(dummy)
    dummy.global_position=Vector2(520,340)
    var feather:Node2D=feathers[1]
    feather._hit_segment(Vector2(420,350),Vector2(530,350))
    assert(feather.embedded)
    assert(dummy.hits==1)
    assert(is_equal_approx(dummy.received,12.0))
    feather._hit_segment(Vector2(420,350),Vector2(530,350))
    assert(dummy.hits==1)
    feather._advance_burn(.50)
    assert(dummy.hits==1)
    feather._advance_burn(.03)
    assert(dummy.hits==2 and is_equal_approx(dummy.received,16.0))
    feather._advance_burn(.52)
    assert(dummy.hits==3 and is_equal_approx(dummy.received,20.0))
    print("FEATHER IMPACT PLUS TWO NON-REPEATING BURN TICKS: PASS")
    var armored=load("res://armored_reliquary.gd").new()
    armored.set_physics_process(false)
    stage.add_child(armored)
    armored.global_position=Vector2(550,340)
    dummy.global_position=Vector2(200,200)
    var second:Node2D=feathers[0]
    var initial:float=armored.health
    second._hit_segment(Vector2(450,350),Vector2(560,350))
    assert(second.embedded)
    assert(armored.health<initial)
    assert(armored.shield_health==armored.SHIELD_HEALTH)
    print("FIRE FEATHERS RESPECT ARMORED TARGET RESISTANCE: PASS")
    quit(0)
