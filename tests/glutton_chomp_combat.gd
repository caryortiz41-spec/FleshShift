extends SceneTree
const DUMMY=preload("res://tests/signature_target_dummy.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://sugar.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    var hero:CharacterBody2D=stage.player
    hero.set_physics_process(false)
    hero._form=12
    hero._facing=1
    hero.health=50
    hero.global_position=Vector2(3300,490)
    for foe in get_nodes_in_group("enemy"):
        foe.remove_from_group("enemy")
    var target:=DUMMY.new()
    var second:=DUMMY.new()
    stage.add_child(target)
    stage.add_child(second)
    target.global_position=Vector2(3380,476)
    second.global_position=Vector2(3180,476)
    hero._start_glutton_chomp()
    var attack:Node2D=get_nodes_in_group("glutton_chomp")[0]
    attack.set_physics_process(false)
    attack._physics_process(.10)
    assert(target.hits==0 and hero.health==50)
    attack._physics_process(.02)
    assert(target.hits==1 and target.received==29)
    assert(hero.health==55)
    print("GLUTTON TELEGRAPH THEN FIRST BITE WITH RECOVERY: PASS")
    attack._physics_process(.24)
    assert(target.hits==2 and target.received==67 and hero.health==60)
    assert(second.hits==0)
    attack._physics_process(.05)
    assert(target.hits==2)
    print("SECOND BITE HITS ONCE, BACKSIDE SAFE: PASS")
    hero.health=hero.max_health-1
    hero._facing=-1
    hero._start_glutton_chomp()
    var other:Node2D=get_nodes_in_group("glutton_chomp")[1]
    other.set_physics_process(false)
    other._physics_process(.12)
    assert(second.hits==1 and target.hits==2)
    assert(hero.health==hero.max_health)
    print("REVERSED MAW AND CAPPED LIFE-STEAL: PASS")
    quit(0)
