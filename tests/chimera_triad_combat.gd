extends SceneTree
const DUMMY=preload("res://tests/signature_target_dummy.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://void.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    var hero:CharacterBody2D=stage.player
    hero.set_physics_process(false)
    hero._form=15
    hero._facing=1
    hero.global_position=Vector2(3400,490)
    for foe in get_nodes_in_group("enemy"):
        foe.remove_from_group("enemy")
    var dummy:=DUMMY.new()
    stage.add_child(dummy)
    dummy.global_position=Vector2(3500,490)
    hero._chimera_triad_attack()
    assert(hero._chimera_last_style==0 and hero._chimera_cycle_step==1)
    assert(dummy.hits==1 and dummy.received==72.0)
    print("CHIMERA FIRST TECHNIQUE: HEAVY CLEAVE: PASS")
    hero._chimera_triad_attack()
    assert(hero._chimera_last_style==1 and hero._chimera_cycle_step==2)
    var feathers:Array=get_nodes_in_group("phoenix_feather")
    assert(feathers.size()==3)
    for feather in feathers:
        assert(feather.base_damage==22)
        feather.set_physics_process(false)
    print("CHIMERA SECOND TECHNIQUE: THREE HIGH-POWER FIRE FEATHERS: PASS")
    hero._chimera_triad_attack()
    assert(hero._chimera_last_style==2 and hero._chimera_cycle_step==0)
    assert(get_nodes_in_group("gravity_well").size()==1)
    print("CHIMERA THIRD TECHNIQUE: GRAVITY RUPTURE: PASS")
    hero._chimera_triad_attack()
    assert(hero._chimera_last_style==0 and hero._chimera_cycle_step==1)
    hero.select_hero(0)
    assert(hero._chimera_cycle_step==0)
    print("CHIMERA ROTATION REPEATS AND RESETS UPON MORPH: PASS")
    quit(0)
