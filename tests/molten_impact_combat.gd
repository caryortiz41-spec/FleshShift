extends SceneTree
const DUMMY=preload("res://tests/signature_target_dummy.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://forge.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    var hero:CharacterBody2D=stage.player
    hero.set_physics_process(false)
    hero._form=14
    hero._facing=1
    hero.global_position=Vector2(3570,490)
    for foe in get_nodes_in_group("enemy"):
        foe.remove_from_group("enemy")
    var close:=DUMMY.new()
    var far:=DUMMY.new()
    var behind:=DUMMY.new()
    stage.add_child(close)
    stage.add_child(far)
    stage.add_child(behind)
    close.global_position=Vector2(3655,473)
    far.global_position=Vector2(3775,473)
    behind.global_position=Vector2(3480,473)
    hero._slam_molten_hammer()
    var impact:Node2D=get_nodes_in_group("molten_impact")[0]
    impact.set_physics_process(false)
    impact._physics_process(.2)
    assert(close.hits==0 and far.hits==0)
    impact._physics_process(.05)
    assert(close.hits==1 and far.hits==0 and behind.hits==0)
    assert(close.received==56)
    print("MOLTEN SMASH IS TELEGRAPHED WITH A SINGLE HEAVY HIT: PASS")
    impact._physics_process(.55)
    assert(close.hits==2 and far.hits==0)
    assert(close.received==65)
    impact._physics_process(1.15)
    assert(impact.pulse_count==3)
    assert(close.hits==4 and behind.hits==0)
    assert(close.received==83)
    assert(hero.health==hero.max_health)
    print("THREE LINGERING HEAT PULSES, SAFE PLAYER AND BEHIND: PASS")
    hero._facing=-1
    hero._slam_molten_hammer()
    var reverse:Node2D=get_nodes_in_group("molten_impact")[1]
    reverse.set_physics_process(false)
    reverse._physics_process(.25)
    assert(behind.hits==1 and close.hits==4)
    print("HEAVY HAMMER SWINGS IN EITHER DIRECTION: PASS")
    quit(0)
